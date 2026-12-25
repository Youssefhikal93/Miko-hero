// The cover of a book: one portrait picture composed around the story, with calm
// room for a title the app typesets itself. The prompt and the request checks
// live here so the cover can change without touching the page prompts; the
// Worker only routes to `coverRequest` and `renderCover`.

import {pictureReferenceBrief, readReferences, validAppearance} from "./references.mjs";
import {aboutBook, appears, cleanLook} from "./scenes.mjs";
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
 * The picture the cover is built around, taken from the look book when there is
 * one: the theme's central moment, what the book is about, a place, one object
 * and the light. With a moment, only a place and an object it names are added,
 * so the cover never mixes in another place or a second main object (in a
 * sequel the first of each is the earlier book's). Without one it is the main
 * place and first object, or the first scene.
 */
export function coverSubject({look, scene = "", theme = ""}) {
  const book = cleanLook(look);
  const moment = (book?.cover ?? "").replaceAll("HERO", "the child").replace(/[. ]+$/, "");
  const place = moment ? book.places.find(p => appears(p, moment)) ?? ""
    : book?.places[0] || (scene ? tidy(scene).replaceAll("HERO", "the child") : "");
  const prop = (moment ? book.props.find(p => appears(p, moment)) : book?.props[0]) ?? "";
  return {moment, about: aboutBook({look: book, theme}), place, prop, light: book?.light || ""};
}

/**
 * The prompt for one cover, or null when the request is out of bounds.
 * [setting] and [islamic] are the Worker's own place and guidance sentences.
 */
export function coverPrompt({gender, appearance, references, style, theme = "", scene = "", look, filters = [], setting = () => "", islamic = ""}) {
  const {moment, about, place, prop, light} = coverSubject({look, scene, theme});
  return [
    pictureReferenceBrief({gender, appearance, references}),
    "Draw a children's book cover, not a page: a portrait picture composed as one calm, balanced poster.",
    moment ? `The moment on the cover: ${moment}.` : "",
    about && `The story is about ${about}. ${moment ? "Anyone can tell that from the picture alone." : "Show the hero in the middle of doing just that, so anyone can tell it from the picture alone."}`,
    "The hero is large, in the upper two thirds of the frame, seen from the knees up and turned toward the viewer, with the face about a quarter of the way down from the top, clear, bright and never covered. Hands and action stay at chest height, big enough to read. Place the child firmly on the ground, or on whatever solid thing the moment gives to stand or sit on, with a natural contact shadow. Never float the child above the scene. Show the hero exactly once, the only person in the picture. Preserve the exact face, age, hairstyle, outfit colors and accessories.",
    place ? `Around and behind the hero, clearly recognizable, the ${moment ? "" : "story's main "}place: ${place}.` : moment && "Around and behind the hero, clearly recognizable, the place where this happens.",
    prop && `The one main object, close to the hero and easy to see: ${prop}.`,
    light && `Light: ${light}.`,
    "One single picture fills the whole frame to all four edges: the scene's own ground continues down to the bottom edge, never a blank band, panel, frame or border. In the bottom quarter that ground is calm and simple, with no objects or faces. Nothing important touches the edges.",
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
