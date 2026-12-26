import test from 'node:test';
import assert from 'node:assert/strict';
import {mkdtemp, readFile, readdir} from 'node:fs/promises';
import {tmpdir} from 'node:os';
import {join} from 'node:path';
import {pathToFileURL} from 'node:url';
import {allStyles, compare, estimate, httpAi, perPicture, prices, renderPage, scene} from './compare_styles.mjs';
import {heroPng} from './make_fictional_hero.mjs';
import {styleDirections} from '../cloud/styles.mjs';

const pixel='iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';
const quiet=()=>{};

async function outDir(){return pathToFileURL(await mkdtemp(join(tmpdir(),'styles-'))+'/');}
async function promptOf(input){
  const form=await new Response(input.multipart.body,{headers:{'Content-Type':input.multipart.contentType}}).formData();
  return {prompt:form.get('prompt'),image:form.get('input_image_0')};
}

test('the estimate comes from the published prices and covers nine styles',()=>{
  assert.equal(allStyles.length,9);
  assert.equal(new Set(allStyles).size,9);
  assert.ok(allStyles.every(name=>name in styleDirections));
  assert.ok(Math.abs(perPicture.byArea-(5.37+2.25*26.05))<1e-9);
  const e=estimate(9);
  assert.equal(e.low,Math.ceil(9*perPicture.byArea));
  assert.ok(e.high>e.low&&e.high<prices.freeDaily/5,'a full run is a small part of the day');
});

test('the hero is a bundled made-up picture, a small valid PNG',()=>{
  const png=heroPng();
  assert.deepEqual([...png.subarray(0,8)],[137,80,78,71,13,10,26,10]);
  assert.equal(png.readUInt32BE(16),512);
  assert.ok(png.length<400000);
});

test('every style draws the same scene from the same hero through the Worker',async()=>{
  const calls=[];
  const ai={run:async(model,input)=>{
    assert.equal(model,prices.model);
    calls.push(await promptOf(input));
    return {image:pixel};
  }};
  const dir=await outDir();
  const {results,used}=await compare({ai,outDir:dir,log:quiet});
  assert.equal(calls.length,9);
  assert.equal(used.drawn,9);
  assert.equal(used.low,estimate(9).low);
  assert.ok(results.every(r=>r.file));
  for(const [i,call] of calls.entries()){
    assert.ok(call.prompt.includes(scene.replace('HERO','the child')),'same scene');
    assert.ok(call.prompt.includes(styleDirections[allStyles[i]]),allStyles[i]);
    assert.equal(call.image.size,(await readFile(new URL('hero.png',dir))).length,'same hero picture');
  }
  const files=await readdir(dir);
  for(const name of ['index.html','neurons.json','hero.png',...allStyles.map(n=>n+'.png')])assert.ok(files.includes(name),name);
  const page=await readFile(new URL('index.html',dir),'utf8');
  for(const name of allStyles)assert.ok(page.includes(name+'.png'));
  assert.equal(JSON.parse(await readFile(new URL('neurons.json',dir),'utf8')).used.drawn,9);
});

test('a used-up daily allowance stops the run and the page says so',async()=>{
  let calls=0;
  const ai={run:async()=>{if(++calls===3)throw new Error('4006: daily free allocation of 10,000 neurons');return {image:pixel};}};
  const dir=await outDir();
  const {results,used}=await compare({ai,outDir:dir,log:quiet});
  assert.equal(calls,3);
  assert.equal(used.drawn,2);
  assert.match(results[2].error,/429/);
  assert.match(await readFile(new URL('index.html',dir),'utf8'),/No picture/);
});

test('the page escapes names and only compares what it is given',()=>{
  const page=renderPage({results:[{style:'<b>x</b>',file:'a.png'}],heroFile:'hero.png',sceneText:'a <scene>'});
  assert.ok(!page.includes('<b>x</b>'));
  assert.ok(page.includes('&lt;scene&gt;'));
});

test('the real service call carries the key and the form, and reports failures',async()=>{
  const seen=[];
  const fetchImpl=async(url,init)=>{
    seen.push({url,init});
    return new Response(JSON.stringify(seen.length===1?{success:true,result:{image:pixel}}:{success:false,errors:[{code:4006}]}),{status:seen.length===1?200:429});
  };
  const ai=httpAi({accountId:'acct',token:'tok',fetchImpl});
  const form=new FormData();form.set('prompt','p');
  const encoded=new Response(form);
  const input={multipart:{body:encoded.body,contentType:encoded.headers.get('content-type')}};
  assert.deepEqual(await ai.run(prices.model,input),{image:pixel});
  assert.match(seen[0].url,/accounts\/acct\/ai\/run\/@cf\/black-forest-labs\/flux-2-klein-4b$/);
  assert.equal(seen[0].init.headers.Authorization,'Bearer tok');
  assert.match(seen[0].init.headers['Content-Type'],/^multipart\/form-data; boundary=/);
  const again=new Response(form);
  await assert.rejects(ai.run(prices.model,{multipart:{body:again.body,contentType:again.headers.get('content-type')}}),e=>e.status===429);
});
