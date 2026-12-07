// screenshot: save the X screen, the focused window or a clicked window as a
// PNG. Linked dynamically against the shared libX11 and libz on the desktop
// image; the PNG encoder is the few lines below, so libpng is not needed.
//
//   screenshot [-c] [-d seconds] [-u | -s] [file.png]
//
//   -c    also copy the image to the clipboard (CLIPBOARD, as image/png)
//   -d N  wait N seconds first
//   -u    the focused window instead of the whole screen
//   -s    click a window to capture (Escape or right-click cancels)
//
// X keeps no clipboard contents itself: with -c a background copy of this
// program owns the CLIPBOARD selection and hands the PNG to whoever pastes,
// until something else is copied.
//
// Without a file name the PNG goes to $HOME (or /home/serval, else /tmp) as
// screenshot-YYYYmmdd-HHMMSS.png. The path written is printed on stdout.
#include <X11/Xatom.h>
#include <X11/Xlib.h>
#include <X11/Xutil.h>
#include <X11/cursorfont.h>
#include <X11/keysym.h>
#include <zlib.h>

#include <errno.h>
#include <fcntl.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

static void put32(unsigned char *p, uint32_t v)
{
    p[0] = v >> 24;
    p[1] = v >> 16;
    p[2] = v >> 8;
    p[3] = v;
}

// The PNG is built in memory so that -c can serve the same bytes on the
// clipboard that went to the file.
struct png {
    unsigned char *data;
    size_t len;
};

static void chunk(struct png *png, const char *type, const unsigned char *data, uint32_t len)
{
    unsigned char *p = png->data + png->len;
    put32(p, len);
    memcpy(p + 4, type, 4);
    if (len)
        memcpy(p + 8, data, len);
    put32(p + 8 + len, (uint32_t)crc32(0, p + 4, 4 + len));
    png->len += 12 + len;
}

// rows: height lines of 1 + width * 3 bytes, each starting with its filter byte.
static int encode_png(struct png *png, const unsigned char *rows, int width, int height)
{
    uLong raw = (uLong)height * (1 + (uLong)width * 3);
    uLongf packed = compressBound(raw);
    unsigned char *idat = malloc(packed);
    if (!idat || compress2(idat, &packed, rows, raw, 6) != Z_OK) {
        free(idat);
        return -1;
    }
    png->data = malloc(8 + 25 + 12 + packed + 12);
    if (!png->data) {
        free(idat);
        return -1;
    }
    static const unsigned char signature[8] = {0x89, 'P', 'N', 'G', '\r', '\n', 0x1a, '\n'};
    memcpy(png->data, signature, 8);
    png->len = 8;
    unsigned char ihdr[13];
    put32(ihdr, width);
    put32(ihdr + 4, height);
    ihdr[8] = 8;  // bit depth
    ihdr[9] = 2;  // truecolour RGB
    ihdr[10] = ihdr[11] = ihdr[12] = 0;
    chunk(png, "IHDR", ihdr, 13);
    chunk(png, "IDAT", idat, packed);
    chunk(png, "IEND", NULL, 0);
    free(idat);
    return 0;
}

static int write_file(const char *path, const struct png *png)
{
    FILE *f = fopen(path, "wb");
    if (!f) {
        fprintf(stderr, "screenshot: %s: %s\n", path, strerror(errno));
        return -1;
    }
    int ok = fwrite(png->data, 1, png->len, f) == png->len;
    ok = (fclose(f) == 0) && ok;
    if (!ok) {
        fprintf(stderr, "screenshot: %s: write failed\n", path);
        unlink(path);
        return -1;
    }
    return 0;
}

static int mask_shift(unsigned long mask)
{
    int shift = 0;
    while (mask && !(mask & 1)) {
        mask >>= 1;
        shift++;
    }
    return shift;
}

static unsigned scale(unsigned long pixel, unsigned long mask, int shift)
{
    unsigned long max = mask >> shift;
    unsigned long v = (pixel & mask) >> shift;
    return max == 255 ? (unsigned)v : max ? (unsigned)(v * 255 / max) : 0;
}

// Convert an XImage to PNG rows. Each row uses the Sub filter (the
// difference from the pixel to its left), which shrinks flat desktop areas.
static unsigned char *image_rows(XImage *img, Display *dpy, Visual *visual, Colormap cmap)
{
    int w = img->width, h = img->height;
    size_t stride = 1 + (size_t)w * 3;
    unsigned char *rows = malloc(stride * h);
    if (!rows)
        return NULL;
    unsigned long rm = img->red_mask, gm = img->green_mask, bm = img->blue_mask;
    int truecolor = rm && gm && bm;
    int rs = mask_shift(rm), gs = mask_shift(gm), bs = mask_shift(bm);
    int fast = truecolor && img->bits_per_pixel == 32 && rm == 0xff0000 && gm == 0xff00 &&
               bm == 0xff && img->byte_order == LSBFirst;
    XColor *palette = NULL;
    if (!truecolor) {
        // Pseudo-colour visuals: look every colour up once.
        int n = visual->map_entries;
        palette = calloc(n, sizeof *palette);
        if (!palette) {
            free(rows);
            return NULL;
        }
        for (int i = 0; i < n; i++)
            palette[i].pixel = i;
        XQueryColors(dpy, cmap, palette, n);
    }
    for (int y = 0; y < h; y++) {
        unsigned char *out = rows + stride * y;
        *out++ = 1;  // Sub filter
        unsigned char *line = (unsigned char *)img->data + (size_t)img->bytes_per_line * y;
        unsigned pr = 0, pg = 0, pb = 0;
        for (int x = 0; x < w; x++) {
            unsigned r, g, b;
            if (fast) {
                r = line[x * 4 + 2];
                g = line[x * 4 + 1];
                b = line[x * 4];
            } else {
                unsigned long p = XGetPixel(img, x, y);
                if (truecolor) {
                    r = scale(p, rm, rs);
                    g = scale(p, gm, gs);
                    b = scale(p, bm, bs);
                } else {
                    XColor *c = &palette[p < (unsigned long)visual->map_entries ? p : 0];
                    r = c->red >> 8;
                    g = c->green >> 8;
                    b = c->blue >> 8;
                }
            }
            out[0] = r - pr;
            out[1] = g - pg;
            out[2] = b - pb;
            out += 3;
            pr = r;
            pg = g;
            pb = b;
        }
    }
    free(palette);
    return rows;
}

// Let the user click a window. Returns its top-level frame, the root for a
// click on the desktop, or None when cancelled.
static Window pick_window(Display *dpy, Window root)
{
    Cursor cross = XCreateFontCursor(dpy, XC_crosshair);
    if (XGrabPointer(dpy, root, False, ButtonPressMask, GrabModeAsync, GrabModeAsync, root,
                     cross, CurrentTime) != GrabSuccess) {
        fprintf(stderr, "screenshot: cannot grab the pointer\n");
        return None;
    }
    XGrabKeyboard(dpy, root, False, GrabModeAsync, GrabModeAsync, CurrentTime);
    Window picked = None;
    for (;;) {
        XEvent ev;
        XNextEvent(dpy, &ev);
        if (ev.type == KeyPress && XLookupKeysym(&ev.xkey, 0) == XK_Escape)
            break;
        if (ev.type == ButtonPress) {
            if (ev.xbutton.button == Button1)
                picked = ev.xbutton.subwindow ? ev.xbutton.subwindow : root;
            break;
        }
    }
    XUngrabKeyboard(dpy, CurrentTime);
    XUngrabPointer(dpy, CurrentTime);
    XFreeCursor(dpy, cross);
    XSync(dpy, False);
    return picked;
}

// The top-level child of the root that contains w, so that the capture
// includes the window manager's frame and border.
static Window toplevel(Display *dpy, Window root, Window w)
{
    while (w && w != root) {
        Window r, parent, *children;
        unsigned n;
        if (!XQueryTree(dpy, w, &r, &parent, &children, &n))
            return None;
        if (children)
            XFree(children);
        if (parent == root)
            return w;
        w = parent;
    }
    return w;
}

// One in-progress INCR transfer: the requestor deletes the property after
// reading each piece, and the next piece goes into it; an empty piece ends it.
struct transfer {
    Window requestor;
    Atom property;
    size_t offset;
    int active;
};

static int ignore_x_error(Display *dpy, XErrorEvent *error)
{
    // A pasting client that exits mid-transfer turns our next write into
    // BadWindow; that must not end the clipboard owner.
    (void)dpy;
    (void)error;
    return 0;
}

static void serve_clipboard(const struct png *png)
{
    Display *dpy = XOpenDisplay(NULL);
    if (!dpy)
        return;
    XSetErrorHandler(ignore_x_error);
    Window win = XCreateSimpleWindow(dpy, DefaultRootWindow(dpy), -10, -10, 1, 1, 0, 0, 0);
    XSelectInput(dpy, win, PropertyChangeMask);
    Atom clipboard = XInternAtom(dpy, "CLIPBOARD", False);
    Atom targets = XInternAtom(dpy, "TARGETS", False);
    Atom timestamp = XInternAtom(dpy, "TIMESTAMP", False);
    Atom incr = XInternAtom(dpy, "INCR", False);
    Atom image_png = XInternAtom(dpy, "image/png", False);

    // ICCCM wants a real timestamp for the ownership, not CurrentTime: an
    // empty append to our own window yields one in its PropertyNotify.
    XChangeProperty(dpy, win, XA_WM_NAME, XA_STRING, 8, PropModeAppend, NULL, 0);
    XEvent ev;
    do
        XNextEvent(dpy, &ev);
    while (ev.type != PropertyNotify || ev.xproperty.window != win);
    Time owned = ev.xproperty.time;
    XSetSelectionOwner(dpy, clipboard, win, owned);
    if (XGetSelectionOwner(dpy, clipboard) != win) {
        XCloseDisplay(dpy);
        return;
    }

    // Larger images go in pieces (INCR) well under the request size limit.
    long max_request = XExtendedMaxRequestSize(dpy);
    if (!max_request)
        max_request = XMaxRequestSize(dpy);
    size_t piece = (size_t)max_request * 4 / 2;
    if (piece > 256 * 1024)
        piece = 256 * 1024;

    struct transfer transfers[8] = {0};
    for (;;) {
        XNextEvent(dpy, &ev);
        if (ev.type == SelectionClear && ev.xselectionclear.selection == clipboard)
            break;
        if (ev.type == SelectionRequest) {
            XSelectionRequestEvent *rq = &ev.xselectionrequest;
            XSelectionEvent reply = {
                .type = SelectionNotify,
                .display = dpy,
                .requestor = rq->requestor,
                .selection = rq->selection,
                .target = rq->target,
                // Obsolete clients send no property; ICCCM says use the target.
                .property = rq->property ? rq->property : rq->target,
                .time = rq->time,
            };
            if (rq->selection != clipboard) {
                reply.property = None;
            } else if (rq->target == targets) {
                Atom list[] = {targets, timestamp, image_png};
                XChangeProperty(dpy, rq->requestor, reply.property, XA_ATOM, 32,
                                PropModeReplace, (unsigned char *)list, 3);
            } else if (rq->target == timestamp) {
                long t = owned;
                XChangeProperty(dpy, rq->requestor, reply.property, XA_INTEGER, 32,
                                PropModeReplace, (unsigned char *)&t, 1);
            } else if (rq->target == image_png && png->len <= piece) {
                XChangeProperty(dpy, rq->requestor, reply.property, image_png, 8,
                                PropModeReplace, png->data, png->len);
            } else if (rq->target == image_png) {
                // Reuse the slot of a transfer to the same place (a retried
                // paste), else a free one, else the first.
                struct transfer *t = &transfers[0];
                for (size_t i = 0; i < sizeof transfers / sizeof *transfers; i++) {
                    struct transfer *c = &transfers[i];
                    if (c->active && c->requestor == rq->requestor && c->property == reply.property) {
                        t = c;
                        break;
                    }
                    if (!c->active && t->active)
                        t = c;
                }
                *t = (struct transfer){rq->requestor, reply.property, 0, 1};
                XSelectInput(dpy, rq->requestor, PropertyChangeMask);
                long size = png->len;
                XChangeProperty(dpy, rq->requestor, reply.property, incr, 32, PropModeReplace,
                                (unsigned char *)&size, 1);
            } else {
                reply.property = None;
            }
            XSendEvent(dpy, rq->requestor, False, NoEventMask, (XEvent *)&reply);
            XFlush(dpy);
        } else if (ev.type == PropertyNotify && ev.xproperty.state == PropertyDelete) {
            for (size_t i = 0; i < sizeof transfers / sizeof *transfers; i++) {
                struct transfer *t = &transfers[i];
                if (!t->active || t->requestor != ev.xproperty.window ||
                    t->property != ev.xproperty.atom)
                    continue;
                size_t n = png->len - t->offset;
                if (n > piece)
                    n = piece;
                XChangeProperty(dpy, t->requestor, t->property, image_png, 8, PropModeReplace,
                                png->data + t->offset, n);
                t->offset += n;
                if (n == 0) {
                    t->active = 0;
                    XSelectInput(dpy, t->requestor, NoEventMask);
                }
                XFlush(dpy);
            }
        }
    }
    XCloseDisplay(dpy);
}

static void default_path(char *buf, size_t size)
{
    const char *dir = getenv("HOME");
    if (!dir || !*dir || access(dir, W_OK) != 0)
        dir = access("/home/serval", W_OK) == 0 ? "/home/serval" : "/tmp";
    time_t now = time(NULL);
    char stamp[32];
    strftime(stamp, sizeof stamp, "%Y%m%d-%H%M%S", localtime(&now));
    snprintf(buf, size, "%s/screenshot-%s.png", dir, stamp);
    // Two shots in the same second get -2, -3, ...
    for (int i = 2; access(buf, F_OK) == 0 && i < 1000; i++)
        snprintf(buf, size, "%s/screenshot-%s-%d.png", dir, stamp, i);
}

static void usage(void)
{
    fprintf(stderr, "usage: screenshot [-c] [-d seconds] [-u | -s] [file.png]\n");
    exit(2);
}

int main(int argc, char **argv)
{
    int delay = 0, focused = 0, select = 0, clip = 0, opt;
    while ((opt = getopt(argc, argv, "cd:ush")) != -1) {
        switch (opt) {
        case 'c': clip = 1; break;
        case 'd': delay = atoi(optarg); break;
        case 'u': focused = 1; break;
        case 's': select = 1; break;
        default: usage();
        }
    }
    if (argc - optind > 1 || (focused && select))
        usage();

    Display *dpy = XOpenDisplay(NULL);
    if (!dpy) {
        fprintf(stderr, "screenshot: cannot open display %s\n", XDisplayName(NULL));
        return 1;
    }
    int screen = DefaultScreen(dpy);
    Window root = RootWindow(dpy, screen);
    Window target = root;

    if (select) {
        target = pick_window(dpy, root);
        if (target == None)
            return 1;
    }
    if (delay > 0)
        sleep(delay);
    if (focused) {
        int revert;
        XGetInputFocus(dpy, &target, &revert);
        if (target == None || target == PointerRoot)
            target = root;
    }
    if (target != root)
        target = toplevel(dpy, root, target);
    if (target == None)
        target = root;

    // Capture from the root so overlapping windows and the frame appear as
    // they do on screen, clipped to the screen edges.
    int x = 0, y = 0;
    unsigned w = DisplayWidth(dpy, screen), h = DisplayHeight(dpy, screen);
    if (target != root) {
        XWindowAttributes attr;
        Window child;
        if (!XGetWindowAttributes(dpy, target, &attr) ||
            !XTranslateCoordinates(dpy, target, root, 0, 0, &x, &y, &child)) {
            fprintf(stderr, "screenshot: window vanished\n");
            return 1;
        }
        x -= attr.border_width;
        y -= attr.border_width;
        int right = x + attr.width + 2 * attr.border_width;
        int bottom = y + attr.height + 2 * attr.border_width;
        if (x < 0) x = 0;
        if (y < 0) y = 0;
        if (right > (int)w) right = w;
        if (bottom > (int)h) bottom = h;
        if (right <= x || bottom <= y) {
            fprintf(stderr, "screenshot: window is off screen\n");
            return 1;
        }
        w = right - x;
        h = bottom - y;
    }

    XImage *img = XGetImage(dpy, root, x, y, w, h, AllPlanes, ZPixmap);
    if (!img) {
        fprintf(stderr, "screenshot: XGetImage failed\n");
        return 1;
    }
    unsigned char *rows =
        image_rows(img, dpy, DefaultVisual(dpy, screen), DefaultColormap(dpy, screen));
    XDestroyImage(img);
    XCloseDisplay(dpy);
    if (!rows) {
        fprintf(stderr, "screenshot: out of memory\n");
        return 1;
    }

    char path[4096];
    if (optind < argc)
        snprintf(path, sizeof path, "%s", argv[optind]);
    else
        default_path(path, sizeof path);
    struct png png;
    int rc = encode_png(&png, rows, w, h);
    free(rows);
    if (rc) {
        fprintf(stderr, "screenshot: compression failed\n");
        return 1;
    }
    if (write_file(path, &png))
        return 1;
    printf("%s\n", path);
    if (!clip)
        return 0;
    fflush(stdout);
    pid_t pid = fork();
    if (pid < 0) {
        fprintf(stderr, "screenshot: fork: %s\n", strerror(errno));
        return 1;
    }
    if (pid > 0)
        return 0;
    // The clipboard owner outlives the shell or dwm key that started it.
    setsid();
    int null = open("/dev/null", O_RDWR);
    if (null >= 0) {
        dup2(null, 0);
        dup2(null, 1);
        dup2(null, 2);
        if (null > 2)
            close(null);
    }
    serve_clipboard(&png);
    return 0;
}
