# Hero likeness (ticket 106)

How the illustrated hero is made to look like the child's photo, what the
picture model accepts, and what it costs. Read on 2026-12-23.

## What the model accepts

`@cf/black-forest-labs/flux-2-klein-4b` on Workers AI, from Cloudflare's
[FLUX.2 klein 4B changelog](https://developers.cloudflare.com/changelog/post/2026-01-15-flux-2-klein-4b-workers-ai/)
and [model page](https://developers.cloudflare.com/workers-ai/models/flux-2-klein-4b/):

- Up to **4 input images**, named `input_image_0` to `input_image_3` in the
  multipart form.
- "All input images must be smaller than 512x512." The app keeps every
  reference at 448 px or below.
- `width` and `height` 256 to 1920; `steps` is fixed at 4; the answer is one
  base64 `image`.
- Cloudflare's own example prompt counts from zero ("take the subject of image 1
  and style it like image 0"), while Black Forest Labs' prompting guides count
  from one and say to give each image a role
  ([multi-reference prompting](https://docs.bfl.ml/guides/prompting_editing_multi_reference),
  [FLUX.2 guide](https://docs.bfl.ai/guides/prompting_guide_flux2)). The two
  disagree, so the Worker never uses numbers: it says "first reference image is
  ..., second reference image is ..." and names each by its job.
- Not found in any official page: a limit on the file size of one input, and
  the exact tile counting of an output that is not 512 by 512. The Black Forest
  Labs klein prompting guide itself could not be fetched (every mirror
  returned 404); only the pages linked here were read.

## Price (published)

[Workers AI pricing](https://developers.cloudflare.com/workers-ai/platform/pricing/):
5.37 Neurons per input 512x512 tile, 26.05 Neurons per output 512x512 tile;
10,000 free Neurons a day; Llama 4 Scout 24,545 Neurons per million input
tokens and 77,273 per million output tokens (image tokens are not described).

A 768 by 768 picture is billed either by area (2.25 tiles) or rounded up
(4 tiles); the page does not say which, so both are shown. Each reference
under 512 by 512 is one input tile.

| | Today | After this ticket |
|---|---|---|
| References per page | 1 (drawn hero) | 2 (face close-up, drawn hero) |
| One page, by area | 64 | 69 |
| One page, rounded up | 110 | 115 |
| Eight-page book, by area | 512 | 555 |
| Eight-page book, rounded up | 877 | 920 |
| The hero, once per child (and once per redraw) | 31 | 37 |
| Reading the look from the photo, once per parent request | - | about 40 (estimate) |

The added cost is 5.37 Neurons per page. Of the 10,000 free Neurons a day,
pictures alone allow about 156 pages before and 145 after (by area), or 91 and
87 (rounded up); stories are written with a separate model and use part of the
same allowance.

## What was changed and why

- The face is now seen at full size. The hero is drawn from a 384 px close-up
  of the framed face plus the whole photo (for outfit colours), in a soft
  painted storybook style with natural child proportions instead of a clay
  toy. Each page then receives the real face close-up (first) and the drawn hero
  (second), each named by its job in the prompt.
- Recommendation and default (`PageReferenceMode.faceAndDrawn`): send the real
  face with every page. It costs 5 to 8 percent more and gives the model the
  one thing the drawn hero loses most. `drawnOnly` keeps the old cost.
- The look in words (hair, eyes, skin tone, glasses, head covering, freckles)
  is read by the vision model already used, corrected by the parent, saved on
  the child and repeated in every picture request. The Worker cleans it (letters,
  digits and a little punctuation, 240 characters), quotes it as description,
  and never as an instruction.
- The hero is versioned by photo bytes, face frame, gender and words. A hero
  made before this change carries the old tag and is replaced once, by the
  first book or by the parent's approval; it is then cached again.

## Reuse for family members (ticket 107)

`lib/core/illustrations/person_reference.dart` is keyed by a person id, not by
a child. `allocateReferences` fills the four slots one person at a time, best
reference first, and the Worker accepts several references with the same role
and an optional `who` ("the grandmother"). With two references per person, two
people fit in one picture; with one reference each (face only), four fit.

## Family members in pictures (ticket 107, part 2)

### Decision: send the real face, do not draw a reference per person

Two ways were weighed for a saved person's picture reference:

| | Real face close-up, one per person (built) | One drawn reference per person first |
|---|---|---|
| Likeness | Best: the model sees the real face (the part a drawing loses most, see above). | Weaker: a drawing of a drawing; one more step where the face drifts. |
| Cost | 5.37 Neurons per person per page, nothing else. | The same 5.37 per page (a drawn reference is also one input) plus about 31 to 37 Neurons once per person, and again after every change of photo, frame or words. |
| Slots | One slot per person: with the hero's two, two people with a face; with four inputs and no hero drawing, four. | Also one slot per person, or two if the drawing and the face are both sent. |
| Stored data | Nothing new: the crop is cut from the saved photo for each request. | A drawing per person in the browser store, to remove on delete, photo change, "delete all" and to carry through a backup restore. |
| Style | The photo may pull a page toward a photographic face; the prompt asks for the book style, and the clothes come from words. | Already in the book style, and clothes fixed. |

The real face is built, because likeness is what the owner asked for and it needs no stored drawings. The
drawn route is not built; `PersonReference` and `allocateReferences` remain ready for it if the real photos
pull pictures out of style (the owner's test below decides). Because nothing is drawn or stored, there are no
drawn references to remove on delete or to restore from a backup.

### What a page sends

- The hero always comes first and keeps both references (face, then drawn hero). The people share the slots
  that are left: `4 - 2 = 2` people get a face; the rest of the people on the page are described in words
  (what the parent wrote about them, then the story's look book).
- Only the people the page's scene shows are sent. The match is made in the app (`story_cast.dart`) on whole
  words: the name, a role word ("mum", "grandma", "sister"), a plural ("sisters", "parents"). Several of one
  role: a name picks one, a plural all of them, an unnamed singular with two candidates picks nobody (a wrong
  face is worse than a description).
- Each face is tied to its person with `person` (its position in `cast`); the prompt says "a real close-up photo
  of Nana. It decides only Nana's face", names the person's role as a fixed phrase that states age and kind (a
  grown woman, an elderly man, a girl), and says never to swap, merge or average faces, never to give the hero's
  face or outfit to anyone else, and to draw every adult as an adult. With nobody else the prompt is exactly
  what it was.
- A person's words (their saved `looks`, plus the look book's clothes for the story) are cleaned like the
  hero's: letters, digits and a little punctuation, 240 characters, quoted as description only.
- Photos go only for people the parent allowed in the consent dialog (every person with a photo is listed; unticked
  means words only), and only on the run that was asked. The local id of a saved person is stored with the book on
  this device, never sent, and removed from story files on export and on import. An id that finds nobody (deleted,
  or a book from another device) leaves that person drawn from words.

### Added Neurons (published prices, 5.37 per input tile, 26.05 per output tile)

Every face crop is 384 by 384, one input tile. A 768 by 768 picture is billed by area (2.25 tiles) or rounded up
(4 tiles); both are shown. A page never carries more than four inputs, so more than two photographed people
on one page cost no more than two.

| People on the page (with photo and consent) | Inputs | One page, by area | One page, rounded up | Added per page |
|---|---|---|---|---|
| None (as today) | 2 | 69 | 115 | 0 |
| 1 | 3 | 75 | 120 | +5.4 |
| 2 | 4 | 80 | 126 | +10.7 |
| 4 (two with a face, two in words) | 4 | 80 | 126 | +10.7 |

An eight-page book, as an upper bound with the people on every page: 1 person 598 (by area) or 962 (rounded up),
2 or 4 people 641 or 1005, against 555 or 920 today. With the people on four of the eight pages: 576 or 941 for
1 person, 598 or 962 for 2 or 4. The writer also receives each person's saved words, a few tokens (under 5
Neurons a book, estimated). Of the 10,000 free Neurons a day, pictures alone allow about 125 pages with two people
on each (by area) or about 79 (rounded up), shared with the story writing.

### Test recipe for the owner (real photos, with you)

1. Settings, then Family, then People: save a grandmother and a sibling who is not a child profile, each with a
   clear front photo; use "Frame the face" if the face is small. Add a few words (for example "grey hair, round
   glasses").
2. Create a story for a child. On the adventure step the saved people and the other children appear as pictures
   with names; tap two of them. Add a plain chip (for example a second sister) with a name.
3. Allow the story. The dialog names every person whose photo goes. Try once with one person unticked.
4. When the pictures are ready, look at the pages that show each person: the face close to the photo, an adult
   drawn as an adult, no face swapped or blended with the hero's or between people, the hero's outfit only on
   the hero. Compare with and without the photo.
5. Draw one page again (Pictures, "another version") and check the person is the same.
6. Delete a person in Settings, open the older book and draw a page again: the book opens and the person is
   drawn from words.
7. Note whether the faces look too photographic: if so, the drawn-reference route above is the next step.

Not verified here: likeness on real photos and the real cost on Cloudflare; no generation was run.
