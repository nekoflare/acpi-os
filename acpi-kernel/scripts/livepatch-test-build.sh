#!/bin/sh
# "// disk-late" step of userspace/livepatch-tests/livepatch-tool.c: run the
# guest livepatch tool on the host against the kernel the test boots. It
# writes two stacked SYPC (prctl) patches to $DISK_ROOT/lp and checks that the
# tool refuses a changed slot map, unknown and unpatchable methods, and a
# bundle that does not match the kernel.
set -eu
bundle="$BOOT_BUILD/livepatch"
work="$BOOT_BUILD/livepatch-test"
rm -rf "$work"
mkdir -p "$work" "$DISK_ROOT/lp"
# The aac the kernel was just built with (cargo run, debug profile).
export AAC="$(cd ../target/debug && pwd)/amlaot"
tool() { python3 -I scripts/livepatch.py "$@"; }

# /proc/livepatch as the freshly booted kernel will show it.
build_id=$(readelf -nW "$bundle/kernel.elf" | sed -n 's/.*Build ID: //p')
arena=$(readelf -SW "$bundle/kernel.elf" | sed -n 's/.*\.livepatch *NOBITS *\([0-9a-f]*\).*/\1/p')
layout=$(sha256sum "$bundle/layout.txt" | cut -d' ' -f1)
# Addresses are above 2^63, so the arithmetic is in Python, not sh.
status() { # next-free-address
    python3 -I -c 'import sys; arena, nxt = int(sys.argv[1], 16), int(sys.argv[2], 16)
print("next %#x" % nxt); print("free %d" % (arena + 0x200000 - nxt))' "$arena" "$1" > "$work/free"
    printf 'build-id %s\nlayout %s\narena 0x%s\n' "$build_id" "$layout" "$arena" > "$work/status"
    cat "$work/free" >> "$work/status"
    echo "patches 0" >> "$work/status"
}
next=$arena

# A prctl option the kernel lacks (0x4C50), returning Value.
edit() { # directory value
    cp -R kernel "$1"
    sed -i "s|^        If (Arg1 == 3) { Return (One) } // PR_GET_DUMPABLE|        If (Arg1 == 0x4C50) { Return ($2) }\n&|" "$1/kernel.asl"
    grep -q "Arg1 == 0x4C50" "$1/kernel.asl"
}
edit "$work/a" 77
edit "$work/b" 78

status $next
tool build --lib "$bundle" --status "$work/status" --work "$work/cache" --src "$work/a" \
    -o "$DISK_ROOT/lp/prctl-a.lp" SYPC
# The kernel advances the arena to the next 64-byte boundary after a patch.
next=$(python3 -I -c 'import struct, sys
load, size = struct.unpack_from("<QQ", open(sys.argv[1], "rb").read(), 64)
print("%x" % ((load + size + 63) & ~63))' "$DISK_ROOT/lp/prctl-a.lp")
status $next
tool build --lib "$bundle" --status "$work/status" --work "$work/cache" --src "$work/b" \
    --name prctl-b -o "$DISK_ROOT/lp/b.lp" '\SYPC'

refuse() { # what expected-message tool-arguments...
    what=$1 message=$2
    shift 2
    if tool "$@" >"$work/refuse.log" 2>&1; then
        echo "livepatch tool accepted $what" >&2
        exit 1
    fi
    grep -q -- "$message" "$work/refuse.log" ||
        { cat "$work/refuse.log" >&2; echo "livepatch tool: wrong message for $what" >&2; exit 1; }
    echo "refused $what: $(grep 'livepatch: [^w]' "$work/refuse.log" | tail -n 1)"
}
common="--lib $bundle --status $work/status --work $work/cache --no-baseline -o $work/x.lp"
cp -R "$work/a" "$work/slot"
sed -i 's|^    Method (SYPC, 3, NotSerialized)|    Name (LPXX, Zero)\n&|' "$work/slot/kernel.asl"
refuse "a changed slot map" "slot map of" build $common --src "$work/slot" SYPC
refuse "an unknown method" "no such method" build $common --src "$work/a" NOPE
refuse "an unpatchable method" "not patchable" build $common --src "$work/a" KERN
sed "s/^build-id /build-id 0/" "$work/status" > "$work/stale"
refuse "another kernel's bundle" "does not match the running kernel" \
    build --lib "$bundle" --status "$work/stale" --no-baseline -o "$work/x.lp" --src "$work/a" SYPC

# Patching another method from the edited tree: SYPC's change is left out,
# and SYRL is unchanged. Both are warnings, and the patch is still built.
tool build --lib "$bundle" --status "$work/status" --work "$work/cache" --src "$work/a" \
    -o "$work/x.lp" SYRL 2>"$work/warn.log"
grep -q "warning: aml.impl.SYRL is unchanged" "$work/warn.log" &&
    grep -q "methods changed but are not on the command line.*: SYPC$" "$work/warn.log" ||
    { cat "$work/warn.log" >&2; echo "livepatch tool: missing warnings" >&2; exit 1; }
echo "warned about an unlisted change"
