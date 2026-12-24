// Keeps one story's scenery consistent from picture to picture while the
// framing changes on purpose. The writer returns a small "look book" with the
// story; the Worker checks and bounds it here, and every picture request
// repeats only the parts that belong to that page. The framing of each page
// is chosen in code from the page count, never by the model. A missing or
// malformed look book is dropped: a story never fails because of it.

/** Bounds, matched by StoryLookBook in the app. */
export const limits = {places: 2, place: 120, light: 80, props: 3, prop: 60, people: 5, who: 40, looks: 160};

/** Tokens the writer may add to its answer for the look book. */
export const lookTokens = 400;

const plain = (value, most) => typeof value === "string" && value.length <= most && !/\p{Cc}/u.test(value) && value.trim() !== "";
const tidy = value => value.replace(/\s+/g, " ").trim();
const list = value => Array.isArray(value) ? value : [];

/**
 * The checked look book, or null when [look] holds nothing usable. Items that
 * are invalid or beyond a bound are dropped one by one; nothing here throws.
 */
export function cleanLook(look) {
  if (!look || typeof look !== "object" || Array.isArray(look)) return null;
  const places = list(look.places).filter(p => plain(p, limits.place)).slice(0, limits.places).map(tidy);
  const light = plain(look.light, limits.light) ? tidy(look.light) : "";
  const props = list(look.props).filter(p => plain(p, limits.prop)).slice(0, limits.props).map(tidy);
  const people = list(look.people)
    .filter(p => p && typeof p === "object" && plain(p.who, limits.who) && plain(p.looks, limits.looks))
    .slice(0, limits.people).map(p => ({who: tidy(p.who), looks: tidy(p.looks)}));
  return places.length || light || props.length || people.length ? {places, light, props, people} : null;
}

/** The writer's instructions for the look book, as prompt lines. */
export const lookInstructions = `Also return "look": {"places":[1 or 2 main places, each a short English phrase],"light":"time of day and light","props":[2 or 3 recurring objects, each with its color],"people":[{"who":"how the scenes name them (for example the hero's grandmother, or a name)","looks":"hair, skin tone and clothes in a few English words"}]}. Omit HERO from people. List every companion and supporting person once in people, with clothes different from the hero's. Keep it short.`;

// Wide, medium, action, expression close-up and detail shots, in an order that
// never repeats a shot twice in a row, starts wide and ends warm.
const shots = {
  wide: "wide establishing shot, the whole place in view with the hero's face still clear",
  medium: "medium shot, the hero from the knees up with the place behind",
  action: "dynamic action shot, the movement in the middle of the frame",
  close: "expression close-up, the hero's face large and clear, the place softly blurred behind",
  detail: "detail shot of the important object or hands, the place hinted behind",
  warm: "warm wide closing shot in soft golden light, caught mid-gesture, eyes on one another or the shared discovery"
};
const sequences = {
  6: ["wide", "medium", "action", "close", "detail", "warm"],
  8: ["wide", "medium", "action", "close", "detail", "action", "medium", "warm"],
  10: ["wide", "medium", "action", "close", "detail", "wide", "action", "close", "medium", "warm"]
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
const modifiers = new Set("neighborhood child companion hero the and with near from that this over under into beside their small large little big tiny bright dark pale light warm soft red orange yellow green blue purple pink white black brown golden gold silver gray grey".split(" "));
const words = text => text.toLowerCase().match(/[\p{L}\p{N}]+/gu) ?? [];
function appears(label, scene) {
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

/** What is added to one picture prompt: the framing phrase and the page's look lines. */
export function sceneAddition({look, scene, page, pages}) {
  const shot = Number.isInteger(page) && Number.isInteger(pages) ? framing(page, pages) : "";
  return [shot && `Shot: ${shot}.`, lookLines(cleanLook(look), scene)].filter(Boolean).join(" ");
}
