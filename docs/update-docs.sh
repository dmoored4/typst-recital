#!/usr/bin/env bash
# Regenerates the README images (docs/images/) and the example PDFs
# (docs/examples/). Run this after changing how the template looks:
#   ./docs/update-docs.sh
set -euo pipefail
cd "$(dirname "$0")/.."

if command -v typst >/dev/null 2>&1; then TYPST=(typst)
elif command -v quarto >/dev/null 2>&1; then TYPST=(quarto typst)
else echo "Install Typst or Quarto first." >&2; exit 1; fi

out=docs/images
mkdir -p "$out" docs/examples

# A fixed creation date makes the PDFs byte-identical between runs, so git
# only sees a change when the content actually changes.
export SOURCE_DATE_EPOCH=1767225600   # 2026-01-01

# shot <file> <page> <output name> [--input key=value ...]
shot() {
  local file="$1" page="$2" name="$3"; shift 3
  "${TYPST[@]}" compile --root . --font-path fonts --ppi 100 --pages "$page" "$@" \
    "docs/showcase/$file.typ" "$out/$name.png"
  echo "  ✓ $out/$name.png"
}

# Themes: cover, program and first texts page, in each theme (half-letter).
for theme in classic modern; do
  shot recital 1 "theme-$theme-cover"   --input theme=$theme
  shot recital 2 "theme-$theme-program" --input theme=$theme
  shot recital 3 "theme-$theme-texts"   --input theme=$theme
done

# Page sizes: the first texts page at each size.
for size in letter a4 half-letter a5; do
  shot recital 3 "size-$size" --input paper=$size
done

# Translation layouts, and a long text continuing onto a second page.
shot long-text 2 "layout-side-by-side" --input translations=side-by-side
shot long-text 2 "layout-stacked-1"    --input translations=stacked
shot long-text 3 "layout-stacked-2"    --input translations=stacked

# A song cycle: complete, and a selection with its texts.
shot cycle 1 "cycle-full"            --input cycle=full
shot cycle 1 "cycle-selection"       --input cycle=selection
shot cycle 2 "cycle-selection-texts" --input cycle=selection

# Example PDFs linked from the README: the full sample recital, built two ways.
sample=recitals/2027-03-12-spring-recital/program.typ
pdf() {
  local name="$1"; shift
  "${TYPST[@]}" compile --root . --font-path fonts "$@" "$sample" "docs/examples/$name.pdf"
  echo "  ✓ docs/examples/$name.pdf"
}
pdf spring-recital-half-letter-classic --input paper=half-letter --input theme=classic
pdf spring-recital-a4-modern           --input paper=a4 --input theme=modern
