/* Records a disposable, local walk-through. Never point this at production. */
const {chromium}=require('playwright');
const fs=require('node:fs/promises');
const path=require('node:path');

const base='http://127.0.0.1:8082';
const out=process.env.NISHAAN_EVIDENCE_DIR || path.resolve(__dirname,'../docs/evidence');
const pause=ms=>new Promise(resolve=>setTimeout(resolve,ms));
const status=(page, value)=>page.locator('#agentStatus').filter({hasText:value});

async function caption(page,text,seconds) {
  await page.evaluate(message=>{
    let node=document.querySelector('#release-caption');
    if(!node){
      node=document.createElement('aside');node.id='release-caption';
      Object.assign(node.style,{position:'fixed',zIndex:'10000',bottom:'18px',left:'7%',right:'7%',padding:'12px 16px',color:'#fff',background:'#20382b',borderRadius:'9px',font:'600 17px/1.4 system-ui',textAlign:'center',pointerEvents:'none'});
      document.body.append(node);
    }
    node.textContent=message;
  },text);
  await pause(seconds*1000);
}

async function run(page,region,goal,ai,simulate=false) {
  await page.locator('#region').selectOption(region);
  await page.locator('#goal').fill(goal);
  await page.locator('#sampleMode').uncheck();
  await page.locator('#useAi').setChecked(ai);
  await page.locator('#simulateFailure').setChecked(simulate);
  await page.locator('#radius').selectOption('5000');
  if(region==='custom'){
    await page.locator('#latitude').fill('28.63');
    await page.locator('#longitude').fill('77.22');
    await page.locator('#radius').selectOption('2000');
  }
  const create=page.waitForResponse(response=>response.url().endsWith('/api/tasks')&&response.request().method()==='POST');
  await page.locator('#runButton').click();
  const response=await create;
  if(response.status()!==201) throw new Error(`Task create returned ${response.status()}`);
  await status(page,'Waiting for your review').waitFor({timeout:90000});
  return page.evaluate(async()=>{
    const own=JSON.parse(sessionStorage.getItem('nishaanTask'));
    const task=await (await fetch('/api/tasks/'+own.taskKey,{headers:{'X-Task-Token':own.token}})).json();
    return {status:task.status,steps:task.model.steps,modelToolSelections:task.model.modelToolSelections||0,
      events:task.events.map(({title,level,simulated})=>({title,level,simulated})),
      cards:task.results.map(({title,sourceMode,conflictingYears,institutionalMatch})=>({title,sourceMode,conflictingYears,institutionalMatch}))};
  });
}

async function main(){
 const health=await (await fetch(base+'/api/health')).json();
 if(!health.databaseReady||health.runMode==='production') throw new Error('Use the disposable local database.');
 await fs.mkdir(out,{recursive:true});
 const browser=await chromium.launch({headless:true});
 const context=await browser.newContext({viewport:{width:1280,height:720},recordVideo:{dir:out,size:{width:1280,height:720}}});
 const page=await context.newPage();
 const videoPath=await page.video().path();
 const notes={recordedAt:new Date().toISOString(),scope:'Local service; live discovery and curated citations; scripted approval; separately labelled fault injection'};
 try {
   await page.goto(base);
   await caption(page,'Nishaan researches places, shows its sources and asks before publishing.',10);
   await page.locator('#explore').scrollIntoViewIfNeeded();
   await caption(page,'The first task asks for Chandigarh architecture and an official World Heritage designation.',8);
   notes.live=await run(page,'chandigarh','Find modernist architecture in Chandigarh, compare founding accounts, and verify UNESCO designation',true);
   await page.locator('#agentTitle').scrollIntoViewIfNeeded();
   const choices=notes.live.modelToolSelections;
   await caption(page,choices?`The live model chose ${choices} tools. The timeline shows which choices came from the provider.`:'The provider did not return a usable decision. The timeline shows how local policy continued.',13);
   const evidence=page.locator('.place-card').filter({hasText:/Capitol Complex/i}).first();
   if(await evidence.count()){
     await evidence.locator('.claim-panel summary').click();
     await evidence.scrollIntoViewIfNeeded();
     await caption(page,'Inspect the cited inscription year and its scope. A property listing and a construction date describe different events.',15);
   }
   await page.locator('#approveButton').click();
   await status(page,'Saved & read back').waitFor({timeout:25000});
   notes.approval='The application confirmed Saved & read back after scripted approval.';
   await page.locator('#saveMessage').scrollIntoViewIfNeeded();
   await caption(page,'Approval is scripted in this demo. The local database independently returned matching saved URLs and coordinates.',14);
   await page.locator('#explore').scrollIntoViewIfNeeded();
   await caption(page,'Now compare the reports of Jantar Mantar’s construction date in New Delhi.',8);
   notes.dispute=await run(page,'custom','Compare conflicting construction accounts for Jantar Mantar in New Delhi',false);
   const conflict=page.locator('.place-card').filter({hasText:/Jantar Mantar/i}).first();
   await conflict.getByText('Conflicting years · no date selected').waitFor();
   await conflict.scrollIntoViewIfNeeded();
   await caption(page,'The archived survey records 1710 and 1724 as different historical attributions. The card leaves the disputed year open.',17);
   await page.locator('#explore').scrollIntoViewIfNeeded();
   await caption(page,'The next run explicitly injects a source outage to test the labelled fallback.',8);
   notes.controlledRecovery=await run(page,'chandigarh','Find architecture in Chandigarh',false,true);
   await page.locator('#agentTitle').scrollIntoViewIfNeeded();
   await page.getByText('Injected failure',{exact:true}).waitFor();
   await caption(page,'The simulated outage is marked in the timeline. The fallback uses dated sample cards and waits for review.',15);
   await caption(page,'Real provider decisions, cited disagreements and a separately labelled recovery test are available in the release evidence.',11);
 } finally {
   await context.close();
   await browser.close();
 }
 await fs.copyFile(videoPath,path.join(out,'nishaan-refined-demo.webm'));
 await fs.writeFile(path.join(out,'refined-demo-observations.json'),JSON.stringify(notes,null,2)+'\n');
}
main().catch(error=>{console.error(error.message);process.exitCode=1;});
