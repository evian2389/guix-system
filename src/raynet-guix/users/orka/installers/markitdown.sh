#!/usr/bin/env bash
# Install the verified wheel and expose a command-local Nix C++ runtime.
set -euo pipefail
version=0.1.10
sha256=06972598b8181beac613fb4187625516f88f9c541a62db667a53f0b7edba7a1d
url=https://files.pythonhosted.org/packages/ef/53/0e0c4f23f99cc0562858e1f66616c56f2e17ed0b77868418d05fa9ad6fce/markitdown-0.1.10-py3-none-any.whl
python="$HOME/.nix-profile/bin/python3.14"
cache="$HOME/.cache/guix-system/markitdown-$version"
wheel="$cache/markitdown-$version-py3-none-any.whl"
tool="$HOME/.local/share/uv/tools/markitdown/bin/markitdown"
link="$HOME/.local/bin/markitdown"
[ -x "$python" ] || { echo "Nix Python 3.14 not found: $python" >&2; exit 1; }
mapfile -t runtimes < <(nix-store -qR "$(readlink -f "$python")" | while IFS= read -r path; do
    case "$path" in *-gcc-*-lib) [ -f "$path/lib/libstdc++.so.6" ] && printf '%s\n' "$path/lib" ;; esac
done)
[ "${#runtimes[@]}" -eq 1 ] || { echo "Expected exactly one Nix Python gcc runtime; found ${#runtimes[@]}" >&2; exit 1; }
mkdir -p "$cache" "$HOME/.local/bin"
if [ ! -f "$wheel" ]; then
    curl -fsSL "$url" -o "$wheel.download"
    mv "$wheel.download" "$wheel"
fi
printf '%s  %s\n' "$sha256" "$wheel" | sha256sum --check --status || { echo 'MarkItDown wheel checksum mismatch' >&2; exit 1; }
if [ -e "$link" ] || [ -L "$link" ]; then
    if [ -L "$link" ] && [ "$(readlink -f "$link")" = "$tool" ]; then :
    elif [ -f "$link" ] && grep -qx '# guix-system-managed-markitdown' "$link"; then :
    else echo "Refusing to replace existing $link" >&2; exit 1; fi
fi
uv tool install --python "$python" "markitdown[xlsx,docx,pptx,pdf] @ file://$wheel"
[ -x "$tool" ] || { echo "MarkItDown entrypoint not found: $tool" >&2; exit 1; }
[ "$(readlink -f "$HOME/.local/share/uv/tools/markitdown/bin/python")" = "$(readlink -f "$python")" ] || { echo "Installed tool uses a different Python runtime" >&2; exit 1; }
[ "$("$HOME/.local/share/uv/tools/markitdown/bin/python" -c 'import importlib.metadata; print(importlib.metadata.version("markitdown"))')" = "$version" ] || { echo 'Installed MarkItDown version mismatch' >&2; exit 1; }
wrapper=$(mktemp "$HOME/.local/bin/.markitdown.XXXXXXXX")
trap 'rm -f -- "$wrapper"' EXIT
{
    printf '#!/usr/bin/env bash\n# guix-system-managed-markitdown\n'
    printf 'export LD_LIBRARY_PATH=%q\n' "${runtimes[0]}"
    printf 'exec %q "$@"\n' "$tool"
} > "$wrapper"
chmod 755 "$wrapper"
mv -f -- "$wrapper" "$link"
echo "Installed MarkItDown $version: $link"
