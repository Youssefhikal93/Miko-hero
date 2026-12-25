// Every text call goes through here: which free model writes, how it is asked
// and how its answer is read. The first model is Gemma 4 with its thinking
// switched off: left on, it spends the whole answer on notes and no story
// comes back. The second steps in when the first is down or answers nonsense.

const gemma = "@cf/google/gemma-4-26b-a4b-it";
const scout = "@cf/meta/llama-4-scout-17b-16e-instruct";

/** The writing models in the order they are tried. */
export const writers = [gemma, scout];

/** What the family's free allowance or a rate limit says; another model shares it. */
const isQuota = error => error?.status === 429
  || /daily|allocation|4006|quota|rate limit|neurons|429/i.test(String(error?.message ?? ""));

const settings = {[gemma]: {chat_template_kwargs: {enable_thinking: false}}};

// The models answer in two shapes: `response`, or the chat form with `choices`.
const answerOf = result => result?.response ?? result?.choices?.[0]?.message?.content;

/** The JSON object in an answer, with any code fence around it left out; null when there is none. */
export function readJson(answer) {
  if (typeof answer !== "string") return answer && typeof answer === "object" ? answer : null;
  const from = answer.indexOf("{"), to = answer.lastIndexOf("}");
  if (from < 0 || to < from) return null;
  try { return JSON.parse(answer.slice(from, to + 1)); } catch { return null; }
}

async function ask(ai, input, read, backup) {
  let failure;
  for (const model of backup ? writers : writers.slice(0, 1)) {
    try {
      const value = read(answerOf(await ai.run(model, {...input, ...settings[model]})));
      if (value) return value;
      failure = undefined;
    } catch (error) {
      if (isQuota(error)) throw error;
      failure = error;
    }
  }
  if (failure) throw failure;
  return null;
}

/**
 * Asks for a JSON object that [usable] accepts; null when no model gave one.
 * Set [backup] to false for an optional improvement that is not worth a second
 * call. Throws the provider's own error when the last model failed.
 */
export const writeJson = (ai, {messages, maxTokens, usable = () => true, backup = true}) =>
  ask(ai, {messages, response_format: {type: "json_object"}, max_tokens: maxTokens}, answer => {
    const value = readJson(answer);
    return value && usable(value) ? value : null;
  }, backup);

/** Asks one [question] about a PNG [picture] (base64); the trimmed answer, or null for none. */
export const describePicture = (ai, {picture, question, maxTokens}) =>
  ask(ai, {messages: [{role: "user", content: [
    {type: "image_url", image_url: {url: "data:image/png;base64," + picture}},
    {type: "text", text: question}
  ]}], max_tokens: maxTokens}, answer => typeof answer === "string" ? answer.trim() || null : null, true);
