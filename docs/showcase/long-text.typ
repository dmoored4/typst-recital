// Used by docs/screenshots.sh: one long song, to show the translation
// layouts and how a text continues onto the next page. Texts start on page 2.
#import "/lib/recital.typ": *
#show: recital.with(paper: "half-letter")
#program[ #song("schubert-erlkonig") ]
#texts-and-translations()
