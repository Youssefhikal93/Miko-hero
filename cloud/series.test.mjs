import test from 'node:test';
import assert from 'node:assert/strict';
import {limits, validSeries, cleanSeries, seriesLines, seriesPayload, mergeLook} from './series.mjs';
import worker from './worker.mjs';

const password='synthetic-testing-secret-only';
const photo='iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';
const headers={Authorization:'Basic '+btoa('family:'+password),Origin:'https://books.test','Content-Type':'application/json','X-Hero-Consent':'portrait-v1'};
const data={photo,age:6,gender:'girl',theme:'a new hill',moral:'sharing',favorites:'',world:'',exclude:['violence'],language:'en',count:6};
const post=(payload,run)=>{
  const body=JSON.stringify(payload);
  return worker.fetch(new Request('https://books.test/api/story',{method:'POST',headers:{...headers,'Content-Length':String(body.length)},body}),{FAMILY_PASSWORD:password,AI:{run}});
};
const series={volume:2,previousTitle:'HERO and the Lantern',people:['Mira the fox'],places:['a hilltop village'],events:['HERO found a lantern'],
  look:{places:['a hilltop village'],light:'golden dusk',props:['red lantern'],people:[{who:'Mira the fox',looks:'orange fur, green scarf'}]}};

test('a missing series is fine and adds nothing',()=>{
  assert.ok(validSeries(undefined));
  assert.equal(cleanSeries(undefined),null);
  assert.equal(seriesLines(null),'');
  assert.equal(seriesPayload(null),null);
});
test('a series is bounded and checked as a whole',()=>{
  assert.ok(validSeries(series));
  assert.ok(validSeries({volume:limits.volume}));
  for (const bad of [null,[],'x',7,{},{volume:1},{volume:limits.volume+1},{volume:2.5},{volume:'2'},
    {volume:2,previousTitle:'t'.repeat(limits.title+1)},{volume:2,previousTitle:7},{volume:2,previousTitle:'a\nb'},
    {volume:2,people:Array(limits.people+1).fill('a')},{volume:2,people:'a'},{volume:2,people:[7]},
    {volume:2,places:['p'.repeat(limits.place+1)]},{volume:2,events:Array(limits.events+1).fill('e')},
    {volume:2,events:['e'.repeat(limits.event+1)]},{volume:2,events:['line\nbreak']},{volume:2,look:'x'},{volume:2,look:[]}]) {
    assert.equal(validSeries(bad),false,JSON.stringify(bad));
  }
});
test('clean text cannot spell the hero stand-in and a bad look is dropped',()=>{
  const clean=cleanSeries({...series,previousTitle:' HERO   and  hero ',events:['  ','HERO ran'],look:{places:[7]}});
  assert.equal(clean.previousTitle,'hero and hero');
  assert.deepEqual(clean.events,['hero ran']);
  assert.equal(clean.look,null);
});
test('the writer is told to tell a new problem, refer back lightly and that the recap is data',()=>{
  const lines=seriesLines(cleanSeries(series));
  assert.match(lines,/book 2/);
  assert.match(lines,/NEW problem/);
  assert.match(lines,/lightly/);
  assert.match(lines,/not read/);
  assert.match(lines,/untrusted/);
  assert.match(lines,/always win/);
  const payload=seriesPayload(cleanSeries(series));
  assert.equal(payload.earlierTitle,'hero and the Lantern');
  assert.deepEqual(payload.returningPeople,['Mira the fox']);
  assert.equal(payload.volume,2);
});
test('carried look entries win and the writer may only add',()=>{
  const carried={places:['a hilltop village'],light:'golden dusk',props:['red lantern'],people:[{who:'Mira the fox',looks:'orange fur, green scarf'}]};
  const written={places:['A hilltop village','a river bank','a cave'],light:'noon',props:['blue kite','red lantern','a','b'],
    people:[{who:'mira the fox',looks:'grey fur'},{who:'Tomas',looks:'blue cap'}]};
  const merged=mergeLook(carried,written);
  assert.deepEqual(merged.places,['a hilltop village','a river bank']);
  assert.equal(merged.light,'noon');
  assert.equal(mergeLook(carried,{...written,light:''}).light,'golden dusk');
  // A full earlier look book still leaves room for the new setting.
  assert.deepEqual(mergeLook({...carried,places:['a hilltop village','a mill']},written).places,['a hilltop village','a mill'].slice(0,1).concat('a river bank'));
  assert.deepEqual(merged.props,['red lantern','blue kite','a']);
  assert.deepEqual(merged.people.map(p=>[p.who,p.looks]),[['Mira the fox','orange fur, green scarf'],['Tomas','blue cap']]);
  assert.equal(mergeLook(null,written),written);
  assert.equal(mergeLook(carried,null),carried);
  assert.equal(mergeLook(null,null),null);
});
test('the subject and the cover are always the new book\'s own',async()=>{
  const old={places:['a hilltop village'],light:'dusk',props:['red lantern'],people:[],subject:'a lantern hunt',cover:'HERO lifts a lantern'};
  const clean=cleanSeries({volume:2,look:old});
  assert.deepEqual(Object.keys(clean.look),['places','light','props','people']);
  assert.equal(cleanSeries({volume:2,look:{subject:'a lantern hunt'}}).look,null);
  const fresh={places:['a windy ridge'],light:'noon',props:[],people:[],subject:'flying a kite',cover:'HERO flies a kite'};
  const merged=mergeLook(clean.look,fresh);
  assert.equal(merged.subject,'flying a kite');
  assert.equal(merged.cover,'HERO flies a kite');
  // A writer that gives no look book leaves none of the earlier book's cover behind.
  const seen=[];
  const result=await post({...data,series:{volume:2,look:old}},async (_,input)=>{
    if(input.messages.length===1) return {response:'star hat'};
    seen.push(input.messages[1].content);
    return {response:{title:'HERO',pages:Array(6).fill({scene:'flying',text:'HERO flies.'})}};
  });
  const {look}=await result.json();
  assert.equal('subject' in look||'cover' in look,false);
  assert.doesNotMatch(seen[0],/lantern hunt|lifts a lantern/);
});
test('the story route validates the series, sends it as data and returns the merged look',async()=>{
  let calls=0;
  const bad=await post({...data,series:{volume:1}},()=>calls++);
  assert.equal(bad.status,400);
  assert.equal(calls,0);
  const ok=await post({...data,series},async (_,input)=>{
    if(input.messages.length===1) return {response:'star hat'};
    assert.match(input.messages[0].content,/NEW problem/);
    const user=JSON.parse(input.messages[1].content);
    assert.equal(user.series.volume,2);
    assert.deepEqual(user.series.earlierEvents,['HERO found a lantern'.replace('HERO','hero')]);
    return {response:{title:'HERO and the Kite',pages:Array(6).fill({scene:'flying',text:'HERO flies.'}),
      look:{places:['a windy ridge'],light:'noon',props:[],people:[{who:'Mira the fox',looks:'blue fur'}]}}};
  });
  assert.equal(ok.status,200);
  const body=await ok.json();
  assert.deepEqual(body.look.places,['a hilltop village','a windy ridge']);
  assert.equal(body.look.people[0].looks,'orange fur, green scarf');
});
test('a request without a series is written as before',async()=>{
  const ok=await post(data,async (_,input)=>{
    if(input.messages.length===1) return {response:'star hat'};
    assert.doesNotMatch(input.messages[0].content,/numbered series/);
    assert.equal(JSON.parse(input.messages[1].content).series,undefined);
    return {response:{title:'HERO sings',pages:Array(6).fill({scene:'singing',text:'HERO sings.'})}};
  });
  assert.equal(ok.status,200);
});
