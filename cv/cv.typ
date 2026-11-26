// CV layout. Content lives in cv.yaml; build with `npm run cv`.

#let cv = yaml("cv.yaml")
#let visible(entries) = entries.filter(e => not e.at("hidden", default: false))

#let muted = luma(25%)

#set document(title: cv.name + " — CV", author: cv.name, date: none)
#set page(paper: "a4", margin: (x: 2cm, top: 1.6cm, bottom: 1.4cm))
#set text(font: "Source Sans 3", size: 10.5pt, lang: "en", hyphenate: false)
#set par(leading: 0.68em, spacing: 1em)

// --- helpers ---------------------------------------------------------------

#let icon(name, size: 1em) = pdf.artifact(
  box(baseline: 0.15em, image("icons/" + name + ".svg", height: size)),
)

// "2019-01" → "01.2019", "2006" → "2006"
#let fmt-date(value) = {
  let parts = str(value).split("-")
  if parts.len() == 2 { parts.at(1) + "." + parts.at(0) } else { parts.at(0) }
}

#let period(e) = (
  fmt-date(e.start) + " – " + if "end" in e { fmt-date(e.end) } else { "Present" }
)

#let paragraphs(value) = {
  let items = if type(value) == array { value } else { (value,) }
  items.map(p => [#p]).join(parbreak())
}

#let section(title, icon-name) = heading(level: 2)[
  #icon(icon-name, size: 1.1em)#h(0.5em)#title
]

#let entry-head(left, right) = block(sticky: true, below: 0.65em, grid(
  columns: (1fr, auto),
  column-gutter: 1em,
  left, text(size: 10pt, fill: muted, right),
))

// (name, detail-or-none) pairs in a 3-column grid; kept on one page.
#let card-grid(items) = block(breakable: false, grid(
  columns: (1fr,) * 3,
  column-gutter: 1.2em,
  row-gutter: 0.9em,
  ..items.map(((name, detail)) => {
    strong(name)
    if detail != none { linebreak(); text(size: 9.5pt, detail) }
  }),
))

// --- headings ----------------------------------------------------------------

#show heading.where(level: 1): it => align(center, block(
  below: 1em,
  text(size: 22pt, weight: "bold", it.body),
))

#show heading.where(level: 2): it => block(
  width: 100%,
  above: 1.35em,
  below: 0.8em,
  inset: (bottom: 0.35em),
  stroke: (bottom: 1.5pt + black),
  text(size: 13pt, weight: "bold", it.body),
)

// --- document --------------------------------------------------------------

= #cv.name

#{
  let c = cv.contacts
  let items = (
    ("email", link("mailto:" + c.email, c.email)),
    ("telegram", link("https://t.me/" + c.telegram, "@" + c.telegram)),
    ("location", c.location),
    ("website", link(c.website)),
  )
  set text(size: 10pt)
  align(center, items
    .map(((name, body)) => [#icon(name, size: 0.95em)#h(0.35em)#body])
    .join(h(1.3em)))
}

#section("Profile", "profile")
#paragraphs(cv.profile)

#section("Professional Experience", "experience")
#for e in visible(cv.experience) {
  block(above: 1.3em, {
    entry-head([*#e.company,* _#e.role _], period(e))
    paragraphs(e.summary)
    if "highlights" in e { list(..e.highlights) }
    if "technologies" in e {
      block(above: 0.72em)[Technologies: #e.technologies.join(", ").]
    }
  })
}

#section("Education", "education")
#for e in visible(cv.education) {
  block(above: 1.3em, {
    let right = period(e)
    if "location" in e { right += "  |  " + e.location }
    entry-head(strong(e.institution), right)
    emph(e.degree)
    if "field" in e { linebreak(); e.field }
  })
}

#section("Languages", "languages")
#card-grid(cv.languages.map(l => (l.name, l.at("note", default: none))))

#section("Skills", "skills")
#card-grid(cv.skills.map(s => (s.name, s.at("details", default: none))))
