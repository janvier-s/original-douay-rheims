// Data preview for the Zenodo record. Every sample is read from the repo files.
// Build: typst compile --root . preview/preview.typ original-douay-rheims-preview.pdf
#set document(title: "Original Douay-Rheims Bible: data preview", author: "Janvier Sabatès")
#set page(paper: "a4", margin: (x: 2cm, y: 2cm), numbering: "1 / 1")
#set text(font: "Libertinus Serif", size: 10.5pt, lang: "en")
#set par(leading: 0.6em)
#show heading.where(level: 1): set text(size: 15pt)
#show heading.where(level: 1): set block(above: 1.6em, below: 0.7em)
#show raw: set text(font: "DejaVu Sans Mono", size: 8pt)
#show raw.where(block: true): it => block(
  width: 100%, breakable: false, fill: luma(246), stroke: 0.5pt + luma(210), inset: 8pt, radius: 3pt, it,
)
#show link: set text(fill: rgb("#1a4f8b"))

#let old = "/original-spelling"
#let path(p) = text(size: 9pt, fill: luma(90), raw(p))
#let file(p) = block(sticky: true, path(p))
#let manifest = json("/manifest.json")
#let n(key) = {
  let s = str(manifest.counts.at(key))
  if s.len() > 3 { s.slice(0, -3) + "," + s.slice(-3) } else { s }
}
#let verses(root, book, chapter, count) = (
  json(root + "/bible/raw/" + book + ".json").chapters.at(chapter - 1).verses.slice(0, count)
)
#let plain(s) = (
  s.replace(regex("<(mn|na|cr)>.*?</(mn|na|cr)>"), "").replace(regex("</?[a-z]+>"), "")
    .replace(regex("\s+"), " ").trim()
)
#let excerpt(s, size) = {
  let words = plain(s).split(" ")
  if words.len() > size { words.slice(0, size).join(" ") + " [...]" } else { words.join(" ") }
}
#let parallel(book, chapter, count) = table(
  columns: (auto, 1fr, 1fr),
  stroke: none,
  inset: (x: 5pt, y: 4pt),
  table.header([], [*Modern spelling*], [*Original spelling*]),
  table.hline(stroke: 0.5pt),
  ..verses("", book, chapter, count).zip(verses(old, book, chapter, count))
    .map(((a, b)) => (text(size: 8pt, str(a.verse)), a.text, b.text)).flatten(),
)
#let usfm(p, count) = {
  let lines = read(p).split("\n")
  let start = lines.position(l => l.trim() == "\\c 1")
  raw(block: true, lines.slice(start).filter(l => l.starts-with("\\c 1") or l.starts-with("\\v")).slice(0, count + 1).join("\n"))
}

#text(size: 20pt, weight: "bold")[The Original Douay-Rheims Bible]
#v(-0.6em)
#text(size: 12pt)[Data preview: New Testament 1582, Old Testament 1609-1610]

This document shows what the dataset looks like. The full dataset has #n("books") books, #n("verses") verses and #n("annotations") annotations, each in modern and in original spelling, as JSON and USFM 3.

= The text in two spellings

Genesis 1 #h(1fr) #path("bible/raw/genesis.json")
#parallel("genesis", 1, 6)

John 1 #h(1fr) #path("bible/raw/john.json")
#parallel("john", 1, 5)

= JSON: one verse with its markup, cross-references and notes

Genesis 1:6. `<cr>` and `<na>` mark where the printed cross-reference and note stand in the verse.

#let gen6(root) = json(root + "/bible/tagged/genesis.json").chapters.at(0).verses.at(5)
#file("bible/tagged/genesis.json")
#raw(block: true, lang: "json", json.encode(gen6("")))
#file("original-spelling/bible/tagged/genesis.json")
#raw(block: true, lang: "json", json.encode(gen6(old)))

= Annotations

The long commentary printed after a chapter is stored per chapter and linked to its verse. Opening of the first annotation on John 1:

#file("annotations/john/001.json")
#let note(root, label) = {
  let a = json(root + "/annotations/john/001.json").annotations.at(0)
  block(inset: (left: 10pt), stroke: (left: 1.5pt + luma(200)))[
    #text(size: 9pt, fill: luma(90), label) \
    *#a.verse. #plain(a.title)* #excerpt(a.text, 75)
  ]
}
#note("", "Modern spelling")
#note(old, "Original spelling")

= USFM 3

The same text for Bible software (Paratext and similar), with notes as `\f` and cross-references as `\x`.

#file("usfm/01-GEN.usfm")
#usfm("/usfm/01-GEN.usfm", 6)
#file("original-spelling/usfm/01-GEN.usfm")
#usfm(old + "/usfm/01-GEN.usfm", 3)

= Where to get it

- *This Zenodo record:* the zip holds the whole repository (JSON, USFM, annotations, front and back matter, `README.md`, `SCHEMA.md`).
- *Ready-made EPUB, DOCX, HTML, OSIS, Markdown, plain text, CSV and SQLite:* #link("https://github.com/janvier-s/original-douay-rheims/releases")[GitHub releases].
- *Read online:* #link("https://thedouayrheims.com")[thedouayrheims.com].

License: CC0 1.0, public domain.
