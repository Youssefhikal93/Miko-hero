# Cover art (ticket 83)

Each new cloud book gets one dedicated cover, drawn last. Read on 2026-12-23.

## What is drawn

`POST /api/cover` (`cloud/cover.mjs`) draws one portrait picture from the same
two references as the pages (the real face close-up, then the drawn hero; see
`docs/HERO_LIKENESS.md`). The prompt shows the theme's central moment: the
writer returns it once with the story, in English, as `look.cover` (the hero
alone, doing the one thing the theme is about, with its main object, where it
happens), together with `look.subject` (what the book is about). A place or prop
from the look book joins only when that moment names it. The hero is seen from
the knees up, turned to the viewer, with a large clear face about a quarter of
the way down; a waist-up portrait hid what the hero was doing. The bottom
quarter stays calm and lettering is forbidden.

When a book has no moment, the cover says what the story is about (the subject,
else the theme when it is plain ASCII, because words in another script end up
painted as letters) and uses the main place and first prop, or the first scene.
A sequel never inherits the earlier
book's subject or moment. The app typesets the title itself: over a scrim on
the shelf, under the picture in the PDF.

## Size and why

`@cf/black-forest-labs/flux-2-klein-4b` accepts 256 to 1920 pixels a side
(Cloudflare model page, cited in `docs/HERO_LIKENESS.md`). The cover is
**512 by 768** (2:3 portrait):

- one output tile is 512 by 512, so this is 1.5 tiles by area and exactly two
  whole tiles if the page rounds up: the cheapest portrait with no rounding
  doubt about the width;
- on the shelf a 3:4 compact cover shows 89 percent of it, and a wide tile is
  aimed at the face, not the middle;
- in the PDF it is printed 267 by 400 points (about 123 dpi), as sharp as a
  768 pixel page across its own sheet.

## Neurons per book (published prices)

5.37 Neurons per input 512x512 tile, 26.05 per output tile, two references
(10.74 in):

| | By area | Rounded up |
|---|---|---|
| Cover | 26.05 x 1.5 + 10.74 = **49.8** | 26.05 x 2 + 10.74 = **62.8** |
| Eight-page book before (ticket 106) | 555 | 920 |
| Eight-page book with its cover | 605 | 983 |

About 9 percent (by area) or 7 percent (rounded up) more per book. A redraw of
a cover costs the same. The 10,000 free Neurons a day allow about 165 covers
alone; stories use the same allowance.

## Behaviour

- A failed, refused, out-of-allowance or full-storage cover never fails the
  book; the shelf, reader and PDF fall back to the first picture, then to the
  bundled art. Only the parent stopping the run stops it.
- A resumed book draws only what is missing, the cover included. Progress counts
  the cover as one more picture ("8 of 9").
- The parent can draw or redraw the cover in the pictures sheet; the current one
  stays until the new one is accepted. Nothing is drawn by itself for older
  books.
- It is stored under its own key (`StoryContent.coverId`), deleted with the
  story and a dropped draft, carried by backups and story files (renamed with
  the pages on import) and kept through edits, versions and re-homing.
- `AppTheme.coverShade` went from 45 to 55 percent black: a pure white picture
  now keeps 4.5:1 for the white title with no scrim at all.
