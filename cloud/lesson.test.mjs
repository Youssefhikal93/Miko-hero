import test from 'node:test';
import assert from 'node:assert/strict';
import {cleanLesson, limits} from './lesson.mjs';

test('a lesson keeps its sentence and question, trimmed to one line each', () => {
  assert.deepEqual(cleanLesson({text: ' HERO found out\n that waiting helps. ', question: 'When did you wait?', extra: 1}, 'en'),
    {text: 'HERO found out that waiting helps.', question: 'When did you wait?'});
  assert.deepEqual(cleanLesson({text: 'Tålamod hjälper.', question: 7}, 'sv'), {text: 'Tålamod hjälper.'});
});

test('a malformed, over-long or wrong-script lesson is dropped, never an error', () => {
  for (const bad of [undefined, null, 'x', [], {}, {question: 'Why?'}, {text: '...'}, {text: 'x'.repeat(limits.text + 1)}, {text: 'a\u0000b'}]) {
    assert.equal(cleanLesson(bad, 'en'), null);
  }
  assert.equal(cleanLesson({text: 'HERO learned to share.'}, 'ar'), null);
  assert.equal(cleanLesson({text: 'المشاركة تفرحنا.'}, 'en'), null);
  assert.deepEqual(cleanLesson({text: 'المشاركة تفرح HERO.', question: 'Why?'}, 'ar'), {text: 'المشاركة تفرح HERO.'});
});
