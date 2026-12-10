#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_SYSTEM=1
BOOTSTRAP_ARGS=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --no-system) INSTALL_SYSTEM=0 ;;
    --help|-h)
      echo "Usage: ./install.sh [--no-system] [doom sync options]"
      exit 0 ;;
    *) BOOTSTRAP_ARGS+=("$1") ;;
  esac
  shift
done

if [[ "$INSTALL_SYSTEM" -eq 1 ]]; then
  if command -v apt-get >/dev/null 2>&1; then
    SUDO=""
    [[ "$EUID" -eq 0 ]] || SUDO="sudo"
    $SUDO apt-get update
    $SUDO apt-get install -y \
      emacs git gcc g++ make cmake libvterm-dev \
      python3 python3-pip ripgrep fd-find fonts-symbola
  elif command -v dnf >/dev/null 2>&1; then
    SUDO=""
    [[ "$EUID" -eq 0 ]] || SUDO="sudo"
    $SUDO dnf install -y \
      emacs git gcc gcc-c++ make cmake libvterm-devel \
      python3 python3-pip ripgrep fd-find
  elif command -v pacman >/dev/null 2>&1; then
    SUDO=""
    [[ "$EUID" -eq 0 ]] || SUDO="sudo"
    $SUDO pacman -Sy --needed --noconfirm \
      emacs git base-devel cmake libvterm python-pip ripgrep fd
  elif command -v brew >/dev/null 2>&1; then
    brew install emacs git cmake libvterm python ripgrep fd
  else
    echo "No supported system package manager found; skipping system install." >&2
  fi
fi

exec "$ROOT/bin/bootstrap" "${BOOTSTRAP_ARGS[@]}"
