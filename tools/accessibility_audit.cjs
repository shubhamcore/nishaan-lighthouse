const {chromium}=require('playwright');
const AxeBuilder=require('@axe-core/playwright').default;
const fs=require('node:fs');const path=require('node:path');
const base=process.env.NISHAAN_BASE||'http://127.0.0.1:8082';
const out=process.env.NISHAAN_EVIDENCE_DIR||path.resolve(__dirname,'../docs/evidence');
async function inspect(page,name){
  const r=await new AxeBuilder({page}).withTags(['wcag2a','wcag2aa','wcag21a','wcag21aa']).analyze();
  return {name,passes:r.passes.length,incomplete:r.incomplete.map(v=>({id:v.id,impact:v.impact,nodes:v.nodes.map(n=>({target:n.target,html:n.html,failureSummary:n.failureSummary}))})),
    violations:r.violations.map(v=>({id:v.id,impact:v.impact,help:v.help,helpUrl:v.helpUrl,nodes:v.nodes.map(n=>({target:n.target,html:n.html,failureSummary:n.failureSummary}))}))};
}
(async()=>{let browser;try{
  browser=await chromium.launch({headless:true,args:['--no-sandbox','--disable-dev-shm-usage']});
  const context=await browser.newContext({viewport:{width:1440,height:950}});const page=await context.newPage();
  await page.goto(base,{waitUntil:'domcontentloaded'});await page.locator('.place-card').first().waitFor();
  const states=[await inspect(page,'desktop initial')];
  await page.locator('#sampleHero').click();await page.waitForFunction(()=>document.querySelector('#agentStatus')?.textContent.includes('Waiting for your review'));
  states.push(await inspect(page,'desktop awaiting approval'));
  await page.locator('#storyAudio').setInputFiles(path.resolve(__dirname,'../nishaan_server/test/fixtures/synthetic_tone.wav'));
  states.push(await inspect(page,'desktop voice note attached'));
  const mobile=await browser.newContext({viewport:{width:390,height:844}});const mp=await mobile.newPage();
  await mp.goto(base,{waitUntil:'domcontentloaded'});await mp.locator('.place-card').first().waitFor();states.push(await inspect(mp,'mobile initial'));
  const report={timeUtc:new Date().toISOString(),scope:'Automated axe-core WCAG 2 A/AA and 2.1 A/AA checks on four browser states; incomplete checks and manual interaction/assistive-technology review remain necessary.',states};
  fs.mkdirSync(out,{recursive:true});fs.writeFileSync(path.join(out,'accessibility-audit.json'),JSON.stringify(report,null,2));
  for(const state of states){console.log(state.name,'passes',state.passes,'violations',state.violations.length,'incomplete',state.incomplete.length);for(const v of state.violations)console.log(' ',v.impact,v.id,v.nodes.length);}
  if(states.some(s=>s.violations.length))process.exitCode=1;
  await mobile.close();await context.close();
}catch(e){console.error(e);process.exitCode=1;}finally{if(browser)await browser.close();}})();
