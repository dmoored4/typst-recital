// The program listing: #program, #song / #aria / #cycle / #work, #group,
// #intermission.
#import "state.typ" as st
#import "data.typ": *
#import "common.typ": *

#let piece-options = ("note", "notes", "translation", "text", "page", "only")

// The first line of an entry: the title, styled by kind.
#let title-line(d, opts, L) = {
  let src = source-of(d)
  let cat = d.at("catalog", default: none)
  // With a source ("from Serse"), the catalog number goes on the source line.
  let cat-here = if src == none and cat != none { [, #cat] }
  if d.kind == "aria" {
    let t = if "recitative" in d { d.recitative + " … " + d.title } else { d.title }
    ["#t"#cat-here]
  } else if d.kind == "cycle" {
    let sel = if opts.at("only", default: none) != none { [ (#L.selections)] }
    [#emph(d.title)#cat-here#sel]
  } else {
    [#d.title#cat-here]
  }
}

#let source-line(d, L) = {
  let src = source-of(d)
  if src == none { return none }
  let cat = d.at("catalog", default: none)
  [#L.from #emph(src)#if cat != none [, #cat]]
}

// The right-hand column: composer name(s) with dates, and any arranger.
#let composer-block(composers, arrangers, t, L) = {
  let lines = ()
  for c in composers {
    let ls = lifespan(c, L)
    if ls == none { lines.push(c.name) }
    else if t.dates == "inline" { lines.push([#c.name #text(fill: t.muted, size: 0.9em)[(#ls)]]) }
    else { lines.push(c.name); lines.push(text(fill: t.muted, size: 0.9em, "(" + ls + ")")) }
  }
  for a in arrangers { lines.push(text(size: 0.9em, [#L.arranged #a.name])) }
  lines.join(linebreak())
}

// The page a piece's text starts on, for "p. 7" references.
#let text-page(index) = {
  let marks = query(metadata).filter(m => (type(m.value) == dictionary
    and m.value.at("marker", default: none) == "unit-start"
    and m.value.piece == index))
  if marks.len() > 0 { counter(page).at(marks.first().location()).first() }
}

#let listing-entry(d, opts) = context {
  let cfg = st.config.get()
  let t = cfg.theme
  let L = cfg.labels
  let index = st.pieces.get().len() - 1
  let grp = st.group.get()

  let lines = ()
  let first = title-line(d, opts, L)
  if t.page-refs and opts.at("text", default: true) != false {
    let p = text-page(index)
    if p != none { first = [#first#h(0.6em)#text(size: 0.8em, fill: t.muted)[#L.page #p]] }
  }
  lines.push(first)
  let src = source-line(d, L)
  if src != none { lines.push(text(size: 0.92em, src)) }
  if t.show-poet and d.kind in ("song", "cycle") and d.poet.len() > 0 {
    lines.push(text(size: 0.88em, fill: t.muted, style: "italic",
      join-names(d.poet.map(p => p.name), L)))
  }
  if d.kind == "cycle" and t.list-movements {
    for (n, m) in selected-movements(d, opts.at("only", default: none)) {
      lines.push([#h(1em)#n. #m.title])
    }
  }
  if "note" in opts { lines.push(text(size: 0.88em, style: "italic", opts.note)) }

  // One paragraph per line, so a long title that wraps is indented under
  // itself and can't be mistaken for the next line.
  let lhs = stack(spacing: 0.32em,
    ..lines.map(l => par(hanging-indent: 1.2em, justify: false, l)))
  // Inside a #group for the same composer, the group prints the composer
  // once, so the entry leaves it out.
  let same-group = grp != none and d.composer.len() == 1 and d.composer.first().id == grp
  block(breakable: false, width: 100%, below: t.listing-spacing,
    if same-group and d.arranger.len() == 0 {
      lhs
    } else {
      grid(columns: (1fr, auto), column-gutter: 1.5em,
        lhs, align(right, composer-block(if same-group { () } else { d.composer }, d.arranger, t, L)))
    })
}

/// Add a piece from the database to the program.
///
///   #song("strauss-zueignung")
///   #cycle("schumann-dichterliebe", only: (1, 2, 7))
///   #aria("mozart-come-scoglio", page: "new")
///
/// Options, all optional:
///   note:        a short line under the title, e.g. [Sam Lee, piano]
///   notes:       program notes for this recital, replacing the database ones
///   translation: false to print the original text only
///   text:        false to leave this piece out of Texts and Translations
///   page:        "new" to start its text on a new page,
///                "spread" to start it on a left-hand page
///   only:        for cycles, which songs to perform, e.g. (1, 2, 7)
///
/// #song, #aria, #cycle and #work all do the same thing; the database
/// entry decides how the piece is laid out. Use whichever reads best.
#let piece(id, ..args) = {
  if args.pos().len() > 0 {
    panic("#song(\"" + str(id) + "\", ...): extra values must be named, e.g. note: [Sam Lee, piano].")
  }
  let opts = args.named()
  for k in opts.keys() {
    if k not in piece-options {
      panic("#song(\"" + id + "\"): unknown option `" + k + "`. Options: " + piece-options.join(", ") + ".")
    }
  }
  let d = load-piece(id)
  if "only" in opts {
    if d.kind != "cycle" { panic("#song(\"" + id + "\"): `only:` is for cycles, and this piece is a " + d.kind + ".") }
    let only = opts.only
    if type(only) == int { only = (only,) }
    for n in only {
      if type(n) != int or n < 1 or n > d.movements.len() {
        panic("#cycle(\"" + id + "\"): there is no movement " + repr(n) + "; " + d.where
          + " lists " + str(d.movements.len()) + ".")
      }
    }
    opts.insert("only", only)
  }
  if opts.at("page", default: auto) not in (auto, "new", "spread") {
    panic("#song(\"" + id + "\"): `page:` can be \"new\" or \"spread\".")
  }
  st.pieces.update(ps => ps + ((data: d, opts: opts),))
  listing-entry(d, opts)
}

#let song = piece
#let aria = piece
#let cycle = piece
#let work = piece

/// Several pieces by one composer. The composer is printed once, in the
/// right-hand column beside the first piece, like any other entry:
///
///   Zueignung, Op. 10, No. 1               Richard Strauss
///   Morgen!, Op. 27, No. 4                     (1864–1949)
///
///   #group("strauss-r")[ #song(...) #song(...) ]
#let group(composer-id, body) = {
  let c = lookup-person(composer-id, "#group(\"" + composer-id + "\")")
  st.group.update(composer-id)
  context {
    let cfg = st.config.get()
    let t = cfg.theme
    block(width: 100%, below: t.listing-spacing,
      grid(columns: (1fr, auto), column-gutter: 1.5em,
        body, align(right, composer-block((c,), (), t, cfg.labels))))
  }
  st.group.update(none)
}

#let intermission(label: auto) = context {
  let cfg = st.config.get()
  let label = if label == auto { cfg.labels.intermission } else { label }
  block(above: 1.5em, below: 1.7em, width: 100%,
    align(center, heading-text(cfg.theme, [— #label —], size: 0.95em, fill: cfg.theme.muted)))
}

/// The program listing page. Put the pieces inside the brackets.
#let program(title: auto, body) = {
  pagebreak(weak: true)
  section-heading(title, "program")
  body
}
