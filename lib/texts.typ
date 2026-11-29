// Texts and translations.
//
// Layout rules, in order:
//   1. A piece (or one song of a cycle) that fits on a page is never split:
//      if it doesn't fit in the space left, it moves to the next page.
//   2. A longer piece breaks only between stanzas, never inside one.
//   3. The title always stays with the first stanza.
//   4. On the following page the running header says "Title (continued)".
//   5. `page: "new"` / `page: "spread"` on a piece override 1–4.
//
// Original and translation sit side by side with one row per line, so
// line 7 of the original is always level with line 7 of the translation,
// however either one wraps.
#import "state.typ" as st
#import "data.typ": *
#import "common.typ": *

// Split a text into stanzas (separated by blank lines), each a list of
// lines. A line containing only `~` is an intentionally empty line, used
// to keep the two languages lined up.
#let stanzas(s) = {
  if s == none { return () }
  let out = ()
  let cur = ()
  for l in str(s).split("\n") {
    let l = l.trim(at: end)
    if l.trim() == "" {
      if cur.len() > 0 { out.push(cur); cur = () }
    } else {
      cur.push(if l.trim() == "~" { "" } else { l })
    }
  }
  if cur.len() > 0 { out.push(cur) }
  out
}

// One line of verse. Leading spaces in the data become an indent.
#let verse(l, lang) = {
  let indent = l.len() - l.trim(at: start).len()
  if indent > 0 { h(0.5em * indent) }
  smart-quotes(l.trim(), lang)
}

// Each line is its own paragraph with a hanging indent, so when a long line
// wraps, the continuation is indented and reads as part of the same line.
#let verse-par(x) = par(hanging-indent: 1em, justify: false, x)

#let column-gap = 1.3em

#let stanza-content(orig, trans, mode, t, olang, tlang) = {
  let tr(l) = verse-par(text(lang: tlang, {
    let x = verse(l, tlang)
    if t.translation-style == "italic" { emph(x) } else { text(fill: t.muted, x) }
  }))
  let og(l) = verse-par(text(lang: olang, verse(l, olang)))
  if mode == "side-by-side" {
    let cells = ()
    for i in range(calc.max(orig.len(), trans.len())) {
      cells.push(og(orig.at(i, default: "")))
      cells.push(tr(trans.at(i, default: "")))
    }
    grid(columns: (1fr, 1fr), column-gutter: column-gap, row-gutter: t.line-gap, ..cells)
  } else {
    let lines(ls, f) = stack(spacing: t.line-gap, ..ls.map(f))
    if mode == "stacked" and trans.len() > 0 {
      stack(spacing: 0.6em, lines(orig, og), lines(trans, tr))
    } else {
      lines(orig, og)
    }
  }
}

// An unbreakable block, unless it's taller than a whole page (a very long
// stanza), in which case it's allowed to break so it doesn't run off the page.
#let keep(body, cfg, below) = {
  let h = measure(width: cfg.body-width, block(width: 100%, body)).height
  block(width: 100%, below: below, breakable: h > cfg.body-height * 0.95, body)
}

// One unit of text: a song, an aria, or one song of a cycle.
#let text-unit(head, orig-src, trans-src, mode, olang, tlang, cfg, key, cont-title, index, tail, where) = {
  let t = cfg.theme
  let L = cfg.labels
  let os = stanzas(orig-src)
  let ts = if mode == "none" { () } else { stanzas(trans-src) }

  let blocks = ()
  for k in range(calc.max(os.len(), ts.len())) {
    let o = os.at(k, default: ())
    let tr = ts.at(k, default: ())
    let b = stanza-content(o, tr, mode, t, olang, tlang)
    if ts.len() > 0 and o.len() != tr.len() {
      b += flag[Stanza #(k + 1) has #o.len() lines in the original and #tr.len() in the translation. Fix the text in #raw(where), or add a line with just `~` where a line should stay empty.]
    }
    blocks.push(b)
  }
  if os.len() == 0 {
    blocks.push(flag[No text has been entered yet. Add `text:` in #raw(where), or use `text: false` on this piece in the recital file.])
  }
  if mode != "none" and os.len() > 0 and ts.len() == 0 {
    blocks.at(0) += flag[No #L.languages.at(tlang, default: tlang) translation yet. Add `translations:` → #raw(tlang + ":") in #raw(where), or use `translation: false` on this piece.]
  }

  let start = metadata((marker: "unit-start", key: key, title: cont-title, piece: index))
  let end = metadata((marker: "unit-end", key: key))
  let col-labels = if mode == "side-by-side" and ts.len() > 0 {
    let lab(code) = heading-text(t, L.languages.at(code, default: code), size: 0.72em, fill: t.muted, case: "upper")
    block(below: 0.7em, grid(columns: (1fr, 1fr), column-gutter: column-gap, lab(olang), lab(tlang)))
  }
  let opening = start + head + col-labels
  let gap = t.stanza-gap

  let whole = opening + blocks.map(b => block(below: gap, b)).join() + tail + end
  if measure(width: cfg.body-width, block(width: 100%, whole)).height <= cfg.body-height * 0.97 {
    block(breakable: false, width: 100%, below: t.piece-gap, whole)
  } else {
    let n = blocks.len()
    for (k, b) in blocks.enumerate() {
      let body = b
      if k == 0 { body = opening + body }
      if k == n - 1 { body = body + tail + end }
      keep(body, cfg, if k == n - 1 { t.piece-gap } else { gap })
    }
  }
}

#let piece-head(d, cfg, size: 1.2em) = {
  let t = cfg.theme
  let L = cfg.labels
  let title = if "recitative" in d { d.recitative + " … " + d.title } else { d.title }
  let sub = ()
  let src = source-of(d)
  let cat = d.at("catalog", default: none)
  if src != none { sub.push([#L.from #emph(src)#if cat != none [, #cat]]) }
  else if cat != none { sub.push(cat) }
  if "act" in d {
    let a = [#L.act #numbering("I", d.act)]
    if "scene" in d { a += [, #L.scene #d.scene] }
    sub.push(a)
  }
  if "role" in d { sub.push([#L.role #d.role]) }

  let credits = ()
  credits.push(join-names(d.composer.map(p => name-with-dates(p, L)), L))
  let writers = d.librettist + d.poet
  if writers.len() > 0 {
    let label = d.at("text-label", default: if d.kind == "aria" { L.libretto-by } else { L.text-by })
    let src = if "text-source" in d { [, #markup(d.text-source)] }
    credits.push([#label #join-names(writers.map(p => name-with-dates(p, L)), L)#src])
  }

  block(below: 0.9em, {
    heading-text(t, title, size: size, case: "normal")
    set text(size: 0.88em)
    if sub.len() > 0 { linebreak(); emph(sub.join(" · ")) }
    linebreak()
    text(fill: t.muted, credits.join(" · "))
  })
}

#let credit-line(d, tlang, mode, t) = {
  let c = d.at("translation-credits", default: (:)).at(tlang, default: none)
  if mode != "none" and c != none {
    block(above: t.stanza-gap, text(size: 0.78em, fill: t.muted, markup(c)))
  }
}

/// Every piece in the program, in program order, with its text and
/// translation. Instrumental works are skipped.
#let texts-and-translations(title: auto) = {
  pagebreak(weak: true)
  section-heading(title, "texts")
  context {
    let cfg = st.config.get()
    let t = cfg.theme
    let L = cfg.labels
    let shown = 0
    for (index, entry) in st.pieces.final().enumerate() {
      let d = entry.data
      let opts = entry.opts
      if d.kind == "work" or opts.at("text", default: true) == false { continue }

      let olang = d.language
      let mode = if opts.at("translation", default: true) == false or olang == cfg.tlang { "none" } else { cfg.mode }
      let trans-of(x) = x.at("translations", default: (:)).at(cfg.tlang, default: none)

      let pg = opts.at("page", default: auto)
      if pg == "new" and shown > 0 { pagebreak(weak: true) }
      if pg == "spread" { pagebreak(weak: true, to: "even") }
      shown += 1

      set par(justify: false)
      set text(size: cfg.paper.at("texts-size", default: 1em))
      if d.kind == "cycle" {
        let sel = selected-movements(d, opts.at("only", default: none))
        for (j, (n, m)) in sel.enumerate() {
          let mhead = block(below: 0.7em, text(style: "italic", size: 1.05em, [#n. #m.title]))
          let head = if j == 0 { piece-head(d, cfg) + mhead } else { mhead }
          let tail = if j == sel.len() - 1 { credit-line(d, cfg.tlang, mode, t) }
          text-unit(head, m.at("text", default: none), trans-of(m), mode, olang, cfg.tlang, cfg,
            str(index) + "-" + str(n), d.title + ": " + m.title, index, tail,
            d.where + " (movement " + str(n) + ")")
        }
      } else {
        text-unit(piece-head(d, cfg), d.at("text", default: none), trans-of(d), mode, olang, cfg.tlang,
          cfg, str(index), d.title, index, credit-line(d, cfg.tlang, mode, t), d.where)
      }
    }
  }
}
