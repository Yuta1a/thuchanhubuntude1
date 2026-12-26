#!/usr/bin/env bash
if [[ $# -ne 1 ]]; then echo "Usage: $0 username"; exit 2; fi
if getent passwd "$1" >/dev/null; then
  echo "User exists:"; getent passwd "$1"; id "$1"
else
  echo "User '$1' does not exist."; exit 1
fi
