// Owner-run comparison of the picture styles: the three the app offers and the six
// under evaluation (ticket 86), drawn from the same fictional hero and the same
// scene, through the real Worker code.
//
//   CF_ACCOUNT_ID=... CF_API_TOKEN=... node tool/compare_styles.mjs [--yes] [--only paperCutout,cozy3d]
//
// It prints a Neurons estimate first and asks for confirmation (--yes skips the
// question). It calls Workers AI only after you confirm, saves the pictures and a
// page that shows them side by side in tool/out/styles/ (git-ignored), and prints
// the Neurons used. The hero is the made-up child in tool/fixtures/, never a photo.
// The pictures you keep can become the sample artwork of the styles you turn on.
import {createInterface} from "node:readline/promises";
import {mkdir, readFile, writeFile} from "node:fs/promises";
import {pathToFileURL} from "node:url";
import worker from "../cloud/worker.mjs";
import {evaluatedStyles, styleDirections} from "../cloud/styles.mjs";

/** Published Workers AI price of the picture model (checked in December 2026), see docs/HERO_LIKENESS.md. */
export const prices = {model: "@cf/black-forest-labs/flux-2-klein-4b", inputTile: 5.37, outputTile: 26.05, freeDaily: 10000};
/** The picture is 768 by 768 and the hero reference one 512 by 512 tile. */
const outputTilesByArea = 2.25, outputTilesRoundedUp = 4, inputTiles = 1;
/** The three styles the app offers, then the six under evaluation. */
export const allStyles = ["pictureBook", "watercolor", "colorful3d", ...evaluatedStyles];
/** The one scene every style draws. */
export const scene = "HERO sits under a big fig tree on a sunny afternoon, reading a picture book, with a small orange cat curled up beside, a garden path and a low stone wall behind";

/** Neurons of one picture, by area and rounded up to whole tiles (the page does not say which). */
export const perPicture = {
  byArea: inputTiles * prices.inputTile + outputTilesByArea * prices.outputTile,
  roundedUp: inputTiles * prices.inputTile + outputTilesRoundedUp * prices.outputTile
};

/** Estimate for [count] pictures. */
export function estimate(count) {
  return {count, low: Math.ceil(count * perPicture.byArea), high: Math.ceil(count * perPicture.roundedUp)};
}

const escapeHtml = value => String(value).replace(/[&<>"']/g, c => ({"&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;"}[c]));
const extensionOf = base64 => base64.startsWith("/9j/") ? "jpg" : base64.startsWith("UklGR") ? "webp" : "png";

/** One simple page showing the hero, the scene and each style's picture side by side. */
export function renderPage({results, heroFile, sceneText}) {
  const cards = results.map(r => `<figure><figcaption><strong>${escapeHtml(r.style)}</strong>${evaluatedStyles.includes(r.style) ? "" : " (offered today)"}</figcaption>${
    r.file ? `<img src="${escapeHtml(r.file)}" alt="${escapeHtml(r.style)}" width="384" height="384">` : `<p class="failed">No picture: ${escapeHtml(r.error)}</p>`
  }<details><summary>Style words</summary><p>${escapeHtml(styleDirections[r.style])}</p></details></figure>`).join("\n");
  return `<!doctype html><html lang="en"><meta charset="utf-8"><title>Picture styles, side by side</title>
<style>body{font:16px system-ui;margin:24px;background:#faf5ea;color:#2b2420}main{display:grid;grid-template-columns:repeat(auto-fill,minmax(384px,1fr));gap:16px}figure{margin:0;padding:8px;background:#fff;border-radius:12px}img{max-width:100%;height:auto;border-radius:8px}.failed{color:#a33}.ref img{width:160px;height:160px}</style>
<h1>Picture styles, side by side</h1>
<p class="ref"><img src="${escapeHtml(heroFile)}" alt="The made-up hero used for every picture"> The same made-up hero (not a real child) and the same scene for every style.</p>
<p>Scene: ${escapeHtml(sceneText)}</p>
<p>For each look ask: is the child still the same child (face, hair, skin tone), is it clearly different from the others, is it pleasant for a young child?</p>
<main>${cards}</main></html>`;
}

/** The AI binding the Worker draws with, calling Workers AI over HTTP. */
export function httpAi({accountId, token, fetchImpl = fetch}) {
  return {run: async (model, input) => {
    const form = new Response(input.multipart.body);
    const response = await fetchImpl(`https://api.cloudflare.com/client/v4/accounts/${accountId}/ai/run/${model}`, {
      method: "POST", headers: {Authorization: `Bearer ${token}`, "Content-Type": input.multipart.contentType}, body: await form.arrayBuffer()
    });
    const body = await response.json().catch(() => ({}));
    if (!response.ok || body.success === false) throw Object.assign(new Error(`HTTP ${response.status} ${JSON.stringify(body.errors ?? "")}`), {status: response.status});
    return body.result;
  }};
}

/**
 * Draws [styles] through the Worker with [ai] and writes pictures and the page to [outDir].
 * Stops at the first used-up allowance. Returns the results and the Neurons used.
 */
export async function compare({ai, outDir, styles = allStyles, heroPath = new URL("./fixtures/fictional_hero.png", import.meta.url), log = console.log}) {
  const password = "fictional-comparison-password-0123456789";
  const hero = (await readFile(heroPath)).toString("base64");
  await mkdir(outDir, {recursive: true});
  await writeFile(new URL("hero.png", outDir), Buffer.from(hero, "base64"));
  const results = [];
  let drawn = 0;
  for (const style of styles) {
    const body = JSON.stringify({style, scene, gender: "girl", references: [{role: "drawn", image: hero}], appearance: "dark curly hair, brown skin, brown eyes", theme: "", filters: []});
    const request = new Request("https://compare.test/api/picture", {method: "POST", body, headers: {
      Authorization: "Basic " + btoa("family:" + password), Origin: "https://compare.test", "Content-Type": "application/json",
      "X-Hero-Consent": "portrait-v1", "Content-Length": String(body.length)}});
    const response = await worker.fetch(request, {FAMILY_PASSWORD: password, AI: ai});
    const answer = await response.json().catch(() => ({}));
    if (response.status === 200 && typeof answer.image === "string") {
      const file = `${style}.${extensionOf(answer.image)}`;
      await writeFile(new URL(file, outDir), Buffer.from(answer.image, "base64"));
      drawn++;
      results.push({style, file});
      log(`  ${style}: saved ${file}`);
    } else {
      results.push({style, error: `${response.status} ${answer.error ?? ""}`.trim()});
      log(`  ${style}: no picture (${response.status} ${answer.error ?? ""})`);
      if (response.status === 429) break; // the daily allowance is used up; nothing more can be drawn today
    }
  }
  await writeFile(new URL("index.html", outDir), renderPage({results, heroFile: "hero.png", sceneText: scene}));
  const used = {drawn, low: Math.ceil(drawn * perPicture.byArea), high: Math.ceil(drawn * perPicture.roundedUp)};
  await writeFile(new URL("neurons.json", outDir), JSON.stringify({model: prices.model, prices, used, results}, null, 2));
  return {results, used};
}

async function main() {
  const only = process.argv.find(a => a.startsWith("--only="))?.slice(7) ?? (process.argv.includes("--only") ? process.argv[process.argv.indexOf("--only") + 1] : "");
  const styles = only ? only.split(",").map(s => s.trim()).filter(Boolean) : allStyles;
  const unknown = styles.filter(s => !allStyles.includes(s));
  if (unknown.length) { console.log(`Unknown style(s): ${unknown.join(", ")}. Nothing was called.`); process.exit(1); }
  const e = estimate(styles.length);
  console.log(`Pictures: ${e.count} (${styles.join(", ")}), one 768 by 768 picture each, from one 512 by 512 reference.`);
  console.log(`Published price: ${prices.inputTile} Neurons per input tile, ${prices.outputTile} per output tile (${prices.model}).`);
  console.log(`About ${e.low} to ${e.high} Neurons (${(e.low / prices.freeDaily * 100).toFixed(0)}% to ${(e.high / prices.freeDaily * 100).toFixed(0)}% of the ${prices.freeDaily} a day free). The page does not say whether a 768 picture counts by area or rounded up to 4 tiles, so both are shown.`);
  console.log(`The free allowance covers this run ${Math.floor(prices.freeDaily / e.high)} to ${Math.floor(prices.freeDaily / e.low)} times a day; stories and everything else use the same allowance.`);
  const accountId = process.env.CF_ACCOUNT_ID, token = process.env.CF_API_TOKEN;
  if (!accountId || !token) { console.log("Set CF_ACCOUNT_ID and CF_API_TOKEN to run. Nothing was called."); return; }
  if (!process.argv.includes("--yes")) {
    const rl = createInterface({input: process.stdin, output: process.stdout});
    const answer = await rl.question("Call Cloudflare now and use those Neurons? Type yes: ");
    rl.close();
    if (answer.trim().toLowerCase() !== "yes") { console.log("Cancelled. Nothing was called."); return; }
  }
  const outDir = new URL("./out/styles/", import.meta.url);
  const {used} = await compare({ai: httpAi({accountId, token}), outDir, styles});
  console.log(`Used: ${used.drawn} pictures = about ${used.low} to ${used.high} Neurons by the published prices (Cloudflare does not report image Neurons per call; check the dashboard for the exact figure).`);
  console.log("Open tool/out/styles/index.html to compare them side by side.");
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) await main();
