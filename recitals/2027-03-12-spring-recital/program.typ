// A full-featured sample: cover with artwork, grouped songs, an aria, a
// partial cycle, a piano solo, remarks, notes, texts, bios.
//
// Build:  ./build.sh recitals/2027-03-12-spring-recital          (half-letter, as set below)
//         ./build.sh recitals/2027-03-12-spring-recital a4       (any other size)
//         ./build.sh recitals/2027-03-12-spring-recital all      (every size)

#import "/lib/recital.typ": *

#show: recital.with(
  paper: "half-letter",
  theme: "classic",
  translations: "side-by-side",
)

#cover(
  presenter: "Riverside Recital Series",
  logo: image("/assets/sample/riverside-logo.svg"),
  title: "Spring Song Recital",
  performers: ("jane-doe", "sam-lee"),
  date: "Friday, 12 March 2027 · 7:30 pm",
  venue: "Riverside Hall",
  background: image("cover.svg"),
  fade: 20%,
)

#program[
  #group("strauss-r")[
    #song("strauss-zueignung")
    #song("strauss-morgen")
  ]
  #aria("handel-ombra-mai-fu")
  #song("faure-apres-un-reve")

  #intermission()

  #cycle("schumann-dichterliebe", only: (1, 2, 7))
  #work("schumann-traumerei", note: [Sam Lee, piano])
  #song("schubert-erlkonig", note: [In memory of my first teacher])
]

#remarks[
  Thank you for joining us this evening. This program moves from the
  warmth of Strauss's love songs, through Handel and Fauré, to three
  songs from Schumann's _Dichterliebe_ and finally to Schubert's
  _Erlkönig_, a ghost story told in four minutes.

  Please hold your applause until the end of each group, and turn pages
  quietly during the songs.
]

#notes()
#texts-and-translations()
#bios()

#acknowledgments[
  With thanks to the Riverside Recital Series, and to everyone who helped
  make this evening possible.

  #v(1fr)
  #align(center, image("/assets/sample/riverside-logo.svg", height: 0.7in))
]
