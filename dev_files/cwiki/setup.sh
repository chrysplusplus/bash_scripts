#!/usr/bin/env bash

clean=0

# parse options
while (( $# > 0 )); do
  case "$1" in
    --clean)
      clean=1
      shift
      ;;
    *)
      break
      ;;
  esac
done

if (( $clean )); then
  nvim -u NORC -S setup.vim
else
  nvim -S setup.vim
fi

