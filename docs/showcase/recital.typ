// Used by docs/screenshots.sh to make the README images. It is the sample
// recital (recitals/2027-03-12-spring-recital) cut down so pages are always
// in the same place: cover = 1, program = 2, texts start on 3.
// Paper and theme come from the command line.
#import "/lib/recital.typ": *
#show: recital.with(paper: "half-letter")

#cover(
  presenter: "Riverside Recital Series",
  logo: image("/assets/sample/riverside-logo.svg"),
  title: "Spring Song Recital",
  performers: ("jane-doe", "sam-lee"),
  date: "Friday, 12 March 2027 · 7:30 pm",
  venue: "Riverside Hall",
  background: image("/recitals/2027-03-12-spring-recital/cover.svg"),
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

#texts-and-translations()
