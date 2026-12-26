// The few words a child sees after the last page: what the hero learned, and
// one question to talk about. The prose itself never states the lesson (see
// plots.mjs), so this is the only place it is said out loud. A missing or
// malformed lesson is dropped: a story never fails because of it.

/** Bounds; StoryLesson in the app leaves room for the name in place of HERO. */
export const limits = {text: 240, question: 200};

/** Tokens the writer may add to its answer for the lesson. */
export const lessonTokens = 200;

const tidy = value => typeof value === "string" ? value.replace(/\s+/g, " ").trim() : "";
const arabic = /\p{Script=Arabic}/u;

// In the story's own script: a sentence in the wrong one would reach the child.
const usable = (value, most, language) =>
  value !== "" && value.length <= most && /\p{L}/u.test(value) && !/\p{Cc}/u.test(value)
  && arabic.test(value) === (language === "ar");

/** The checked {text, question}, or null; a bad question alone is only left out. */
export function cleanLesson(lesson, language) {
  if (!lesson || typeof lesson !== "object" || Array.isArray(lesson)) return null;
  const text = tidy(lesson.text), question = tidy(lesson.question);
  if (!usable(text, limits.text, language)) return null;
  return {text, ...(usable(question, limits.question, language) && {question})};
}

/** The writer's instructions for the lesson; [language] is its English name. */
export const lessonInstructions = language =>
  `Also return "lesson": {"text":"one warm, short sentence in ${language} that a child of this age understands: what HERO found out by making that choice, true to the moral field","question":"one simple question in ${language} the family can talk about, tied to the child's own life"}. It is shown after the last page, so the pages still never say it. No preaching, no orders, no blame.`;
