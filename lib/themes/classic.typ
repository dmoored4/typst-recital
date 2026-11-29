// "classic": Garamond throughout, deep red accents, a thin double frame
// on every page, translations in italics.
//
// To make a new theme, copy this file, change what you like, and add one
// line for it in lib/themes.typ.

#let accent = rgb("#7b2d26")

#let classic = (
  // Fonts. Later fonts in each list fill in any characters the first lacks.
  body-font: ("EB Garamond", "Libertinus Serif"),
  heading-font: ("EB Garamond", "Libertinus Serif"),
  heading-weight: 500,
  heading-case: "upper",        // "upper" or "normal"
  heading-tracking: 0.14em,     // letter spacing for headings

  // Colours.
  ink: rgb("#211c19"),
  muted: rgb("#5f5751"),
  accent: accent,

  // Decoration under section headings and on the cover. `none` for nothing.
  ornament: grid(
    columns: 3, align: horizon, column-gutter: 0.5em,
    line(length: 2.4em, stroke: 0.5pt + accent),
    rotate(45deg, square(size: 0.32em, fill: accent)),
    line(length: 2.4em, stroke: 0.5pt + accent),
  ),

  // Drawn behind every page. `none` for a plain page.
  frame: {
    place(center + horizon, rect(width: 100% - 0.56in, height: 100% - 0.56in,
      stroke: 0.6pt + accent.lighten(35%)))
    place(center + horizon, rect(width: 100% - 0.66in, height: 100% - 0.66in,
      stroke: 0.3pt + accent.lighten(35%)))
  },

  // Program listing.
  dates: "below",               // composer dates "below" or "inline"
  show-poet: true,              // poet under each song title
  page-refs: false,             // "p. 7" after each title, pointing to its text
  list-movements: true,         // list the songs of a cycle
  listing-spacing: 1.1em,       // space between entries

  // Texts and translations.
  translation-style: "italic",  // "italic" or "normal"
  stanza-gap: 0.95em,
  line-gap: 0.32em,
  piece-gap: 2.2em,             // space between pieces
)
