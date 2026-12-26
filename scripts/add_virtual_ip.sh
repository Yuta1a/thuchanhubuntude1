#!/usr/bin/env bash
if [[ $EUID -ne 0 ]]; then echo "Run with sudo."; exit 1; fi
if [[ $# -ne 2 ]]; then echo "Usage: $0 interface IPv4/CIDR"; exit 2; fi
ip addr add "$2" dev "$1"
ip -br addr show dev "$1"
