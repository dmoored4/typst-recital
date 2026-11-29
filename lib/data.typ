// Loading and checking database entries, and formatting names and dates.
// Every problem in the data stops the build with a message that names the
// file to fix, rather than printing a program with a gap in it.

#let people = yaml("/db/people.yaml")

#let kinds = ("song", "aria", "cycle", "work")

#let piece-fields = (
  "kind", "title", "recitative", "catalog", "year", "key",
  "composer", "arranger", "poet", "librettist", "text-label", "text-source",
  "opera", "act", "scene", "role", "from",
  "language", "text", "translations", "translation-credits",
  "notes", "movements",
)
#let movement-fields = ("title", "catalog", "text", "translations", "notes")
#let performer-fields = ("name", "role", "photo", "bio")

#let as-list(x) = if x == none { () } else if type(x) == array { x } else { (x,) }

// Turn a string of Typst markup from a YAML file (notes, bios) into content.
#let markup(x) = if type(x) == str { eval(x, mode: "markup") } else { x }

// Typographic quotes, so the data can be typed with plain " and ' keys.
// A quote at the start of a line or after a space opens; anything else
// closes. A plain ' after a letter is an apostrophe (Kron', I'll).
// Curly quotes typed directly are left alone.
#let smart-quotes(s, lang) = {
  if type(s) != str { return s }
  let (dq-open, dq-close, sq-open) = if lang == "de" { ("„", "“", "‚") } else { ("“", "”", "‘") }
  let opener = regex("(^|[\\s(\\[—–])([\"'])")
  s = s.replace(opener, m => m.captures.at(0) + if m.captures.at(1) == "\"" { dq-open } else { sq-open })
  s.replace("\"", dq-close).replace("'", "’")
}

#let lookup-person(id, where) = {
  if type(id) != str {
    panic(where + ": expected a person ID such as `schubert`, got " + repr(id))
  }
  if id not in people {
    panic("Unknown person `" + id + "` in " + where
      + ". Add an entry for `" + id + "` to db/people.yaml (or fix the spelling).")
  }
  let p = people.at(id)
  if type(p) != dictionary or "name" not in p {
    panic("db/people.yaml: the entry `" + id + "` needs a `name:` line.")
  }
  (id: id) + p
}

#let check-fields(d, allowed, where) = {
  for k in d.keys() {
    if k not in allowed {
      panic(where + ": unknown field `" + k + "`. Allowed fields: "
        + allowed.join(", ") + ".")
    }
  }
}

#let load-piece(id) = {
  if type(id) != str or id == "" {
    panic("A piece ID must be text in quotes, e.g. #song(\"strauss-zueignung\"). Got "
      + repr(id) + ".")
  }
  let where = "db/pieces/" + id + ".yaml"
  let d = yaml("/" + where)
  if type(d) != dictionary { panic(where + " is empty or is not a list of fields.") }
  check-fields(d, piece-fields, where)
  for f in ("kind", "title", "composer") {
    if f not in d { panic(where + " is missing the required field `" + f + "`.") }
  }
  if d.kind not in kinds {
    panic(where + ": `kind: " + str(d.kind) + "` is not one of " + kinds.join(", ") + ".")
  }
  if d.kind != "work" and "language" not in d {
    panic(where + " needs a `language:` code (de, fr, it, en, ...).")
  }
  if d.kind == "cycle" {
    if type(d.at("movements", default: none)) != array or d.movements.len() == 0 {
      panic(where + ": a cycle needs a `movements:` list.")
    }
    for (i, m) in d.movements.enumerate() {
      let mw = where + " (movement " + str(i + 1) + ")"
      if type(m) != dictionary or "title" not in m { panic(mw + " needs a `title:`.") }
      check-fields(m, movement-fields, mw)
    }
  }
  let r = d
  r.insert("id", id)
  r.insert("where", where)
  let lang = d.at("language", default: "en")
  r.insert("title", smart-quotes(str(d.title), lang))
  if "recitative" in d { r.insert("recitative", smart-quotes(d.recitative, lang)) }
  if d.kind == "cycle" {
    r.insert("movements", d.movements.map(m => m + (title: smart-quotes(str(m.title), lang))))
  }
  for role in ("composer", "arranger", "poet", "librettist") {
    r.insert(role, as-list(d.at(role, default: none))
      .map(p => lookup-person(p, where + " (" + role + ")")))
  }
  if type(d.at("translations", default: (:))) != dictionary {
    panic(where + ": `translations:` should list one entry per language, e.g.\n"
      + "translations:\n  en: |\n    First line...")
  }
  r
}

#let load-performer(id) = {
  let where = "db/performers/" + id + ".yaml"
  let d = yaml("/" + where)
  if type(d) != dictionary or "name" not in d { panic(where + " needs a `name:`.") }
  check-fields(d, performer-fields, where)
  let r = d
  r.insert("id", id)
  if "photo" in d and d.photo != none {
    // Photos sit next to the performer file (which may be in a subfolder
    // such as private/) unless a full path is given.
    let folder = where.split("/").slice(0, -1).join("/")
    r.insert("photo", if d.photo.starts-with("/") { d.photo } else { "/" + folder + "/" + d.photo })
  }
  r
}

// "1797–1828", "b. 1962", or whatever the `dates:` field says.
#let lifespan(p, L) = {
  if "dates" in p { return p.dates }
  let b = p.at("born", default: none)
  let d = p.at("died", default: none)
  if b != none and d != none { str(b) + "–" + str(d) }
  else if b != none { L.born + " " + str(b) }
  else if d != none { L.died + " " + str(d) }
  else { none }
}

#let name-with-dates(p, L) = {
  let ls = lifespan(p, L)
  if ls == none { p.name } else { p.name + " (" + ls + ")" }
}

#let join-names(list, L) = {
  if list.len() == 0 { none }
  else if list.len() == 1 { list.first() }
  else { list.join(", ", last: " " + L.and-word + " ") }
}

// The place a piece comes from: an opera for arias, a collection otherwise.
#let source-of(d) = d.at("opera", default: d.at("from", default: none))

// Movements of a cycle selected by `only:`, as (number, movement) pairs.
#let selected-movements(d, only) = {
  let all = d.movements.enumerate().map(((i, m)) => (i + 1, m))
  if only == none { all } else { only.map(n => all.at(n - 1)) }
}
