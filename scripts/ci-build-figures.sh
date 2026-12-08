#!/usr/bin/env bash
set -euo pipefail

figures=(media/*.tex)
pending=()
for source in "${figures[@]}"; do
  if [[ ${1:-} != true || ! -s ${source%.tex}.pdf ]]; then
    pending+=("$source")
  fi
done

if (( ${#pending[@]} )); then
  workers=$(nproc)
  echo "Building ${#pending[@]} figures with $workers workers"
  printf '%s\0' "${pending[@]}" | xargs -0 -n 1 -P "$workers" bash -c '
    xelatex -interaction=batchmode -halt-on-error -output-directory=media "$1" || {
      cat "${1%.tex}.log" >&2
      exit 1
    }
  ' _
fi
echo "Prepared ${#figures[@]} figures in ${SECONDS}s (${#pending[@]} compiled)"
