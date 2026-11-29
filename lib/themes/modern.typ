// "modern": Jost headings, Libertinus body text, navy accents, no frame,
// composer dates on the same line, page references in the listing.

#let accent = rgb("#1d3557")

#let modern = (
  body-font: ("Libertinus Serif",),
  heading-font: ("Jost", "Libertinus Serif"),
  heading-weight: 500,
  heading-case: "upper",
  heading-tracking: 0.22em,

  ink: rgb("#15171a"),
  muted: rgb("#59616e"),
  accent: accent,

  ornament: line(length: 3em, stroke: 1.2pt + accent),
  frame: none,

  dates: "inline",
  show-poet: false,
  page-refs: true,
  list-movements: true,
  listing-spacing: 0.95em,

  translation-style: "normal",
  stanza-gap: 0.95em,
  line-gap: 0.3em,
  piece-gap: 2.4em,
)
