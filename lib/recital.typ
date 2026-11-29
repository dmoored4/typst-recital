// Recital programs: the commands used in a recital file.
//
// A recital file starts with
//
//   #import "/lib/recital.typ": *
//   #show: recital.with(paper: "half-letter", theme: "classic")
//
// and then lists its sections in order: #cover, #program, #remarks,
// #notes, #texts-and-translations, #bios, #acknowledgments, #contents.
// See README.md for the full list of options.

#import "paper.typ": papers
#import "themes.typ": themes
#import "labels.typ": default-labels, british
#import "state.typ" as st
#import "data.typ": load-piece, load-performer
#import "common.typ": flag
#import "listing.typ": program, piece, song, aria, cycle, work, group, intermission
#import "texts.typ": texts-and-translations
#import "sections.typ": cover, section, remarks, acknowledgments, notes, bios, contents

// "Erlkönig (continued)" at the top of any page where a text carries over
// from the previous page.
#let continuation-header(t, L) = context {
  let p = here().page()
  let marks = query(metadata).filter(m => type(m.value) == dictionary
    and m.value.at("marker", default: none) in ("unit-start", "unit-end"))
  let starts = marks.filter(m => m.value.marker == "unit-start")
  let ends = (:)
  for m in marks.filter(m => m.value.marker == "unit-end") { ends.insert(m.value.key, m.location().page()) }
  let current = starts.find(s => s.location().page() < p and ends.at(s.value.key, default: 0) >= p)
  if current != none {
    align(center, text(size: 0.8em, style: "italic", fill: t.muted,
      [#current.value.title (#L.continued)]))
  }
}

/// Page setup for the whole program.
///   paper:        "letter", "a4", "half-letter", "a5" (see lib/paper.typ)
///   theme:        "classic", "modern" (see lib/themes/)
///   options:      change single theme settings, e.g. (page-refs: true)
///   translations: "side-by-side", "stacked" or "none"
///   translation-language: which translation to print, e.g. "en" or "de"
///   labels:       change any printed word, e.g. (intermission: "Pause"),
///                 or `british` for Programme / Interval
///   lang:         language of the program itself, for hyphenation
///   page-numbers: true or false
///
/// `paper`, `theme` and `translations` can also be set when building:
///   ./build.sh recitals/my-recital a4 modern
///   typst compile --input translations=stacked ...
#let recital(
  paper: "letter",
  theme: "classic",
  options: (:),
  translations: "side-by-side",
  translation-language: "en",
  labels: (:),
  lang: "en",
  page-numbers: true,
  body,
) = {
  let paper = sys.inputs.at("paper", default: paper)
  let theme = sys.inputs.at("theme", default: theme)
  let translations = sys.inputs.at("translations", default: translations)
  if paper not in papers {
    panic("Unknown paper `" + paper + "`. Choose one of: " + papers.keys().join(", ")
      + " (or add one in lib/paper.typ).")
  }
  let pp = papers.at(paper)
  let t = if type(theme) == str {
    if theme not in themes {
      panic("Unknown theme `" + theme + "`. Choose one of: " + themes.keys().join(", ") + ".")
    }
    themes.at(theme)
  } else { theme }
  t = t + options
  if translations not in ("side-by-side", "stacked", "none") {
    panic("`translations:` can be \"side-by-side\", \"stacked\" or \"none\".")
  }
  let L = default-labels + labels
  L.insert("languages", default-labels.languages + labels.at("languages", default: (:)))

  let cfg = (
    paper-name: paper, paper: pp, theme: t, labels: L,
    mode: translations, tlang: translation-language,
    body-width: pp.width - 2 * pp.margin-x,
    body-height: pp.height - pp.margin-top - pp.margin-bottom,
  )

  set page(
    width: pp.width, height: pp.height,
    margin: (x: pp.margin-x, top: pp.margin-top, bottom: pp.margin-bottom),
    header: continuation-header(t, L),
    header-ascent: 18%,
    footer: if page-numbers {
      context align(center, text(size: 0.8em, fill: t.muted, counter(page).display()))
    },
    background: t.frame,
  )
  set text(font: t.body-font, size: pp.size, fill: t.ink, lang: lang)
  set par(leading: 0.58em, spacing: 0.95em)
  st.config.update(cfg)
  body
}
