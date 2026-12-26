// Keeps one story's scenery consistent from picture to picture while the
// framing changes on purpose. The writer returns a small "look book" with the
// story; the Worker checks and bounds it here, and every picture request
// repeats only the parts that belong to that page. The framing of each page
// is chosen in code from the page count, never by the model. A missing or
// malformed look book is dropped: a story never fails because of it.
// It also says in English what the book is about, whatever language the parent
// typed the theme in, so every picture and the cover can stay on it.

import {cleanAppearance} from "./references.mjs";

/** Bounds, matched by StoryLookBook in the app. */
export const limits = {subject: 120, cover: 200, places: 2, place: 120, light: 80, props: 3, prop: 60, people: 5, who: 40, looks: 160};

/** Tokens the writer may add to its answer for the look book. */
export const lookTokens = 480;

const plain = (value, most) => typeof value === "string" && value.length <= most && !/\p{Cc}/u.test(value) && value.trim() !== "";
const tidy = value => value.replace(/\s+/g, " ").trim();
const list = value => Array.isArray(value) ? value : [];

// A picture prompt is written in English, and words in another script end up
// painted as lettering, so such a phrase is dropped. Quotation marks go too.
const english = (value, most) => {
  if (!plain(value, most)) return "";
  const clean = cleanAppearance(value.replace(/[\u2018\u2019]/g, "'"));
  return /\p{L}/u.test(clean) && !/(?!\p{Script=Latin})\p{L}/u.test(clean) ? clean : "";
};

/**
 * What the book is about, for a picture prompt: the look book's subject, else
 * the parent's own theme when it is plain ASCII (an older book, or a writer
 * that left the subject out), else "". Untrusted words: subject matter only.
 */
export function aboutBook({look, theme = ""}) {
  if (look?.subject) return look.subject.replaceAll("HERO", "the child");
  const words = cleanAppearance(theme.replace(/[\u2018\u2019]/g, "'")).replaceAll("HERO", "the child");
  if (!/[A-Za-z]/.test(words) || /[^\x20-\x7e]/.test(words)) return "";
  return words.length <= limits.subject ? words : words.slice(0, limits.subject).replace(/\s+\S*$/, "");
}

/**
 * The checked look book, or null when [look] holds nothing usable. Items that
 * are invalid or beyond a bound are dropped one by one; nothing here throws.
 */
export function cleanLook(look) {
  if (!look || typeof look !== "object" || Array.isArray(look)) return null;
  const subject = english(look.subject, limits.subject);
  const cover = english(look.cover, limits.cover);
  const places = list(look.places).filter(p => plain(p, limits.place)).slice(0, limits.places).map(tidy);
  const light = plain(look.light, limits.light) ? tidy(look.light) : "";
  const props = list(look.props).filter(p => plain(p, limits.prop)).slice(0, limits.props).map(tidy);
  const people = list(look.people)
    .filter(p => p && typeof p === "object" && plain(p.who, limits.who) && plain(p.looks, limits.looks))
    .slice(0, limits.people).map(p => ({who: tidy(p.who), looks: tidy(p.looks)}));
  return subject || cover || places.length || light || props.length || people.length
    ? {...(subject && {subject}), ...(cover && {cover}), places, light, props, people} : null;
}

/** The writer's instructions for the look book, as prompt lines. */
export const lookInstructions = `Also return "look": {"subject":"what this book is about in 4 to 12 English words: the theme field translated, no person named","cover":"the cover picture in one English sentence of at most 25 words: HERO alone, doing the one thing this theme is about, with its one most important object, in the place where it happens","places":[1 or 2 main places, each a short English phrase],"light":"time of day and light","props":[2 or 3 recurring objects, each with its color],"people":[{"who":"how the scenes name them (for example the hero's grandmother, or a name)","looks":"hair, skin tone and clothes in a few English words"}]}. Omit HERO from people. List every companion and supporting person once in people, with clothes different from the hero's. Keep it short.`;

// Each shot suits what happens on that page (the beats in spine.mjs): the wish
// is wide, the temptation a close-up, the choice an action, and the page where
// somebody is glad shows both faces. Never the same shot twice in a row.
const shots = {
  wide: "wide establishing shot, the whole place in view with the hero's face still clear",
  medium: "medium shot, the hero from the knees up with the place behind",
  action: "dynamic action shot, the movement in the middle of the frame",
  close: "expression close-up, the hero's face large and clear, the place softly blurred behind",
  together: "medium shot of the hero and whoever else the scene names, all faces in full view, turned to one another",
  detail: "detail shot of the important object or hands, the place hinted behind",
  warm: "warm wide closing shot in soft golden light, caught mid-gesture, eyes on one another or the shared discovery"
};
const sequences = {
  6: ["wide", "medium", "close", "action", "together", "warm"],
  8: ["wide", "medium", "close", "action", "together", "detail", "together", "warm"],
  10: ["wide", "medium", "action", "close", "detail", "together", "medium", "wide", "together", "warm"]
};
const middle = ["medium", "action", "close", "detail"];

/** The shot names for a book of [count] pages: a tested table, with a cycle for other counts. */
export function shotPlan(count) {
  if (sequences[count]) return sequences[count];
  if (!Number.isInteger(count) || count < 2 || count > 40) return [];
  return ["wide", ...Array.from({length: count - 2}, (_, i) => middle[i % middle.length]), "warm"];
}

/** One short framing phrase for zero-based [page] of [count], or "" when unknown. */
export function framing(page, count) {
  const name = Number.isInteger(page) ? shotPlan(count)[page] : undefined;
  return name ? shots[name] : "";
}

// A blue cushion should never summon a blue cup.
const modifiers = new Set("neighborhood child companion hero the and with near from that this over under into beside to of in on at for by an or its his her their small large little big tiny bright dark pale light warm soft red orange yellow green blue purple pink white black brown golden gold silver gray grey".split(" "));
const words = text => text.toLowerCase().match(/[\p{L}\p{N}]+/gu) ?? [];
export function appears(label, scene) {
  const tokens = new Set(words(scene));
  return words(label).some(word => word.length > 1 && !modifiers.has(word) && tokens.has(word));
}

export function staging(scene) {
  const lines = [
    "Only the named cast. Candid action, eyes on the task instead of the viewer, one focal point, never a posed lineup.",
    "Keep hands distinct and natural. Show each named prop once unless the action explicitly needs several. Place unused objects on a surface."
  ];
  if (/\b(mama|mother|mom|mum|mummy|mommy)\b/i.test(scene)) lines.push("The mother is one adult woman.");
  if (/\b(baba|father|dad|daddy|papa)\b/i.test(scene)) lines.push("The father is one adult man.");
  if (/\b(cup|mug|teacup|bowl)\b/i.test(scene)) {
    lines.push("One vessel per person at most. Keep its rim, handle and base connected. A free hand is empty.");
  }
  return lines.join(" ");
}

/**
 * The look book lines for one page: the light and a place always, props and
 * people only when the scene mentions them. [look] is already clean.
 */
export function lookLines(look, scene) {
  if (!look) return "";
  const place = look.places.find(p => appears(p, scene)) ?? look.places[0];
  const props = look.props.filter(p => appears(p, scene));
  const people = look.people.filter(p => appears(p.who, scene));
  return [
    place && `Place, drawn the same way every time: ${place}.`,
    look.light && `Light: ${look.light}.`,
    props.length && `Recurring objects, same color and shape: ${props.join("; ")}.`,
    people.length && `Other people, never in the hero's outfit and always looking the same: ${people.map(p => `${p.who} (${p.looks})`).join("; ")}.`
  ].filter(Boolean).join(" ");
}

// Words for people a scene does not count, so the number cannot be told.
const uncounted = /\b(?:everybody|everyone|people|crowd|guests|visitors|children|kids|neighbou?rs|friends|cousins|relatives|parents|grandparents|siblings|brothers|sisters|classmates|others|class|team|passers)\b/i;

/** Who exactly is in the picture, so nobody is drawn twice; "" when the scene leaves it open. */
export function headcount(look, scene) {
  const others = (look?.people ?? []).filter(p => appears(p.who, scene)).map(p => p.who);
  if (!others.length || uncounted.test(scene)) return "";
  return `Exactly ${others.length + 1} people in the whole picture, each one time only: the hero child, ${others.join(", ")}. Nobody else.`;
}

/** What is added to one picture prompt: the framing phrase and the page's look lines. */
export function sceneAddition({look, scene, page, pages}) {
  const shot = Number.isInteger(page) && Number.isInteger(pages) ? framing(page, pages) : "";
  const book = cleanLook(look);
  return [shot && `Shot: ${shot}.`, lookLines(book, scene), headcount(book, scene)].filter(Boolean).join(" ");
}
