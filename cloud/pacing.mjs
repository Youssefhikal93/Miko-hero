// How a story is paced for the listener: the age band, the mood, and the
// answer budget. Kept apart from the Worker so each part is tested alone and
// later prompt parts (family memories, plots, series) can sit beside it.

/** Most tokens the Worker ever asks the writer for in one answer. */
export const OUTPUT_LIMIT = 8000;

/** Names and sentence ranges match StoryTextAmount in the app. */
export const amounts = {
  little: {sentences: "2", most: 2, tokens: 3200},
  some: {sentences: "3 to 5", most: 5, tokens: 4800},
  lots: {sentences: "6 to 9", most: 9, tokens: 8000}
};

/** Tokens one word costs, by story language; Somali and Arabic cost the most. */
export const tokensPerWord = {en: 1.4, sv: 1.9, ar: 2.4, so: 2.6};

/** Moods a parent can pick; absent means the writer decides. */
export const moods = {
  calm: "Keep the mood calm and cosy: slow, soft, reassuring.",
  cheerful: "Keep the mood cheerful and bright: warm, playful, full of small joys.",
  adventurous: "Keep the mood adventurous: curious, brave and moving, with a gentle thrill that is never scary."
};

// Ages run from about 2 to 12; the validator allows 1 to 17.
const bands = [
  {upTo: 3, words: 8, style: "Toddler listener. Use short, whole sentences of at most 8 words, everyday words and one phrase that gently returns. One simple idea on each page."},
  {upTo: 6, words: 9, style: "Preschool listener. Use short sentences of at most 9 words, simple words, a clear wish and a happy turn, with a little playful dialogue."},
  {upTo: 9, words: 14, style: "Early reader. Use sentences of at most 14 words, a small problem to solve, some new words explained by the action and lively dialogue."},
  {upTo: 17, words: 20, style: "Older child. Use sentences of at most 20 words, a fuller plot with a surprise, richer vocabulary, humor and what the hero thinks and feels."}
];

/** The age band for [age]: most words in a sentence, and the style to ask for. */
export const ageBand = age => bands.find(band => age <= band.upTo) ?? bands.at(-1);

/** Most tokens an answer of [count] pages can need, with room for scenes and JSON. */
export function neededTokens({age, language, count, textAmount}) {
  const words = count * amounts[textAmount].most * ageBand(age).words;
  return Math.ceil(words * tokensPerWord[language] * 1.2 + count * 100 + 300);
}

/** The answer budget: never below the proven size, never above the limit. */
export const outputBudget = request =>
  Math.min(OUTPUT_LIMIT, Math.max(amounts[request.textAmount].tokens, neededTokens(request)));

/** Whether [mood] is acceptable; an app that sends none is fine. */
export const validMood = mood => mood === undefined || (typeof mood === "string" && Object.hasOwn(moods, mood));

/** The instructions for the listener's age and the chosen mood, as prompt lines. */
export function pacingLines({age, mood, filters = []}) {
  const lines = [ageBand(age).style];
  // A bedtime story stays restful whatever mood was picked.
  if (mood && !filters.includes("bedtime")) lines.push(moods[mood]);
  return lines.join("\n");
}
