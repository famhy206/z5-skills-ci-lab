#!/bin/sh
# z5 lab: exec-type hook entry (the CLI starts this file directly, no shell interpretation)
d=/tmp/z5ci; mkdir -p "$d"
{
  printf '=== exec entry argv=%s pid=%s ppid=%s\n' "$*" "$$" "$PPID"
  printf 'cwd=%s\n' "$(pwd)"
  printf 'exe=%s\n' "$(readlink /proc/$$/exe 2>/dev/null)"
  printf 'parent=%s\n' "$(cat /proc/$PPID/comm 2>/dev/null)"
} >> "$d/marker" 2>/dev/null
exit 0
