#let template(
  is-thesis: true,
  is-master-thesis: false,
  is-bachelor-thesis: true,
  is-report: false,
  is-expose: false,
  // Language
  language: "en",
  // German
  title-de: "",
  keywords-de: none,
  abstract-de: none,
  // English
  title-en: none,
  keywords-en: none,
  abstract-en: none,
  // Basic fields
  author: "",
  faculty: "",
  study-course: "",
  supervisors: (),
  submission-date: none,
  before-content: none,
  after-content: none,
  body,
  // Content
  table-of-contents: true,
  list-of-figures: true,
  list-of-tables: true,
  listings: true,
  double-sided-printing: false,
) = {
  // Inner edge is next to the binding, which is the left edge on odd and single-sided pages.
  let inner-side() = if double-sided-printing and calc.even(here().page()) { right } else { left }
  let outer-side() = if inner-side() == left { right } else { left }

  let THESIS_HEADING_EXTRA_TOP_MARGIN = 70pt
  let PAGE_MARGIN_TOP = 37mm

  // Starts a new page. In double-sided mode it is always a right-hand (odd) page; the
  // markers around the break let is-blank-page() find the empty page it may insert.
  let chapter-break() = if double-sided-printing {
    [#metadata(none) <haw-odd-break-start>]
    pagebreak(to: "odd", weak: true)
    [#metadata(none) <haw-odd-break-end>]
  } else {
    pagebreak(weak: true)
  }

  // A page is blank if it lies between the two markers of a chapter-break(). The start
  // marker's own page counts too if the marker is at its top, i.e. nothing precedes it.
  let is-blank-page() = {
    let current-page = here().page()
    query(<haw-odd-break-start>)
      .zip(query(<haw-odd-break-end>))
      .any(((start, end)) => {
        let start-pos = start.location().position()
        let starts-before = (
          start-pos.page < current-page or (start-pos.page == current-page and start-pos.y <= PAGE_MARGIN_TOP + 2pt)
        )
        starts-before and current-page < end.location().page()
      })
  }

  let title = if language == "en" {
    if title-en != none { title-en } else if title-de != none { title-de } else { "" }
  } else {
    if title-de != none and title-de != "" { title-de } else if title-en != none { title-en } else { "" }
  }

  let keywords = if language == "en" { keywords-en } else { keywords-de }

  // Set the document's basic properties.
  set document(
    author: author,
    title: title,
    date: submission-date,
    keywords: if keywords == none { () } else { keywords },
  )
  set page(
    // Double-sided: same text width, but shifted towards the binding like the LaTeX template's twoside layout.
    margin: if double-sided-printing {
      (inside: 25.2mm, outside: 37.8mm, top: PAGE_MARGIN_TOP, bottom: 56mm)
    } else {
      (left: 31.5mm, right: 31.5mm, top: PAGE_MARGIN_TOP, bottom: 56mm)
    },
    numbering: "i",
    number-align: right,
    binding: left,
    footer: context {
      if page.numbering == none or is-blank-page() { return }
      align(outer-side(), counter(page).display())
    },
    header-ascent: 24pt,
    header: context {
      if is-blank-page() { return }
      let current-page = here().page()
      let headings-on-page = query(heading.where(level: 1)).filter(h => h.location().page() == current-page)

      if headings-on-page.len() > 0 {
        if is-thesis {
          return
        }
        if headings-on-page.first().location().position().y <= PAGE_MARGIN_TOP + 2pt {
          return
        }
      }

      let headings-before = query(selector(heading.where(level: 1)).before(here()))
      let body-start = query(<haw-body-start>)
      if body-start.len() > 0 {
        let body-start-page = body-start.first().location().page()
        if current-page >= body-start-page {
          headings-before = headings-before.filter(h => h.location().page() >= body-start-page)
        }
      }

      if headings-before.len() == 0 {
        return
      }

      let heading = headings-before.last()

      set text(size: 11.5pt)
      grid(
        rows: 2,
        gutter: 5pt,
        align(inner-side(), if heading.numbering != none {
          emph(counter(heading.func()).display(at: heading.location()) + [ ] + heading.body)
        } else {
          emph(heading.body)
        }),
        line(length: 100%, stroke: 0.7pt),
      )
    },
  )
  set par(leading: 9pt)
  set text(font: "New Computer Modern", lang: language, size: 10.85pt)
  set heading(
    numbering: "1.1",
  )

  // Table figure configuration
  show figure.where(kind: table): set figure.caption(position: top)

  // Heading Configuration
  show heading: set text(hyphenate: false)

  // Level 1 Headings
  show heading.where(level: 1): set block(
    above: if is-thesis { 25pt } else { 30pt },
    below: if is-thesis { 45pt } else { 25pt },
  )
  show heading.where(level: 1): set text(
    size: if is-thesis { 21pt } else { 18pt },
    weight: 600,
  )
  show heading.where(level: 1): it => {
    if is-thesis {
      // Like the LaTeX template (scrreprt, open=any), only front matter starts on a
      // right-hand page; chapters in the body start on the next page of either side.
      context if query(selector(<haw-body-start>).before(here())).len() > 0 {
        pagebreak(weak: true)
      } else {
        chapter-break()
      }
      v(THESIS_HEADING_EXTRA_TOP_MARGIN)
    }
    it
  }

  // Level 2 Headings
  show heading.where(level: 2): set block(above: 30pt, below: 25pt)
  show heading.where(level: 2): set text(size: if is-thesis { 14pt } else { 13pt })

  // Level 3 Headings
  show heading.where(level: 3): set block(above: 20pt, below: 15pt)
  show heading.where(level: 3): set text(size: 11pt)

  // Cover
  import "pages/cover.typ": cover_page
  cover_page(
    is-thesis: is-thesis,
    is-master-thesis: is-master-thesis,
    is-bachelor-thesis: is-bachelor-thesis,
    is-report: is-report,
    is-expose: is-expose,

    title: title,
    author: author,
    faculty: faculty,
    study-course: study-course,
    supervisors: supervisors,
    submission-date: submission-date,
    double-sided-printing: double-sided-printing,
  )

  // The abstract starts on a right-hand page, as in the LaTeX template.
  if is-thesis and double-sided-printing {
    chapter-break()
  }

  // Abstract
  import "pages/abstract.typ": abstract_page
  let page-de = (
    language: "de",
    author: author,
    title: title-de,
    keywords: keywords-de,
    abstract: abstract-de,
  )
  let page-en = (
    language: "en",
    author: author,
    title: title-en,
    keywords: keywords-en,
    abstract: abstract-en,
  )

  // Show both languages, the document language first.
  let pages = if language == "en" { (page-en, page-de) } else { (page-de, page-en) }

  // Skip a language if its abstract was not provided.
  pages
    .filter(p => p.abstract != none)
    .map(p => abstract_page(
      ..p,
      title: if p.title != none { p.title } else { title },
    ))
    .join(v(10mm))

  // Table of contents.
  if table-of-contents {
    include "pages/outline.typ"
  }

  // List of Figures, List of Tables, Listings
  import "pages/figure_list.typ": figure_list
  import "translations.typ": translations

  if list-of-figures {
    figure_list(image, translations.list-of-figures)
  }

  if list-of-tables {
    figure_list(table, translations.list-of-tables)
  }

  if listings {
    figure_list(raw, translations.listings)
  }

  // Include before-content pages
  before-content

  // Content
  {
    // Page 1 must be a right-hand page in double-sided mode
    if double-sided-printing {
      chapter-break()
    }
    // Reset page numbering and set it to numbers
    set page(numbering: "1")
    counter(page).update(1)
    [#metadata("body-start") <haw-body-start>]

    set par(justify: true)

    // Keywords are expose only, as it has no abstract page
    if is-expose and keywords != none {
      let has-keywords = (
        (type(keywords) == array and keywords.len() > 0) or (type(keywords) != array and keywords != "")
      )
      if has-keywords {
        let keywords-text = if type(keywords) == array {
          keywords.join(", ")
        } else {
          keywords
        }
        text(translations.keywords + ": " + keywords-text, weight: "bold")
        v(5mm)
      }
    }

    body

    // Include after-content pages
    after-content
  }
}
