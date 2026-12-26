import test from 'node:test';
import assert from 'node:assert/strict';
import {cleanLook, framing, headcount, limits, lookLines, sceneAddition, shotPlan, staging} from './scenes.mjs';

const look = {places: ['a mossy garden', 'a quiet harbour'], light: 'soft dawn', props: ['red kite', 'blue watering can'],
  people: [{who: "the hero's grandmother", looks: 'grey bun, green shawl'}, {who: 'Lina', looks: 'curly hair, yellow dress'}]};

test('every supported book starts wide, ends warm and never repeats a shot twice running', () => {
  for (const count of [6, 8, 10, 7, 12]) {
    const plan = shotPlan(count);
    assert.equal(plan.length, count);
    assert.equal(plan[0], 'wide');
    assert.equal(plan.at(-1), 'warm');
    plan.forEach((shot, i) => i && assert.notEqual(shot, plan[i - 1]));
  }
});
test('the books the app makes use every kind of shot their page needs', () => {
  for (const count of [6, 8, 10]) {
    const kinds = new Set(shotPlan(count));
    for (const kind of ['wide', 'medium', 'action', 'close', 'together']) assert.ok(kinds.has(kind), `${count} ${kind}`);
  }
});
test('everybody is counted once, unless the scene leaves the number open', () => {
  const look = {people: [{who: 'the mother', looks: 'green dress'}, {who: 'the father', looks: 'beige shirt'}]};
  assert.match(headcount(look, 'The mother, father and HERO eat dates'), /^Exactly 3 people .*the hero child, the mother, the father\. Nobody else\.$/);
  assert.match(headcount(look, 'HERO hugs the mother'), /^Exactly 2 people/);
  for (const open of ['HERO sleeps', 'The mother waves to the neighbours', 'HERO and the father in a crowd']) assert.equal(headcount(look, open), '');
  assert.equal(headcount(null, 'The mother'), '');
});
test('the framing is one short phrase and is empty for an unknown page', () => {
  assert.match(framing(2, 6), /close-up/);
  assert.match(framing(4, 6), /all faces in full view/);
  for (const [page, count] of [[-1, 6], [6, 6], [0, 1], [0.5, 6], ['1', 6], [0, undefined]]) assert.equal(framing(page, count), '');
  for (let i = 0; i < 10; i++) assert.ok(framing(i, 10).length < 120);
});
test('only valid pieces of a look book are kept, within the bounds', () => {
  const clean = cleanLook({places: ['a', 'b', 'c'], light: '', props: ['p1', 'p2', 'p3', 'p4'], people: Array(8).fill({who: 'Lina', looks: 'red'})});
  assert.equal(clean.places.length, limits.places);
  assert.equal(clean.props.length, limits.props);
  assert.equal(clean.people.length, limits.people);
  assert.deepEqual(cleanLook({places: ['  a   garden\n']}), null);
  assert.deepEqual(cleanLook({places: ['a   garden']}).places, ['a garden']);
  assert.deepEqual(cleanLook({people: [{who: 'Lina'}, {who: 'Omar', looks: 'blue cap'}, 5]}).people, [{who: 'Omar', looks: 'blue cap'}]);
});
test('a look book that is missing or malformed gives nothing, never an error', () => {
  for (const bad of [undefined, null, 'x', 7, [], {}, {places: 'x', props: {}, people: 'y'}, {places: [1], light: 5}]) assert.equal(cleanLook(bad), null);
  assert.equal(sceneAddition({look: 'x', scene: 'a garden', page: 0, pages: 6}).includes('Place'), false);
});
test('the subject and cover are kept only as short phrases in Latin letters', () => {
  assert.deepEqual(cleanLook({subject: ' a trip to the  moon ', cover: 'HERO waves a "flag"'}),
    {subject: 'a trip to the moon', cover: 'HERO waves a flag', places: [], light: '', props: [], people: []});
  for (const bad of [7, '', '12', 'x'.repeat(201), 'رحلة إلى القمر', 'the moon القمر', 'a\nb']) {
    assert.deepEqual(Object.keys(cleanLook({...look, subject: bad, cover: bad})), ['places', 'light', 'props', 'people']);
  }
  assert.doesNotMatch(lookLines(cleanLook({places: ['a bridge of stone', 'a hall to the sea']}), 'HERO runs to a boat'), /hall/);
});
test('a page gets the place and light always, the objects and people it mentions', () => {
  const lines = lookLines(cleanLook(look), 'HERO and the hero\'s grandmother fly the red kite');
  assert.match(lines, /mossy garden/);
  assert.match(lines, /soft dawn/);
  assert.match(lines, /red kite/);
  assert.match(lines, /grey bun/);
  assert.doesNotMatch(lines, /watering can|Lina|harbour/);
  assert.match(lookLines(cleanLook(look), 'the boats in the harbour'), /harbour/);
});
test('supporting people keep one look and are never dressed as the hero', () => {
  const a = lookLines(cleanLook(look), 'Lina waves');
  const b = lookLines(cleanLook(look), 'Lina laughs by the well');
  assert.match(a, /Lina \(curly hair, yellow dress\)/);
  assert.match(b, /Lina \(curly hair, yellow dress\)/);
  assert.match(a, /never in the hero's outfit/);
});
test('the added text stays small', () => {
  const full = cleanLook({places: ['x'.repeat(120)], light: 'y'.repeat(80), props: Array(3).fill('z'.repeat(60)),
    people: Array(5).fill({who: 'w'.repeat(40), looks: 'v'.repeat(160)})});
  const everything = ['x', 'y', 'z', 'w'].join(' ').repeat(1) + ' ' + 'x'.repeat(120) + ' ' + 'z'.repeat(60) + ' ' + 'w'.repeat(40);
  assert.ok(sceneAddition({look: full, scene: everything, page: 2, pages: 8}).length < 2000);
});

test('colors and substrings do not introduce extra objects or people', () => {
  const lines = lookLines(cleanLook({props:['blue cup','red pen'],people:[{who:'HERO', looks:'extra child'},{who:'Ali',looks:'blue coat'}]}),'HERO opens a blue box with Alina');
  assert.equal(lines, '');
  assert.match(staging('Mama and Baba wave'), /one adult woman.*one adult man/);
  assert.match(staging('HERO lifts a mug'), /free hand is empty/);
  assert.doesNotMatch(staging('HERO catches the ball'), /vessel/);
});
