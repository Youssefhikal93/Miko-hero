import test from 'node:test';
import assert from 'node:assert/strict';
import worker from './worker.mjs';
import {coverPrompt, coverSize, coverSubject} from './cover.mjs';

const password = 'synthetic-testing-secret-only';
const headers = {Authorization: 'Basic ' + btoa('family:' + password), Origin: 'https://books.test', 'Content-Type': 'application/json', 'X-Hero-Consent': 'portrait-v1'};
const png = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';
const look = {places: ['a mossy garden'], light: 'soft dawn', props: ['red kite', 'blue watering can'], people: []};
const request = {gender: 'girl', style: 'watercolor', theme: 'a kite day', scene: 'HERO on a hill', look,
  references: [{role: 'face', image: png}, {role: 'drawn', image: png}]};
const post = (payload, run) => {
  const body = JSON.stringify(payload);
  return worker.fetch(new Request('https://books.test/api/cover', {method: 'POST', headers: {...headers, 'Content-Length': String(body.length)}, body}), {FAMILY_PASSWORD: password, AI: {run}});
};

test('the cover is a portrait inside the model limits and costs whole tiles', () => {
  assert.ok(coverSize.height > coverSize.width);
  for (const side of [coverSize.width, coverSize.height]) assert.ok(side >= 256 && side <= 1920 && side % 16 === 0);
  assert.equal(coverSize.width, 512);
});

test('the subject is the look book place and first prop, else the first scene', () => {
  assert.deepEqual(coverSubject({look}), {place: 'a mossy garden', prop: 'red kite', light: 'soft dawn'});
  assert.equal(coverSubject({scene: 'HERO on a hill'}).place, 'the child on a hill');
  assert.deepEqual(coverSubject({look: 'nonsense'}), {place: '', prop: '', light: ''});
});

test('the prompt asks for a large clear face, one place, one prop, room for a title and no lettering', async () => {
  let seen;
  const result = await post(request, async (_, input) => {
    const form = await new Response(input.multipart.body, {headers: {'Content-Type': input.multipart.contentType}}).formData();
    seen = {prompt: form.get('prompt'), width: form.get('width'), height: form.get('height'), second: form.get('input_image_1')};
    return {image: png};
  });
  assert.equal(result.status, 200);
  assert.equal(seen.width, '512');
  assert.equal(seen.height, '768');
  assert.ok(seen.second);
  assert.match(seen.prompt, /face about a quarter of the way down from the top, clear/);
  assert.match(seen.prompt, /a mossy garden/);
  assert.match(seen.prompt, /red kite/);
  assert.doesNotMatch(seen.prompt, /blue watering can/);
  assert.match(seen.prompt, /bottom quarter.*title is printed there/);
  assert.match(seen.prompt, /no lettering/i);
  assert.match(seen.prompt, /first reference image is a real close-up/);
});

test('a cover request out of bounds never reaches the model', async () => {
  let calls = 0;
  const run = () => calls++;
  for (const bad of [{...request, style: 'oil'}, {...request, gender: 'x'}, {...request, theme: 'x'.repeat(601)}, {...request, scene: 'x'.repeat(901)},
    {...request, filters: ['bad']}, {...request, references: []}, {...request, appearance: 'a'.repeat(241)}]) {
    assert.equal((await post(bad, run)).status, 400);
  }
  assert.equal(calls, 0);
});

test('a refused picture and a used-up allowance map to the same answers as pictures', async () => {
  assert.equal((await post(request, async () => ({image: 'not an image'}))).status, 502);
  const daily = await post(request, () => { throw new Error('4006: daily free allocation of 10,000 neurons'); });
  assert.equal(daily.status, 429);
  assert.deepEqual(await daily.json(), {error: 'daily'});
});

test('coverPrompt works without a look book', () => {
  const text = coverPrompt({gender: 'boy', style: 'watercolor', styles: {watercolor: 'soft'}, references: [{role: 'drawn', image: png}], scene: 'a harbour'});
  assert.match(text, /a harbour/);
  assert.doesNotMatch(text, /recurring object/);
});
