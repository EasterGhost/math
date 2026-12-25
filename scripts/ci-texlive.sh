#!/usr/bin/env bash
set -euo pipefail
root="$HOME/.ci-texlive"
archive="$RUNNER_TEMP/tinytex.tar.gz"
curl -fsSL --retry 3 https://github.com/rstudio/tinytex-releases/releases/download/v2025.12/TinyTeX-1-v2025.12.tar.gz -o "$archive"
echo "c42f071e11a56349546ce3ee3e840a4bd5e0ddaf350a3434f7c9d7520ad281b2  $archive" | sha256sum -c -
mkdir -p "$root"
tar -xzf "$archive" --strip-components=1 -C "$root"
export PATH="$root/bin/x86_64-linux:$PATH"
tlmgr option repository https://texlive.info/historic/systems/texlive/2025/tlnet-final
tlmgr option docfiles 0
tlmgr option srcfiles 0
tlmgr update --self
tlmgr install latexmk xetex fandol cm-unicode ctex xecjk standalone pgf adjustbox amscls amsfonts amsmath booktabs capt-of geometry hyperref needspace placeins tools varwidth wrapfig xcolor zapfding
