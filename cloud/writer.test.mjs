import assert from "node:assert/strict";
import test from "node:test";
import {describePicture, readJson, writeJson, writers} from "./writer.mjs";

const chat = content => ({choices: [{message: {content}}]});
const ask = (run, extra) => writeJson({run}, {messages: [], maxTokens: 9, usable: v => v.ok === true, ...extra});

test("the first model writes without thinking and both answer shapes are read", async () => {
  const seen = [];
  const run = answer => async (model, input) => { seen.push([model, input]); return answer; };
  assert.deepEqual(await ask(run(chat('```json\n{"ok":true}\n```'))), {ok: true});
  assert.deepEqual(await ask(run({response: {ok: true}})), {ok: true});
  assert.equal(seen[0][0], writers[0]);
  assert.deepEqual(seen[0][1].chat_template_kwargs, {enable_thinking: false});
  assert.equal(seen[0][1].max_tokens, 9);
});

test("the second model steps in for an outage or a useless answer", async () => {
  for (const first of [() => { throw Error("3046: Request timeout"); }, () => chat(null), () => chat("{broken"), () => chat('{"ok":false}')]) {
    const models = [];
    assert.deepEqual(await ask(async (model, input) => {
      models.push(model);
      if (model === writers[0]) return first();
      assert.equal(input.chat_template_kwargs, undefined);
      return {response: '{"ok":true}'};
    }), {ok: true});
    assert.deepEqual(models, writers);
  }
});

test("a used-up allowance, an optional call and two failures do not go on", async () => {
  let calls = 0;
  await assert.rejects(ask(() => { calls++; throw Error("4006: you have used up your daily free allocation"); }), /4006/);
  assert.equal(calls, 1);
  assert.equal(await ask(async () => { calls++; return chat("no"); }, {backup: false}), null);
  assert.equal(calls, 2);
  assert.equal(await ask(async () => chat("no")), null);
  await assert.rejects(ask(() => { throw Error("down"); }), /down/);
});

test("a picture question carries the picture and gives plain text", async () => {
  let input;
  const answer = await describePicture({run: async (_, i) => { input = i; return chat(" a yellow shirt "); }}, {picture: "abc", question: "What?", maxTokens: 5});
  assert.equal(answer, "a yellow shirt");
  assert.equal(input.messages[0].content[0].image_url.url, "data:image/png;base64,abc");
  assert.equal(readJson("no braces"), null);
});
