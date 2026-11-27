#!/usr/bin/env bash
# El1Syum Scanner — installer
set -euo pipefail

INSTALL_DIR="${INSTALL_DIR:-$HOME/.local/bin}"
SRC="$(cd "$(dirname "$0")" && pwd)/el1syum.sh"

printf '\033[1;36m[*] El1Syum Scanner installer\033[0m\n'

for dep in bash curl python3; do
  if command -v "$dep" >/dev/null 2>&1; then
    printf '  \033[1;32mOK\033[0m   %s -> %s\n' "$dep" "$(command -v "$dep")"
  else
    printf '  \033[1;31mMISS\033[0m %s (wajib)\n' "$dep"
    exit 1
  fi
done

[[ -f "$SRC" ]] || { printf '[!] file tidak ada: %s\n' "$SRC"; exit 1; }

mkdir -p "$INSTALL_DIR"
install -m 0755 "$SRC" "$INSTALL_DIR/el1syum"
ln -sfn "$INSTALL_DIR/el1syum" "$INSTALL_DIR/el1syum.sh"

printf '  \033[1;32mOK\033[0m   install -> %s/el1syum\n' "$INSTALL_DIR"
printf '  \033[1;32mOK\033[0m   alias  -> %s/el1syum.sh\n' "$INSTALL_DIR"

case ":$PATH:" in
  *":$INSTALL_DIR:"*) printf '  \033[1;32mOK\033[0m   PATH sudah memuat %s\n' "$INSTALL_DIR" ;;
  *) printf '  \033[1;33mTODO\033[0m tambahkan ke shell profile: export PATH="%s:$PATH"\n' "$INSTALL_DIR" ;;
esac

"$INSTALL_DIR/el1syum" --version
printf '\033[1;32m[+] selesai\033[0m\n'
