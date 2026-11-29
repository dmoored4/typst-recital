# Guide for AI assistants

This project makes classical recital programs with [Typst](https://typst.app).
The people using it are musicians, not programmers. They edit content (the
database and recital files) and ask you to change how things look. Explain
what you changed in plain language, and show the result.

## How it fits together

```
recitals/<name>/program.typ   a recital: settings + a list of sections
        │  #song("id") etc. load ↓ and record each piece in document state
db/pieces/<id>.yaml           one piece: titles, people (by ID), text, translations, notes
db/people.yaml                composers, poets, librettists with dates
db/performers/<id>.yaml       performer name, role, photo, bio
        │
lib/recital.typ               entry point: recital() page setup, re-exports everything
lib/listing.typ               program page: #program, #song/#aria/#cycle/#work, #group, #intermission
lib/texts.typ                 texts & translations: line alignment and page-break rules
lib/sections.typ              #cover, #section/#remarks/#acknowledgments, #notes, #bios, #contents
lib/data.typ                  loads and validates YAML; names, dates, smart quotes
lib/common.typ                shared styling: headings, ornaments, backgrounds, red "Check:" boxes
lib/state.typ                 document state (config, pieces, current group, performers)
lib/paper.typ                 page-size presets
lib/themes/*.typ, themes.typ  themes: fonts, colours, layout choices
lib/labels.typ                every word the template prints
```

`#program[...]` records each piece in `st.pieces`; `#notes()` and
`#texts-and-translations()` read `st.pieces.final()`, so every section
follows the program order automatically.

## Where to make a change

| Request | File |
|---|---|
| Colours, fonts, ornament, frame, spacing | `lib/themes/<theme>.typ` (keep the same keys in every theme) |
| A new theme | copy `lib/themes/classic.typ`, register in `lib/themes.typ` |
| A new page size | `lib/paper.typ`, and `SIZES` in `build.sh` |
| Wording ("Program", "Intermission") | `lib/labels.typ` |
| Program page layout | `lib/listing.typ` |
| Texts and translations layout, page breaks | `lib/texts.typ` |
| Cover, bios, notes, free-text pages | `lib/sections.typ` |
| New field in piece files | add it to `piece-fields` in `lib/data.typ`, use it, update the `_TEMPLATE-*.yaml` files and README |

## Rules

- **Content stays out of `lib/`.** Titles, names, dates and texts belong in
  `db/` or the recital file. Never hard-code a piece or person in the template.
- **Style values live in the theme**, words in `labels.typ`, page sizes in
  `paper.typ`. If you add a theme setting, add it to *every* theme file.
- **Sizes are relative** (`em`) everywhere except `paper.typ`, so all page
  sizes keep working.
- **Keep the error checking.** Bad data stops the build with `panic(...)`
  naming the file and the fix; missing content shows a red `flag[...]` in
  the PDF. Follow the same pattern for anything new.
- **Every change must work at every page size.** A layout that's fine on
  letter can break on half-letter.
- **Don't edit `db/` unless asked**, and never add copyrighted texts or
  translations to this public repository (see README, "What can be
  shared"). Material that can't be shared goes in a folder named `private/`
  (git ignores it); IDs then include the folder, e.g. `"private/strauss-zueignung"`.
- Update `README.md` when you add or change a command or option.
- Licences: template code is MIT, everything else is CC0. Don't add
  dependencies or assets under more restrictive terms.

## Checking your work

```sh
./build.sh recitals/2027-03-12-spring-recital all          # must build with no errors or warnings
./build.sh recitals/example-a4-modern
./build.sh recitals/2027-03-12-spring-recital all --png    # page images in .../preview/
```

Look at the PNG pages for the sizes your change affects; check at least
`half-letter` (narrowest) and `letter`. The `preview/` folders are ignored by
git.

If the change affects how things look, run `./docs/update-docs.sh` to
regenerate the README images (from `docs/showcase/*.typ`, whose pages are in
fixed positions) and the example PDFs in `docs/examples/`. Then check that
the README captions and page counts still describe them.

## Typst notes (version 0.15)

- Text directly inside a grid cell is **not a paragraph**, so `set par(...)`
  doesn't reach it. Wrap it: `par(hanging-indent: 1em, body)`.
- Block-level elements (`pad`, `block`, `grid`) can't go inside a paragraph;
  use `h(1em)` for an inline indent.
- `and`, `or`, `not`, `in` are keywords and can't be dictionary keys.
- Paths starting with `/` are relative to the project root, which is why
  builds pass `--root .`. A relative path in `image("x.jpg")` is resolved
  from the file that *calls* `image`, so recital files pass images as
  `image(...)` content, not as path strings.
- Functions that need settings read them with `context { st.config.get() }`.
- Keeping a piece together: `texts.typ` measures the piece and uses an
  unbreakable block if it fits on a page, otherwise unbreakable stanza blocks.
- Typst docs: https://typst.app/docs

## Git

Commit before and after each change with a message that says what changed
and why, so any change can be undone.
