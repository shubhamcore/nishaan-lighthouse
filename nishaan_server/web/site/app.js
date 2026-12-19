'use strict';
const $ = (id) => document.getElementById(id);
const state = { taskKey: null, token: null, task: null, places: [], map: null, markers: null, watchId: null, pollTimer: null, sample: [] };
const esc = (v) => String(v ?? '').replace(/[&<>"']/g, (c) => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const href = (v) => { try { const u = new URL(v); return u.protocol === 'https:' ? u.href : '#'; } catch (_) { return '#'; } };
const sleep = (ms) => new Promise(resolve => setTimeout(resolve, ms));
function toast(text) { const el=$('toast'); el.textContent=text; el.classList.add('show'); clearTimeout(el._timer); el._timer=setTimeout(()=>el.classList.remove('show'),3200); }
async function api(path, options={}) {
  const headers = {'Content-Type':'application/json', ...(options.headers||{})};
  const response = await fetch(path, {...options, headers});
  let data; try { data=await response.json(); } catch (_) { throw new Error('The server returned an unreadable response.'); }
  if (!response.ok) throw new Error(data.error || `Request failed (${response.status}).`);
  return data;
}
function meters(a,b,c,d) { const rad=Math.PI/180, dlat=(c-a)*rad, dlon=(d-b)*rad;const x=Math.sin(dlat/2)**2+Math.cos(a*rad)*Math.cos(c*rad)*Math.sin(dlon/2)**2;return 12742000*Math.atan2(Math.sqrt(Math.min(1,x)),Math.sqrt(Math.max(0,1-x))); }
function initMap() {
  try {
    if (!window.L) throw new Error('Map library unavailable');
    state.map=L.map('map',{zoomControl:false,scrollWheelZoom:false}).setView([30.75,76.81],13);
    L.control.zoom({position:'bottomright'}).addTo(state.map);
    const tiles=L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png',{maxZoom:19,attribution:'© <a href="https://www.openstreetmap.org/copyright">OpenStreetMap contributors</a>'});
    tiles.on('tileerror',()=>{$('mapFallback').hidden=false;});
    tiles.addTo(state.map);
    state.markers=L.layerGroup().addTo(state.map);
  } catch (_) { $('mapFallback').hidden=false; }
}
function mapPlaces(places) {
  if (!state.map || !state.markers) return;
  state.markers.clearLayers(); const bounds=[];
  places.forEach((p,i)=>{
    if(!Number.isFinite(Number(p.latitude))||!Number.isFinite(Number(p.longitude))) return;
    const point=[Number(p.latitude),Number(p.longitude)]; bounds.push(point);
    const icon=L.divIcon({className:'',html:`<div class="map-marker">${i+1}</div>`,iconSize:[28,28],iconAnchor:[14,14]});
    L.marker(point,{icon,keyboard:true,title:String(p.title||'Place')}).addTo(state.markers)
      .bindPopup(`<strong>${esc(p.title)}</strong><br>${esc(p.description || p.text || '')}`);
  });
  if(bounds.length===1) state.map.setView(bounds[0],15);
  else if(bounds.length>1) state.map.fitBounds(bounds,{padding:[35,35],maxZoom:15});
  setTimeout(()=>state.map.invalidateSize(),80);
}
function modeLabel(p) {
  if(p.sourceMode==='archival_reference') return 'CURATED REFERENCE';
  if(p.sourceMode==='institutional_live') return 'LIVE · UNESCO REGISTER';
  if(p.institutionalMatch) return 'LIVE · UNESCO LINKED';
  if(p.sourceMode==='live') return 'LIVE · TWO COORDINATES';
  if(p.sourceMode==='wikipedia_only') return 'LIVE · SINGLE SOURCE';
  if(p.sourceKind==='community') return p.reviewStatus==='approved' ? 'COMMUNITY · REVIEWED' : 'COMMUNITY · PENDING';
  if(p.sourceKind==='live') return 'LIVE · SAVED';
  return 'SAMPLE ARCHIVE';
}
function sourceLabel(p) {
  if(p.sourceMode==='archival_reference') return 'Curated historical reference';
  if(p.sourceMode==='institutional_live') return 'UNESCO World Heritage Centre';
  if(p.sourceMode==='wikipedia_only') return 'Wikipedia contributors · CC BY-SA 4.0';
  return p.sourceLabel || 'Wikidata · CC0';
}
function evidencePanel(p) {
  if(!p.claims?.length) return '';
  const rows=p.claims.map(claim=>`<div class="claim-row"><strong>${esc(claim.label)}</strong>${claim.retrieval==='curated_reference'?'<small>Curated reference</small>':''}${claim.scope?`<small>${esc(claim.scope)}</small>`:''}${claim.status==='conflicting'?'<span class="claim-warning">Conflicting years · no date selected</span>':''}<ul>${claim.citations.map(c=>`<li><span>${esc(c.value)}</span> <a href="${esc(href(c.url))}" target="_blank" rel="noopener noreferrer">${esc(c.publisher)} ↗</a> <small>${esc(c.quality)}</small></li>`).join('')}</ul></div>`).join('');
  return `<details class="claim-panel" ${p.conflictingYears?'open':''}><summary>${esc(p.evidenceLabel||'Source evidence')}</summary>${rows}</details>`;
}
function renderCards(places) {
  state.places=places;
  if (!places.length) { $('results').innerHTML='<div class="empty-card">No supported places found here. Try another area or a wider radius.</div>'; mapPlaces([]); return; }
  $('results').innerHTML=places.map((p,i)=>{
    const description=p.description || p.text || '';
    const source=p.source || p.sourceUrl || '';
    const location=p.distanceMeters != null ? `${Math.round(Number(p.distanceMeters))} m from search centre` : 'Location in archive';
    const check=p.coordinateCheck==='compared' ? 'Wikimedia coordinates compared' : (p.sourceKind==='community' ? sourceLabel(p) : (p.sourceMode==='institutional_live' ? 'Register location' : p.sourceMode==='wikipedia_only' ? 'One location source' : 'Snapshot / no live check'));
    const media=p.hasImage && p.storyKey ? `<img class="community-photo" src="/api/media/${encodeURIComponent(p.storyKey)}" alt="${esc(p.mediaAlt||'Community photograph')}" loading="lazy">` : '';
    const voice=p.hasAudio && p.storyKey ? `<audio class="community-audio" controls preload="none" src="/api/audio/${encodeURIComponent(p.storyKey)}" aria-label="Voice note for ${esc(p.title)}"></audio><p class="voice-transcript"><strong>Transcript:</strong> ${esc(p.audioTranscript||'')}</p>` : '';
    return `<article class="place-card" id="place-${i}" data-story-key="${esc(p.storyKey||'')}"><div class="card-top"><span class="card-tag">${esc(modeLabel(p))}</span><span class="card-number">${String(i+1).padStart(2,'0')} / ${String(places.length).padStart(2,'0')}</span></div><h3>${esc(p.title)}</h3>${media}<p>${esc(description)}</p>${voice}<div class="card-meta"><span>⌖ ${esc(location)}</span><span>·</span><span>${esc(check)}</span></div>${evidencePanel(p)}<div class="card-actions"><a href="${esc(href(source))}" target="_blank" rel="noopener noreferrer" aria-label="View source for ${esc(p.title)}">View source ↗</a><button type="button" data-action="listen" data-index="${i}">Listen</button><button type="button" data-action="arrive" data-index="${i}">Simulate arrival</button><span class="arrow" aria-hidden="true">↗</span></div><div class="source-foot">${esc(sourceLabel(p))}${p.qid?` · ${esc(p.qid)}`:''}</div></article>`;
  }).join('');
  mapPlaces(places);
}
function renderTimeline(task) {
  const events=task.events || [];
  $('timeline').innerHTML=events.length ? events.map(e=>`<div class="timeline-item ${esc(e.level||'info')}"><strong>${esc(e.tool==='read_snapshot'&&e.decision?'Opening the sample archive':e.title)}</strong><small>${esc(e.detail)}</small>${e.decision?`<span class="decision-label">${esc(e.decision)}</span>`:''}${e.simulated?'<span class="simulated">SIMULATED</span>':''}</div>`).join('') : '<div class="timeline-empty"><span class="empty-orbit">✺</span><p>The research trail will appear here.</p></div>';
  const labels={queued:'Queued',running:'Research in progress',awaiting_approval:'Waiting for your review',completed:'Saved & read back',no_results:'No results found',failed:'Stopped safely'};
  $('agentStatus').textContent=labels[task.status]||task.status;
  $('agentStep').textContent=events.length ? `${String(events.length).padStart(2,'0')} EVENTS` : '—';
  $('agentDot').style.background=(task.status==='failed'||task.status==='no_results')?'#c98b5c':'#82a581';
}
function setStoryPlaces(places) {
  const select=$('storyPlace'); const previous=select.value;
  select.innerHTML='<option value="">Choose a researched place</option>'+places.map(p=>`<option value="${esc(p.qid)}">${esc(p.title)}</option>`).join('');
  if(places.some(p=>p.qid===previous)) select.value=previous;
}
function renderTask(task) {
  state.task=task; renderTimeline(task);
  const places=task.results||[];
  if(places.length){
    $('resultsTitle').innerHTML=task.status==='completed'?'Fieldnotes, <em>saved.</em>':'Fieldnotes, <em>found.</em>';
    const live=places.some(p=>['live','wikipedia_only','institutional_live'].includes(p.sourceMode));
    const curated=places.some(p=>p.sourceMode==='archival_reference');
    const mode=live?(curated?'Live discoveries and curated references':'Live research'):curated?'Curated references':'Sample snapshot';
    const planner=task.model?.modelToolSelections ? `${task.model.modelToolSelections} live AI tool decisions` : task.model?.kind==='live_model' ? 'AI-ranked sample' : 'Local research policy';
    $('resultsSubtitle').textContent=`${mode} · ${planner}. Open a card’s evidence to see what its sources support.`;
    $('resultCount').textContent=`${String(places.length).padStart(2,'0')} FIELDNOTES`;
    $('mapLabel').textContent=`${task.area.toUpperCase()} · ${live?(curated?'MIXED':'LIVE'):curated?'REFERENCES':'SAMPLE'}`;
    renderCards(places); setStoryPlaces(places);
  } else if (task.status==='no_results'||task.status==='failed') {
    $('resultsTitle').innerHTML='A quieter <em>result.</em>';
    $('resultsSubtitle').textContent=task.model?.clarification || 'Research was unable to complete. Try the search again.';
    $('resultCount').textContent='NO RESULTS'; renderCards([]); setStoryPlaces([]);
  }
  $('approvalBox').hidden=task.status!=='awaiting_approval';
  $('saveMessage').hidden=task.status!=='completed';
  if(task.status==='completed') $('saveMessage').textContent=`Saved and read back: ${places.length} of ${places.length} records matched their source URLs and coordinates in PostgreSQL. This verifies the save, not historical truth.`;
  if(task.contributions?.length){
    const last=task.contributions[0];$('storyMessage').textContent=`Your latest contribution: ${last.reviewStatus}. Text remains in this private task history.`;
    $('yourContributions').innerHTML='<strong>Your contributions</strong>'+task.contributions.map(c=>`<div class="contribution-row"><span>${esc(c.title)} · ${esc(c.reviewStatus)}</span>${c.reviewStatus!=='withdrawn'||c.hasImage||c.hasAudio?`<button type="button" data-withdraw="${esc(c.storyKey)}">${c.reviewStatus==='withdrawn'?'Retry media removal':'Withdraw'}</button>`:''}</div>`).join('');
  }else{$('yourContributions').innerHTML='';}
}
function setBusy(busy) { $('runButton').disabled=busy; $('runButton').innerHTML=busy?'Researching… <span>✳</span>':'Start the agent <span aria-hidden="true">↗</span>'; }
async function pollTask() {
  if(!state.taskKey||!state.token) return;
  try {
    const task=await api(`/api/tasks/${encodeURIComponent(state.taskKey)}`,{headers:{'X-Task-Token':state.token}});
    renderTask(task);
    if(task.status==='queued'||task.status==='running') { state.pollTimer=setTimeout(pollTask,850); }
    else { setBusy(false); if(task.status==='awaiting_approval') toast('Fieldnotes are ready for your review.'); }
  } catch(e){setBusy(false);$('formError').textContent=e.message;}
}
$('researchForm').addEventListener('submit',async(e)=>{
  e.preventDefault();clearTimeout(state.pollTimer);$('formError').textContent='';$('saveMessage').hidden=true;$('approvalBox').hidden=true;
  const region=$('region').value;
  const payload={region,goal:$('goal').value.trim(),radius:Number($('radius').value),mode:$('sampleMode').checked?'sample':'live',useAi:$('useAi').checked,simulateFailure:$('simulateFailure').checked};
  if(region==='custom') { payload.latitude=Number($('latitude').value);payload.longitude=Number($('longitude').value);if($('latitude').value===''||$('longitude').value===''){ $('formError').textContent='Enter both coordinates.';return;} }
  setBusy(true);$('agentStatus').textContent='Starting research';$('timeline').innerHTML='<div class="timeline-empty"><span class="empty-orbit">✺</span><p>Preparing a bounded research task…</p></div>';
  try{
    const data=await api('/api/tasks',{method:'POST',body:JSON.stringify(payload)});
    state.taskKey=data.taskKey;state.token=data.token;sessionStorage.setItem('nishaanTask',JSON.stringify({taskKey:data.taskKey,token:data.token}));
    $('workbench').scrollIntoView({behavior:'smooth',block:'start'});await pollTask();
  } catch(err){$('formError').textContent=err.message;setBusy(false);toast(err.message);}
});
$('region').addEventListener('change',()=>{$('customFields').hidden=$('region').value!=='custom';});
$('sampleMode').addEventListener('change',()=>{if($('sampleMode').checked)$('simulateFailure').checked=false;});
$('simulateFailure').addEventListener('change',()=>{if($('simulateFailure').checked)$('sampleMode').checked=false;});
$('sampleHero').addEventListener('click',()=>{$('region').value='chandigarh';$('goal').value='Find overlooked architecture and public art';$('radius').value='5000';$('sampleMode').checked=true;$('simulateFailure').checked=false;$('useAi').checked=false;$('customFields').hidden=true;$('researchForm').requestSubmit();});
$('approveButton').addEventListener('click',async()=>{
  if(!state.taskKey)return;const btn=$('approveButton');btn.disabled=true;
  try{const data=await api(`/api/tasks/${encodeURIComponent(state.taskKey)}/approve`,{method:'POST',headers:{'X-Task-Token':state.token},body:JSON.stringify({confirm:true})});renderTask(data);toast('Saved and verified by database read-back.');}
  catch(e){toast(e.message);}finally{btn.disabled=false;}
});
$('results').addEventListener('click',(e)=>{
  const button=e.target.closest('button[data-action]');if(!button)return;const p=state.places[Number(button.dataset.index)];if(!p)return;
  if(button.dataset.action==='arrive'){$('arrivalBanner').hidden=false;$('arrivalBanner').textContent=`Simulated arrival at ${p.title}. This is a demo, not your device location.`;toast('Simulated arrival — no location used.');}
  if(button.dataset.action==='listen'){
    if(!('speechSynthesis' in window)){toast('Speech is not available in this browser.');return;}
    speechSynthesis.cancel();const u=new SpeechSynthesisUtterance(`${p.title}. ${p.description||p.text||''}. Source: ${sourceLabel(p)}.`);u.lang='en-IN';speechSynthesis.speak(u);toast('Playing browser narration.');
  }
});
$('locationButton').addEventListener('click',()=>{
  if(state.watchId!==null){navigator.geolocation.clearWatch(state.watchId);state.watchId=null;$('locationButton').textContent='◎  Check proximity';toast('Location checking stopped.');return;}
  if(!navigator.geolocation){toast('Location is not available in this browser.');return;}
  $('locationButton').textContent='■  Stop location check';
  state.watchId=navigator.geolocation.watchPosition(pos=>{
    let nearest=null;state.places.forEach(p=>{const d=meters(pos.coords.latitude,pos.coords.longitude,Number(p.latitude),Number(p.longitude));if(!nearest||d<nearest.d)nearest={p,d};});
    $('arrivalBanner').hidden=false;
    $('arrivalBanner').textContent=nearest&&nearest.d<=200?`You are approximately ${Math.round(nearest.d)} m from ${nearest.p.title}. Your device location stays in this browser.`:'No displayed place is within 200 m. Your device location stays in this browser.';
  },err=>{toast(`Location unavailable: ${err.message}`);$('locationButton').textContent='◎  Check proximity';if(state.watchId!==null)navigator.geolocation.clearWatch(state.watchId);state.watchId=null;},{enableHighAccuracy:false,maximumAge:30000,timeout:15000});
});
$('storyPhoto').addEventListener('change',()=>{const chosen=$('storyPhoto').files.length>0;$('photoAltWrap').hidden=!chosen;$('photoAlt').required=chosen;});
let voiceBlob=null, voiceUrl=null, voiceRecording=null;
function setVoiceBlob(blob) {
  if(voiceUrl) URL.revokeObjectURL(voiceUrl);
  voiceBlob=blob;voiceUrl=blob?URL.createObjectURL(blob):null;
  $('audioPreview').hidden=!blob;$('clearAudio').hidden=!blob;
  $('audioTranscriptWrap').hidden=!blob;$('audioTranscript').required=!!blob;
  if(blob) $('audioPreview').src=voiceUrl; else {$('audioPreview').removeAttribute('src');$('audioPreview').load();$('audioTranscript').value='';}
}
$('storyAudio').addEventListener('change',()=>{
  const file=$('storyAudio').files[0];
  if(!file){setVoiceBlob(null);$('audioStatus').textContent='';return;}
  if(file.size>170000){$('storyAudio').value='';setVoiceBlob(null);$('audioStatus').textContent='Choose a WAV under 170 KB and 10 seconds.';return;}
  setVoiceBlob(file);$('audioStatus').textContent='WAV attached. Add a full transcript; the server checks its format.';
});
$('clearAudio').addEventListener('click',()=>{$('storyAudio').value='';setVoiceBlob(null);$('audioStatus').textContent='Voice note removed.';});
function pcmWav(chunks, sampleRate, count) {
  const input=new Float32Array(count);let position=0;for(const c of chunks){input.set(c,position);position+=c.length;}
  const targetRate=8000, ratio=sampleRate/targetRate, length=Math.min(80000,Math.floor(input.length/ratio));
  if(length<1) throw new Error('No audio captured. Please try again.');
  const buffer=new ArrayBuffer(44+length*2),view=new DataView(buffer);
  const text=(offset,value)=>{for(let i=0;i<value.length;i++)view.setUint8(offset+i,value.charCodeAt(i));};
  text(0,'RIFF');view.setUint32(4,36+length*2,true);text(8,'WAVE');text(12,'fmt ');
  view.setUint32(16,16,true);view.setUint16(20,1,true);view.setUint16(22,1,true);view.setUint32(24,targetRate,true);
  view.setUint32(28,targetRate*2,true);view.setUint16(32,2,true);view.setUint16(34,16,true);text(36,'data');view.setUint32(40,length*2,true);
  for(let i=0;i<length;i++){
    const start=Math.floor(i*ratio),end=Math.min(input.length,Math.max(start+1,Math.floor((i+1)*ratio)));let sum=0;
    for(let j=start;j<end;j++)sum+=input[j];const x=Math.max(-1,Math.min(1,sum/(end-start)));
    view.setInt16(44+i*2,x<0?Math.round(x*32768):Math.round(x*32767),true);
  }
  return new Blob([buffer],{type:'audio/wav'});
}
async function stopVoiceRecording() {
  const rec=voiceRecording;if(!rec||rec.stopping)return;rec.stopping=true;clearTimeout(rec.timer);
  try {
    let blob;
    if(rec.recorder){
      if(rec.recorder.state!=='inactive') rec.recorder.stop();
      if(!await rec.finished || !rec.chunks.length) throw new Error('No audio captured. Please try again.');
      const encoded=new Blob(rec.chunks,{type:rec.recorder.mimeType});
      const decoder=new rec.Decoder(1,1,48000);
      const audio=await decoder.decodeAudioData(await encoded.arrayBuffer());
      blob=pcmWav([audio.getChannelData(0)],audio.sampleRate,audio.length);
    }else{
      rec.processor.disconnect();rec.source.disconnect();
      await rec.context.close();
      blob=pcmWav(rec.chunks,rec.context.sampleRate,rec.count);
    }
    $('storyAudio').value='';setVoiceBlob(blob);$('audioStatus').textContent='Recording ready. Add a full transcript before submitting.';
  }
  catch(e){$('audioStatus').textContent=e.message||'Recording could not be saved.';}
  finally{rec.stream.getTracks().forEach(t=>t.stop());voiceRecording=null;$('recordAudio').disabled=false;$('recordAudio').textContent='Start recording';$('storyAudio').disabled=false;}
}
$('recordAudio').addEventListener('click',async()=>{
  if(voiceRecording){await stopVoiceRecording();return;}
  if(!navigator.mediaDevices?.getUserMedia || !(window.AudioContext||window.webkitAudioContext)){$('audioStatus').textContent='Microphone recording is unavailable. Attach a WAV instead.';return;}
  $('recordAudio').disabled=true;let stream,context;
  try{
    stream=await navigator.mediaDevices.getUserMedia({audio:{channelCount:1},video:false});
    const rec={stream,chunks:[],count:0,stopping:false};
    const Decoder=window.OfflineAudioContext||window.webkitOfflineAudioContext;
    if(window.MediaRecorder&&Decoder){
      const recorder=new MediaRecorder(stream,{audioBitsPerSecond:48000});
      rec.recorder=recorder;rec.Decoder=Decoder;
      rec.finished=new Promise(resolve=>{
        recorder.addEventListener('stop',()=>resolve(true),{once:true});
        recorder.addEventListener('error',()=>resolve(false),{once:true});
      });
      recorder.addEventListener('dataavailable',event=>{if(event.data.size)rec.chunks.push(event.data);});
      recorder.start(250);
    }else{
      const AudioCtx=window.AudioContext||window.webkitAudioContext;context=new AudioCtx();await context.resume();
      const source=context.createMediaStreamSource(stream),processor=context.createScriptProcessor(4096,1,1);
      Object.assign(rec,{context,source,processor});
      processor.onaudioprocess=event=>{
        if(rec.stopping)return;const data=event.inputBuffer.getChannelData(0),remaining=Math.max(0,Math.floor(context.sampleRate*10)-rec.count),take=Math.min(data.length,remaining);
        if(take){rec.chunks.push(data.slice(0,take));rec.count+=take;}
        if(rec.count>=Math.floor(context.sampleRate*10))stopVoiceRecording();
      };
      source.connect(processor);processor.connect(context.destination);
    }
    voiceRecording=rec;
    rec.timer=setTimeout(stopVoiceRecording,10000);$('storyAudio').disabled=true;$('recordAudio').textContent='Stop recording';$('recordAudio').disabled=false;
    $('audioStatus').textContent='Recording; stops automatically after 10 seconds.';
  }catch(e){if(stream)stream.getTracks().forEach(t=>t.stop());if(context)await context.close().catch(()=>{});voiceRecording=null;$('storyAudio').disabled=false;$('recordAudio').disabled=false;$('recordAudio').textContent='Start recording';$('audioStatus').textContent='Microphone unavailable or permission denied. Attach a WAV instead.';}
});
window.addEventListener('pagehide',()=>{if(voiceRecording){voiceRecording.stream.getTracks().forEach(t=>t.stop());voiceRecording.context?.close().catch(()=>{});}});
async function blobBase64(blob) {return await new Promise((resolve,reject)=>{const reader=new FileReader();reader.onerror=()=>reject(new Error('Could not read voice note.'));reader.onload=()=>resolve(String(reader.result).split(',')[1]);reader.readAsDataURL(blob);});}
async function photoToBase64(file) {
  if(file.size>8*1024*1024) throw new Error('Choose a photo smaller than 8 MB.');
  if(!['image/jpeg','image/png','image/webp'].includes(file.type)) throw new Error('Choose a JPEG, PNG or WebP image.');
  if(!window.createImageBitmap) throw new Error('This browser cannot safely resize photos. Submit without a photo or use a newer browser.');
  const picture=await createImageBitmap(file);const scale=Math.min(1,1000/Math.max(picture.width,picture.height));
  const canvas=document.createElement('canvas');canvas.width=Math.max(1,Math.round(picture.width*scale));canvas.height=Math.max(1,Math.round(picture.height*scale));
  const ctx=canvas.getContext('2d');ctx.fillStyle='#fff';ctx.fillRect(0,0,canvas.width,canvas.height);ctx.drawImage(picture,0,0,canvas.width,canvas.height);picture.close();
  let blob;for(const quality of [.72,.55,.38,.25]){blob=await new Promise(resolve=>canvas.toBlob(resolve,'image/jpeg',quality));if(blob && blob.size<=160*1024)break;}
  if(!blob||blob.size>160*1024) throw new Error('Photo is still too large after resizing. Choose a simpler image.');
  return await new Promise((resolve,reject)=>{const reader=new FileReader();reader.onerror=()=>reject(new Error('Could not read the photo.'));reader.onload=()=>resolve(String(reader.result).split(',')[1]);reader.readAsDataURL(blob);});
}
$('storyForm').addEventListener('submit',async(e)=>{
  e.preventDefault();if(voiceRecording){$('storyMessage').textContent='Stop recording before submitting.';return;}if(!state.taskKey||!state.token){$('storyMessage').textContent='Run a search before contributing a story.';return;}
  const payload={taskKey:state.taskKey,qid:$('storyPlace').value,text:$('storyText').value.trim(),sourceUrl:$('storySource').value.trim(),consent:$('storyConsent').checked};
  const button=e.submitter; if(button)button.disabled=true;
  try{
    if($('storyPhoto').files[0]){payload.photoBase64=await photoToBase64($('storyPhoto').files[0]);payload.photoAlt=$('photoAlt').value.trim();}
    if(voiceBlob){payload.audioBase64=await blobBase64(voiceBlob);payload.audioTranscript=$('audioTranscript').value.trim();}
    const data=await api('/api/contributions',{method:'POST',headers:{'X-Task-Token':state.token},body:JSON.stringify(payload)});
    $('storyMessage').textContent=data.message;$('storyText').value='';$('storySource').value='';$('storyConsent').checked=false;$('storyPhoto').value='';$('photoAlt').value='';$('photoAlt').required=false;$('photoAltWrap').hidden=true;$('storyAudio').value='';setVoiceBlob(null);$('audioStatus').textContent='';
    toast('Contribution saved for moderator review.');await pollTask();
  } catch(err){$('storyMessage').textContent=err.message;}finally{if(button)button.disabled=false;}
});
$('yourContributions').addEventListener('click',async(e)=>{
  const button=e.target.closest('button[data-withdraw]');if(!button)return;
  if(!window.confirm('Withdraw this contribution from public view? The photo and voice note will be deleted; text and transcripts remain in your private task history.'))return;
  button.disabled=true;try{
    const result=await api(`/api/contributions/${encodeURIComponent(button.dataset.withdraw)}`,{method:'DELETE',headers:{'X-Task-Token':state.token}});
    toast(result.message);await pollTask();
  }catch(err){toast(err.message);await pollTask();}
});
$('loadModeration').addEventListener('click',async()=>{
  const key=$('curatorKey').value;try{const data=await api('/api/moderation',{headers:{'X-Curator-Key':key}});
    $('moderationList').innerHTML=data.stories.length?data.stories.map(s=>`<div class="moderation-item"><strong>${esc(s.title)}</strong><p>${esc(s.text)}</p>${s.hasImage?`<img class="community-photo pending-photo" data-media="${esc(s.storyKey)}" alt="${esc(s.mediaAlt||'Community photograph')}" hidden>`:''}${s.hasAudio?`<audio class="community-audio pending-audio" controls preload="none" data-audio="${esc(s.storyKey)}" aria-label="Pending voice note for ${esc(s.title)}" hidden></audio><p><strong>Transcript:</strong> ${esc(s.audioTranscript||'')}</p>`:''}<p>${esc(s.sourceLabel)} · <a href="${esc(href(s.sourceUrl))}" target="_blank" rel="noopener noreferrer">Review submitted source ↗</a></p><label><input type="checkbox" data-source-reviewed> I checked that the submitted source is relevant to this place</label><button type="button" class="button outline" data-story="${esc(s.storyKey)}">Approve and publish</button></div>`).join(''):'No pending contributions.';
    for(const image of $('moderationList').querySelectorAll('[data-media]')){
      const r=await fetch(`/api/media/${encodeURIComponent(image.dataset.media)}`,{headers:{'X-Curator-Key':key}});
      if(r.ok){image.src=URL.createObjectURL(await r.blob());image.hidden=false;}
    }
    for(const audio of $('moderationList').querySelectorAll('[data-audio]')){
      const r=await fetch(`/api/audio/${encodeURIComponent(audio.dataset.audio)}`,{headers:{'X-Curator-Key':key}});
      if(r.ok){audio.src=URL.createObjectURL(await r.blob());audio.hidden=false;}
    }
  }catch(e){$('moderationList').textContent=e.message;}
});
$('moderationList').addEventListener('click',async(e)=>{const b=e.target.closest('button[data-story]');if(!b)return;const item=b.closest('.moderation-item');b.disabled=true;try{await api(`/api/moderation/${encodeURIComponent(b.dataset.story)}`,{method:'POST',headers:{'X-Curator-Key':$('curatorKey').value},body:JSON.stringify({approve:true,sourceReviewed:item.querySelector('[data-source-reviewed]').checked})});item.remove();toast('Contribution approved and read back.');}catch(err){toast(err.message);b.disabled=false;}});
$('collectionButton').addEventListener('click',async()=>{
  if($('collectionButton').dataset.mode==='archive' && state.task){renderTask(state.task);$('collectionButton').dataset.mode='';$('collectionButton').textContent='▤  Shared archive';return;}
  try{const d=await api('/api/stories');const list=d.stories||[];if(!list.length){toast('The shared archive is empty.');return;}$('resultsTitle').innerHTML='The shared <em>archive.</em>';$('resultsSubtitle').textContent='Cards approved on this server. Sample and community items are labelled.';$('resultCount').textContent=`${list.length} SAVED`;$('mapLabel').textContent='SHARED ARCHIVE';$('approvalBox').hidden=true;renderCards(list);$('collectionButton').dataset.mode='archive';$('collectionButton').textContent='←  Back to your task';}catch(e){toast(e.message);}
});
async function init(){
  initMap();
  try{
    const data=await api('/api/catalog');state.sample=data.places||[];
    const demo=state.sample.map(p=>({...p,sourceMode:'snapshot',distanceMeters:Math.round(meters(30.75,76.81,p.latitude,p.longitude))})).filter(p=>p.distanceMeters<=5000).slice(0,4);
    renderCards(demo);
  }catch(_){$('results').textContent='The sample archive is unavailable.';}
  try{const saved=JSON.parse(sessionStorage.getItem('nishaanTask')||'null');if(saved?.taskKey&&saved?.token){state.taskKey=saved.taskKey;state.token=saved.token;await pollTask();}}catch(_){sessionStorage.removeItem('nishaanTask');}
}
init();
