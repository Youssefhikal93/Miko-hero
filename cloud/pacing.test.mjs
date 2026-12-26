import test from 'node:test';
import assert from 'node:assert/strict';
import {OUTPUT_LIMIT,amounts,tokensPerWord,ageBand,neededTokens,outputBudget,pacingLines,validMood} from './pacing.mjs';

test('older children get longer sentences than toddlers',()=>{
  const words=[1,2,3,4,6,7,9,10,12,17].map(age=>ageBand(age).words);
  assert.deepEqual(words,[...words].sort((a,b)=>a-b));
  assert.ok(ageBand(2).words<ageBand(12).words);
});
test('the longest book in every language fits the output limit',()=>{
  for (const language of Object.keys(tokensPerWord)) for (const textAmount of Object.keys(amounts)) for (const age of [1,2,6,9,12,17]) {
    const need=neededTokens({age,language,count:10,textAmount});
    assert.ok(need<=OUTPUT_LIMIT,`${language} ${textAmount} ${age} needs ${need}`);
    assert.ok(outputBudget({age,language,count:10,textAmount})<=OUTPUT_LIMIT);
  }
});
test('the budget never drops below the proven size and grows with language cost',()=>{
  assert.equal(outputBudget({age:6,language:'en',count:6,textAmount:'little'}),amounts.little.tokens);
  const args={age:12,count:10,textAmount:'lots'};
  assert.ok(neededTokens({...args,language:'so'})>neededTokens({...args,language:'en'}));
});
test('moods are optional but must be known',()=>{
  assert.ok(validMood(undefined)&&validMood('calm'));
  for (const bad of [null,'','scary','constructor',1,{}]) assert.equal(validMood(bad),false);
});
test('pacing lines carry the age style and the mood, but bedtime stays restful',()=>{
  assert.match(pacingLines({age:3,mood:'cheerful'}),/Toddler[\s\S]*cheerful/);
  assert.doesNotMatch(pacingLines({age:3,mood:'cheerful',filters:['bedtime']}),/cheerful/);
  assert.doesNotMatch(pacingLines({age:8}),/mood/i);
});
