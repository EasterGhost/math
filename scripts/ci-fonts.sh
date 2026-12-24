#!/usr/bin/env bash
set -euo pipefail

# Run from the repository root. Keep font files out of the build cache.
mkdir -p .ci-fonts
families=$(fc-list -f '%{family}\n' | tr ',' '\n')
choose_font() {
  local name file=$3
  for name in "$1" "$2"; do
    if grep -Fxiq "$name" <<<"$families"; then
      echo "$name"
      return
    fi
  done
  curl -fsSL -A 'Mozilla/5.0 (FNTM font installer)' --retry 3 --connect-timeout 15 --max-time 120 \
    "https://cdn1.foundertype.com/Public/Uploads/ttf/$file" -o ".ci-fonts/$file" || return 1
  echo "$4  .ci-fonts/$file" | sha256sum -c - >&2 || return 1
  echo "$file"
}

song=$(choose_font SimSun FZShuSong-Z01 FZSSK.TTF 00fdbfb433aaf4c00dd02b79319bbfe94ffca399dba1be9e6455e4bb650e0273)
hei=$(choose_font SimHei FZHei-B01 FZHTK.TTF 5be63dbc864f04b012f83db53b2e0ea4a2c70311c4a42cc33c6206ae9cd47ef0)
kai=$(choose_font KaiTi FZKai-Z03 FZKTK.TTF 6527f1a53414d9d1dcdb64f7f26cc451ef7ab2c57a2a2b1a06e5255e97f2d894)
echo "CJK: $song / $hei / $kai"

# ctexbook and standalone figures both read this after the default fontset.
cat > .ci-fonts/ctex.cfg <<EOF
\setCJKmainfont{$song}[BoldFont=$hei,ItalicFont=$kai]
\setCJKsansfont{$hei}[AutoFakeBold=2]
\setCJKfamilyfont{zhsong}{$song}
\setCJKfamilyfont{zhhei}{$hei}[AutoFakeBold=2]
\setCJKfamilyfont{zhkai}{$kai}[AutoFakeBold=2]
\def\MathNotesCIFonts{}
EOF
