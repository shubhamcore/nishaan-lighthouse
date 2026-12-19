#!/usr/bin/env python3
"""Three blind, separate external model calls against the same non-personal dossier.
Outputs are AI critiques, not independent human judges. Providers may retain prompts.
"""
import concurrent.futures,json,sys,urllib.request,urllib.error
from datetime import datetime,timezone
from pathlib import Path
root=Path(__file__).resolve().parents[1]
dossier=Path(sys.argv[1]) if len(sys.argv)>1 else root/'docs/evidence/judge-dossier.txt'
destination=Path(sys.argv[2]) if len(sys.argv)>2 else root/'docs/evidence/judges-raw.json'
prompt=dossier.read_text()
models=['upstage/solar-mini-4-5-free','nvidia/nemotron-3.5-super-vl:free','nvidia/nemotron-3.5-lightning:free']
def run(model):
    payload={'model':model,'messages':[{'role':'user','content':prompt}], 'temperature':0.1,'max_tokens':1400,'reasoning':{'enabled':False,'effort':'none'}}
    request=urllib.request.Request('https://ai-gateway.kilo.ai/api/v1/chat/completions',data=json.dumps(payload).encode(),headers={'Content-Type':'application/json'})
    try:
        with urllib.request.urlopen(request,timeout=60) as response: data=json.load(response)
        choice=(data.get('choices') or [{}])[0]; text=(choice.get('message') or {}).get('content') or ''
        try: parsed=json.loads(text.removeprefix('```json').removesuffix('```').strip())
        except Exception: parsed=None
        return {'requestedModel':model,'returnedModel':data.get('model'),'finishReason':choice.get('finish_reason'),'content':text,'parsed':parsed,'usage':data.get('usage')}
    except Exception as e: return {'requestedModel':model,'error':str(e)}
with concurrent.futures.ThreadPoolExecutor(max_workers=3) as pool: results=list(pool.map(run,models))
out={'timeUtc':datetime.now(timezone.utc).isoformat(),'provider':'Kilo Gateway; three separate model calls, not human judges','results':results}
destination.write_text(json.dumps(out,indent=2))
for r in results:
    p=r.get('parsed') or {};scores=p.get('scores') or {};total=sum(v for v in scores.values() if isinstance(v,int)) if scores else None
    print(r['requestedModel'], 'parsed',bool(p),'total',total,'error',r.get('error',''))
