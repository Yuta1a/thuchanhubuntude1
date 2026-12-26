#!/usr/bin/env bash
day=$(date +%u) # 6=Saturday, 7=Sunday
if [[ $day -ge 6 ]]; then
  echo "Today is weekend. Goodbye!"
  if [[ -t 0 ]]; then
    read -r -p "Log out now? [y/N] " answer
    [[ $answer =~ ^[Yy]$ ]] && exit
  fi
else
  echo "Today is a weekday."
fi
