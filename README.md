# typst-recital

Printed programs for classical recitals, built with [Typst](https://typst.app)
from an open, shared database of repertoire.

Each piece goes into the database once: title, catalogue number, composer and
poet with their dates, the text, its translation, and program notes. After
that, a program is a short list:

```typst
#show: recital.with(paper: "half-letter", theme: "classic")

#program[
  #song("strauss-zueignung")
  #aria("handel-ombra-mai-fu")
  #intermission()
  #cycle("schumann-dichterliebe", only: (1, 2, 7))
]
#texts-and-translations()
```

The program page, program notes and texts and translations are all
generated from that list, in program order. **The page size and the look are
each one word in that first line**, and every combination works.

**See a finished program.** These two PDFs are built from the
[same recital file](recitals/2027-03-12-spring-recital/program.typ). The only
differences are the page size and the theme:

- [Half-letter, `classic` theme](docs/examples/spring-recital-half-letter-classic.pdf)
  (10 pages): cover, program, welcome, program notes, texts and translations,
  biographies, acknowledgments.
- [A4, `modern` theme](docs/examples/spring-recital-a4-modern.pdf) (9 pages):
  the same content on larger pages, so it needs one page fewer.

## Themes

<table>
  <tr>
    <th></th><th>Cover</th><th>Program</th><th>Texts and translations</th>
  </tr>
  <tr>
    <th><code>classic</code></th>
    <td><img src="docs/images/theme-classic-cover.png" width="210" alt="Classic theme: cover"></td>
    <td><img src="docs/images/theme-classic-program.png" width="210" alt="Classic theme: program page"></td>
    <td><img src="docs/images/theme-classic-texts.png" width="210" alt="Classic theme: texts and translations"></td>
  </tr>
  <tr>
    <th><code>modern</code></th>
    <td><img src="docs/images/theme-modern-cover.png" width="210" alt="Modern theme: cover"></td>
    <td><img src="docs/images/theme-modern-program.png" width="210" alt="Modern theme: program page"></td>
    <td><img src="docs/images/theme-modern-texts.png" width="210" alt="Modern theme: texts and translations"></td>
  </tr>
</table>

*The same recital file built twice. The only change is `theme: "classic"` or
`theme: "modern"`.*

What to notice:

- **Content and structure are identical.** Same pieces, same order, same
  page breaks. A theme changes only how things look.
- **`classic`** uses Garamond throughout, deep red, a thin double frame on
  every page, a small ornament under headings, composer dates *below* the
  name, and translations in italics.
- **`modern`** uses geometric capitals for headings, navy, no frame, dates
  *beside* the name, and a page number after each title pointing to its
  text. Translations are in grey rather than italics.
- The cover artwork and logo come from the recital file, not the theme, so
  they stay the same in both.

**Switching** is one word in the recital file (`theme: "modern"`) or on the
command line (`./build.sh recitals/<folder> half-letter modern`).

**Adjusting one thing** doesn't need a new theme:
`#show: recital.with(theme: "classic", options: (page-refs: true))`.

**Making a new theme:** copy `lib/themes/classic.typ`, change it, and add one
line to `lib/themes.typ`. A theme controls:

- fonts and colours
- the ornament and the page frame
- where composer dates go, and whether poets and page numbers are listed
- how translations are styled
- spacing

## Page sizes

<table>
  <tr>
    <td align="center" valign="bottom"><img src="docs/images/size-letter.png" width="221" alt="Letter"></td>
    <td align="center" valign="bottom"><img src="docs/images/size-a4.png" width="215" alt="A4"></td>
    <td align="center" valign="bottom"><img src="docs/images/size-half-letter.png" width="143" alt="Half-letter"></td>
    <td align="center" valign="bottom"><img src="docs/images/size-a5.png" width="152" alt="A5"></td>
  </tr>
  <tr>
    <td align="center"><code>letter</code><br>8.5 × 11 in</td>
    <td align="center"><code>a4</code><br>210 × 297 mm</td>
    <td align="center"><code>half-letter</code><br>5.5 × 8.5 in</td>
    <td align="center"><code>a5</code><br>148 × 210 mm</td>
  </tr>
</table>

*Page 3 of the same file at each size, shown to scale. Click any page to see
it full size.*

What to notice:

- **Nothing in the recital file changes between sizes.** Each size sets its
  own margins and type size, and everything else scales from those.
- **Page breaks adapt.** Letter and A4 have room for three pieces on this
  page. On the half-page sizes, Handel's aria doesn't fit in the space left,
  so it moves *whole* to the next page instead of being split.
- **Long lines wrap with an indent** on the narrower pages, and each line
  stays level with its translation.

**Switching:** `paper: "a4"` in the recital file, or
`./build.sh recitals/<folder> a4`. Use `all` to build every size at once.

**Half-page sizes** are a full sheet folded in half: half-letter from letter
paper, A5 from A4. To print a folded booklet, use your PDF viewer's booklet
printing option (Adobe Acrobat Reader has one).

**Adding a size:** copy an entry in `lib/paper.typ` and give it a name. Each
entry sets the page width and height, the margins, the base type size, and
optionally a smaller size for the texts. Then add the name to `SIZES` in
`build.sh`.

## Texts and translations

<table>
  <tr>
    <td><img src="docs/images/layout-side-by-side.png" width="210" alt="Side-by-side layout"></td>
    <td><img src="docs/images/layout-stacked-1.png" width="210" alt="Stacked layout, first page"></td>
    <td><img src="docs/images/layout-stacked-2.png" width="210" alt="Stacked layout, continued on the next page"></td>
  </tr>
  <tr>
    <td align="center"><code>side-by-side</code></td>
    <td align="center" colspan="2"><code>stacked</code>: the same song runs onto a second page</td>
  </tr>
</table>

*Schubert's* Erlkönig *on half-letter paper, in the two translation layouts.*

What to notice:

- **Side by side** (the default): every line is printed level with its
  translation. When one side wraps, as at "Mein Sohn, was birgst du so bang
  dein Gesicht?", the other side waits, so the columns never drift apart.
- **Stacked** puts each stanza's translation directly under it. That needs
  more room, so here the song runs past the first page.
- **Where it breaks:** the song continues *between stanzas*, never inside
  one, and the new page is headed "*Erlkönig (continued)*".
- `translations: "none"` prints the original only. A single piece can do
  this with `translation: false`.

## Getting started

1. Get the files: `git clone https://github.com/dmoored4/typst-recital.git`,
   or use the green **Code** button → *Download ZIP*.
2. Install [VS Code](https://code.visualstudio.com) and open the folder
   (*File → Open Folder*).
3. Install the **Tinymist Typst** extension when VS Code offers it. Open any
   `program.typ` and click the preview icon at the top right. The PDF
   updates as you type, and a PDF file is saved next to `program.typ` each
   time you save.

To build several sizes at once from a terminal, you also need
[Typst](https://typst.app/open-source/) or [Quarto](https://quarto.org),
which includes Typst:

```sh
./build.sh recitals/2027-03-12-spring-recital            # size set in the file
./build.sh recitals/2027-03-12-spring-recital a4         # another size
./build.sh recitals/2027-03-12-spring-recital all        # every size
./build.sh recitals/2027-03-12-spring-recital a5 modern  # a size and a theme
./build.sh recitals/2027-03-12-spring-recital all --png  # page images, to check the layout
```

## Making a program

1. Copy a folder in `recitals/` and rename it. Putting the date first keeps
   the folders in order, e.g. `2027-05-20-faculty-recital`.
2. Edit its `program.typ`: the cover details, the list of pieces, remarks,
   and so on.
3. Watch the preview, or build with `./build.sh`.

There are two examples:
- [`recitals/2027-03-12-spring-recital`](recitals/2027-03-12-spring-recital/program.typ)
  uses every feature: cover, program, remarks, notes, texts, biographies and
  acknowledgments.
- [`recitals/example-a4-modern`](recitals/example-a4-modern/program.typ) is
  the smallest useful program, a program page and the texts, using British
  wording ("Programme", "Interval").

## Adding to the database

1. If the composer or poet is new, add them to
   [`db/people.yaml`](db/people.yaml).
2. Copy the right template in `db/pieces/` and rename the copy to the
   piece's ID, e.g. `brahms-wiegenlied.yaml`. The templates are
   `_TEMPLATE-song.yaml`, `_TEMPLATE-aria.yaml`, `_TEMPLATE-cycle.yaml` and
   `_TEMPLATE-work.yaml` (for instrumental pieces).
3. Fill it in. Comments in the template explain each line.

**IDs.** Piece IDs are the composer's surname then a short title, all
lowercase with no accents: `faure-apres-un-reve`. A person's ID is their
surname, with an initial added when two people share it: `strauss-r`.

**Texts.** Type one line of verse per line, with a blank line between
stanzas. The translation needs the same number of lines in each stanza,
because each line is printed level with its original. If a translated
stanza has fewer lines, add a line containing only `~` where the empty line
belongs. Plain `"` and `'` are turned into proper quotation marks, including
German „ “ for German texts.

**YAML tips.** Indent with spaces, not tabs, exactly as the templates do. If
a value contains a colon followed by a space, put the whole value in quotes:
`title: "Lied: An die Musik"`.

**Performers.** Each performer has a file in `db/performers/`; copy
`_TEMPLATE.yaml` to make one. A photo can go in the same folder.

## What goes in a recital file

| Command | What it does |
|---|---|
| `#show: recital.with(...)` | Page size, theme and translation layout (see below). Comes first, after the `#import` line. |
| `#cover(...)` | Cover page: `title`, `subtitle`, `performers`, `presenter`, `logo`, `date`, `venue`, `background`, `fade`. |
| `#program[ ... ]` | The program page. The pieces go inside the brackets. |
| `#song("id")` `#aria("id")` `#cycle("id")` `#work("id")` | A piece from the database. All four do the same thing, so use whichever reads best. |
| `#group("composer-id")[ ... ]` | Several pieces by one composer, with the composer's name printed only once. |
| `#intermission()` | The break. |
| `#remarks[ ... ]` | A page of your own text, headed "Welcome" unless you give a `title:`. Add `background:` for an image behind it. |
| `#notes()` | Program notes for every piece that has them. |
| `#texts-and-translations()` | Texts for every piece, in program order. |
| `#bios()` | Biographies of the performers named on the cover. |
| `#acknowledgments[ ... ]` | Thanks, sponsors, logos. |
| `#section(title: "...")[ ... ]` | Any other page of text. |
| `#contents()` | A list of the sections with their page numbers. |

Sections print in the order they appear in the file. In your own text,
`_italics_` and `*bold*` work, and a blank line starts a new paragraph.

### All the settings

```typst
#show: recital.with(
  paper: "half-letter",          // "letter", "a4", "half-letter", "a5"
  theme: "classic",              // "classic", "modern"
  options: (page-refs: true),    // change a single theme setting
  translations: "side-by-side",  // "stacked", "none"
  translation-language: "en",    // which translation to print
  labels: british,               // Programme, Interval, Acknowledgements
  page-numbers: true,
)
```

To change any printed word, use `labels:`, for example
`labels: (intermission: "Pause", texts: "Texte und Übersetzungen")`.

### Options for a single piece

```typst
#song("schubert-erlkonig", note: [In memory of my teacher])  // a line under the title
#work("schumann-traumerei", note: [Sam Lee, piano])
#song("faure-apres-un-reve", translation: false)   // original text only
#song("strauss-morgen", text: false)               // leave it out of the texts
#song("strauss-morgen", notes: [Different notes for tonight.])
#cycle("schumann-dichterliebe", only: (1, 2, 7))   // only some songs of a cycle
#aria("handel-ombra-mai-fu", page: "new")          // its text starts on a new page
#song("schubert-erlkonig", page: "spread")         // its text starts on a left-hand page
```

### How page breaks work

These rules apply to the texts and translations pages:

- A song that fits on one page is never split. If it doesn't fit in the
  space left, it moves to the next page.
- A song longer than a page breaks only between stanzas, and the next page
  is headed "Title (continued)".
- The title always stays with the first stanza.
- Each song of a cycle is handled separately.
- `page: "new"` and `page: "spread"` on a piece override these rules.
  `"spread"` is meant for long texts in a folded booklet: the text starts on
  a left-hand page, so the audience can read it across two facing pages
  without turning a page mid-song.

### When something goes wrong

- **The build stops with a message.** It names the file and the problem,
  e.g. ``Unknown person `shubert` in db/pieces/... Add an entry to
  db/people.yaml (or fix the spelling)``. A mistyped piece ID shows as
  `file not found ... strauss-zuegnung.yaml`.
- **A red "Check:" box appears in the PDF.** It means a text or translation
  is missing, or a translated stanza has a different number of lines from
  the original. The box says where to fix it.

## Changing the look with an AI assistant

You don't need to know Typst to change the design. Ask an AI assistant. It
works best in a tool that can open and edit the project files directly,
such as Claude Code, Cursor or GitHub Copilot in VS Code, rather than
pasting code into a chat. [`AGENTS.md`](AGENTS.md) tells the assistant how
the project is organised, where each kind of change belongs and how to
check its work. Most of these tools read that file automatically.

Tips:
- Describe what you see and what you want: "On the program page, the
  composer dates should be on the same line as the name", or "Make the
  translation column the same colour as the original."
- Ask it to build every page size and look at the result. A change that
  looks fine on letter paper can break on half-letter.
- Use git (GitHub Desktop is the easiest way) and commit before asking for a
  change. If you don't like the result, you can go back.

## What can be shared

Everything in this repository is open and lives on the one `main` branch.
That includes the template, the repertoire database and the recitals. There
is no separate private branch. Every branch of a public repository is
public anyway, so a branch wouldn't hide anything.

**One thing has to stay out: material that belongs to someone else.** No
licence you choose can give away another person's copyright:

- Published translations, even if you have permission to print them in a
  program.
- Texts by poets still in copyright. As a rough guide, that's anyone who
  died within the last 70 years, but the rules vary by country.
- Photos by a photographer, which includes most headshots, and other
  organisations' logos.

Put these in a folder named **`private`**, such as `db/pieces/private/`,
`db/performers/private/` or `recitals/private/`. Git ignores every folder
with that name, so the files stay on your computer and are never uploaded.
They work like anything else:

```typst
#song("private/strauss-zueignung")       // db/pieces/private/strauss-zueignung.yaml
#cover(performers: ("private/jane-doe",)) // db/performers/private/jane-doe.yaml
```

Because private folders aren't on GitHub, back them up some other way, for
example with iCloud Drive or Dropbox.

## Contributing

Contributions are welcome: bug reports, layout fixes, new themes and page
sizes, and above all new repertoire for the database.

**Reporting a problem.** Open an issue with a screenshot of the page, the
page size and theme you used, and the recital file, or the part of it that
shows the problem.

**Adding repertoire.**
- Only add texts that are in the public domain, and translations that are
  your own work or already openly licensed (see
  [What can be shared](#what-can-be-shared)).
- Check the text against a score; composers often changed a poet's words.
- Follow the ID conventions above, and give the composer and poet their
  dates in `db/people.yaml`.
- You can still credit yourself with `translation-credits:`. That credit is
  printed in programs, but others aren't legally required to keep it (see
  [License](#license)).

**Changing the template.**
- Read [`AGENTS.md`](AGENTS.md). It applies to people as well as AI
  assistants: content stays out of `lib/`, style values go in themes,
  every printed word goes in `labels.typ`, and errors should name the file
  to fix.
- Run `./build.sh recitals/2027-03-12-spring-recital all` and
  `./build.sh recitals/example-a4-modern`. Both must finish without errors
  or warnings. Then check the pages your change affects with `--png`.
- If you change how things look, run `./docs/update-docs.sh` to update the
  images and example PDFs linked from this README.
- If you add a command or option, update this README and the templates in
  `db/pieces/`.

**Pull requests.** Fork the repository, make your change on a branch, and
open a pull request that says what changed and why. For visual changes,
include before and after screenshots. Contributions made with AI
assistance are welcome, but you are responsible for checking them,
especially the texts and translations. By contributing, you agree that your
contribution is released under this project's licences: MIT for code, CC0
for everything else.

## Project layout

```
db/people.yaml        composers, poets, librettists, with dates
db/pieces/            one file per piece; _TEMPLATE-*.yaml to copy
db/performers/        one file per performer, plus photos
recitals/             one folder per concert: program.typ and its images
assets/               shared images (logos, artwork)
fonts/                fonts used by the themes
lib/                  the template
  paper.typ           page sizes
  themes/             classic.typ, modern.typ: fonts, colours, layout
  labels.typ          every word the template prints
docs/images/          screenshots in this README
docs/examples/        example PDFs linked from this README
docs/update-docs.sh   rebuilds both
build.sh              builds PDFs and page previews
AGENTS.md             guide for AI assistants and contributors
CLAUDE.md             points Claude Code to AGENTS.md
```

## License

As open as possible:

- **Template code** (`lib/`, `build.sh`, `docs/update-docs.sh`,
  `docs/showcase/`): [MIT](LICENSE). Use it for anything; keep the licence
  notice in copies of the code.
- **Everything else**, including the repertoire database (`db/`), the
  sample recitals, artwork, documentation, screenshots and example PDFs:
  [CC0 1.0](LICENSE-DATA), a public-domain dedication. Copy texts,
  translations and notes into any program, commercial or not, with no
  credit required.
- **Fonts** keep their own licence, the SIL Open Font License (see
  `fonts/*/OFL.txt`): [EB Garamond](https://github.com/octaviopardo/EBGaramond12)
  and [Jost](https://github.com/indestructible-type/Jost). Libertinus Serif
  is built into Typst.

The sample poems and libretti are in the public domain. The sample
translations, program notes and artwork were written for this project, and
the performers and presenter in the samples are fictional.

Built and tested with Typst 0.15.
