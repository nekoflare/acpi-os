#!/bin/sh
# Download Claude Code's native musl build into a directory (default
# ../target/claude-code-<version>), checking its SHA-256 from the release
# manifest. The guest has no glibc, so the musl build is the one that runs:
# it needs /lib/ld-musl-x86_64.so.1, libstdc++.so.6 and libgcc_s.so.1.
# Bump version and sha256 together (manifest.json, platform linux-x64-musl).
set -eu
cd "$(dirname "$0")/.."
version=2.1.346
sha256=8c07fd11c7a81970e15fd44fc94ebd1cb5afe83ffd013ef35fceab64185a15d2
dest="${1:-../target/claude-code-$version}"
url="https://downloads.claude.ai/claude-code-releases/$version/linux-x64-musl/claude"
mkdir -p "$dest"

if [ -f "$dest/claude" ] && [ "$(sha256sum < "$dest/claude" | cut -d' ' -f1)" = "$sha256" ]; then
    exit 0
fi
curl -fL --retry 3 -o "$dest/claude.part" "$url"
[ "$(sha256sum < "$dest/claude.part" | cut -d' ' -f1)" = "$sha256" ] || {
    echo "$dest/claude: bad SHA-256" >&2
    exit 1
}
chmod 755 "$dest/claude.part"
mv "$dest/claude.part" "$dest/claude"
