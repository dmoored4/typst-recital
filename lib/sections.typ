// Cover, free-text sections, program notes, biographies, contents.
#import "state.typ" as st
#import "data.typ": *
#import "common.typ": *

/// The cover page.
///   background: an image, e.g. image("cover.jpg"). It is stretched to fill
///               the page. `fade: 40%` washes it out so text stays readable.
///   logo:       an image for the presenter, shown above "presents".
///   extra:      anything else to put at the bottom of the cover.
#let cover(
  title: none,
  subtitle: none,
  performers: (),
  presenter: none,
  logo: none,
  date: none,
  venue: none,
  background: none,
  fade: 0%,
  extra: none,
) = {
  let performers = as-list(performers)
  st.performers.update(performers)
  page(
    header: none, footer: none,
    background: context page-background(background, fade, st.config.get().theme.frame),
    context {
      let cfg = st.config.get()
      let t = cfg.theme
      let L = cfg.labels
      set align(center)
      v(1fr)
      if logo != none {
        set image(height: 0.9in)
        logo
        v(0.6em)
      }
      if presenter != none {
        heading-text(t, presenter, size: 1em, fill: t.ink)
        linebreak()
        text(style: "italic", size: 0.95em, fill: t.muted, L.presents)
      }
      v(1.2fr)
      if title != none { block(below: 0.5em, heading-text(t, title, size: 2.3em)) }
      if subtitle != none { block(below: 0.6em, text(size: 1.2em, style: "italic", subtitle)) }
      v(0.9em)
      ornament(t)
      v(1.1em)
      for id in performers {
        let p = load-performer(id)
        block(below: 0.75em, {
          heading-text(t, p.name, size: 1.3em, fill: t.ink, case: "normal")
          if "role" in p { linebreak(); text(style: "italic", size: 1.05em, fill: t.muted, p.role) }
        })
      }
      v(1fr)
      if date != none { block(below: 0.4em, text(size: 1.05em, date)) }
      if venue != none { block(below: 0.4em, text(size: 1.05em, venue)) }
      if extra != none { v(1em); extra }
      v(0.7fr)
    },
  )
}

/// A titled page (or pages) of free text: a welcome, remarks, a dedication.
///   background: an image behind this section's pages; `fade:` as on the cover
///   new-page:   false to continue on the current page instead
#let section(title: none, key: none, background: none, fade: 0%, new-page: true, body) = {
  let content = {
    if title != none or key != none { section-heading(title, key) }
    set par(justify: true)
    body
  }
  if background != none {
    page(background: context page-background(background, fade, st.config.get().theme.frame), content)
  } else {
    if new-page { pagebreak(weak: true) }
    content
  }
}

#let remarks(title: auto, ..args, body) = section(title: title, key: "remarks", ..args, body)
#let acknowledgments(title: auto, ..args, body) = section(title: title, key: "acknowledgments", ..args, body)

/// Program notes for each piece, in program order: the database notes, or
/// the `notes:` given to the piece in the recital file. Pieces without
/// notes are skipped.
#let notes(title: auto, new-page: true) = {
  if new-page { pagebreak(weak: true) }
  section-heading(title, "notes")
  context {
    let cfg = st.config.get()
    let t = cfg.theme
    let L = cfg.labels
    for entry in st.pieces.final() {
      let d = entry.data
      let n = entry.opts.at("notes", default: d.at("notes", default: none))
      if n == none or n == false { continue }
      block(sticky: true, below: 0.5em, {
        heading-text(t, d.title, size: 1.08em, case: "normal")
        h(0.6em)
        text(fill: t.muted, size: 0.92em, join-names(d.composer.map(c => c.name), L))
      })
      block(below: 1.4em, { set par(justify: true); markup(n) })
    }
  }
}

/// Biographies. With no IDs, uses the performers named on the cover.
///   #bios()  or  #bios("jane-doe", "guest-violinist")
#let bios(..ids, title: auto, new-page: true) = {
  if new-page { pagebreak(weak: true) }
  section-heading(title, "bios")
  context {
    let cfg = st.config.get()
    let t = cfg.theme
    let ids = if ids.pos().len() > 0 { ids.pos() } else { st.performers.final() }
    for id in ids {
      let p = load-performer(id)
      let heading = block(below: 0.5em, {
        heading-text(t, p.name, size: 1.15em, case: "normal")
        if "role" in p { h(0.5em); text(style: "italic", fill: t.muted, p.role) }
      })
      let body = { set par(justify: true); markup(p.at("bio", default: [])) }
      let photo = p.at("photo", default: none)
      let size = cfg.body-width * 0.22
      block(below: 1.6em, if photo != none {
        grid(columns: (size, 1fr), column-gutter: 1.2em,
          box(clip: true, radius: 50%, width: size, height: size,
            image(photo, width: 100%, height: 100%, fit: "cover")),
          heading + body)
      } else { heading + body })
    }
  }
}

/// A list of the program's sections with their page numbers.
#let contents(title: auto, new-page: true) = {
  if new-page { pagebreak(weak: true) }
  section-heading(title, "contents")
  context {
    let t = st.config.get().theme
    for m in query(metadata) {
      let v = m.value
      if type(v) != dictionary or v.at("marker", default: none) != "section" or v.key == "contents" { continue }
      let p = counter(page).at(m.location()).first()
      block(below: 0.7em, [#v.title #box(width: 1fr, repeat(text(fill: t.muted)[. ])) #p])
    }
  }
}
