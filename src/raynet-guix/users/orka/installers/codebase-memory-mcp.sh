#!/usr/bin/env bash
# Install the pinned upstream static release without running its installer.
set -euo pipefail
version=0.13.0
sha256=1d5faa15a19db9237fc5ccba5820f9c8c097b9e5001e28e99df7af98614c7681
url="https://github.com/DeusData/codebase-memory-mcp/releases/download/v${version}/codebase-memory-mcp-linux-amd64-portable.tar.gz"
cache="$HOME/.cache/guix-system/codebase-memory-mcp-$version"
archive="$cache/release.tar.gz"
target="$HOME/.local/opt/codebase-memory-mcp/$version"
link="$HOME/.local/bin/codebase-memory-mcp"
[ "$(uname -m)" = x86_64 ] || { echo 'Unsupported architecture' >&2; exit 1; }
mkdir -p "$cache" "$HOME/.local/bin" "$(dirname "$target")"
if [ ! -f "$archive" ]; then
    curl -fL --output "$archive.download" "$url"
    mv "$archive.download" "$archive"
fi
printf '%s  %s\n' "$sha256" "$archive" | sha256sum --check --status || {
    echo 'codebase-memory-mcp archive checksum mismatch' >&2; exit 1;
}
work=$(mktemp -d "$cache/staging.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
tar -xzf "$archive" -C "$work" codebase-memory-mcp LICENSE THIRD_PARTY_NOTICES.md
if [ -e "$target" ]; then
    for item in codebase-memory-mcp LICENSE THIRD_PARTY_NOTICES.md; do
        cmp -s "$work/$item" "$target/$item" || { echo "Existing installation differs: $target/$item" >&2; exit 1; }
    done
else
    mv "$work" "$target"
fi
if [ -L "$link" ] && [ "$(readlink -f "$link")" = "$target/codebase-memory-mcp" ]; then
    :
elif [ -e "$link" ] || [ -L "$link" ]; then
    echo "Refusing to replace existing $link" >&2; exit 1
else
    ln -s "../opt/codebase-memory-mcp/$version/codebase-memory-mcp" "$link"
fi
echo "Installed codebase-memory-mcp $version: $link"
