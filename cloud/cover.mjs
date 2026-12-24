// The cover of a book: one portrait picture composed around the story, with calm
// room for a title the app typesets itself. The prompt and the request checks
// live here so the cover can change without touching the page prompts; the
// Worker only routes to `coverRequest` and `renderCover`.

import {pictureReferenceBrief, readReferences, validAppearance} from "./references.mjs";
import {cleanLook} from "./scenes.mjs";
import {styleDirection} from "./styles.mjs";

/**
 * 512 by 768 pixels (2:3 portrait). The model accepts 256 to 1920 on a side.
 * One output tile is 512 by 512, so this is exactly 1.5 tiles by area and two
 * whole tiles rounded up: the cheapest portrait that still prints well. A
 * 2:3 cover shown on a 375 px phone card, or across A4 at about 123 dpi, is as
 * sharp as the 768 px pages are on their own sheets.
 */
export const coverSize = {width: 512, height: 768};

/** Longest story theme or first scene the prompt repeats. */
const longest = {theme: 600, scene: 900};

const plain = (value, most) => typeof value === "string" && value.length <= most;
const tidy = value => value.replace(/\s+/g, " ").trim();

/**
 * The picture the cover is built around: the story's main place, one recurring
 * object and the light, taken from the look book when there is one.
 */
export function coverSubject({look, scene = "", theme = ""}) {
  const book = cleanLook(look);
  const place = book?.places[0] || (scene ? tidy(scene).replaceAll("HERO", "the child") : "");
  const prop = book?.props[0] || "";
  return {place, prop, light: book?.light || ""};
}

/**
 * The prompt for one cover, or null when the request is out of bounds.
 * [setting] and [islamic] are the Worker's own place and guidance sentences.
 */
export function coverPrompt({gender, appearance, references, style, theme = "", scene = "", look, filters = [], setting = () => "", islamic = ""}) {
  const {place, prop, light} = coverSubject({look, scene, theme});
  return [
    pictureReferenceBrief({gender, appearance, references}),
    "Draw a children's book cover, not a page: a portrait picture composed as one calm, balanced poster.",
    "The hero is large, in the upper two thirds of the frame, framed as a waist-up portrait, with the face about a quarter of the way down from the top, clear, bright and looking toward the viewer. Place the child firmly on the ground, with a natural contact shadow. Never float the child above the scene. Show the hero exactly once. Preserve the exact face, age, hairstyle, outfit colors and accessories.",
    place && `Behind the hero, the story's main place: ${place}.`,
    prop && `One recurring object from the story sits near the hero: ${prop}.`,
    light && `Light: ${light}.`,
    "Keep the bottom quarter of the picture as calm, simple ground or soft backdrop with no objects or faces, because the book's title is printed there later. Nothing important touches the edges.",
    setting(theme),
    filters.includes("islamic") ? islamic : "",
    `Create a fresh children's book cover illustration, ${styleDirection(style)}. Gentle, fully clothed, family friendly. Absolutely no lettering, words, numbers, logos, signs or captions anywhere.`
  ].filter(Boolean).join(" ");
}

/**
 * Checks a cover request. Returns {prompt, references} or null when anything is
 * out of bounds, so the Worker answers `request` without calling the model.
 */
export function coverRequest(data, {guidance, setting}) {
  const {style, gender, photo, references, appearance, theme = "", scene = "", filters = [], look} = data;
  if (!plain(theme, longest.theme) || !plain(scene, longest.scene)
      || !Array.isArray(filters) || filters.length > 4 || !filters.every(f => typeof f === "string" && Object.hasOwn(guidance, f))
      || !["girl", "boy"].includes(gender) || !validAppearance(appearance)) return null;
  const refs = readReferences({references, photo});
  if (!refs) return null;
  return {
    references: refs,
    prompt: coverPrompt({gender, appearance, references: refs, style, theme, scene, look, filters, setting, islamic: guidance.islamic})
  };
}

/** Sends the cover request to the picture model; returns the base64 image or null. */
export async function renderCover(ai, {prompt, references}) {
  const form = new FormData();
  form.set("prompt", prompt);
  form.set("width", String(coverSize.width));
  form.set("height", String(coverSize.height));
  references.forEach(({image}, index) => {
    const bytes = Uint8Array.fromBase64 ? Uint8Array.fromBase64(image) : Uint8Array.from(atob(image), c => c.charCodeAt(0));
    form.set("input_image_" + index, new Blob([bytes], {type: "image/png"}), "reference" + index + ".png");
  });
  const encoded = new Response(form);
  const {image} = await ai.run("@cf/black-forest-labs/flux-2-klein-4b", {
    multipart: {body: encoded.body, contentType: encoded.headers.get("content-type")}
  });
  return typeof image === "string" && /^(?:\/9j\/|iVBOR|UklGR)/.test(image) ? image : null;
}
