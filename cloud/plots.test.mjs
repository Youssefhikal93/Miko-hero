import test from 'node:test';
import assert from 'node:assert/strict';
import {kinds,choosePlot,cleanHistory,historyLimits,plotLines} from './plots.mjs';
import {OUTPUT_LIMIT,amounts,outputBudget,neededTokens,tokensPerWord} from './pacing.mjs';

test('the same seed gives the same plot, other seeds vary it',()=>{
  const a=choosePlot({age:7,seed:11});
  assert.deepEqual(a,choosePlot({age:7,seed:11}));
  const seen=new Set(Array.from({length:40},(_,seed)=>JSON.stringify(choosePlot({age:7,seed}))));
  assert.ok(seen.size>10);
});
test('kinds used lately are avoided while others exist',()=>{
  const ids=Object.keys(kinds.opening).filter(id=>kinds.opening[id].from<=8);
  const history=ids.slice(0,-1).map(opening=>({opening}));
  for (let seed=0;seed<30;seed++) assert.equal(choosePlot({age:8,history,seed}).opening,ids.at(-1));
});
test('a full history still rotates to the kind used longest ago',()=>{
  const ids=Object.keys(kinds.ending).filter(id=>kinds.ending[id].from<=8&&!kinds.ending[id].birthday);
  const history=[...ids].reverse().map(ending=>({ending}));
  assert.equal(choosePlot({age:8,history,seed:1}).ending,ids[0]);
});
test('age and calm moods limit the kinds',()=>{
  for (let seed=0;seed<40;seed++) {
    const toddler=choosePlot({age:2,seed});
    for (const group of Object.keys(toddler)) assert.ok(kinds[group][toddler[group]].from<=2);
    const calm=choosePlot({age:9,mood:'calm',seed});
    for (const group of Object.keys(calm)) assert.ok(kinds[group][calm[group]].gentle);
    const bed=choosePlot({age:9,mood:'adventurous',filters:['bedtime'],seed});
    for (const group of Object.keys(bed)) assert.ok(kinds[group][bed[group]].gentle);
  }
});
test('history is bounded, cleaned and never throws',()=>{
  assert.deepEqual(cleanHistory(undefined),[]);
  assert.deepEqual(cleanHistory('x'),[]);
  const many=Array.from({length:9},(_,i)=>({title:'T'+i,theme:'sea',opening:'sound',problem:'nope'}));
  const clean=cleanHistory(many);
  assert.equal(clean.length,historyLimits.books);
  assert.equal(clean[0].opening,'sound');
  assert.equal('problem' in clean[0],false);
  assert.deepEqual(cleanHistory([{title:'x'.repeat(81),theme:'a'}]),[]);
  assert.deepEqual(cleanHistory([{title:'a\u0000b',theme:'a'}]),[]);
  assert.deepEqual(cleanHistory([{title:'a',theme:'b',__proto__:{x:1},extra:'ignore'}]),[{title:'a',theme:'b'}]);
});
test('every plot at every age and mood reads as one prompt and keeps the answer budget',()=>{
  for (const age of [2,6,9,12]) for (const mood of [undefined,'calm','adventurous']) {
    const lines=plotLines({plot:choosePlot({age,mood,seed:2}),hasMemory:true});
    assert.match(lines,/dialogue/);
    assert.match(lines,/only colour the plan/);
  }
  for (const count of [6,8,10]) for (const textAmount of Object.keys(amounts)) for (const language of Object.keys(tokensPerWord)) for (const age of [2,6,9,12]) {
    assert.ok(neededTokens({age,language,count,textAmount})<=OUTPUT_LIMIT,`${count} ${textAmount} ${language} ${age}`);
    assert.ok(outputBudget({age,language,count,textAmount})<=OUTPUT_LIMIT);
  }
});

test('a lesson narrows the problem, whatever the age, mood or history',()=>{
  const history=[{problem:'mistake'},{problem:'waiting'}];
  for (let seed=0;seed<20;seed++) for (const age of [2,9]) for (const mood of ['calm',undefined]) {
    assert.equal(choosePlot({age,mood,history,seed,problems:['mistake']}).problem,'mistake');
    assert.equal(choosePlot({age,mood,history,seed,problems:['waiting','tooBig']}).problem==='lostThing',false);
  }
});
