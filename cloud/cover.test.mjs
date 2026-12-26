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
  assert.deepEqual(coverSubject({look}), {moment: '', about: '', place: 'a mossy garden', prop: 'red kite', light: 'soft dawn'});
  assert.equal(coverSubject({scene: 'HERO on a hill'}).place, 'the child on a hill');
  assert.deepEqual(coverSubject({look: 'nonsense'}), {moment: '', about: '', place: '', prop: '', light: ''});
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
  assert.match(seen.prompt, /firmly on the ground/);
  assert.match(seen.prompt, /The story is about a kite day/);
  assert.match(seen.prompt, /a mossy garden/);
  assert.match(seen.prompt, /red kite/);
  assert.doesNotMatch(seen.prompt, /blue watering can/);
  assert.match(seen.prompt, /ground continues down to the bottom edge, never a blank band.*bottom quarter/);
  assert.match(seen.prompt, /no lettering/i);
  assert.match(seen.prompt, /first reference image is a real close-up/);
});

test('a cover request out of bounds never reaches the model', async () => {
  let calls = 0;
  const run = () => calls++;
  for (const bad of [{...request, gender: 'x'}, {...request, theme: 'x'.repeat(601)}, {...request, scene: 'x'.repeat(901)},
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
  const text = coverPrompt({gender: 'boy', style: 'watercolor', references: [{role: 'drawn', image: png}], scene: 'a harbour'});
  assert.match(text, /a harbour/);
  assert.doesNotMatch(text, /main object|story is about/);
});

const space = {subject: 'a first trip to the moon', cover: 'HERO plants a small flag beside the red rocket on the moon.',
  places: ['a cosy bedroom', 'the grey moon with craters'], light: 'starlight', props: ['blue blanket', 'red rocket'], people: []};

test('the cover moment decides: only the place and object it names join it', () => {
  assert.deepEqual(coverSubject({look: space}), {moment: 'the child plants a small flag beside the red rocket on the moon',
    about: 'a first trip to the moon', place: 'the grey moon with craters', prop: 'red rocket', light: 'starlight'});
  const text = coverPrompt({gender: 'boy', style: 'watercolor', references: [{role: 'drawn', image: png}], look: space, theme: 'القمر'});
  assert.match(text, /moment on the cover: the child plants a small flag/);
  assert.match(text, /about a first trip to the moon/);
  assert.match(text, /only person in the picture/);
  assert.doesNotMatch(text, /bedroom|blanket|HERO|\p{Script=Arabic}/u);
  const elsewhere = coverSubject({look: {...space, cover: 'HERO floats in a tin boat'}});
  assert.deepEqual([elsewhere.place, elsewhere.prop], ['', '']);
});

test('without a moment the cover uses the subject, then a plain theme, then nothing new', () => {
  const {cover, subject, ...old} = space;
  assert.equal(coverSubject({look: {...old, subject}, theme: 'x'}).about, subject);
  assert.equal(coverSubject({look: old, theme: 'HERO’s trip to space'}).about, "the child's trip to space");
  assert.equal(coverSubject({look: old, theme: 'رحلة إلى القمر'}).about, '');
  assert.equal(coverSubject({look: old, theme: 'En snöig morgon'}).about, '');
  assert.ok(coverSubject({look: old, theme: 'moon walk '.repeat(50)}).about.length <= 120);
  assert.doesNotMatch(coverSubject({look: old, theme: 'a "sign" <b>\nthat says'}).about, /["<>\n]/);
});
