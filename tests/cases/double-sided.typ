#import "/lib/lib.typ": bachelor-thesis

#show: bachelor-thesis.with(
  language: "en",
  title-en: "Double-Sided Printing",
  abstract-en: "Checks blank pages, right-hand front matter, inner headers, outer page numbers and shifted margins.",
  author: "Alice Example",
  faculty: "Computer Science and Digital Society",
  study-course: "Bachelor of Science Informatik",
  supervisors: ("Prof. Dr. Example", "Prof. Dr. Example"),
  submission-date: datetime(year: 2026, month: 3, day: 15),
  list-of-tables: false,
  listings: false,
  double-sided-printing: true,
)

= Introduction

#lorem(300)

#figure(
  rect(width: 4cm, height: 1.5cm, stroke: 0.6pt)[Diagram],
  caption: [Sample diagram],
)

#lorem(700)

= Background

#lorem(400)
