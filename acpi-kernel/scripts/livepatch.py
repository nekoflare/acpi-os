"""livepatch: build, apply and revert live patches of the ACPI OS kernel's ASL
methods (LIVEPATCH.md).

    livepatch build --src DIR -o fix.lp METHOD...
    livepatch apply fix.lp
    livepatch status
    livepatch revert ID

`build` compiles the edited kernel source with the flags that built the
running kernel, refuses if the slot map or a method signature changed,
extracts the named methods and the read-only code and data they use, resolves
everything else (other methods, the C kernel, mutable data) to the running
kernel, and links the result at the arena's next free address.

Runs with only the guest's tools: python3, iasl, aac, opt and clang. The
bundle in /usr/lib/livepatch (LIVEPATCH_LIB) holds the running kernel.elf,
aml.o, layout.txt, flags and source. Start it with `python3 -c` (the
`livepatch` wrapper does): in the guest, `python3 FILE` treats a regular
file as a terminal.
"""

import argparse
import difflib
import errno
import hashlib
import os
import shlex
import shutil
import struct
import subprocess
import sys
from collections import defaultdict

LIB = os.environ.get("LIVEPATCH_LIB", "/usr/lib/livepatch")
PROC = "/proc/livepatch"

MAGIC = b"AMLPATCH"
VERSION = 1
HEADER = 88
NAME_SIZE = 32
MAX_METHODS = 1024

# What each errno from a /proc/livepatch write means (kernel/livepatch.c).
ERRNO_MEANING = {
    errno.ENOENT: "an old entry is not a patchable method of the running kernel",
    errno.ESRCH: "no patch with that ID",
    errno.E2BIG: "larger than any patch the kernel accepts",
    errno.ENOEXEC: "not a patch (bad magic) and not a command",
    errno.ENOMEM: "the kernel has no memory for the patch",
    errno.EACCES: "only root may livepatch",
    errno.ENXIO: "a new entry lies outside the image",
    errno.EBUSY: "a newer applied patch replaces one of its methods; revert that first",
    errno.EXDEV: "a new entry is out of jmp rel32 reach",
    errno.ENFILE: "the kernel's patch table is full",
    errno.ENOSPC: "the patch does not fit in the arena",
    errno.EDOM: "malformed command",
    errno.ERANGE: "method count or code size out of range",
    errno.EINVAL: "truncated, or sizes disagree with the length",
    errno.EPROTO: "unsupported patch version or flags",
    errno.EBADMSG: "bad patch name",
    errno.ENOTUNIQ: "the same method twice in one patch",
    errno.EIO: "the kernel found no writable alias for its text",
    errno.EOPNOTSUPP: "the running kernel was built without LIVEPATCH=1",
    errno.EADDRNOTAVAIL: "the arena moved on since the patch was built; rebuild it",
    errno.EALREADY: "already reverted",
    errno.ESTALE: "built for a different kernel (build ID differs)",
}


class Error(Exception):
    pass


def warn(message):
    print(f"livepatch: warning: {message}", file=sys.stderr)


def note(message):
    print(f"livepatch: {message}", file=sys.stderr)


# --- ELF ------------------------------------------------------------------

SHT_SYMTAB, SHT_RELA, SHT_NOBITS = 2, 4, 8
SHF_WRITE, SHF_ALLOC, SHF_EXECINSTR = 0x1, 0x2, 0x4
SHF_MERGE, SHF_STRINGS, SHF_TLS = 0x10, 0x20, 0x400
STB_LOCAL, STB_GLOBAL, STB_WEAK = 0, 1, 2
STT_NOTYPE, STT_OBJECT, STT_FUNC, STT_SECTION, STT_FILE = 0, 1, 2, 3, 4
SHN_UNDEF, SHN_LORESERVE = 0, 0xFF00

R_X86_64_NONE, R_X86_64_64, R_X86_64_PC32 = 0, 1, 2
R_X86_64_PLT32, R_X86_64_32, R_X86_64_32S, R_X86_64_PC64 = 4, 10, 11, 24
RELOCATION_NAMES = {0: "NONE", 1: "64", 2: "PC32", 4: "PLT32", 10: "32", 11: "32S", 24: "PC64"}


class Section:
    __slots__ = ("index", "name", "type", "flags", "addr", "offset", "size", "link", "info",
                 "align", "entsize", "data", "relocations")


class Symbol:
    __slots__ = ("index", "name", "bind", "type", "shndx", "value", "size")

    def named(self):
        return self.name and self.type not in (STT_SECTION, STT_FILE)


class Elf:
    def __init__(self, path):
        self.path = path
        with open(path, "rb") as f:
            data = f.read()
        if data[:4] != b"\x7fELF" or data[4] != 2 or data[5] != 1:
            raise Error(f"{path}: not a little-endian ELF64 file")
        (self.type,) = struct.unpack_from("<H", data, 16)
        (shoff,) = struct.unpack_from("<Q", data, 0x28)
        shentsize, shnum, shstrndx = struct.unpack_from("<HHH", data, 0x3A)
        if shnum == 0 or shstrndx >= SHN_LORESERVE:
            raise Error(f"{path}: too many sections")
        self.sections = []
        for i in range(shnum):
            s = Section()
            (name, s.type, s.flags, s.addr, s.offset, s.size, s.link, s.info, s.align,
             s.entsize) = struct.unpack_from("<IIQQQQIIQQ", data, shoff + i * shentsize)
            s.index, s.name = i, name
            s.data = bytes(s.size) if s.type == SHT_NOBITS else data[s.offset:s.offset + s.size]
            s.relocations = []
            self.sections.append(s)
        strings = self.sections[shstrndx].data
        for s in self.sections:
            s.name = cstring(strings, s.name)
        self.symbols = []
        for symtab in self.sections:
            if symtab.type != SHT_SYMTAB:
                continue
            names = self.sections[symtab.link].data
            for i in range(symtab.size // 24):
                sym = Symbol()
                name, info, _, sym.shndx, sym.value, sym.size = struct.unpack_from(
                    "<IBBHQQ", symtab.data, i * 24)
                sym.index, sym.name = i, cstring(names, name)
                sym.bind, sym.type = info >> 4, info & 15
                if sym.shndx == 0xFFFF:
                    raise Error(f"{path}: extended section indices are not supported")
                self.symbols.append(sym)
        for rela in self.sections:
            if rela.type != SHT_RELA:
                continue
            target = self.sections[rela.info]
            for i in range(rela.size // 24):
                offset, info, addend = struct.unpack_from("<QQq", rela.data, i * 24)
                target.relocations.append((offset, info & 0xFFFFFFFF, info >> 32, addend))
        # Named symbols per section, and defined symbols by name.
        self.in_section = defaultdict(list)
        self.by_name = defaultdict(list)
        for sym in self.symbols:
            if sym.named() and SHN_UNDEF < sym.shndx < SHN_LORESERVE:
                self.in_section[sym.shndx].append(sym)
                self.by_name[sym.name].append(sym)

    def section(self, name):
        for s in self.sections:
            if s.name == name:
                return s
        return None

    def build_id(self):
        for s in self.sections:
            if s.name != ".note.gnu.build-id":
                continue
            namesz, descsz, kind = struct.unpack_from("<III", s.data, 0)
            if kind == 3:
                start = 12 + ((namesz + 3) & ~3)
                return s.data[start:start + descsz]
        raise Error(f"{self.path}: no GNU build ID")

    def global_symbol(self, name, kind=None):
        found = [s for s in self.by_name.get(name, ())
                 if s.bind in (STB_GLOBAL, STB_WEAK) and (kind is None or s.type == kind)]
        return found[0] if len(found) == 1 else None


def cstring(data, offset):
    end = data.index(b"\0", offset)
    return data[offset:end].decode("utf-8", "replace")


# --- Kernel interface ---------------------------------------------------------

def read_status(path=PROC):
    try:
        with open(path, "rb") as f:
            text = f.read().decode()
    except OSError as e:
        if e.errno == errno.ENOENT:
            raise Error(f"{path} is missing: the running kernel was built without LIVEPATCH=1")
        raise Error(f"{path}: {e.strerror}")
    status = {"patches": []}
    for line in text.splitlines():
        key, _, value = line.partition(" ")
        if key == "patch":
            fields = value.split()
            status["patches"].append({"id": int(fields[0]), "name": fields[1], "state": fields[2]})
        elif key in ("build-id", "layout"):
            status[key] = value
        elif key in ("arena", "next"):
            status[key] = int(value, 16)
        elif key in ("free",):
            status[key] = int(value)
    for key in ("build-id", "next", "free"):
        if key not in status:
            raise Error(f"{path}: no '{key}' line")
    return status


def write_proc(data):
    """One write() of Data to /proc/livepatch. Returns 0 or the errno."""
    try:
        fd = os.open(PROC, os.O_WRONLY)
    except OSError as e:
        if e.errno == errno.ENOENT:
            raise Error(f"{PROC} is missing: the running kernel was built without LIVEPATCH=1")
        return e.errno
    try:
        written = os.write(fd, data)
    except OSError as e:
        return e.errno
    finally:
        os.close(fd)
    if written != len(data):
        raise Error(f"short write to {PROC}: {written} of {len(data)} bytes")
    return 0


def explain(error):
    meaning = ERRNO_MEANING.get(error, os.strerror(error))
    return f"{meaning} ({errno.errorcode.get(error, '?')} {error})"


# --- Compiling --------------------------------------------------------------

def read_flags(lib):
    flags = {}
    with open(os.path.join(lib, "flags")) as f:
        for line in f:
            if line.strip() and not line.startswith("#"):
                key, _, value = line.rstrip("\n").partition(" ")
                flags[key] = shlex.split(value)
    for key in ("aac", "runtime-cflags", "opt", "codegen"):
        if key not in flags:
            raise Error(f"{lib}/flags: no '{key}' line")
    return flags


def tool(name):
    return os.environ.get(name.upper().replace("-", "_"), name)


def run(command, log=None, stdout=None, env=None):
    """Runs Command, never through a pipe: the guest's pipes reject FIONBIO,
    which some programs need for captured output."""
    out = None
    try:
        if log:
            out = open(log, "wb")
        elif stdout:
            out = open(stdout, "wb")
        result = subprocess.run(command, stdout=out, stderr=out if log else None, env=env)
    except FileNotFoundError:
        raise Error(f"{command[0]}: not found")
    finally:
        if out:
            out.close()
    if result.returncode != 0:
        if log:
            with open(log, "rb") as f:
                tail = f.read().decode("utf-8", "replace").splitlines()[-30:]
            sys.stderr.write("\n".join(tail) + "\n")
        raise Error(f"{os.path.basename(command[0])} failed (status {result.returncode})"
                    + (f"; full log in {log}" if log else ""))


def source_dir(path):
    """The directory holding kernel.asl: DIR itself or DIR/kernel."""
    for candidate in (os.path.join(path, "kernel"), path):
        if os.path.isfile(os.path.join(candidate, "kernel.asl")):
            return candidate
    raise Error(f"{path}: no kernel.asl (give the acpi-kernel or acpi-kernel/kernel directory)")


def compile_kernel(lib, flags, src, out):
    """kernel.asl -> kernel.aml -> linked.ll + layout.txt -> kernel.bc -> aml.o,
    with the running kernel's flags (kernel/build.mk). Returns aml.o's path."""
    os.makedirs(out, exist_ok=True)
    gen = os.path.join(lib, "gen")
    include = [src] + ([gen] if not os.path.isfile(os.path.join(src, "vdso.asl")) else [])
    aml = os.path.join(out, "kernel")
    note(f"compiling {src} in {out}")
    run([tool("iasl")] + [arg for d in include for arg in ("-I", d)]
        + ["-p", aml, os.path.join(src, "kernel.asl")], log=os.path.join(out, "iasl.log"))
    env = dict(os.environ)
    env["AMLAOT_CLANG"] = tool("clang")
    env["AMLAOT_RUNTIME_CFLAGS"] = " ".join(flags["runtime-cflags"])
    layout = os.path.join(out, "layout.txt")
    linked = os.path.join(out, "linked.ll")
    run([tool("aac")] + flags["aac"] + ["--emit-layout", layout, "--intrinsics",
                                        os.path.join(src, "intrinsics.def"), aml + ".aml"],
        stdout=linked, env=env)
    bitcode = os.path.join(out, "kernel.bc")
    # -f: in the guest, opt takes the output file for a terminal.
    run([tool("opt"), "-f"] + flags["opt"] + [linked, "-o", bitcode])
    obj = os.path.join(out, "aml.o")
    run([tool("clang")] + flags["codegen"] + ["-c", bitcode, "-o", obj])
    return obj


def check_layout(lib, built, what):
    with open(os.path.join(lib, "layout.txt")) as f:
        running = f.read().splitlines()
    with open(built) as f:
        new = f.read().splitlines()
    if running == new:
        return running
    diff = list(difflib.unified_diff(running, new, "running kernel", what, lineterm="", n=0))
    sys.stderr.write("\n".join(diff[:40]) + ("\n..." if len(diff) > 40 else "") + "\n")
    raise Error(f"the slot map of {what} differs from the running kernel's: names were "
                "added, removed, reordered or resized, or a method signature changed. "
                "Such a change needs a reboot")


def methods_in_layout(lines):
    """symbol -> layout line for every method."""
    methods = {}
    for line in lines:
        fields = line.split()
        if fields and fields[0] == "method":
            attrs = dict(f.split("=", 1) for f in fields[2:] if "=" in f)
            methods[attrs.get("symbol")] = (fields[1], attrs)
    return methods


def check_sources(lib, src):
    """Warn about changes outside ASL: they cannot be livepatched."""
    shipped = os.path.join(lib, "src")
    for name in sorted(os.listdir(shipped)):
        if name.endswith(".asl") or name == "intrinsics.def":
            continue
        mine = os.path.join(src, name)
        try:
            with open(mine, "rb") as a, open(os.path.join(shipped, name), "rb") as b:
                same = a.read() == b.read()
        except FileNotFoundError:
            continue
        if not same:
            warn(f"{name} differs from the running kernel's source; changes to C or "
                 "assembly (boot.c, x86.S, ...) are unsupported and not in the patch")


# --- Comparing against the baseline ----------------------------------------------

def fingerprints(elf):
    """name -> hash of each function's code and what its relocations point at,
    independent of where read-only data landed."""
    def target_key(sym, addend):
        if sym.shndx == SHN_UNDEF or sym.named():
            return (sym.name, addend)
        target = elf.sections[sym.shndx]
        if target.flags & SHF_EXECINSTR:
            owners = elf.in_section[target.index]
            return (owners[0].name if owners else target.name, addend)
        if target.flags & SHF_STRINGS and 0 <= addend < len(target.data):
            end = target.data.find(b"\0", addend)
            return ("str", target.data[addend:end if end >= 0 else None])
        return ("ro", hashlib.sha256(target.data).hexdigest(), addend)

    result = {}
    for sym in elf.symbols:
        if sym.type != STT_FUNC or not sym.named() or not sym.shndx or sym.shndx >= SHN_LORESERVE:
            continue
        section = elf.sections[sym.shndx]
        start, end = sym.value, sym.value + sym.size
        h = hashlib.sha256(section.data[start:end])
        for offset, kind, index, addend in sorted(section.relocations):
            if start <= offset < end:
                key = target_key(elf.symbols[index], addend)
                h.update(repr((offset - start, kind, key)).encode())
        result[sym.name] = h.hexdigest()
    return result


def baseline(lib, flags, work, build_id):
    """aml.o built from the shipped source with this system's tools, so a
    comparison shows only source changes. Built once per kernel."""
    out = os.path.join(work, "baseline")
    obj = os.path.join(out, "aml.o")
    stamp = os.path.join(out, "build-id")
    try:
        with open(stamp) as f:
            if f.read().strip() == build_id:
                return obj
    except FileNotFoundError:
        pass
    note("building the baseline from the running kernel's source (once per kernel)")
    shutil.rmtree(out, ignore_errors=True)
    compile_kernel(lib, flags, os.path.join(lib, "src"), out)
    check_layout(lib, os.path.join(out, "layout.txt"),
                 "the baseline (the tools here do not reproduce the running kernel)")
    with open(stamp, "w") as f:
        f.write(build_id + "\n")
    return obj


def compare(base, new, wanted):
    before, after = fingerprints(base), fingerprints(new)
    changed = sorted(name for name in after if name in before and before[name] != after[name])
    for name in wanted:
        if name not in changed:
            warn(f"{name} is unchanged from the running kernel")
    methods = [n for n in changed if n.startswith("aml.impl.") and n not in wanted]
    if methods:
        warn("these methods changed but are not on the command line, so the running "
             "kernel keeps their old code: " + " ".join(m[len("aml.impl."):] for m in methods))
    others = [n for n in changed if not n.startswith("aml.impl.") and n not in wanted]
    if others:
        warn("not patched (only methods are): " + " ".join(others))


# --- Linking ------------------------------------------------------------------

class Linker:
    """Places the named functions of a relocatable aml.o, and the code and
    read-only data they reach, at Load, and resolves everything else against
    the running kernel."""

    def __init__(self, obj, kernel, wanted, load):
        self.obj, self.kernel, self.wanted, self.load = obj, kernel, set(wanted), load
        self.placed = {}   # section index -> address
        self.order = []
        self.kernel_bases = {}

    def kind(self, section):
        if not section.flags & SHF_ALLOC or section.flags & SHF_TLS:
            raise Error(f"reference to section {section.name}, which is not loadable code or data")
        if section.flags & SHF_WRITE:
            return "kernel"   # mutable data: never duplicated
        if section.flags & SHF_EXECINSTR:
            exported = [s for s in self.obj.in_section[section.index]
                        if s.bind in (STB_GLOBAL, STB_WEAK)]
            if exported and not any(s.name in self.wanted for s in exported):
                return "kernel"   # another method, or a kernel entry point
        return "copy"   # a wanted method, a local runtime function, read-only data

    def kernel_symbol(self, sym):
        candidates = self.kernel.by_name.get(sym.name, [])
        if sym.bind != STB_LOCAL:
            candidates = [c for c in candidates if c.bind != STB_LOCAL] or candidates
        if len(candidates) > 1 and sym.size:
            candidates = [c for c in candidates if c.size == sym.size]
        if not candidates:
            raise Error(f"undefined symbol: {sym.name} is not in the running kernel")
        if len(candidates) > 1:
            raise Error(f"ambiguous symbol: {sym.name} names {len(candidates)} symbols in the "
                        "running kernel")
        found = candidates[0]
        if sym.size and found.size != sym.size and sym.type == STT_OBJECT:
            raise Error(f"{sym.name} is {sym.size} bytes here but {found.size} in the running kernel")
        return found.value

    def kernel_base(self, section):
        """Where the running kernel put Section, judged by its named symbols."""
        if section.index in self.kernel_bases:
            return self.kernel_bases[section.index]
        bases = {self.kernel_symbol(s) - s.value for s in self.obj.in_section[section.index]}
        if len(bases) != 1:
            raise Error(f"{section.name}: " + ("no symbol to find it by in the running kernel"
                                                 if not bases else "laid out differently in the running kernel"))
        self.kernel_bases[section.index] = bases.pop()
        return self.kernel_bases[section.index]

    def include(self, section):
        if section.index not in self.placed:
            self.placed[section.index] = None
            self.order.append(section)

    def resolve(self, sym, kind, addend):
        """The address relocation (Sym, Kind) refers to, before the addend."""
        if sym.shndx == SHN_UNDEF:
            if sym.bind == STB_WEAK and not self.kernel.by_name.get(sym.name):
                raise Error(f"undefined weak symbol {sym.name}")
            return ("abs", self.kernel_symbol(sym))
        if sym.shndx >= SHN_LORESERVE:
            raise Error(f"symbol {sym.name} in special section {sym.shndx:#x}")
        section = self.obj.sections[sym.shndx]
        how = self.kind(section)
        if how == "copy" and section.flags & SHF_EXECINSTR and kind != R_X86_64_PLT32:
            # A function's address taken, not called: keep function identity
            # by using the running kernel's copy.
            # (Jump tables point into a function, never at its start.)
            offset = sym.value + addend + (4 if kind == R_X86_64_PC32 else 0)
            for owner in self.obj.in_section[section.index]:
                if owner.type == STT_FUNC and owner.value == offset:
                    return ("abs", self.kernel_symbol(owner) - owner.value + sym.value)
        if how == "kernel":
            if section.flags & SHF_EXECINSTR and not sym.named():
                raise Error(f"reference into the middle of {section.name}, which stays in the "
                            "running kernel")
            if sym.named():
                return ("abs", self.kernel_symbol(sym))
            return ("abs", self.kernel_base(section) + sym.value)
        self.include(section)
        return ("section", section.index, sym.value)

    def link(self):
        roots = []
        for name in sorted(self.wanted):
            sym = self.obj.global_symbol(name, STT_FUNC)
            if not sym:
                raise Error(f"{name} is not a function in the patched aml.o")
            roots.append((name, sym))
            self.include(self.obj.sections[sym.shndx])
        # Walk relocations breadth-first; record them to apply once placed.
        pending = []
        i = 0
        while i < len(self.order):
            section = self.order[i]
            i += 1
            for offset, kind, index, addend in section.relocations:
                if kind == R_X86_64_NONE:
                    continue
                if kind not in RELOCATION_NAMES:
                    raise Error(f"{section.name}: unsupported relocation type {kind}")
                target = self.resolve(self.obj.symbols[index], kind, addend)
                pending.append((section.index, offset, kind, target, addend))
        # Lay out: wanted methods first, then everything they reach.
        address = self.load
        for section in self.order:
            align = max(section.align, 16 if section.flags & SHF_EXECINSTR else 1)
            address = (address + align - 1) & -align
            self.placed[section.index] = address
            address += section.size
        image = bytearray(address - self.load)
        for section in self.order:
            start = self.placed[section.index] - self.load
            image[start:start + section.size] = section.data
        for index, offset, kind, target, addend in pending:
            place = self.placed[index] + offset
            if target[0] == "abs":
                value = target[1] + addend
            else:
                value = self.placed[target[1]] + target[2] + addend
            at = place - self.load
            name = self.obj.sections[index].name
            if kind in (R_X86_64_PC32, R_X86_64_PLT32):
                put(image, at, "<i", value - place, name)
            elif kind == R_X86_64_64:
                put(image, at, "<Q", value & (2**64 - 1), name)
            elif kind == R_X86_64_PC64:
                put(image, at, "<q", value - place, name)
            elif kind == R_X86_64_32:
                put(image, at, "<I", value, name)
            elif kind == R_X86_64_32S:
                put(image, at, "<i", value - 2**64 if value >= 2**63 else value, name)
        pairs = []
        for name, sym in roots:
            old = self.kernel.global_symbol(name, STT_FUNC)
            if not old:
                raise Error(f"{name} is not a method of the running kernel")
            pairs.append((old.value, self.placed[sym.shndx] + sym.value))
        return bytes(image), pairs


def put(image, at, form, value, where):
    try:
        struct.pack_into(form, image, at, value)
    except struct.error:
        raise Error(f"relocation in {where} out of range (value {value:#x})")


def blob(name, build_id, load, image, pairs):
    header = MAGIC + struct.pack("<I", VERSION) + build_id + name.encode().ljust(NAME_SIZE, b"\0")
    header += struct.pack("<QQII", load, len(image), len(pairs), 0)
    assert len(header) == HEADER
    return header + b"".join(struct.pack("<QQ", old, new) for old, new in pairs) + image


def parse_blob(data):
    if len(data) < HEADER or data[:8] != MAGIC:
        raise Error("not a livepatch file")
    version, = struct.unpack_from("<I", data, 8)
    name = data[32:64].rstrip(b"\0").decode("ascii", "replace")
    load, size, count, flags = struct.unpack_from("<QQII", data, 64)
    pairs = [struct.unpack_from("<QQ", data, HEADER + 16 * i) for i in range(min(count, MAX_METHODS))]
    return {"version": version, "build-id": data[12:32].hex(), "name": name, "load": load,
            "size": size, "pairs": pairs, "flags": flags}


# --- Commands -------------------------------------------------------------------

def symbol_for(method):
    method = method.lstrip("\\")
    return method if method.startswith("aml.impl.") else "aml.impl." + method


def patch_name(args):
    if args.name:
        name = args.name
    else:
        name = os.path.basename(args.output)
        if name.endswith(".lp"):
            name = name[:-3]
    name = "".join(c if " " < c < "\x7f" else "-" for c in name)[:NAME_SIZE - 1]
    if not name:
        raise Error("empty patch name; give --name")
    return name


def command_build(args):
    lib = args.lib
    flags = read_flags(lib)
    kernel = Elf(os.path.join(lib, "kernel.elf"))
    build_id = kernel.build_id()
    status = read_status(args.status or PROC)
    if status["build-id"] != build_id.hex():
        raise Error(f"{lib} does not match the running kernel (build ID {status['build-id']}, "
                    f"bundle {build_id.hex()})")
    if status.get("layout"):
        with open(os.path.join(lib, "layout.txt"), "rb") as f:
            if hashlib.sha256(f.read()).hexdigest() != status["layout"]:
                raise Error(f"{lib}/layout.txt does not match the running kernel's slot map")
    src = source_dir(args.src)
    wanted = [symbol_for(m) for m in args.methods]
    running = methods_in_layout(open(os.path.join(lib, "layout.txt")).read().splitlines())
    for name in wanted:
        if name not in running:
            raise Error(f"{name}: no such method in the running kernel")
        if running[name][1].get("patchable") != "1":
            raise Error(f"{name}: not patchable (KERN and SSTP never are)")
    check_sources(lib, src)
    work = args.work or os.path.join(os.path.expanduser("~"), ".cache", "livepatch", build_id.hex())
    base = None if args.no_baseline else baseline(lib, flags, work, build_id.hex())
    out = os.path.join(work, "patch")
    shutil.rmtree(out, ignore_errors=True)
    obj = compile_kernel(lib, flags, src, out)
    check_layout(lib, os.path.join(out, "layout.txt"), src)
    new = Elf(obj)
    if base:
        compare(Elf(base), new, wanted)
    image, pairs = Linker(new, kernel, wanted, status["next"]).link()
    if len(image) > status["free"]:
        raise Error(f"the patch needs {len(image)} bytes, the arena has {status['free']} left")
    name = patch_name(args)
    data = blob(name, build_id, status["next"], image, pairs)
    with open(args.output, "wb") as f:
        f.write(data)
    note(f"wrote {args.output}: '{name}', {len(pairs)} method(s), {len(image)} bytes "
         f"to load at {status['next']:#x}")
    for name, (old, new_entry) in zip(sorted(set(wanted)), pairs):
        note(f"  {name} {old:#x} -> {new_entry:#x}")


def command_apply(args):
    with open(args.file, "rb") as f:
        data = f.read()
    patch = parse_blob(data)
    status = read_status()
    if patch["build-id"] != status["build-id"]:
        raise Error(f"{args.file} was built for another kernel (build ID {patch['build-id']})")
    if patch["load"] != status["next"]:
        raise Error(f"{args.file} links at {patch['load']:#x} but the arena's next free address "
                    f"is {status['next']:#x}; rebuild it")
    error = write_proc(data)
    if error:
        raise Error(f"rejected '{patch['name']}': {explain(error)}")
    after = read_status()
    ids = [p["id"] for p in after["patches"] if p["name"] == patch["name"]]
    print(f"applied '{patch['name']}' as patch {ids[-1] if ids else '?'}")


def command_status(args):
    try:
        with open(PROC, "rb") as f:
            sys.stdout.write(f.read().decode())
    except FileNotFoundError:
        raise Error(f"{PROC} is missing: the running kernel was built without LIVEPATCH=1")


def command_revert(args):
    error = write_proc(f"revert {args.id}\n".encode())
    if error:
        raise Error(f"revert {args.id}: {explain(error)}")
    print(f"reverted patch {args.id}")


def main(argv):
    guide = f"Guide: {os.path.join(LIB, 'README')} (rules and workflow)."
    parser = argparse.ArgumentParser(prog="livepatch", description=__doc__.split("\n\n")[0],
                                     epilog=guide)
    sub = parser.add_subparsers(dest="command", required=True)
    build = sub.add_parser("build", help="build a patch from an edited kernel source tree",
                           epilog=guide)
    build.add_argument("--src", required=True, help="edited acpi-kernel (or acpi-kernel/kernel) directory")
    build.add_argument("-o", "--output", required=True, help="patch file to write")
    build.add_argument("--name", help="patch name (default: the output file name)")
    build.add_argument("--lib", default=LIB, help=f"bundle of the running kernel (default {LIB})")
    build.add_argument("--work", help="build directory (default ~/.cache/livepatch/BUILD-ID)")
    build.add_argument("--status", help="read the kernel status from this file, not /proc/livepatch")
    build.add_argument("--no-baseline", action="store_true",
                       help="skip comparing against the unmodified source")
    build.add_argument("methods", nargs="+", metavar="METHOD", help="methods to replace, e.g. SYIO")
    apply = sub.add_parser("apply", help="apply a patch to the running kernel")
    apply.add_argument("file")
    sub.add_parser("status", help="show the arena and applied patches")
    revert = sub.add_parser("revert", help="revert a patch (the newest one for its methods)")
    revert.add_argument("id", type=int)
    if not argv:
        parser.print_help()
        return 2
    args = parser.parse_args(argv)
    try:
        {"build": command_build, "apply": command_apply, "status": command_status,
         "revert": command_revert}[args.command](args)
    except Error as e:
        print(f"livepatch: {e}", file=sys.stderr)
        print(f"livepatch: see {os.path.join(LIB, 'README')}", file=sys.stderr)
        return 1
    except OSError as e:
        print(f"livepatch: {e}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
