// Every word the template prints by itself. Override any of them in a
// recital file, e.g.
//   #show: recital.with(labels: (intermission: "Pause"))
// or use a ready-made set:
//   #show: recital.with(labels: british)

#let default-labels = (
  program: "Program",
  intermission: "Intermission",
  texts: "Texts and Translations",
  notes: "Program Notes",
  bios: "About the Performers",
  remarks: "Welcome",
  acknowledgments: "Acknowledgments",
  contents: "Contents",
  presents: "presents",
  selections: "selections",
  continued: "continued",
  from: "from",
  text-by: "Text:",
  libretto-by: "Libretto:",
  arranged: "arr.",
  role: "Role:",
  act: "Act",
  scene: "Scene",
  and-word: "and",
  page: "p.",
  born: "b.",
  died: "d.",
  // Language names, used above the text columns. The keys are the codes
  // used for `language:` in the piece files.
  languages: (
    en: "English", de: "German", fr: "French", it: "Italian",
    es: "Spanish", pt: "Portuguese", ca: "Catalan", la: "Latin",
    ru: "Russian", cs: "Czech", pl: "Polish", hu: "Hungarian",
    hr: "Croatian", sl: "Slovenian", sk: "Slovak", uk: "Ukrainian",
    nl: "Dutch", sv: "Swedish", nb: "Norwegian", da: "Danish",
    fi: "Finnish", el: "Greek", he: "Hebrew", yi: "Yiddish",
    ja: "Japanese", zh: "Chinese", ko: "Korean",
  ),
)

#let british = (
  program: "Programme",
  notes: "Programme Notes",
  intermission: "Interval",
  acknowledgments: "Acknowledgements",
)
