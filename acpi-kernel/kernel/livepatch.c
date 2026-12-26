/*
 * Livepatching of AML method implementations (LIVEPATCH.md).
 *
 * procfs.asl exposes this through /proc/kallsyms and /proc/livepatch. The
 * ASL side copies a written patch blob into a kernel buffer and calls
 * acpi_livepatch_write; everything else (symbols, status, validation and
 * bookkeeping) happens here. Every entry point runs with the scheduler lock
 * held, from a system call.
 *
 * With LIVEPATCH=0 the kernel has no arena, no build ID and no patchable
 * entries, and acpi_livepatch_enabled() tells procfs to create no nodes.
 */
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#ifndef LIVEPATCH
#define LIVEPATCH 0
#endif

/* Linux errno values, returned negated. Each rejection has its own. */
enum {
    LP_ENOENT = 2,         /* old entry is not a patchable method */
    LP_ESRCH = 3,          /* revert: no such patch */
    LP_E2BIG = 7,          /* blob larger than LIVEPATCH_MAX_BLOB */
    LP_ENOEXEC = 8,        /* bad magic, and not a text command */
    LP_ENOMEM = 12,        /* no kernel buffer for the blob */
    LP_EACCES = 13,        /* not root */
    LP_ENXIO = 6,          /* new entry outside the image */
    LP_EBUSY = 16,         /* revert: a newer patch is still applied */
    LP_EXDEV = 18,         /* new entry out of jmp rel32 reach */
    LP_ENFILE = 23,        /* patch table or method table full */
    LP_ENOSPC = 28,        /* image does not fit in the arena */
    LP_EDOM = 33,          /* malformed text command */
    LP_ERANGE = 34,        /* method count or code size out of range */
    LP_EINVAL = 22,        /* truncated, or sizes disagree with the length */
    LP_EPROTO = 71,        /* unsupported version or flags */
    LP_EBADMSG = 74,       /* bad patch name */
    LP_ENOTUNIQ = 76,      /* the same old entry twice in one patch */
    LP_EIO = 5,            /* kernel text or arena has no writable alias */
    LP_EOPNOTSUPP = 95,    /* LIVEPATCH=0 kernel */
    LP_EADDRNOTAVAIL = 99, /* load address is not the next free address */
    LP_EALREADY = 114,     /* revert: patch already reverted */
    LP_ESTALE = 116,       /* build ID differs from the running kernel */
};

#define LIVEPATCH_MAGIC "AMLPATCH"
#define LIVEPATCH_VERSION 1
#define LIVEPATCH_HEADER 88
#define LIVEPATCH_BUILD_ID 20
#define LIVEPATCH_NAME 32
#define LIVEPATCH_MAX_PATCHES 1024 /* applied or reverted; slots are never reused */
#define LIVEPATCH_MAX_METHODS 1024 /* per patch */
#define LIVEPATCH_MAX_PAIRS 8192   /* over all patches */
#define LIVEPATCH_ALIGN 64         /* of each image's load address */

#if LIVEPATCH

uint64_t acpi_console_queue(uint64_t source, uint64_t length);
uint64_t acpi_rendezvous(void (*work)(void *), void *argument);
uint64_t acpi_kernel_alias(uint64_t address);

/* Bounded text output that keeps counting past the end, so a call with no
   buffer measures. */
struct out {
    char *buffer;
    uint64_t capacity, length;
};

static void put_char(struct out *out, char c)
{
    if (out->length < out->capacity)
        out->buffer[out->length] = c;
    out->length++;
}

static void put_str(struct out *out, const char *s)
{
    while (*s)
        put_char(out, *s++);
}

static void put_bytes(struct out *out, const char *s, uint64_t length)
{
    for (uint64_t i = 0; i < length && s[i]; ++i)
        put_char(out, s[i]);
}

static void put_hex(struct out *out, uint64_t value, unsigned digits)
{
    static const char hex[] = "0123456789abcdef";
    for (unsigned i = digits; i--;)
        put_char(out, hex[(value >> (4 * i)) & 15]);
}

static void put_dec(struct out *out, uint64_t value)
{
    char digits[20];
    unsigned count = 0;
    do {
        digits[count++] = (char)('0' + value % 10);
        value /= 10;
    } while (value);
    while (count)
        put_char(out, digits[--count]);
}

static void put_hex_bytes(struct out *out, const uint8_t *bytes, uint64_t length)
{
    for (uint64_t i = 0; i < length; ++i)
        put_hex(out, bytes[i], 2);
}

#define REQUEST(section_name) __attribute__((used, section(section_name)))

/* Limine executable file request: the kernel ELF as loaded from disk,
   including .symtab, in memory Limine leaves to the kernel. */
struct limine_file {
    uint64_t revision;
    const uint8_t *address;
    uint64_t size;
};

struct executable_file_response {
    uint64_t revision;
    const struct limine_file *file;
};

REQUEST(".limine_requests")
static volatile struct {
    uint64_t id[4], revision;
    const struct executable_file_response *response;
} executable_file_request = {
    .id = {0xc7b1dd30df4c8b88, 0x0a82e883a194f07b, 0xad97e90e83f1ed67, 0x31eb5d1c5ff23b69},
};

extern const uint8_t __livepatch_arena_start[], __livepatch_arena_end[];
extern const uint64_t __patchable_entries_start[], __patchable_entries_end[];
extern const uint8_t __kernel_build_id[], __kernel_build_id_end[];
extern const char livepatch_layout_hash[];

struct elf_header {
    uint8_t ident[16];
    uint16_t type, machine;
    uint32_t version;
    uint64_t entry, phoff, shoff;
    uint32_t flags;
    uint16_t ehsize, phentsize, phnum, shentsize, shnum, shstrndx;
};

struct elf_section {
    uint32_t name, type;
    uint64_t flags, addr, offset, size;
    uint32_t link, info;
    uint64_t addralign, entsize;
};

struct elf_symbol {
    uint32_t name;
    uint8_t info, other;
    uint16_t shndx;
    uint64_t value, size;
};

enum { SHT_SYMTAB = 2, SHT_NOBITS = 8, SHF_WRITE = 1, SHF_EXECINSTR = 4 };
enum { STT_OBJECT = 1, STT_FUNC = 2, STB_GLOBAL = 1, STB_WEAK = 2 };
enum { SHN_UNDEF = 0, SHN_LORESERVE = 0xff00, SHN_ABS = 0xfff1 };

struct symbols {
    const struct elf_section *sections;
    uint64_t section_count;
    const struct elf_symbol *symbols;
    uint64_t count;
    const char *strings;
    uint64_t strings_size;
};

/* The .symtab of the booted kernel file, or false when it is unavailable. */
static bool kernel_symbols(struct symbols *out)
{
    const struct executable_file_response *response = executable_file_request.response;
    if (!response || !response->file)
        return false;
    const uint8_t *image = response->file->address;
    uint64_t size = response->file->size;
    const struct elf_header *header = (const struct elf_header *)image;
    if (size < sizeof *header || __builtin_memcmp(header->ident, "\177ELF\2\1", 6) ||
        header->shentsize != sizeof(struct elf_section) || header->shoff > size ||
        (uint64_t)header->shnum * sizeof(struct elf_section) > size - header->shoff)
        return false;
    const struct elf_section *sections = (const struct elf_section *)(image + header->shoff);
    for (uint64_t i = 0; i < header->shnum; ++i) {
        const struct elf_section *symtab = &sections[i];
        if (symtab->type != SHT_SYMTAB || symtab->entsize != sizeof(struct elf_symbol) ||
            symtab->link >= header->shnum || symtab->offset > size ||
            symtab->size > size - symtab->offset)
            continue;
        const struct elf_section *strtab = &sections[symtab->link];
        if (strtab->offset > size || strtab->size > size - strtab->offset || !strtab->size)
            return false;
        out->sections = sections;
        out->section_count = header->shnum;
        out->symbols = (const struct elf_symbol *)(image + symtab->offset);
        out->count = symtab->size / sizeof(struct elf_symbol);
        out->strings = (const char *)(image + strtab->offset);
        out->strings_size = strtab->size;
        return true;
    }
    return false;
}

static const char *symbol_name(const struct symbols *table, const struct elf_symbol *symbol)
{
    if (symbol->name >= table->strings_size)
        return "";
    /* .strtab ends in NUL, so every in-range offset is a terminated string. */
    if (table->strings[table->strings_size - 1])
        return "";
    return table->strings + symbol->name;
}

/* nm-style type letter, lower case for local symbols. 0 skips the symbol. */
static char symbol_type(const struct symbols *table, const struct elf_symbol *symbol)
{
    unsigned type = symbol->info & 15, bind = symbol->info >> 4;
    if (type != STT_FUNC && type != STT_OBJECT && type != 0)
        return 0;
    if (symbol->shndx == SHN_UNDEF || !symbol->name)
        return 0;
    char letter;
    if (symbol->shndx == SHN_ABS)
        letter = 'a';
    else if (symbol->shndx >= SHN_LORESERVE || symbol->shndx >= table->section_count)
        return 0;
    else {
        const struct elf_section *section = &table->sections[symbol->shndx];
        if (section->flags & SHF_EXECINSTR)
            letter = 't';
        else if (section->type == SHT_NOBITS)
            letter = 'b';
        else if (section->flags & SHF_WRITE)
            letter = 'd';
        else
            letter = 'r';
    }
    if (bind == STB_WEAK)
        return letter == 't' ? 'W' : 'V';
    if (bind == STB_GLOBAL)
        letter = (char)(letter - 'a' + 'A');
    return letter;
}

/* The function symbol at Address, for naming methods in status output. */
static const char *function_at(uint64_t address)
{
    struct symbols table;
    if (!kernel_symbols(&table))
        return "?";
    for (uint64_t i = 0; i < table.count; ++i) {
        const struct elf_symbol *symbol = &table.symbols[i];
        if ((symbol->info & 15) == STT_FUNC && symbol->value == address)
            return symbol_name(&table, symbol);
    }
    return "?";
}

struct pair {
    uint64_t old_entry, new_entry;
    uint8_t saved[8]; /* the entry bytes this patch replaced, for revert */
};

enum patch_state { PATCH_APPLIED = 1, PATCH_REVERTED = 2 };

struct patch {
    uint64_t id;
    char name[LIVEPATCH_NAME];
    uint64_t load, size;
    uint32_t first_pair, pair_count;
    enum patch_state state;
};

static struct patch patches[LIVEPATCH_MAX_PATCHES];
static uint64_t patch_count;
static struct pair pairs[LIVEPATCH_MAX_PAIRS];
static uint64_t pair_count;
static uint64_t arena_next; /* 0 until first use: the arena start */

static uint64_t arena_next_free(void)
{
    if (!arena_next)
        arena_next = (uint64_t)__livepatch_arena_start;
    return arena_next;
}

/* The GNU build ID descriptor: 20 bytes for --build-id=sha1. */
static const uint8_t *build_id(uint64_t *length)
{
    const uint8_t *note = __kernel_build_id;
    uint64_t size = (uint64_t)(__kernel_build_id_end - __kernel_build_id);
    uint32_t namesz, descsz, type;
    if (size < 12)
        return NULL;
    __builtin_memcpy(&namesz, note, 4);
    __builtin_memcpy(&descsz, note + 4, 4);
    __builtin_memcpy(&type, note + 8, 4);
    uint64_t name_padded = ((uint64_t)namesz + 3) & ~UINT64_C(3);
    if (type != 3 || namesz != 4 || __builtin_memcmp(note + 12, "GNU", 4) ||
        12 + name_padded + descsz > size)
        return NULL;
    *length = descsz;
    return note + 12 + name_padded;
}

static bool patchable_entry(uint64_t address)
{
    for (const uint64_t *entry = __patchable_entries_start; entry < __patchable_entries_end; ++entry)
        if (*entry == address)
            return true;
    return false;
}

/* Queue Line to the console, truncated if need be, ending in CR LF. */
static void log_line(struct out *line)
{
    if (line->length > line->capacity - 2)
        line->length = line->capacity - 2;
    line->buffer[line->length++] = '\r';
    line->buffer[line->length++] = '\n';
    acpi_console_queue((uint64_t)line->buffer, line->length);
}

static uint64_t reject(const char *name, uint64_t name_length, const char *reason, uint64_t error)
{
    char text[160];
    struct out line = {text, sizeof text, 0};
    put_str(&line, "livepatch: rejected");
    if (name_length) {
        put_str(&line, " '");
        put_bytes(&line, name, name_length);
        put_char(&line, '\'');
    }
    put_str(&line, ": ");
    put_str(&line, reason);
    put_str(&line, " (errno ");
    put_dec(&line, error);
    put_char(&line, ')');
    log_line(&line);
    return (uint64_t)-(int64_t)error;
}

static uint64_t read_u64(const uint8_t *p)
{
    uint64_t value;
    __builtin_memcpy(&value, p, 8);
    return value;
}

static uint32_t read_u32(const uint8_t *p)
{
    uint32_t value;
    __builtin_memcpy(&value, p, 4);
    return value;
}

/* The 8 bytes at an old entry after patching: jmp rel32 to New, then the
   3 bytes that followed the 5-byte NOP. Entries are 16-byte aligned, so one
   aligned 8-byte store replaces the whole instruction at once. */
static uint64_t jump_word(uint64_t old_entry, uint64_t new_entry, const uint8_t saved[8])
{
    uint8_t bytes[8];
    int32_t displacement = (int32_t)(new_entry - (old_entry + 5));
    bytes[0] = 0xe9;
    __builtin_memcpy(bytes + 1, &displacement, 4);
    __builtin_memcpy(bytes + 5, saved + 5, 3);
    uint64_t word;
    __builtin_memcpy(&word, bytes, 8);
    return word;
}

/* The writable alias of an old entry, or 0. The alias must show the bytes
   the entry executes, or it is not the same memory. */
static uint64_t entry_alias(uint64_t entry)
{
    uint64_t alias = acpi_kernel_alias(entry);
    if (!alias || (alias & 7) || (entry & 7))
        return 0;
    if (*(volatile const uint64_t *)alias != *(volatile const uint64_t *)entry)
        return 0;
    return alias;
}

struct entry_write {
    uint64_t alias, word;
};

struct entry_writes {
    const struct entry_write *writes;
    uint64_t count;
};

/* Runs inside acpi_rendezvous, with every other CPU stopped. */
static void write_entries(void *argument)
{
    const struct entry_writes *batch = argument;
    for (uint64_t i = 0; i < batch->count; ++i)
        __atomic_store_n((uint64_t *)batch->writes[i].alias, batch->writes[i].word, __ATOMIC_RELAXED);
}

/* Whether a later applied patch replaces a method Patch also replaces:
   only the newest patch to each method may be reverted. */
static bool newer_patch_shares_a_method(const struct patch *patch)
{
    for (const struct patch *newer = patch + 1; newer < patches + patch_count; ++newer) {
        if (newer->state != PATCH_APPLIED)
            continue;
        for (uint32_t i = 0; i < patch->pair_count; ++i)
            for (uint32_t j = 0; j < newer->pair_count; ++j)
                if (pairs[patch->first_pair + i].old_entry == pairs[newer->first_pair + j].old_entry)
                    return true;
    }
    return false;
}

/* "livepatch: applied 'name' as patch N: ..." and one line per method. */
static void report(const struct patch *patch, const char *what)
{
    char text[160];
    struct out line = {text, sizeof text, 0};
    put_str(&line, "livepatch: ");
    put_str(&line, what);
    put_str(&line, " '");
    put_bytes(&line, patch->name, LIVEPATCH_NAME);
    put_str(&line, "' (patch ");
    put_dec(&line, patch->id);
    put_str(&line, "): ");
    put_dec(&line, patch->pair_count);
    put_str(&line, patch->pair_count == 1 ? " method, " : " methods, ");
    put_dec(&line, patch->size);
    put_str(&line, " bytes at 0x");
    put_hex(&line, patch->load, 16);
    log_line(&line);
    for (uint32_t i = 0; i < patch->pair_count; ++i) {
        const struct pair *pair = &pairs[patch->first_pair + i];
        line.length = 0;
        put_str(&line, "livepatch:   ");
        put_str(&line, function_at(pair->old_entry));
        put_str(&line, " 0x");
        put_hex(&line, pair->old_entry, 16);
        put_str(&line, " -> 0x");
        put_hex(&line, pair->new_entry, 16);
        log_line(&line);
    }
}

static uint64_t revert_command(const uint8_t *text, uint64_t length)
{
    uint64_t id = 0, digits = 0, i = 7;
    for (; i < length && text[i] >= '0' && text[i] <= '9'; ++i, ++digits) {
        if (id > (UINT64_MAX - 9) / 10)
            return reject(NULL, 0, "patch ID out of range", LP_EDOM);
        id = id * 10 + (uint64_t)(text[i] - '0');
    }
    if (i < length && text[i] == '\n')
        ++i;
    if (!digits || i != length)
        return reject(NULL, 0, "expected 'revert <id>'", LP_EDOM);
    struct patch *patch = NULL;
    for (uint64_t p = 0; p < patch_count; ++p)
        if (patches[p].id == id)
            patch = &patches[p];
    if (!patch)
        return reject(NULL, 0, "no such patch", LP_ESRCH);
    if (patch->state != PATCH_APPLIED)
        return reject(patch->name, LIVEPATCH_NAME, "already reverted", LP_EALREADY);
    if (newer_patch_shares_a_method(patch))
        return reject(patch->name, LIVEPATCH_NAME,
                      "a newer applied patch replaces one of its methods", LP_EBUSY);
    static struct entry_write writes[LIVEPATCH_MAX_METHODS]; /* under the scheduler lock */
    for (uint32_t i = 0; i < patch->pair_count; ++i) {
        const struct pair *pair = &pairs[patch->first_pair + i];
        writes[i].alias = entry_alias(pair->old_entry);
        if (!writes[i].alias)
            return reject(patch->name, LIVEPATCH_NAME, "kernel text has no writable alias", LP_EIO);
        __builtin_memcpy(&writes[i].word, pair->saved, 8);
    }
    struct entry_writes batch = {writes, patch->pair_count};
    acpi_rendezvous(write_entries, &batch);
    patch->state = PATCH_REVERTED;
    report(patch, "reverted");
    return 0;
}

/* Validate one complete patch blob (format in LIVEPATCH.md and README.md).
   Nothing changes unless every check passes. */
static uint64_t patch_blob(const uint8_t *blob, uint64_t length)
{
    if (length < LIVEPATCH_HEADER)
        return reject(NULL, 0, "shorter than the patch header", LP_EINVAL);
    if (__builtin_memcmp(blob, LIVEPATCH_MAGIC, 8))
        return reject(NULL, 0, "bad magic", LP_ENOEXEC);
    const char *name = (const char *)blob + 32;
    if (read_u32(blob + 8) != LIVEPATCH_VERSION || read_u32(blob + 84))
        return reject(NULL, 0, "unsupported version or flags", LP_EPROTO);
    uint64_t name_length = 0;
    while (name_length < LIVEPATCH_NAME && name[name_length])
        ++name_length;
    bool name_ok = name_length > 0 && name_length < LIVEPATCH_NAME;
    for (uint64_t i = 0; i < name_length; ++i)
        name_ok &= name[i] > ' ' && name[i] < 0x7f;
    for (uint64_t i = name_length; i < LIVEPATCH_NAME; ++i)
        name_ok &= !name[i];
    if (!name_ok)
        return reject(NULL, 0, "name must be 1-31 printable characters, NUL-padded", LP_EBADMSG);
    uint64_t id_length = 0;
    const uint8_t *id = build_id(&id_length);
    if (!id || id_length != LIVEPATCH_BUILD_ID || __builtin_memcmp(blob + 12, id, LIVEPATCH_BUILD_ID))
        return reject(name, name_length, "build ID differs from the running kernel", LP_ESTALE);
    uint64_t load = read_u64(blob + 64), code_size = read_u64(blob + 72);
    uint32_t count = read_u32(blob + 80);
    if (!count || count > LIVEPATCH_MAX_METHODS || !code_size)
        return reject(name, name_length, "method count or code size out of range", LP_ERANGE);
    uint64_t image_offset = LIVEPATCH_HEADER + (uint64_t)count * 16;
    if (image_offset > length || code_size != length - image_offset)
        return reject(name, name_length, "sizes disagree with the write length", LP_EINVAL);
    uint64_t next = arena_next_free();
    if (load != next)
        return reject(name, name_length, "load address is not the next free address", LP_EADDRNOTAVAIL);
    if (code_size > (uint64_t)__livepatch_arena_end - next)
        return reject(name, name_length, "image does not fit in the arena", LP_ENOSPC);
    for (uint32_t i = 0; i < count; ++i) {
        uint64_t old_entry = read_u64(blob + LIVEPATCH_HEADER + i * 16);
        uint64_t new_entry = read_u64(blob + LIVEPATCH_HEADER + i * 16 + 8);
        if (!patchable_entry(old_entry))
            return reject(name, name_length, "old entry is not a patchable method", LP_ENOENT);
        for (uint32_t j = 0; j < i; ++j)
            if (read_u64(blob + LIVEPATCH_HEADER + j * 16) == old_entry)
                return reject(name, name_length, "old entry listed twice", LP_ENOTUNIQ);
        if (new_entry < load || new_entry - load >= code_size)
            return reject(name, name_length, "new entry outside the image", LP_ENXIO);
        int64_t displacement = (int64_t)(new_entry - (old_entry + 5));
        if (displacement != (int32_t)displacement)
            return reject(name, name_length, "new entry out of jmp rel32 reach", LP_EXDEV);
    }
    if (patch_count == LIVEPATCH_MAX_PATCHES || count > LIVEPATCH_MAX_PAIRS - pair_count)
        return reject(name, name_length, "patch table full", LP_ENFILE);

    /* Every old entry needs a direct-map alias that shows its current bytes. */
    static struct entry_write writes[LIVEPATCH_MAX_METHODS]; /* under the scheduler lock */
    for (uint32_t i = 0; i < count; ++i) {
        uint64_t old_entry = read_u64(blob + LIVEPATCH_HEADER + i * 16);
        writes[i].alias = entry_alias(old_entry);
        if (!writes[i].alias)
            return reject(name, name_length, "kernel text has no writable alias", LP_EIO);
    }

    /* Copy the image into unused arena space. Nothing executes or refers to
       it yet, so the other CPUs need not stop for this. */
    const uint8_t *image = blob + image_offset;
    for (uint64_t done = 0; done < code_size;) {
        uint64_t address = load + done;
        uint64_t chunk = 4096 - (address & 4095);
        if (chunk > code_size - done)
            chunk = code_size - done;
        uint64_t alias = acpi_kernel_alias(address);
        if (!alias)
            return reject(name, name_length, "arena has no writable alias", LP_EIO);
        __builtin_memcpy((void *)alias, image + done, chunk);
        done += chunk;
    }
    if (__builtin_memcmp((const void *)load, image, code_size))
        return reject(name, name_length, "arena alias does not match the arena", LP_EIO);

    /* Record the patch, then redirect every old entry in one rendezvous.
       Each entry keeps its current bytes (the NOP, or the jmp of an older
       patch) in its pair, for revert. */
    struct patch *patch = &patches[patch_count];
    patch->id = patch_count + 1;
    __builtin_memcpy(patch->name, name, LIVEPATCH_NAME);
    patch->load = load;
    patch->size = code_size;
    patch->first_pair = (uint32_t)pair_count;
    patch->pair_count = count;
    patch->state = PATCH_APPLIED;
    for (uint32_t i = 0; i < count; ++i) {
        struct pair *pair = &pairs[pair_count + i];
        pair->old_entry = read_u64(blob + LIVEPATCH_HEADER + i * 16);
        pair->new_entry = read_u64(blob + LIVEPATCH_HEADER + i * 16 + 8);
        __builtin_memcpy(pair->saved, (const void *)pair->old_entry, 8);
        writes[i].word = jump_word(pair->old_entry, pair->new_entry, pair->saved);
    }
    pair_count += count;
    patch_count++;
    uint64_t end = (uint64_t)__livepatch_arena_end;
    uint64_t after = (load + code_size + LIVEPATCH_ALIGN - 1) & ~(uint64_t)(LIVEPATCH_ALIGN - 1);
    arena_next = after < end ? after : end;

    struct entry_writes batch = {writes, count};
    acpi_rendezvous(write_entries, &batch);
    report(patch, "applied");
    return 0;
}

uint64_t acpi_livepatch_enabled(void)
{
    return 1;
}

/* Called before a write is copied in: 0 when Length bytes may follow, or
   -E2BIG when more than a full arena of code plus the method table. */
uint64_t acpi_livepatch_admit(uint64_t length)
{
    uint64_t limit = LIVEPATCH_HEADER + LIVEPATCH_MAX_METHODS * 16 +
                     (uint64_t)(__livepatch_arena_end - __livepatch_arena_start);
    if (length > limit)
        return reject(NULL, 0, "write larger than any patch", LP_E2BIG);
    return 0;
}

/* One write() to /proc/livepatch, already copied to Buffer. Returns 0 or a
   negated errno. */
uint64_t acpi_livepatch_write(uint64_t buffer, uint64_t length)
{
    const uint8_t *data = (const uint8_t *)buffer;
    if (length >= 7 && !__builtin_memcmp(data, "revert ", 7))
        return revert_command(data, length);
    return patch_blob(data, length);
}

/* /proc/kallsyms: "address type name" for every symbol in the booted
   kernel's .symtab, in table order, then each applied patch's replacement
   entries as "address t name [patch]". Writes at most Capacity bytes to
   Buffer and returns the full length, so Buffer 0 measures. */
uint64_t acpi_livepatch_kallsyms(uint64_t buffer, uint64_t capacity)
{
    struct out out = {(char *)buffer, buffer ? capacity : 0, 0};
    struct symbols table;
    if (!kernel_symbols(&table))
        return 0;
    for (uint64_t i = 1; i < table.count; ++i) {
        const struct elf_symbol *symbol = &table.symbols[i];
        char type = symbol_type(&table, symbol);
        if (!type)
            continue;
        put_hex(&out, symbol->value, 16);
        put_char(&out, ' ');
        put_char(&out, type);
        put_char(&out, ' ');
        put_str(&out, symbol_name(&table, symbol));
        put_char(&out, '\n');
    }
    for (uint64_t p = 0; p < patch_count; ++p) {
        if (patches[p].state != PATCH_APPLIED)
            continue;
        for (uint32_t i = 0; i < patches[p].pair_count; ++i) {
            const struct pair *pair = &pairs[patches[p].first_pair + i];
            put_hex(&out, pair->new_entry, 16);
            put_str(&out, " t ");
            put_str(&out, function_at(pair->old_entry));
            put_str(&out, " [");
            put_bytes(&out, patches[p].name, LIVEPATCH_NAME);
            put_str(&out, "]\n");
        }
    }
    return buffer ? (out.length < capacity ? out.length : capacity) : out.length;
}

/* /proc/livepatch. Same calling convention as acpi_livepatch_kallsyms. */
uint64_t acpi_livepatch_status(uint64_t buffer, uint64_t capacity)
{
    struct out out = {(char *)buffer, buffer ? capacity : 0, 0};
    uint64_t id_length = 0;
    const uint8_t *id = build_id(&id_length);
    uint64_t next = arena_next_free(), end = (uint64_t)__livepatch_arena_end;
    put_str(&out, "build-id ");
    if (id)
        put_hex_bytes(&out, id, id_length);
    put_str(&out, "\nlayout ");
    put_str(&out, livepatch_layout_hash);
    put_str(&out, "\narena 0x");
    put_hex(&out, (uint64_t)__livepatch_arena_start, 16);
    put_str(&out, "\nnext 0x");
    put_hex(&out, next, 16);
    put_str(&out, "\nfree ");
    put_dec(&out, end - next);
    put_str(&out, "\npatches ");
    put_dec(&out, patch_count);
    put_char(&out, '\n');
    for (uint64_t p = 0; p < patch_count; ++p) {
        const struct patch *patch = &patches[p];
        put_str(&out, "patch ");
        put_dec(&out, patch->id);
        put_char(&out, ' ');
        put_bytes(&out, patch->name, LIVEPATCH_NAME);
        put_str(&out, patch->state == PATCH_APPLIED ? " applied" : " reverted");
        put_str(&out, " load=0x");
        put_hex(&out, patch->load, 16);
        put_str(&out, " size=");
        put_dec(&out, patch->size);
        put_str(&out, " methods=");
        put_dec(&out, patch->pair_count);
        put_char(&out, '\n');
        for (uint32_t i = 0; i < patch->pair_count; ++i) {
            const struct pair *pair = &pairs[patch->first_pair + i];
            put_str(&out, "  0x");
            put_hex(&out, pair->old_entry, 16);
            put_str(&out, " -> 0x");
            put_hex(&out, pair->new_entry, 16);
            put_char(&out, ' ');
            put_str(&out, function_at(pair->old_entry));
            put_char(&out, '\n');
        }
    }
    return buffer ? (out.length < capacity ? out.length : capacity) : out.length;
}

#else /* !LIVEPATCH */

uint64_t acpi_livepatch_enabled(void) { return 0; }
uint64_t acpi_livepatch_admit(uint64_t length)
{
    (void)length;
    return (uint64_t)-(int64_t)LP_EOPNOTSUPP;
}
uint64_t acpi_livepatch_write(uint64_t buffer, uint64_t length)
{
    (void)buffer, (void)length;
    return (uint64_t)-(int64_t)LP_EOPNOTSUPP;
}
uint64_t acpi_livepatch_kallsyms(uint64_t buffer, uint64_t capacity)
{
    (void)buffer, (void)capacity;
    return 0;
}
uint64_t acpi_livepatch_status(uint64_t buffer, uint64_t capacity)
{
    (void)buffer, (void)capacity;
    return 0;
}

#endif
