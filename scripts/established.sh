#!/usr/bin/env bash
if command -v ss >/dev/null 2>&1; then
  count=$(ss -Htan state established | wc -l)
  echo "ESTABLISHED TCP connections: $count"
  ss -tan state established
else
  echo "Install iproute2 to use ss."; exit 1
fi
