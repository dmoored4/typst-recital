// The smallest useful program: a listing page and the texts.
// A4, "modern" theme, British wording (Programme, Interval).

#import "/lib/recital.typ": *

#show: recital.with(paper: "a4", theme: "modern", labels: british)

#program[
  #song("faure-apres-un-reve")
  #aria("handel-ombra-mai-fu")
  #intermission()
  #cycle("schumann-dichterliebe", only: (1, 2, 7))
  #song("schubert-erlkonig")
]

#texts-and-translations()
