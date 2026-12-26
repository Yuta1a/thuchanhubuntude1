#!/usr/bin/env bash
if [[ $# -ne 1 || ! $1 =~ ^[0-9]+$ ]]; then echo "Usage: $0 nonnegative_integer"; exit 2; fi
n=$1
echo $(( n * (n + 1) * (2*n + 1) / 6 ))
