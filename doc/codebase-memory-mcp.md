# codebase-memory-mcp user installation

The pinned upstream portable release is installed outside Guix in the user
account. It is a statically linked x86-64 executable; this avoids system or
home reconfiguration and keeps its 336 MiB executable out of `/tmp`.

- Version: 0.13.0
- Source: https://github.com/DeusData/codebase-memory-mcp/releases/download/v0.13.0/codebase-memory-mcp-linux-amd64-portable.tar.gz
- Archive SHA-256: `1d5faa15a19db9237fc5ccba5820f9c8c097b9e5001e28e99df7af98614c7681`
- Executable: `~/.local/opt/codebase-memory-mcp/0.13.0/codebase-memory-mcp`
- User command: `~/.local/bin/codebase-memory-mcp`, a symlink to that version.
- The upstream MIT license and third-party notices are beside the executable.

The project non-Guix installation script calls `installers/codebase-memory-mcp.sh`.
The installer verifies the pinned archive hash, extracts only the executable and
notices, and refuses to overwrite a different installation or command. It does
not execute upstream `install.sh` or the executable's `install` command. To
install only this tool, run `bash src/raynet-guix/users/orka/installers/codebase-memory-mcp.sh`
from the repository root; the full non-Guix script also changes other packages.

To remove this installation, remove the symlink after verifying its target, then
remove the versioned directory. This does not remove any separately created
indexes or client configuration. No MCP client registration was performed.

The initial `--version` and `--help` checks ran with bubblewrap network isolation,
a temporary empty home, and a read-only host filesystem. Selected Claude, Codex,
and Gemini configuration files had identical contents before and after.
