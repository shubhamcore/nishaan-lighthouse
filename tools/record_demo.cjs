/* Records a captioned, silent demonstration of actual local UI actions.
   Needs the disposable local curator test key and test-mode server. */
const {chromium}=require('playwright');const fs=require('node:fs');const path=require('node:path');
const base=process.env.NISHAAN_BASE||'http://127.0.0.1:8082';
const out=process.env.NISHAAN_EVIDENCE_DIR||path.resolve(__dirname,'../docs/evidence');
const key=process.env.NISHAAN_CURATOR_TEST_KEY||'local-only-curator-test-key-1234567890';
const pause=ms=>new Promise(r=>setTimeout(r,ms));
(async()=>{let browser,context,video,observed={};try{
  fs.mkdirSync(out,{recursive:true});browser=await chromium.launch({headless:true,args:['--no-sandbox','--disable-dev-shm-usage']});
  context=await browser.newContext({viewport:{width:1280,height:720},recordVideo:{dir:out,size:{width:1280,height:720}}});
  const page=await context.newPage();video=page.video();await page.goto(base,{waitUntil:'domcontentloaded'});await page.locator('.place-card').first().waitFor();
  async function caption(text){await page.evaluate(t=>{let d=document.querySelector('#demo-caption');if(!d){d=document.createElement('div');d.id='demo-caption';Object.assign(d.style,{position:'fixed',zIndex:'99999',left:'80px',right:'80px',bottom:'24px',padding:'14px 20px',borderRadius:'9px',background:'rgba(22,45,32,.95)',color:'#fff',font:'600 20px/1.35 Arial,sans-serif',textAlign:'center',boxShadow:'0 3px 16px #0004',pointerEvents:'none'});document.body.append(d);}d.textContent=t;},text);}
  await caption('NISHAAN · A real local prototype. Initial cards are labelled sample records.');await pause(4500);
  await page.locator('#explore').scrollIntoViewIfNeeded();await caption('Choose a place and goal. The live AI planner is optional and sends the goal to a gateway.');await pause(4000);
  await page.locator('#useAi').check();await page.locator('#simulateFailure').check();
  await caption('For this demonstration, the source outage is intentionally simulated.');await pause(3500);
  await page.locator('#runButton').click();await page.waitForFunction(()=>document.querySelector('#agentStatus')?.textContent.includes('Waiting for your review'),null,{timeout:45000});
  const own=await page.evaluate(()=>JSON.parse(sessionStorage.getItem('nishaanTask')));
  const task=await page.evaluate(async x=>await(await fetch('/api/tasks/'+x.taskKey,{headers:{'X-Task-Token':x.token}})).json(),own);
  observed={plannerKind:task.model.kind,model:task.model.model||null,sourceModes:[...new Set(task.results.map(x=>x.sourceMode))],events:task.events.map(x=>({phase:x.phase,title:x.title,simulated:x.simulated})),resultCount:task.results.length};
  await page.locator('#agentTitle').scrollIntoViewIfNeeded();
  await caption(task.model.kind==='live_model'?'A real structured AI tool call selected the plan. The event trail makes each step visible.':'The external AI call was unavailable; a labelled local rules-based plan took over.');await pause(5500);
  await caption('The injected failure is marked SIMULATED; the agent switches to a clearly labelled snapshot.');await pause(5000);
  await page.locator('#approvalBox').scrollIntoViewIfNeeded();await caption('The agent pauses. Nothing from this task is shared until a person approves.');await pause(4000);
  await page.locator('#approveButton').click();await page.waitForFunction(()=>document.querySelector('#agentStatus')?.textContent.includes('Saved & read back'));
  await page.locator('#saveMessage').scrollIntoViewIfNeeded();await caption(`Approved: ${task.results.length} records saved and read back. This checks persistence, not historical truth.`);await pause(5500);
  await page.locator('[data-action="arrive"]').first().click();await page.locator('#arrivalBanner').scrollIntoViewIfNeeded();
  await caption('Arrival is simulated here; optional device proximity requires permission and stays in the browser.');await pause(5000);
  await page.locator('#community').scrollIntoViewIfNeeded();await page.locator('#storyPlace').selectOption({index:1});
  await page.locator('#storyText').fill('Synthetic demo memory: this example is not a historical claim.');
  await page.locator('#storySource').fill('https://www.wikidata.org/wiki/Q3041915');
  await page.locator('#storyPhoto').setInputFiles(path.resolve(__dirname,'../nishaan_server/test/fixtures/synthetic_photo.jpg'));
  await page.locator('#photoAlt').fill('Synthetic illustration of a pavilion');
  await page.locator('#storyAudio').setInputFiles(path.resolve(__dirname,'../nishaan_server/test/fixtures/synthetic_tone.wav'));
  await page.locator('#audioTranscript').fill('Synthetic test tone; no spoken words.');await page.locator('#storyConsent').check();
  await caption('A contributor supplies permission, a source, a synthetic photo and an audio transcript.');await pause(5000);
  await page.locator('#storyForm button[type=submit]').click();await page.waitForFunction(()=>document.querySelector('#storyMessage')?.textContent.includes('pending'));
  await caption('The contribution, photo and voice note stay private until a moderator approves them.');await pause(5000);
  await page.locator('.moderation-section summary').click();await page.locator('#curatorKey').fill(key);await page.locator('#loadModeration').click();
  const item=page.locator('.moderation-item').filter({hasText:'Synthetic demo memory:'});await item.waitFor();await item.scrollIntoViewIfNeeded();
  await caption('The moderator can inspect the photo, voice note, transcript and source.');await pause(4500);
  await item.locator('button').click();await item.waitFor({state:'detached'});await caption('After moderator approval, the community note is eligible for the shared map.');await pause(4500);
  await page.locator('#collectionButton').click();await page.locator('#resultsTitle').scrollIntoViewIfNeeded();
  await caption('The archive labels community and sample records. Owner withdrawal is available in the task.');await pause(5000);
  await caption('Status: local prototype. Serverpod Cloud and public GitHub submission still required.');await pause(5000);
  observed.recordedUtc=new Date().toISOString();observed.outage='simulated';observed.humanApproval='automated browser click representing a user';observed.narration='none; on-screen captions';
}catch(e){console.error(e);process.exitCode=1;observed.error=String(e);}finally{
  if(context)await context.close();if(video){const source=await video.path();fs.copyFileSync(source,path.join(out,'nishaan-demo.webm'));if(source!==path.join(out,'nishaan-demo.webm'))fs.unlinkSync(source);}
  if(browser)await browser.close();fs.writeFileSync(path.join(out,'demo-observation.json'),JSON.stringify(observed,null,2));console.log(JSON.stringify(observed));
}})();
