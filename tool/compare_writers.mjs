// Owner-run comparison of the story writer: the current model and one cheaper
// free one, on the same fictional requests, through the real Worker code.
//
//   CF_ACCOUNT_ID=... CF_API_TOKEN=... node tool/compare_writers.mjs [--yes]
//
// It prints a Neurons estimate first and asks for confirmation (--yes skips the
// question). It calls Workers AI only after you confirm, writes the books to
// tool/out/ (git-ignored), and uses fictional data only.
// The picture of the hero is a stub: only the writer is compared.
import {createInterface} from "node:readline/promises";
import {mkdir, writeFile} from "node:fs/promises";
import worker from "../cloud/worker.mjs";
import {outputBudget} from "../cloud/pacing.mjs";

// Published Workers AI prices, Neurons per million tokens (checked in December 2026).
const models = {
  current: {id: "@cf/meta/llama-4-scout-17b-16e-instruct", input: 24545, output: 77273},
  cheaper: {id: "@cf/google/gemma-4-26b-a4b-it", input: 9091, output: 27273}
};
const freeDaily = 10000;
const password = "fictional-comparison-password-0123456789";
const photo = "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=";
const history = [{title: "The Blue Kite", theme: "a windy day at the park", opening: "sound", problem: "lostThing", ending: "sharedMeal"}];
const base = {photo, gender: "girl", favorites: "", world: "", exclude: ["violence"], history, seed: 1};
// Same fictional requests for both models: every language, a few lengths and amounts.
const requests = [
  {...base, age: 6, language: "en", count: 6, textAmount: "some", theme: "A picnic under the old fig tree", moral: "sharing"},
  {...base, age: 8, language: "ar", count: 8, textAmount: "some", theme: "A lantern walk before supper", moral: "kindness", mood: "calm"},
  {...base, age: 7, language: "sv", count: 6, textAmount: "little", theme: "A snowy morning at the lake", moral: "patience"},
  {...base, age: 10, language: "so", count: 10, textAmount: "lots", theme: "A market day with grandmother", moral: "honesty", memory: {event: "a market day", people: [{name: "Amina", role: "grandmother"}]}}
];

// Rough worst case: the prompt is about 1500 tokens (input) and the answer fills its whole budget.
const promptTokens = 1500;
const estimate = model => requests.reduce((sum, r) =>
  sum + (promptTokens * model.input + outputBudget(r) * model.output) / 1e6, 0);

console.log(`Requests: ${requests.length} per model (worst case, answers fill the budget).`);
for (const [name, model] of Object.entries(models)) {
  const neurons = Math.ceil(estimate(model));
  console.log(`  ${name} ${model.id}: about ${neurons} Neurons (${(neurons / freeDaily * 100).toFixed(0)}% of the ${freeDaily} a day free)`);
}
const total = Object.values(models).reduce((sum, m) => sum + estimate(m), 0);
console.log(`Both together: about ${Math.ceil(total)} Neurons. Real use is usually lower.`);
if (total > freeDaily) console.log("This is over the free daily allowance; run one model per day.");

const accountId = process.env.CF_ACCOUNT_ID, token = process.env.CF_API_TOKEN;
if (!accountId || !token) { console.log("Set CF_ACCOUNT_ID and CF_API_TOKEN to run. Nothing was called."); process.exit(0); }
if (!process.argv.includes("--yes")) {
  const rl = createInterface({input: process.stdin, output: process.stdout});
  const answer = await rl.question("Call Cloudflare now and use those Neurons? Type yes: ");
  rl.close();
  if (answer.trim().toLowerCase() !== "yes") { console.log("Cancelled. Nothing was called."); process.exit(0); }
}

async function run(model, input) {
  const response = await fetch(`https://api.cloudflare.com/client/v4/accounts/${accountId}/ai/run/${model}`, {
    method: "POST", headers: {Authorization: `Bearer ${token}`, "Content-Type": "application/json"}, body: JSON.stringify(input)
  });
  const body = await response.json();
  if (!response.ok || body.success === false) throw new Error(`HTTP ${response.status}`);
  return body.result;
}

await mkdir(new URL("./out/", import.meta.url), {recursive: true});
for (const [name, model] of Object.entries(models)) {
  const used = {input: 0, output: 0};
  const ai = {run: async (_, input) => {
    if (input.messages.length === 1) return {response: "a yellow star hat"}; // the stubbed portrait step
    const result = await run(model.id, input);
    used.input += result.usage?.prompt_tokens ?? 0;
    used.output += result.usage?.completion_tokens ?? 0;
    return result;
  }};
  const books = [];
  for (const request of requests) {
    const body = JSON.stringify(request);
    const response = await worker.fetch(new Request("https://compare.test/api/story", {method: "POST", body, headers: {
      Authorization: "Basic " + btoa("family:" + password), Origin: "https://compare.test", "Content-Type": "application/json",
      "X-Hero-Consent": "portrait-v1", "Content-Length": String(body.length)}}), {FAMILY_PASSWORD: password, AI: ai});
    books.push({language: request.language, count: request.count, status: response.status, book: await response.json()});
  }
  const neurons = Math.ceil((used.input * model.input + used.output * model.output) / 1e6);
  await writeFile(new URL(`./out/${name}.json`, import.meta.url), JSON.stringify({model: model.id, used, neurons, books}, null, 2));
  console.log(`${name}: ${used.input} input + ${used.output} output tokens = about ${neurons} Neurons. Read tool/out/${name}.json`);
}
