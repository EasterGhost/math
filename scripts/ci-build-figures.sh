#!/usr/bin/env bash
set -euo pipefail

mkdir -p .ci-figures
# A restored snapshot may predate a rename or deletion.
for pdf in media/*.pdf; do
  [[ -e $pdf && ! -f ${pdf%.pdf}.tex ]] || continue
  rm -- "$pdf" ".ci-figures/$(basename "${pdf%.pdf}").sha256"
done

# These standalone sources currently have no shared inputs. If a figure starts
# reading external assets, rebuild it rather than trusting a source-only hash.
figures=(media/*.tex)
pending=()
for source in "${figures[@]}"; do
  stamp=".ci-figures/$(basename "${source%.tex}").sha256"
  if [[ ! -s ${source%.tex}.pdf || ! -s $stamp ]] ||
     ! sha256sum -c "$stamp" >/dev/null ||
     grep -Eq '\\(input|include|includegraphics|usepgfplotslibrary|lstinputlisting)|addplot.*table' "$source"; then
    pending+=("$source")
  fi
done

if (( ${#pending[@]} )); then
  workers=$(nproc)
  printf '%s\0' "${pending[@]}" | xargs -0 -n 1 -P "$workers" bash -ec '
    xelatex -interaction=batchmode -halt-on-error -output-directory=media "$1" || {
      cat "${1%.tex}.log" >&2
      exit 1
    }
    sha256sum "$1" > ".ci-figures/$(basename "${1%.tex}").sha256"
  ' _
fi
echo "Prepared ${#figures[@]} figures in ${SECONDS}s (${#pending[@]} compiled)"
