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

// "2019-01" → "Jan 2019", "2006" → "2006"
#let fmt-date(value) = {
  let parts = str(value).split("-").map(int)
  if parts.len() == 1 { return str(parts.at(0)) }
  datetime(year: parts.at(0), month: parts.at(1), day: 1).display(
    "[month repr:short] [year]",
  )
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

// Dates sit inline after the title (not right-aligned) so text extractors
// used by ATS parsers keep each title and its dates together.
#let entry-head(left, right) = block(
  sticky: true,
  below: 0.65em,
  [#left #text(size: 10pt, fill: muted)[· #right]],
)

// 3-column grid of cells, kept on one page.
#let card-grid(cells) = block(breakable: false, grid(
  columns: (1fr,) * 3,
  column-gutter: 1.2em,
  row-gutter: 1.4em,
  ..cells,
))

// --- headings ----------------------------------------------------------------

#show heading.where(level: 1): it => align(center, block(
  below: 0.5em,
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

#if "title" in cv {
  align(center, block(below: 0.9em, text(size: 12pt, fill: muted, cv.title)))
}

#{
  let c = cv.contacts
  let items = (
    ("email", link("mailto:" + c.email, c.email)),
    ("telegram", link("https://t.me/" + c.telegram, "t.me/" + c.telegram)),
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

#section("Recent Professional Experience", "experience")
#let entry-body(e) = {
  paragraphs(e.summary)
  if "highlights" in e { list(..e.highlights) }
  if "technologies" in e {
    block(above: 0.72em)[Technologies: #e.technologies.join(", ").]
  }
}

// Overall period of a company's roles: earliest start to latest end (or open).
#let span(roles) = {
  let s = (start: roles.map(r => str(r.start)).sorted().first())
  if roles.all(r => "end" in r) {
    s.insert("end", roles.map(r => str(r.end)).sorted().last())
  }
  s
}

#let jobs = visible(cv.experience).filter(e => (
  "roles" not in e or visible(e.roles).len() > 0
))
// Spacing: paragraphs 1em < roles 1.3em < companies 1.7em.
// Entries and roles never split across pages; only grouped companies may.
#for (i, e) in jobs.enumerate() {
  block(above: if i == 0 { 1.3em } else { 1.7em }, breakable: "roles" in e, if "roles" in e {
    let roles = visible(e.roles)
    entry-head(strong(e.company), period(span(roles)))
    // Roles indented behind a thin rule so they read as one company.
    block(
      above: 0.65em,
      inset: (left: 0.9em),
      stroke: (left: 0.75pt + luma(75%)),
      for (i, r) in roles.enumerate() {
        block(above: if i == 0 { 0em } else { 1.3em }, breakable: false, {
          entry-head(emph(r.role), period(r))
          entry-body(r)
        })
      },
    )
  } else {
    entry-head([*#e.company,* _#e.role _], period(e))
    entry-body(e)
  })
}

#section("Education", "education")
#for e in visible(cv.education) {
  block(above: 1.3em, breakable: false, {
    let right = period(e)
    if "location" in e { right += " · " + e.location }
    entry-head(strong(e.institution), right)
    emph(e.degree)
    if "field" in e { linebreak(); e.field }
  })
}

#section("Languages", "languages")
#card-grid(cv.languages.map(l => {
  strong(l.name)
  if "note" in l [ – #l.note]
}))

#section("Skills", "skills")
#card-grid(cv.skills.map(s => {
  strong(s.name)
  if "details" in s { linebreak(); text(size: 9.5pt, s.details) }
}))
