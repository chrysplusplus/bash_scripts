#!/usr/bin/env bash

clean=0
dev_only=0

# parse options
while (( $# > 0 )); do
  case "$1" in
    --clean)
      clean=1
      shift
      ;;
    --dev)
      dev_only=1
      shift
      ;;
    *)
      break
      ;;
  esac
done

if (( $clean )); then
  nvim -u NORC -S setup.lua
elif (( $dev_only )); then
  CWIKI_DEV_ONLY=1 nvim -S setup.lua
else
  nvim -S setup.lua
fi

