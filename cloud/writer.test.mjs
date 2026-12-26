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

test("a useless answer is asked again, an outage goes straight to the second model", async () => {
  const [gemma, , scout] = writers;
  for (const [first, tried] of [[() => { throw Error("3046: Request timeout"); }, [gemma, scout]],
    ...[null, "{broken", '{"ok":false}'].map(bad => [() => chat(bad), writers])]) {
    const models = [];
    assert.deepEqual(await ask(async (model, input) => {
      models.push(model);
      if (model === writers[0]) return first();
      assert.equal(input.chat_template_kwargs, undefined);
      return {response: '{"ok":true}'};
    }), {ok: true});
    assert.deepEqual(models, tried);
  }
});

test("an answer that never ends is given up and the same model is asked again", async context => {
  context.mock.timers.enable({apis: ["setTimeout"]});
  const models = [];
  const answer = ask(async model => {
    models.push(model);
    return models.length === 1 ? new Promise(() => {}) : {response: '{"ok":true}'};
  });
  context.mock.timers.tick(60000);
  assert.deepEqual(await answer, {ok: true});
  assert.deepEqual(models, [writers[0], writers[1]]);
});

test("a shared deadline ends the waiting and leaves out a hopeless call", async () => {
  let calls = 0;
  const hangs = () => { calls++; return new Promise(() => {}); };
  const start = Date.now();
  await assert.rejects(ask(hangs, {until: start + 5050}), /slow/);
  assert.ok(Date.now() - start < 7000);
  assert.equal(calls, 1);
  assert.equal(await ask(hangs, {until: Date.now() + 100}), null);
  assert.equal(calls, 1);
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
