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
