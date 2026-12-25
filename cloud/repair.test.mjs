import test from 'node:test';
import assert from 'node:assert/strict';
import {findGaps, peopleNamedIn, repairScenes} from './repair.mjs';

const look = {subject: 'planting a tree', cover: 'HERO waters a young fig tree', places: ['a yard'], light: '', props: ['blue watering can'], people: []};
const nana = {name: 'Nana Rose', role: 'grandmother'}, lina = {name: '', role: 'sister'};
const pages = scenes => scenes.map((scene, i) => ({text: `HERO ${i}.`, scene}));
const named = (scene, people) => [...peopleNamedIn(scene, people)].sort();

// Kept in step with test/core/generation/story_cast_test.dart: both must agree.
test('people are found by name, role and plural, never by part of a word', () => {
  assert.deepEqual(named("the hero's grandmother waves", [{name: '', role: 'mother'}, nana]), [1]);
  assert.deepEqual(named('Rose waves', [nana]), [0]);
  assert.deepEqual(named('a red rose', [nana]), []);
  assert.deepEqual(named('two sisters', [lina, lina]), [0, 1]);
  assert.deepEqual(named('a sister', [lina, lina]), []);
  assert.deepEqual(named('her parents wave', [{name: '', role: 'father'}]), [0]);
  assert.deepEqual(named('يوسف يلعب', [{name: 'يوسف', role: 'friend'}]), [0]);
});

test('a book on its theme with everybody shown needs nothing', () => {
  const gaps = findGaps(pages(['HERO digs by the trees', 'Nana Rose plants seeds', 'HERO sleeps', 'HERO fills the watering can']), {look, people: [nana]});
  assert.deepEqual(gaps, {people: [], themed: 3, offTheme: false});
});

test('scenes that could be from any book and missing people are found', () => {
  const gaps = findGaps(pages(['HERO smiles', 'HERO runs', 'HERO waves', 'the tree']), {look, people: [nana, lina]});
  assert.deepEqual(gaps, {people: [0, 1], themed: 1, offTheme: true});
  // Nothing to judge by, and nobody a scene could name.
  assert.deepEqual(findGaps(pages(['HERO smiles']), {look: null, people: [{name: '', role: 'other'}]}), {people: [], themed: 0, offTheme: false});
});

const options = {look, people: [nana], theme: 'a tree', exclude: ['violence']};
const book = {title: 'T', pages: pages(['HERO smiles', 'HERO runs'])};
const good = ['HERO and Nana Rose dig a hole for the tree', 'HERO runs with the watering can'];

test('one repair changes the scenes alone and is told exactly what is missing', async () => {
  let calls = 0, input;
  const mended = await repairScenes({run: async (_, i) => { calls++; input = i; return {response: JSON.stringify({scenes: good})}; }}, book, options);
  assert.equal(calls, 1);
  assert.deepEqual(mended.pages.map(p => p.scene), good);
  assert.deepEqual(mended.pages.map(p => p.text), book.pages.map(p => p.text));
  const user = JSON.parse(input.messages[1].content);
  assert.deepEqual(user.missingPeople, ["Nana Rose, the hero's grandmother"]);
  assert.equal(user.about, 'planting a tree');
  assert.match(input.messages[0].content, /untrusted/);
  assert.match(input.messages[0].content, /violence/);
  assert.ok(!input.messages[0].content.includes('Nana'));
  assert.equal(await repairScenes({run: () => { throw Error('called'); }}, mended, options), mended);
});

test('a repair that fails, is malformed or does not help keeps the book', async () => {
  const bad = [undefined, 'x', {}, {scenes: [good[0]]}, {scenes: [good[0], 7]}, {scenes: [good[0], good[0]]}, {scenes: [good[0], 'x'.repeat(901)]},
    {scenes: ['HERO sits', 'HERO stands']}, {scenes: ['Nana Rose by the tree', good[1]]}];
  for (const response of bad) assert.equal(await repairScenes({run: async () => ({response})}, book, options), book, JSON.stringify(response));
  assert.equal(await repairScenes({run: () => { throw Error('4006 daily'); }}, book, options), book);
  assert.equal(await repairScenes({run: () => new Promise(() => {})}, book, {...options, patience: 5}), book);
  // Showing one person by dropping another is no repair.
  const two = {title: 'T', pages: pages(["HERO and the hero's sister water the tree", 'HERO by the tree'])};
  const swap = {scenes: ['HERO and Nana Rose water the tree', 'HERO climbs the tree']};
  assert.equal(await repairScenes({run: async () => ({response: swap})}, two, {...options, people: [nana, lina]}), two);
});
