# typst-recital

Printed programs for classical recitals, built with [Typst](https://typst.app)
from an open, shared database of repertoire.

Each piece goes into the database once: title, catalogue number, composer and
poet with their dates, the text, its translation, and program notes. After
that, a recital is a short list of pieces, and the program page, program
notes and texts and translations are generated from it in program order, at
any page size and in any theme.

<table>
  <tr>
    <td><img src="docs/images/theme-classic-cover.png" width="250" alt="Cover page"></td>
    <td><img src="docs/images/theme-classic-program.png" width="250" alt="Program page"></td>
    <td><img src="docs/images/theme-classic-texts.png" width="250" alt="Texts and translations page"></td>
  </tr>
  <tr>
    <td align="center">Cover, with artwork and a presenter's logo</td>
    <td align="center">Program page, built from the list of pieces</td>
    <td align="center">Texts with translations, line for line</td>
  </tr>
</table>

**See a finished program.** These two PDFs are built from the
[same recital file](recitals/2027-03-12-spring-recital/program.typ). The only
differences are the page size and the theme:

- [Half-letter, `classic` theme](docs/examples/spring-recital-half-letter-classic.pdf)
  (10 pages): cover, program, welcome, program notes, texts and translations,
  biographies, acknowledgments.
- [A4, `modern` theme](docs/examples/spring-recital-a4-modern.pdf) (9 pages):
  the same content on larger pages, so it needs one page fewer.

## Contents

- [Making a recital](#making-a-recital)
  - [Set up once](#set-up-once)
  - [Start a new recital](#start-a-new-recital)
  - [Write the recital file](#write-the-recital-file)
  - [Add pieces to the program](#add-pieces-to-the-program)
  - [Perform part of a cycle](#perform-part-of-a-cycle)
  - [Build the PDF](#build-the-pdf)
  - [When something goes wrong](#when-something-goes-wrong)
- [Adding to the database](#adding-to-the-database)
  - [Add a person](#add-a-person)
  - [Add an artist](#add-an-artist)
  - [Add a piece](#add-a-piece)
  - [Writing texts and translations](#writing-texts-and-translations)
- [Changing the output](#changing-the-output)
  - [Page sizes](#page-sizes)
  - [Themes](#themes)
  - [Translation layouts](#translation-layouts)
  - [Page breaks](#page-breaks)
  - [Wording and languages](#wording-and-languages)
  - [All the settings](#all-the-settings)
  - [Using an AI assistant](#using-an-ai-assistant)
- [What can be shared](#what-can-be-shared)
- [Contributing](#contributing)
- [Project layout](#project-layout)
- [License](#license)

## Making a recital

### Set up once

1. Get the files: `git clone https://github.com/dmoored4/typst-recital.git`,
   or use the green **Code** button → *Download ZIP*.
2. Install [VS Code](https://code.visualstudio.com) and open the folder
   (*File → Open Folder*).
3. Install the **Tinymist Typst** extension when VS Code offers it.

That's all you need to write programs and get PDFs. To build several page
sizes at once from a terminal (see [Build the PDF](#build-the-pdf)), also
install [Typst](https://typst.app/open-source/) or
[Quarto](https://quarto.org), which includes Typst.

### Start a new recital

1. In the `recitals/` folder, copy an existing recital folder and rename it.
   Putting the date first keeps the folders in order, e.g.
   `2027-05-20-faculty-recital`.
2. Open its `program.typ` and click the preview icon at the top right of the
   editor. The preview updates as you type.

Two examples to copy from:

- [`recitals/2027-03-12-spring-recital`](recitals/2027-03-12-spring-recital/program.typ)
  uses every feature: cover, program, remarks, notes, texts, biographies and
  acknowledgments.
- [`recitals/example-a4-modern`](recitals/example-a4-modern/program.typ) is
  the smallest useful program, a program page and the texts, using British
  wording ("Programme", "Interval").

### Write the recital file

A recital file is a list of sections, printed in the order you write them:

```typst
#import "/lib/recital.typ": *

#show: recital.with(paper: "half-letter", theme: "classic")

#cover(
  title: "Spring Song Recital",
  performers: ("jane-doe", "sam-lee"),
  date: "Friday, 12 March 2027 · 7:30 pm",
  venue: "Riverside Hall",
  background: image("cover.jpg"),
)

#program[
  #song("strauss-zueignung")
  #aria("handel-ombra-mai-fu")
  #intermission()
  #cycle("schumann-dichterliebe", only: (1, 2, 7))
]

#remarks[
  Thank you for joining us this evening. ...
]

#notes()
#texts-and-translations()
#bios()
```

The first two lines are always the same, apart from the page size and theme.
After that, use whichever sections you need:

| Section | What it does |
|---|---|
| `#cover(...)` | Cover page: `title`, `subtitle`, `performers`, `presenter`, `logo`, `date`, `venue`, `background` (an image), `fade` (washes the image out so text stays readable, e.g. `fade: 30%`). |
| `#program[ ... ]` | The program page. The pieces go inside the brackets. |
| `#remarks[ ... ]` | A page of your own text, headed "Welcome" unless you give a `title:`. Add `background:` for an image behind it. |
| `#notes()` | Program notes for every piece that has them, in program order. |
| `#texts-and-translations()` | Texts and translations for every piece, in program order. |
| `#bios()` | Biographies of the performers named on the cover. |
| `#acknowledgments[ ... ]` | Thanks, sponsors, logos. |
| `#section(title: "...")[ ... ]` | Any other page of text. |
| `#contents()` | A list of the sections with their page numbers. |

In your own text, `_italics_` and `*bold*` work, and a blank line starts a
new paragraph. Images in your recital's folder are used with
`image("file.jpg")`.

### Add pieces to the program

Each piece in the database has an ID, which is its file name in `db/pieces/`
without `.yaml`. Put pieces inside `#program[ ... ]` in the order they're
performed:

```typst
#program[
  #group("strauss-r")[              // several songs by one composer:
    #song("strauss-zueignung")      //   the composer is printed once
    #song("strauss-morgen")
  ]
  #aria("handel-ombra-mai-fu")
  #intermission()
  #cycle("schumann-dichterliebe", only: (1, 2, 7))
  #work("schumann-traumerei", note: [Sam Lee, piano])
]
```

`#song`, `#aria`, `#cycle` and `#work` all do the same thing. The database
entry decides how a piece is laid out, so use whichever name reads best.

Options for a single piece:

```typst
#song("schubert-erlkonig", note: [In memory of my teacher])  // a line under the title
#song("faure-apres-un-reve", translation: false)   // original text only
#song("strauss-morgen", text: false)               // leave it out of the texts
#song("strauss-morgen", notes: [Different notes for tonight.])
#cycle("schumann-dichterliebe", only: (1, 2, 7))   // some songs of a cycle
#aria("handel-ombra-mai-fu", page: "new")          // its text starts on a new page
#song("schubert-erlkonig", page: "spread")         // its text starts on a left-hand page
```

### Perform part of a cycle

A cycle's database entry lists every song in it, so any selection can be
programmed. Choose songs by their numbers in the cycle:

```typst
#cycle("schumann-dichterliebe")                    // the whole cycle
#cycle("schumann-dichterliebe", only: (1, 2, 7))   // songs 1, 2 and 7
```

<table>
  <tr>
    <td valign="top"><img src="docs/images/cycle-full.png" width="250" alt="Program listing of the whole cycle"></td>
    <td valign="top"><img src="docs/images/cycle-selection.png" width="250" alt="Program listing of songs 1, 2 and 7"></td>
    <td valign="top"><img src="docs/images/cycle-selection-texts.png" width="250" alt="Texts and translations for songs 1, 2 and 7"></td>
  </tr>
  <tr>
    <td align="center">The whole cycle</td>
    <td align="center"><code>only: (1, 2, 7)</code></td>
    <td align="center">Texts for the selection</td>
  </tr>
</table>

What to notice:

- **The program says it's a selection.** The title reads "(selections)" and
  only the chosen songs are listed.
- **Songs keep their numbers in the cycle**, 1, 2 and 7, so the audience can
  tell what was left out.
- **Only the chosen songs get texts.** They appear under a single heading for
  the cycle, with its composer, poet and source.
- **Order follows what you write.** `only: (7, 1)` lists No. 7 first.
- **Texts can be added one song at a time.** In the sample, only songs 1, 2
  and 7 have texts so far. If you choose a song without one, a red box in
  the PDF reminds you to add it.

To change the word "selections", use `labels: (selections: "excerpts")`
(see [Wording and languages](#wording-and-languages)).

### Build the PDF

**In VS Code**, a PDF is saved next to `program.typ` every time you save the
file.

**From a terminal**, `build.sh` builds any size or theme, or all of them:

```sh
./build.sh recitals/2027-03-12-spring-recital            # size set in the file
./build.sh recitals/2027-03-12-spring-recital a4         # another size
./build.sh recitals/2027-03-12-spring-recital all        # every size
./build.sh recitals/2027-03-12-spring-recital a5 modern  # a size and a theme
./build.sh recitals/2027-03-12-spring-recital all --png  # page images, to check the layout
```

To print a folded booklet from a half-page size, use your PDF viewer's
booklet printing option (Adobe Acrobat Reader has one).

### When something goes wrong

- **The build stops with a message.** It names the file and the problem,
  e.g. ``Unknown person `shubert` in db/pieces/... Add an entry to
  db/people.yaml (or fix the spelling)``. A mistyped piece ID shows as
  `file not found ... strauss-zuegnung.yaml`.
- **A red "Check:" box appears in the PDF.** It means a text or translation
  is missing, or a translated stanza has a different number of lines from
  the original. The box says where to fix it.

## Adding to the database

The database is a set of plain text files in `db/`. Each piece, person and
artist is entered once and reused in every recital.

### Add a person

Composers, poets, librettists and arrangers all live in
[`db/people.yaml`](db/people.yaml). Add an entry with an ID, the name, and
dates:

```yaml
brahms:
  name: Johannes Brahms
  born: 1833
  died: 1897
```

- **The ID** (`brahms`) is how piece files refer to the person. Use the
  surname in lowercase without accents, adding an initial when two people
  share it: `strauss-r`, `strauss-j`.
- **Dates** print as (1833–1897). With only `born:`, they print as
  (b. 1962). For anything unusual, write the dates out:
  `dates: "c. 1627–1698"` or `dates: "fl. 1590–1610"`.
- `traditional` and `anonymous` are already there for folk songs and
  anonymous texts.

### Add an artist

Performers have one file each in `db/performers/`. Copy `_TEMPLATE.yaml` and
rename it; the file name is the artist's ID:

```yaml
# db/performers/jane-doe.yaml
name: Jane Doe
role: soprano
photo: jane-doe.jpg          # optional; put the photo next to this file
bio: |
  Jane Doe is a soprano whose repertoire ranges from Handel to new music.

  A blank line starts a new paragraph. _Italics_ and *bold* work here.
```

Use the ID on the cover (`performers: ("jane-doe", "sam-lee")`). `#bios()`
then prints their biographies, with photos cropped to a circle. To include
someone who isn't on the cover, name them: `#bios("jane-doe", "guest-violinist")`.

### Add a piece

1. If the composer or poet is new, [add them first](#add-a-person).
2. In `db/pieces/`, copy the template for the kind of piece and rename the
   copy to the piece's ID. Use the composer's surname and a short title,
   lowercase, no accents: `brahms-wiegenlied.yaml`.
3. Fill it in. Comments in the template explain each line, and anything
   marked optional can be deleted.

| Kind | Template | What's special about it |
|---|---|---|
| Song | `_TEMPLATE-song.yaml` | `poet`, and optionally where the poem comes from (`text-source`) |
| Aria | `_TEMPLATE-aria.yaml` | `opera`, `librettist`, and optionally `recitative`, `act`, `scene`, `role` |
| Cycle | `_TEMPLATE-cycle.yaml` | `movements:`, a list of every song in the cycle, each with its own title, text and translation |
| Instrumental work | `_TEMPLATE-work.yaml` | no text; optionally `from:` a larger work, e.g. `from: Kinderszenen` |

A complete song entry looks like this
([`db/pieces/strauss-zueignung.yaml`](db/pieces/strauss-zueignung.yaml)):

```yaml
kind: song
title: Zueignung
catalog: Op. 10, No. 1
year: 1885
composer: strauss-r
poet: gilm
text-source: from _Letzte Blätter_
language: de

text: |
  Ja, du weißt es, teure Seele,
  Daß ich fern von dir mich quäle,
  ...

translations:
  en: |
    Yes, you know it, dearest soul,
    how I suffer far from you;
    ...

translation-credits:
  en: Translation by ...

notes: |
  Strauss was twenty-one when he wrote _Zueignung_ ...
```

**Cycles or separate songs?** Use a cycle for works that people think of as
a whole and often excerpt, such as Dichterliebe, Winterreise and Frauenliebe
und -leben. List every song's title right away, and add texts as songs are
performed. For songs from a numbered set that are usually performed on
their own, use separate song files, like Zueignung (Op. 10, No. 1) in the
samples.

### Writing texts and translations

- **One line of verse per line, with a blank line between stanzas.** Keep
  the `|` after `text:` and indent every line by two spaces, as in the
  templates.
- **Match the lines.** Each line of the translation is printed level with
  the same line of the original, so each stanza needs the same number of
  lines in both. If a translated stanza has fewer lines, add a line
  containing only `~` where the empty line belongs.
- **Quotation marks are automatic.** Type plain `"` and `'`. They become
  proper quotation marks, including German „ “ for German texts.
- **Translations are listed by language code** (`en:`, `de:`, `fr:` ...), so
  one piece can carry translations into several languages. The recital
  chooses which one to print (see
  [Wording and languages](#wording-and-languages)).
- **`language:`** is the language of the original, as a code: `de`, `fr`,
  `it`, `en`, `ru`, `es`, `cs`, `la`, and so on.
- **Check the text against your score.** Composers often changed a poet's
  words.

**YAML tips.** Indent with spaces, not tabs. If a value contains a colon
followed by a space, put the whole value in quotes:
`title: "Lied: An die Musik"`.

## Changing the output

Everything below changes how programs look without touching their content.

### Page sizes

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
paper, A5 from A4.

**Adding a size:** copy an entry in `lib/paper.typ` and give it a name. Each
entry sets the page width and height, the margins, the base type size, and
optionally a smaller size for the texts. Then add the name to `SIZES` in
`build.sh`.

### Themes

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

### Translation layouts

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

Set the layout with `translations: "side-by-side"`, `"stacked"` or `"none"`
(original only). A single piece can leave out its translation with
`translation: false`.

### Page breaks

These rules apply to the texts and translations pages, at every page size:

- A song that fits on one page is never split. If it doesn't fit in the
  space left, it moves to the next page.
- A song longer than a page breaks only between stanzas, and the next page
  is headed "Title (continued)".
- The title always stays with the first stanza.
- Each song of a cycle is handled separately.

To override them for one piece:

- `page: "new"` starts its text on a new page.
- `page: "spread"` starts it on a left-hand page. This is for long texts in
  a folded booklet: the audience can read the whole text across two facing
  pages without turning a page mid-song.

### Wording and languages

Every word the template prints itself, such as "Program", "Intermission" or
"Texts and Translations", can be changed with `labels:`:

```typst
#show: recital.with(labels: (intermission: "Pause", texts: "Texte und Übersetzungen"))
#show: recital.with(labels: british)   // Programme, Interval, Acknowledgements
```

The full list is in `lib/labels.typ`. To print translations into a language
other than English, set `translation-language: "de"`, for example. The
database entries need translations in that language.

### All the settings

```typst
#show: recital.with(
  paper: "half-letter",          // "letter", "a4", "half-letter", "a5"
  theme: "classic",              // "classic", "modern"
  options: (page-refs: true),    // change a single theme setting
  translations: "side-by-side",  // "stacked", "none"
  translation-language: "en",    // which translation to print
  labels: british,               // or (intermission: "Pause", ...)
  lang: "en",                    // language of the program, for hyphenation
  page-numbers: true,
)
```

### Using an AI assistant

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
- Follow the ID conventions in [Adding to the database](#adding-to-the-database),
  and give the composer and poet their dates.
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
db/performers/        one file per artist, plus photos
recitals/             one folder per concert: program.typ and its images
assets/               shared images (logos, artwork)
fonts/                fonts used by the themes
lib/                  the template
  paper.typ           page sizes
  themes/             classic.typ, modern.typ: fonts, colours, layout
  labels.typ          every word the template prints
docs/images/          screenshots in this README
docs/examples/        example PDFs linked from this README
docs/showcase/        small recital files used to make the screenshots
docs/update-docs.sh   rebuilds the screenshots and example PDFs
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
