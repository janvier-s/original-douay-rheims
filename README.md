# Original Douay-Rheims Bible: JSON, USFM, and Reading Editions

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25656891.svg)](https://doi.org/10.5281/zenodo.25656891)

The complete text of the Original Douay-Rheims Bible (New Testament 1582, Old Testament 1609-1610) in structured JSON, USFM 3, and ready-to-read e-book and document formats, with marginal notes, cross-references, extended annotations, and prefatory matter.

This is the original historic translation from the Latin Vulgate by the English College at Rheims and Douai, predating the 18th-century Challoner revision, verified against the original printed volumes and cross-checked with the live [Wikisource 1:1 transcription](https://en.wikisource.org/wiki/Bible_(Douay-Rheims_Original)) (3,062 pages across all three volumes, open for community proofreading).

It comes in two spellings of the same text:

- **Modern spelling** (top-level folders): the 1582/1609-1610 wording with spelling modernised ("the Spirit of God moved over the waters").
- **Original spelling** (`original-spelling/`): the spelling of the printed volumes, with long s (`ſ`), `u`/`v` and `i`/`j` as printed, `vv` where the print sets it, and macrons ("the Spirite of God moued ouer the waters").

**License:** [CC0 1.0 Universal](LICENSE). Public domain. Use freely, no attribution required.

---

## Read, proofread, and explore

- **Web reader (original & modern spelling):** [thedouayrheims.com](https://thedouayrheims.com)
- **Wikisource 1:1 edition (all 3 volumes, open for proofreading):** [Bible (Douay-Rheims Original)](https://en.wikisource.org/wiki/Bible_(Douay-Rheims_Original))
  - [Index:1609 Doway Old Testament.pdf](https://en.wikisource.org/wiki/Index:1609_Doway_Old_Testament.pdf) (Vol. 1: Genesis to Job)
  - [Index:1610 Douai Old Testament.pdf](https://en.wikisource.org/wiki/Index:1610_Douai_Old_Testament.pdf) (Vol. 2: Psalms to 2 Machabees & Apocrypha)
  - [Index:1582 Rhemes New Testament.pdf](https://en.wikisource.org/wiki/Index:1582_Rhemes_New_Testament.pdf) (Vol. 3: Matthew to Apocalypse)
- **TEI XML editions:** [original-douay-rheims-ot](https://github.com/janvier-s/original-douay-rheims-ot) (`A11777.xml`) · [original-douay-rheims-nt](https://github.com/janvier-s/original-douay-rheims-nt) (`A16049.xml`)
- **Website & pipeline source:** [janvier-s/douayrheimsbible](https://github.com/janvier-s/douayrheimsbible)

---

## Contents

| Path | Description |
|------|-------------|
| `bible/tagged/` | Bible text with all original markup (`<sc>`, `<i>`, `<na>`, `<mn>`, `<cr>`): 76 books, 37,155 verses. **Canonical.** |
| `bible/raw/` | Bible text as plain prose, with all markup and markers stripped |
| `annotations/` | Chapter-level annotation sidecars (commentary, extended notes): 1,517 annotations in 397 files |
| `usfm/` | USFM 3 files, one per book, with footnotes and cross-references |
| `usfm-study/` | The same, plus the annotations as `\ef` study notes |
| *(release assets)* | Reading editions as EPUB, OSIS, DOCX, and HTML (verse-only and study, in verse and paragraph layouts, in both spellings) |
| *(release assets)* | Verse-only data: scripture text alone in JSON, USFM, Markdown, plain text, CSV, and SQLite (with FTS5), in both spellings |
| `index/lemmas/` | Where each annotation's catchword sits in the verse it annotates |
| `reference/ot/` | Old Testament front and back matter (preface, tables, glossary, particular table, errata) |
| `reference/nt/` | New Testament front and back matter (preface, tables, explication of words, errata) |
| `manifest.json` | Schema version, source commit, and counts for every part of the bundle |
| `original-spelling/` | The same `bible/`, `annotations/`, `usfm/`, `usfm-study/`, and `index/` trees plus `manifest.json` in original 1582/1609-1610 spelling |

The JSON trees are canonical and lossless. The USFM trees are a projection into a format that cannot express the whole 1582/1610 apparatus; [SCHEMA.md](SCHEMA.md) documents every detail and count.

---

## Bible JSON format

Each file in `bible/tagged/` and `bible/raw/` represents one book.

```json
{
  "book": "genesis",
  "book_title": "The Book of Genesis",
  "short_title": "Genesis",
  "chapters": [
    {
      "chapter": 1,
      "verses": [
        {
          "verse": 6,
          "text": "God also said: Be a firmament made amidst the waters.",
          "notes": [
            { "label": "a", "text": "The firmament is all the space from the earth..." }
          ]
        }
      ]
    }
  ]
}
```

### Markup tags (`bible/tagged/` only)

| Tag | Meaning |
|-----|---------|
| `<sc>Word</sc>` | Small caps for proper nouns and significant passages |
| `<i>word</i>` | Italic for words supplied by the translators, absent from the Latin |

`bible/raw/` strips all tags. `bible/tagged/` preserves everything including footnote anchors (`<na>`), marginal note numbers (`<mn>`), and cross-reference markers (`<cr>`). Note content is always in the verse's `notes[]` array regardless of version.

---

## Annotations format

Files in `annotations/{book}/{chapter}.json` contain verse-level commentary and extended notes. Chapters without annotations have no file.

```json
{
  "chapter": 1,
  "annotations": [
    {
      "verse": 1,
      "part": 1,
      "title": "In the beginning.",
      "text": "Commentary text.",
      "notes": [
        { "marker": "a", "text": "Sub-note text." }
      ]
    }
  ]
}
```

`part` distinguishes several annotations on the same verse. `title` is the catchword: the phrase from the verse the annotation comments on.

---

## USFM format

Files in `usfm/` and `usfm-study/` follow the Unified Standard Format Markers (USFM 3) spec. They are named `<NN>-<CODE>.usfm`, where `NN` is the book's position in the ODR canon (01-76) rather than its Paratext number, so the files sort in the order the ODR prints them. The Paratext number is in `manifest.json`.

| ODR tag | USFM marker |
|---------|-------------|
| `<sc>Word</sc>` | `\sc Word\sc*` |
| `<i>word</i>` | `\it word\it*` |

A character marker opened inside a note takes the `\+` prefix on both forms (`\+it word\+it*`), as does one opened inside another marker. Footnotes are embedded inline using `\f <label> \fr {ch}.{v} \ft {text}\f*`, and cross-references using `\x - \xt {text}\x*`.

---

## Books included

76 books: the 73 of the Catholic canon, including the deuterocanonical books (Tobias, Judith, 1 & 2 Machabees, Wisdom, Ecclesiasticus, Baruch), plus the three printed in the 1610 appendix: 3 Esdras, 4 Esdras, and the Prayer of Manasses.

The ODR follows Vulgate numbering: 1 and 2 Esdras are Ezra and Nehemias (`EZR`, `NEH`), and 3 and 4 Esdras are the apocryphal books (`1ES`, `2ES`). See [SCHEMA.md](SCHEMA.md) for the full table.

---

## Original spelling

`original-spelling/` has the same layout and formats as the top level, in the spelling of the 1582 New Testament and 1609-1610 Old Testament:

- Long s (`ſ`) wherever the print sets it (including medial `ſ` and scan-verified `ſh`/`sh` distinctions); final `s` is round.
- `u` and `v`, and `i` and `j`, as printed ("vs", "ouer", "Iohn").
- `vv` where the print sets double-v, otherwise `w`.
- Original macrons, ligatures (`æ`, `œ`), and print readings verified against page scans and EEBO-TCP XML.

Each original-spelling book file has a top-level `"spelling": "original"` field. To search or compare across both spellings, NFKD normalisation folds `ſ` to `s`.

The reference documents (`reference/ot/` and `reference/nt/`) exist in modern spelling only and are shared by both study editions; full original-spelling front and back matter is transcribed on Wikisource.

---

## Release assets

Every release is also archived on [Zenodo](https://doi.org/10.5281/zenodo.25656891) as a snapshot of this repository, with a short [preview PDF](original-douay-rheims-preview.pdf) showing what the data looks like. The assets below are on GitHub only.

GitHub releases reach Zenodo automatically. To put the preview on the new Zenodo version, run `ZENODO_TOKEN=... python3 preview/attach_to_zenodo.py`: it rebuilds the PDF from the current text (with [Typst](https://typst.app)) and attaches it.

Every [GitHub Release](https://github.com/janvier-s/original-douay-rheims/releases) ships 80 assets (40 in modern spelling and 40 in original spelling, prefixed `original-douay-rheims-original-spelling-`):

### Verse-only data (8 files per spelling)

Scripture text with no footnotes, annotations, cross-references, markers, chapter summaries, or introductions:

| Release asset | Contents |
|---------------|----------|
| `original-douay-rheims-verse-only-json.zip` | Per-book `<book>.json` files plus whole-Bible `original-douay-rheims.json` |
| `original-douay-rheims-verse-only-usfm.zip` | USFM 3, one file per book (`\c`, `\p`, `\v`, `\it`, `\sc`) |
| `original-douay-rheims-verse-only-markdown.zip` | One `.md` per book, bold verse numbers, italics kept |
| `original-douay-rheims-verse-only-text.zip` | One `.txt` per book, wrapped at 76 columns with hanging verse numbers |
| `original-douay-rheims-verse-only.md.zip` / `.txt.zip` | Whole Bible in one file |
| `original-douay-rheims-verse-only.csv.zip` | `book,code,chapter,verse,part,text`, one row per verse |
| `original-douay-rheims-verse-only.sqlite.zip` | Tables `books` and `verses` plus FTS5 index `verses_fts` |

### Reading editions: EPUB, OSIS, DOCX, HTML (32 files per spelling)

Every combination of four choices is built (16 whole-Bible files + 16 book-by-book zips per spelling):

| Choice | Values |
|--------|--------|
| Spelling | modern, or original (`-original-spelling` in the file name) |
| Edition | `verse-only` (scripture text alone) or `study` (with full printed apparatus) |
| Layout | `verse` (one paragraph per verse) or `paragraph` (site paragraph breaks) |
| Format | `epub`, `osis`, `docx`, or `html` |

| Format | What it gives you |
|--------|-------------------|
| `epub` | EPUB 3 with navigation by testament, book, and chapter, real footnotes in the study edition, and the 1582 Rheims title page cover on whole-Bible files |
| `osis` | OSIS 2.1.1 XML (`osisID` on every book, chapter, and verse), valid against `osisCore.2.1.1.xsd` |
| `docx` | Word documents with heading styles, Word footnotes in the study edition, and a linked contents page |
| `html` | Self-contained offline HTML with collapsible contents sidebar and light/dark themes |
