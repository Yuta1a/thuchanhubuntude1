#!/usr/bin/env bash
set -euo pipefail
if [[ $EUID -ne 0 ]]; then echo "Run with sudo: $0 username [group]"; exit 1; fi
if [[ $# -lt 1 || $# -gt 2 ]]; then echo "Usage: $0 username [group]"; exit 2; fi
u=$1
g=${2:-"$u"}
if getent passwd "$u" >/dev/null; then echo "User already exists."; exit 1; fi
if ! getent group "$g" >/dev/null; then groupadd "$g"; fi
useradd -m -g "$g" "$u"
echo "Created user $u. Set password now:"
passwd "$u"
