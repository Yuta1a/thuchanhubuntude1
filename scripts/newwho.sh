#!/usr/bin/env bash
set -u
if [[ $# -ne 1 ]]; then echo "Usage: $0 username"; exit 2; fi
name=$1
if ! getent passwd "$name" >/dev/null; then
  echo "User '$name' does not exist."; exit 1
fi
entry=$(getent passwd "$name")
shell=${entry##*:}
echo "User '$name' exists. Login shell: $shell"
if [[ "$shell" == */nologin || "$shell" == */false ]]; then
  echo "This account is configured not to allow interactive login."
else
  echo "The account has an interactive login shell; this does not prove Telnet is enabled."
  if systemctl is-active --quiet inetd 2>/dev/null || systemctl is-active --quiet xinetd 2>/dev/null; then
    echo "An inetd-style service manager is active; inspect its Telnet configuration."
  else
    echo "No active inetd/xinetd service manager detected."
  fi
fi
