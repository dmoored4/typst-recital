#!/usr/bin/env bash
# Build a recital program as PDF (or as PNG images, to check the layout).
#
#   ./build.sh recitals/<folder>              the size set in program.typ
#   ./build.sh recitals/<folder> a4           a specific size
#   ./build.sh recitals/<folder> all          every size
#   ./build.sh recitals/<folder> a4 modern    a specific size and theme
#   ./build.sh recitals/<folder> all --png    page images in <folder>/preview/
#
# PDFs are written into the recital's folder.
set -euo pipefail
cd "$(dirname "$0")"

SIZES=(letter half-letter a4 a5)   # keep in step with lib/paper.typ

png=false
args=()
for a in "$@"; do
  if [ "$a" = "--png" ]; then png=true; else args+=("$a"); fi
done
set -- "${args[@]+"${args[@]}"}"

dir="${1:?Usage: ./build.sh recitals/<folder> [size|all] [theme] [--png]}"
dir="${dir%/}"
size="${2:-}"
theme="${3:-}"
[ -f "$dir/program.typ" ] || { echo "No program.typ in $dir" >&2; exit 1; }

# Use a standalone Typst if installed, otherwise the copy that comes with Quarto.
if command -v typst >/dev/null 2>&1; then TYPST=(typst)
elif command -v quarto >/dev/null 2>&1; then TYPST=(quarto typst)
else echo "Install Typst (https://typst.app/open-source/) or Quarto first." >&2; exit 1; fi

build() {
  local name="program${1:+-$1}${theme:+-$theme}"
  local opts=(compile --root . --font-path fonts)
  [ -n "$1" ] && opts+=(--input "paper=$1")
  [ -n "$theme" ] && opts+=(--input "theme=$theme")
  if $png; then
    mkdir -p "$dir/preview"
    "${TYPST[@]}" "${opts[@]}" --ppi 90 "$dir/program.typ" "$dir/preview/$name-{0p}.png"
    echo "  ✓ $dir/preview/$name-*.png"
  else
    "${TYPST[@]}" "${opts[@]}" "$dir/program.typ" "$dir/$name.pdf"
    echo "  ✓ $dir/$name.pdf"
  fi
}

if [ "$size" = "all" ]; then
  for s in "${SIZES[@]}"; do build "$s"; done
else
  build "$size"
fi
