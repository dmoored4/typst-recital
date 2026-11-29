// Styling helpers shared by all sections. Internal.
#import "state.typ" as st

// Text in the theme's heading style (font, weight, case, letter spacing).
#let heading-text(t, body, size: 1em, fill: auto, case: auto) = {
  let case = if case == auto { t.heading-case } else { case }
  text(
    font: t.heading-font,
    weight: t.heading-weight,
    size: size,
    tracking: if case == "upper" { t.heading-tracking } else { 0em },
    fill: if fill == auto { t.accent } else { fill },
    if case == "upper" { upper(body) } else { body },
  )
}

#let ornament(t) = if t.ornament != none { align(center, t.ornament) }

// A centred section title with the theme's ornament, plus an invisible
// marker that `#contents()` uses to list sections and their pages.
#let section-heading(title, key) = context {
  let cfg = st.config.get()
  let t = cfg.theme
  let title = if title == auto { cfg.labels.at(key) } else { title }
  block(below: 1.5em, width: 100%, sticky: true, {
    metadata((marker: "section", title: title, key: key))
    align(center, heading-text(t, title, size: 1.45em))
    if t.ornament != none { v(0.35em); ornament(t) }
  })
}

// Background for a page: the user's image (stretched to cover the page),
// an optional white wash to fade it, then the theme's frame on top.
#let page-background(bg, fade, frame) = {
  if bg != none {
    place(top + left, {
      set image(width: 100%, height: 100%, fit: "cover")
      bg
    })
    if fade > 0% {
      place(top + left, rect(width: 100%, height: 100%, fill: white.transparentize(100% - fade)))
    }
  }
  if frame != none { frame }
}

// A red box for data that needs attention. It shows up in the PDF so the
// problem can't be missed in the preview.
#let flag(msg) = block(
  width: 100%, inset: 5pt, radius: 2pt, above: 0.6em, below: 0.6em,
  fill: rgb("#fdecec"), stroke: 0.6pt + rgb("#c0392b"),
  text(size: 0.8em, fill: rgb("#8e2a1f"), font: "Libertinus Serif", style: "normal",
    [*Check:* #msg]),
)
