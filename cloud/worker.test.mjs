import test from 'node:test';
import assert from 'node:assert/strict';
import worker from './worker.mjs';

const password='synthetic-testing-secret-only';
const headers={Authorization:'Basic '+btoa('family:'+password),Origin:'https://books.test','Content-Type':'application/json','X-Hero-Consent':'portrait-v1'};
const photo='iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';
const data={photo,age:6,gender:'girl',theme:'trees',moral:'sharing',favorites:'',world:'',exclude:['violence'],language:'en',count:6};
function post(payload,run,h=headers,route='story'){
  const body=JSON.stringify(payload);
  return worker.fetch(new Request('https://books.test/api/'+route,{method:'POST',headers:{...h,'Content-Length':String(body.length)},body}),{FAMILY_PASSWORD:password,AI:{run}});
}

test('no account access, no consent or foreign origin never reaches AI',async()=>{
  let calls=0;
  for (const [field,status] of [['Authorization',401],['Origin',403],['X-Hero-Consent',403]]) {
    assert.equal((await post(data,()=>calls++,{...headers,[field]:'no'})).status,status);
  }
  assert.equal((await post({...data,count:50},()=>calls++)).status,400);
  assert.equal(calls,0);
});
test('photo, topic exclusions and exact count reach vision generation',async()=>{
  const result=await post(data,async (_,input)=>{
    if(input.messages.length===1){
      assert.ok(input.messages[0].content[0].image_url.url.endsWith(photo));
      return {response:"star hat"};
    }
    assert.match(input.messages[0].content,/violence/);
    assert.match(input.messages[1].content,/star hat/);
    return {response:{title:'HERO sings',pages:Array(6).fill({scene:'singing',text:'HERO sings.'})}};
  });
  assert.equal(result.status,200);
  assert.equal((await result.json()).pages.length,6);
});
test('image editing receives the reference, not just the prompt',async()=>{
  const result=await post({...data,scene:'A garden',style:'watercolor'},async (_,input)=>{
    const form=await new Response(input.multipart.body,{headers:{'Content-Type':input.multipart.contentType}}).formData();
    assert.equal(Buffer.from(await form.get('input_image_0').arrayBuffer()).toString('base64'),photo);
    return {image:photo};
  },headers,'picture');
  assert.equal(result.status,200);
});
test('provider failures keep prompts out of responses',async()=>{
  assert.equal((await post(data,()=>({response:{pages:[]}}))).status,502);
  const result=await post(data,()=>{throw new Error('quota secret')});
  assert.equal(result.status,429);
  assert.deepEqual(await result.json(),{error:'quota'});
});
