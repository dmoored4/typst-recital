// Page-size presets.
//
// Each preset sets the page size, the margins and the base text size.
// Every other size in the template (headings, captions, spacing) is
// relative to `size`, so a smaller page automatically gets smaller type.
// `texts-size` (optional) scales the texts and translations a little further
// on narrow pages, where two columns of verse would otherwise wrap a lot.
//
// To add a size, copy an entry and give it a new name. To build it from
// the command line, also add the name to the list in build.sh.

#let papers = (
  "letter": (
    width: 8.5in, height: 11in,
    margin-x: 1in, margin-top: 0.9in, margin-bottom: 0.9in,
    size: 11pt, texts-size: 0.96em,
  ),
  "a4": (
    width: 210mm, height: 297mm,
    margin-x: 24mm, margin-top: 22mm, margin-bottom: 22mm,
    size: 11pt, texts-size: 0.96em,
  ),
  // Half of a letter sheet, folded: 5.5 × 8.5 in.
  "half-letter": (
    width: 5.5in, height: 8.5in,
    margin-x: 0.55in, margin-top: 0.65in, margin-bottom: 0.6in,
    size: 9.5pt, texts-size: 0.94em,
  ),
  // Half of an A4 sheet, folded.
  "a5": (
    width: 148mm, height: 210mm,
    margin-x: 14mm, margin-top: 16mm, margin-bottom: 15mm,
    size: 9.5pt, texts-size: 0.94em,
  ),
)
