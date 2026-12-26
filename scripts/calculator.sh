#!/usr/bin/env bash
while true; do
  read -r -p "First integer (q to quit): " a
  [[ "$a" == q ]] && break
  read -r -p "Operator (+ - '*' / %): " op
  read -r -p "Second integer: " b
  if [[ ! $a =~ ^-?[0-9]+$ || ! $b =~ ^-?[0-9]+$ ]]; then
    echo "Please enter integers."; continue
  fi
  if [[ "$b" == 0 && ( "$op" == "/" || "$op" == "%" ) ]]; then
    echo "Cannot divide by zero."; continue
  fi
  case "$op" in
    +) result=$((a+b));; -) result=$((a-b));; '*') result=$((a*b));; /) result=$((a/b));; %) result=$((a%b));; *) echo "Unknown operator."; continue;;
  esac
  echo "Result: $result"
done
