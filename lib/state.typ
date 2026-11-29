// Document-wide state shared by the template's sections. Internal.

// The resolved settings from `recital(...)`: paper, theme, labels, ...
#let config = state("recital:config", none)
// Every piece placed in the program, in order, with its options.
#let pieces = state("recital:pieces", ())
// The composer of the `#group(...)` currently open, if any.
#let group = state("recital:group", none)
// Performer IDs named on the cover, used by `#bios()`.
#let performers = state("recital:performers", ())
