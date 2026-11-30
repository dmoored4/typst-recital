// Used by docs/update-docs.sh: a song cycle, complete or as a selection.
//   --input cycle=full       the whole cycle
//   --input cycle=selection  only: (1, 2, 7)
// Page 1 (the program) is trimmed to its content; page 2 is a normal texts page.
#import "/lib/recital.typ": *
#show: recital.with(paper: "half-letter", page-numbers: false)

#let selection = sys.inputs.at("cycle", default: "selection") == "selection"

#set page(height: auto)
#program[
  #if selection {
    cycle("schumann-dichterliebe", only: (1, 2, 7))
  } else {
    cycle("schumann-dichterliebe")
  }
]

#set page(height: 8.5in)
#if selection { texts-and-translations() }
