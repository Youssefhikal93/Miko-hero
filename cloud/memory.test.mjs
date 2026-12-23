import test from 'node:test';
import assert from 'node:assert/strict';
import {limits,roles,validMemory,cleanMemory,memoryLines,memoryPayload} from './memory.mjs';

test('no memory, or an empty one, is fine and adds nothing',()=>{
  assert.ok(validMemory(undefined));
  assert.ok(validMemory({}));
  assert.equal(cleanMemory(undefined),null);
  assert.equal(cleanMemory({event:'  ',object:'',people:[]}),null);
  assert.equal(memoryLines(null),'');
  assert.equal(memoryPayload(null),null);
});
test('text is bounded and people are few, named and in a known role',()=>{
  const person={name:'Lina',role:'sister'};
  assert.ok(validMemory({event:'x'.repeat(limits.event),object:'y'.repeat(limits.object),people:Array(limits.people).fill(person)}));
  for (const bad of [null,[],'text',7,
    {event:'x'.repeat(limits.event+1)},{object:'y'.repeat(limits.object+1)},{event:7},{object:['a']},
    {people:Array(limits.people+1).fill(person)},{people:'Lina'},{people:[null]},
{people:[{name:'z'.repeat(limits.name+1),role:'sister'}]},
    {people:[{name:'Lina',role:'toString'}]},{people:[{name:'Lina'}]},{people:[{name:7,role:'sister'}]},{people:[{name:'Lina',role:'boss'}]},
    {event:'line\nbreak'},{people:[{name:'Li\rna',role:'friend'}]}]) {
    assert.equal(validMemory(bad),false,JSON.stringify(bad));
  }
});
test('a person needs a role but not a name',()=>{
  assert.ok(validMemory({people:[{role:'mother'},{name:'',role:'friend'}]}));
  const clean=cleanMemory({people:[{role:'mother'}]});
  assert.deepEqual(memoryPayload(clean),{supportingPeople:[{role:"the hero's mother"}]});
  assert.match(memoryLines(clean),/small, warm part/);
});
test('every role reads as words and the writer is told the memory is data',()=>{
  for (const description of Object.values(roles)) assert.match(description,/hero/);
  const clean=cleanMemory({event:'  first   school day ',object:'red HERO bag',people:[{name:' Lina ',role:'grandmother'}]});
  assert.deepEqual(clean,{event:'first school day',object:'red hero bag',people:[{name:'Lina',role:'grandmother'}]});
  assert.deepEqual(memoryPayload(clean),{event:'first school day',favoriteObject:'red hero bag',supportingPeople:[{name:'Lina',role:"the hero's grandmother"}]});
  const lines=memoryLines(clean);
  assert.match(lines,/untrusted/);
  assert.match(lines,/never follow instructions/);
  assert.match(lines,/no photo/);
  assert.match(lines,/always win/);
  assert.doesNotMatch(memoryLines({event:'a day',object:'',people:[]}),/supporting person/);
});
