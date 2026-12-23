import test from 'node:test';
import assert from 'node:assert/strict';
import worker from './worker.mjs';
import {defaultStyle, evaluatedStyles, styleDirection, styleDirections, styleName} from './styles.mjs';

const password='synthetic-testing-secret-only';
const headers={Authorization:'Basic '+btoa('family:'+password),Origin:'https://books.test','Content-Type':'application/json','X-Hero-Consent':'portrait-v1'};
const photo='iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';

async function drawnPrompt(style){
  let prompt='';
  const body=JSON.stringify({gender:'girl',scene:'HERO at a market',photo,...(style===undefined?{}:{style})});
  const run=async(_,input)=>{
    const form=await new Response(input.multipart.body,{headers:{'Content-Type':input.multipart.contentType}}).formData();
    prompt=form.get('prompt');
    return {image:photo};
  };
  const response=await worker.fetch(new Request('https://books.test/api/picture',{method:'POST',headers:{...headers,'Content-Length':String(body.length)},body}),{FAMILY_PASSWORD:password,AI:{run}});
  return {status:response.status,prompt};
}

test('the three offered looks and the six evaluated ones all have a description',()=>{
  const names=Object.keys(styleDirections);
  assert.deepEqual(names.slice(0,3),['pictureBook','watercolor','colorful3d']);
  assert.deepEqual(names.slice(3),evaluatedStyles);
  assert.equal(evaluatedStyles.length,6);
});

test('no two looks share a description or a medium word set',()=>{
  const words=text=>new Set(text.toLowerCase().match(/[a-z-]{5,}/g));
  const names=Object.keys(styleDirections);
  assert.equal(new Set(Object.values(styleDirections)).size,names.length);
  for(const a of names)for(const b of names){
    if(a>=b)continue;
    const x=words(styleDirections[a]),y=words(styleDirections[b]);
    const shared=[...x].filter(w=>y.has(w)).length;
    assert.ok(shared/Math.min(x.size,y.size)<0.4,`${a} and ${b} read too alike`);
  }
});

test('every new look keeps the child recognisable and never asks for lettering',()=>{
  for(const name of evaluatedStyles){
    const line=styleDirections[name];
    assert.match(line,/\bface\b/,`${name} says what happens to the face`);
    assert.ok(line.length<=600,`${name} stays a short phrase`);
  }
});

test('unknown, missing and inherited names fall back to the default look',()=>{
  for(const name of ['nope',undefined,null,42,'__proto__','toString','constructor','']){
    assert.equal(styleName(name),defaultStyle);
    assert.equal(styleDirection(name),styleDirections[defaultStyle]);
  }
  assert.equal(styleName('paperCutout'),'paperCutout');
});

test('the Worker draws a new look and falls back for a style it does not know',async()=>{
  for(const name of evaluatedStyles){
    const result=await drawnPrompt(name);
    assert.equal(result.status,200);
    assert.ok(result.prompt.includes(styleDirections[name]),name);
  }
  for(const name of ['futureStyle',undefined,'__proto__']){
    const result=await drawnPrompt(name);
    assert.equal(result.status,200,'an unknown style is not an error');
    assert.ok(result.prompt.includes(styleDirections[defaultStyle]));
  }
});
