// The backbone of a story: what the hero wants, why the lesson is hard just
// then, what the hero does about it and what good comes of it. The writer fills
// in this plan before the first page, so theme and lesson make the problem and
// the bundled plot kinds (plots.mjs) only colour it. The plan stays in the
// Worker: it is never sent to the app, and a book without one is still a book.

/**
 * What each lesson the app suggests looks like in a story, and the problems
 * that can carry it. A lesson a parent typed in other words uses the general
 * shape and any problem.
 */
const lessons = {
  patience: {
    words: /patien|\bwait|صبر|انتظار|tålamod|tålig|vänta|dulqaad|samir|sabar/iu,
    problems: ["waiting", "tooBig"],
    shape: "HERO longs for one thing that can only come later. The waiting is felt: HERO asks again, peeks, sighs. Giving in early is possible and tempting, and it would spoil something. HERO finds a good use for the waiting time, and when the moment comes it is better because of that."
  },
  sharing: {
    words: /\bshar(?:e|ing)\b|مشارك|تقاسم|\bdela\b|wadaag/iu,
    problems: ["sharing", "twoWishes"],
    shape: "HERO has something HERO really wants to keep, and somebody else needs or longs for it too. Keeping it is easy and feels less good than expected. HERO divides it or gives a part, truly has less, and gets something out of it that nobody can have alone."
  },
  courage: {
    words: /courage|brave|شجاع|\bmod(?:et|ig|igt)?\b|geesin/iu,
    problems: ["newPlace", "tooBig"],
    shape: "HERO wants to reach something but one small, everyday thing on the way feels scary. HERO first turns back or hides behind somebody. HERO takes one small step, still nervous, then another, and that opens the way."
  },
  kindness: {
    words: /kind|لطف|طيب|رحم|vänlig|snäll|naxariis/iu,
    problems: ["twoWishes", "misunderstanding", "newPlace"],
    shape: "HERO is busy with something HERO wants. Then HERO notices somebody who is sad, left out or stuck, and helping costs HERO time or a turn. HERO helps with one concrete act, and that person later makes HERO's own wish possible or better."
  },
  gratitude: {
    words: /gratitude|grateful|thank|شكر|امتنان|tacksam|mahad/iu,
    problems: ["waiting", "sharing", "lostThing"],
    shape: "HERO wants something bigger or newer and overlooks what is already there. Then HERO sees what somebody quietly did for HERO, and the hands and the work behind it. HERO gives thanks by doing something in return, and the ordinary thing becomes the best one."
  },
  honesty: {
    words: /honest|truth|صدق|أمان|ärlig|sanning|daacad|run sheeg/iu,
    problems: ["mistake"],
    shape: "HERO breaks, loses or takes something small by accident and nobody saw it. Staying silent is easy and sits heavily. HERO tells the truth in HERO's own words, and together they put it right."
  }
};
const anyLesson = "HERO wants one thing, and doing the opposite of the lesson would be the easy way to it. HERO is tempted, then does what the lesson asks, in one concrete act that costs a little. What comes of it could not have come the easy way.";

const lessonIn = moral => Object.values(lessons).find(lesson => lesson.words.test(moral));

/** The problem kinds that can carry [moral], or null when any can. */
export const problemsFor = (moral = "") => lessonIn(moral)?.problems ?? null;

/** Tokens the writer may add to its answer for the plan of [count] pages. */
export const planTokens = count => 320 + count * 45;

const beats = {
  want: "Start inside the theme, on the day itself. HERO wants one particular thing that only this theme can bring. Say what it is and why HERO wants it so much.",
  block: "It cannot happen now, or not so easily. Say why in words a child understands. HERO feels it: show how.",
  tempt: "The easy way is right there. HERO nearly takes it.",
  choose: "HERO stops and chooses what the lesson asks, and does it with HERO's own hands.",
  result: "Because of that, something good happens to somebody, seen in what they do or say.",
  arrive: "What HERO wanted comes at last, and it is better than on page 1 because of what HERO did. Let one thing from page 1 return, changed.",
  again: "It becomes hard once more. HERO nearly gives up on it.",
  help: "Somebody joins in, and they do it together. A small funny or tender moment.",
  close: "The moment is very near. Everything HERO did is ready.",
  try: "HERO's first try goes wrong in a small, funny way."
};
const orders = {
  6: ["want", "block", "tempt", "choose", "result", "arrive"],
  8: ["want", "block", "tempt", "choose", "help", "again", "result", "arrive"],
  10: ["want", "block", "try", "tempt", "choose", "help", "again", "close", "result", "arrive"]
};

/** What happens on every page of a book of [count] pages, as prompt lines. */
export const pageBeats = count => orders[count].map((beat, i) => `${i + 1}. ${beats[beat]}`).join("\n");

/** The instructions for the plan and the pages that follow it. */
export const spineLines = ({count, moral = "", short = false}) => `Plan first. Return "plan" before anything else, in English: {"wishes":["three quite different things a child could long for on such a day, not all of them food"],"want":"the one of them that makes the freshest story and tests the lesson; only the theme can bring it","hard":"why the lesson in the moral field is hard for HERO right now","act":"the one concrete thing HERO does that is the lesson","good":"what comes of it that would not have come the easy way","pages":[${count} short strings: what happens on each page, each one because of the page before]}.
Shape of a story about this lesson: ${lessonIn(moral)?.shape ?? anyLesson}
Pages:
${pageBeats(count)}
Then write the pages from the plan. Check them against it:
- Take the theme away and the story must fall apart. The theme makes the wish, the obstacle and the ending. It is spoken of in the words of the first pages, not only seen in the pictures.
- One wish, one problem, a few people. No second errand, no lost object, helper or visitor that turns up from nowhere. A person or thing is introduced in the words before it matters, and nothing is found or solved twice.
- A listener who only hears the words, without the pictures, understands who wants what, why it is hard and what changed. Each page starts from what the page before left open.
- Never name the lesson or call HERO by it (patient, kind, brave and the like), not in the title and not on any page. Show it. The title names a thing or a moment that is only in this book.
- Do not open with a knock, a mysterious sound or "one day".${short
    ? "\n- There are few words, so each sentence must carry the story: who does what, or what somebody says. No empty exclamations, no lists, no question to the listener."
    : "\n- On the page where HERO chooses, ask the listening child one simple question about what they would do, then go on."}`;
