#!/usr/bin/env bash
if [[ $# -lt 1 ]]; then echo "Usage: $0 number [number ...]"; exit 2; fi
max=$1
for n in "$@"; do
  if ! [[ $n =~ ^-?[0-9]+$ ]]; then echo "All arguments must be integers."; exit 1; fi
  (( n > max )) && max=$n
done
echo "Largest number: $max"
