#!/usr/bin/env python3
"""Build the editable Nishaan presentation from local evidence and artwork."""
from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.dml.color import RGBColor
from pptx.enum.shapes import MSO_SHAPE
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from PIL import Image, ImageOps
from pathlib import Path
import os
ROOT=Path(__file__).resolve().parents[1]; E=ROOT/'docs/evidence'; OUT=ROOT/'docs/Nishaan_Pitch_Deck.pptx'
TMP=Path('/home/user/.cache/nishaan/deck');TMP.mkdir(parents=True,exist_ok=True)
prs=Presentation();prs.slide_width=Inches(13.333333);prs.slide_height=Inches(7.5)
prs.core_properties.title='Nishaan — stories, rooted in place';prs.core_properties.subject='LightHouse Track 03 · local prototype';prs.core_properties.author='Nishaan contributors';prs.core_properties.comments='Conceptual AI-generated imagery and sample data are explicitly labelled.'
DARK='233A2D'; INK='20362B'; MUTED='51675A'; RUST='A96E46'; CREAM='F7F7F1'; WHITE='FFFEFA'; PALE='E9EFE5'; BORDER='D5E0D2'; GOLD='C99C72'; WARM='F5EADF'
def color(x):return RGBColor.from_string(x)
def rect(slide,x,y,w,h,fill,stroke=None,radius=False):
    s=slide.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE if radius else MSO_SHAPE.RECTANGLE, Inches(x), Inches(y), Inches(w), Inches(h));s.fill.solid();s.fill.fore_color.rgb=color(fill)
    if stroke:s.line.color.rgb=color(stroke);s.line.width=Pt(.8)
    else:s.line.fill.background()
    if radius:
      try:s.adjustments[0]=.07
      except Exception:pass
    return s
def text(slide,x,y,w,h,value,size=18,fill=INK,font='DejaVu Sans',bold=False,italic=False,align='left',leading=1.17):
    s=slide.shapes.add_textbox(Inches(x), Inches(y), Inches(w), Inches(h));tf=s.text_frame;tf.clear();tf.word_wrap=True
    tf.margin_left=tf.margin_right=tf.margin_top=tf.margin_bottom=0
    for i,line in enumerate(value.split('\n')):
      p=tf.paragraphs[0] if i==0 else tf.add_paragraph();p.text=line;p.alignment={'left':PP_ALIGN.LEFT,'center':PP_ALIGN.CENTER,'right':PP_ALIGN.RIGHT}[align];p.space_after=Pt(0);p.line_spacing=leading
      for r in p.runs:r.font.name=font;r.font.size=Pt(size);r.font.bold=bold;r.font.italic=italic;r.font.color.rgb=color(fill)
    return s
def line(slide,x1,y1,x2,y2,fill=BORDER,width=1):
    s=slide.shapes.add_connector(1, Inches(x1), Inches(y1), Inches(x2), Inches(y2));s.line.color.rgb=color(fill);s.line.width=Pt(width);return s
def image(slide,path,x,y,w,h,mode='cover'):
    im=Image.open(path).convert('RGB');px=(max(1,int(w*180)),max(1,int(h*180)))
    if mode=='cover': im=ImageOps.fit(im,px,method=Image.Resampling.LANCZOS,centering=(.5,.5))
    else: im.thumbnail(px,Image.Resampling.LANCZOS)
    dest=TMP/(Path(path).stem+'_'+str(len(list(TMP.glob('*'))))+'.jpg');im.save(dest,quality=90,optimize=True)
    return slide.shapes.add_picture(str(dest),Inches(x),Inches(y),width=Inches(w),height=Inches(h))
def base(kicker,title,number,subtitle=None):
    s=prs.slides.add_slide(prs.slide_layouts[6]);s.background.fill.solid();s.background.fill.fore_color.rgb=color(CREAM)
    rect(s,0,0,13.333,.08,RUST);text(s,.65,.31,11,.25,kicker.upper(),10,RUST,bold=True)
    text(s,.65,.75,12,0.66,title,31,INK,'DejaVu Serif')
    if subtitle:text(s,.68,1.46,12,.38,subtitle,14,MUTED)
    line(s,.65,7.13,12.68,7.13);text(s,.65,7.20,8,.16,'NISHAAN   /   LIGHTHOUSE TRACK 03   /   LOCAL PROTOTYPE',8,MUTED,bold=True);text(s,12.05,7.20,.6,.16,f'{number:02}',8,MUTED,align='right')
    return s
def notes(s,n):
    try:s.notes_slide.notes_text_frame.text=n
    except Exception:pass
def chip(s,x,y,w,label,fill=PALE,ink=MUTED):
    rect(s,x,y,w,.32,fill,None,True);text(s,x+.11,y+.08,w-.22,.18,label,9,ink,bold=True)
# 1 — cover
s=prs.slides.add_slide(prs.slide_layouts[6]);s.background.fill.solid();s.background.fill.fore_color.rgb=color(DARK)
image(s,ROOT/'nishaan_server/web/site/assets/heritage-illustration.jpg',7.0,0,6.333,7.5)
rect(s,0,0,7.0,7.5,DARK);text(s,.7,.55,5.7,.3,'LIGHTHOUSE 2026  /  TRACK 03',11,GOLD,bold=True)
text(s,.7,1.55,6.1,.7,'Every place',44,WHITE,'DejaVu Serif');text(s,.7,2.27,6.1,.75,'has a story.',44,'D3AA7E','DejaVu Serif',italic=True)
text(s,.72,3.43,5.7,1.05,'A source-aware heritage agent for curious people and the communities behind a place.',19,'E6EEE4')
line(s,.72,5.46,6.25,5.46,'65806B',1);text(s,.72,5.78,4.5,.35,'nishaan',25,WHITE,'DejaVu Serif',bold=True)
text(s,.72,6.26,5.8,.48,'LOCAL PROTOTYPE  ·  CLOUD DEPLOYMENT PENDING',10,'D3E0D2',bold=True)
rect(s,8.5,6.93,4.5,.35,DARK);text(s,8.65,7.02,4.1,.16,'CONCEPTUAL AI ILLUSTRATION — NOT A REAL PLACE',8,WHITE,bold=True)
notes(s,'The hero illustration was AI-generated and is not a photograph. The prototype is not yet deployed to Serverpod Cloud.')
# 2 — problem
s=base('01 / The opportunity','Stories need context, not confident guesses.',2,'A product hypothesis, informed by desk research — not a measured user study.')
for x,num,title,body in [(0.67,'01','Scattered sources','Place records, articles and memories are not always easy to connect.'),(4.83,'02','Uncertain claims','A fluent summary can sound more certain than its sources deserve.'),(8.99,'03','Community consent','People need control over what they contribute and share.')]:
 rect(s,x,2.25,3.66,2.86,WHITE,BORDER,True);text(s,x+.23,2.54,.6,.25,num,11,RUST,bold=True);text(s,x+.23,2.99,3.2,.46,title,22,INK,'DejaVu Serif');text(s,x+.23,3.65,3.16,1.04,body,16,MUTED)
text(s,.68,5.68,11.7,.55,'Our response: a transparent research and moderation workflow, not an authority on historical truth.',18,INK,'DejaVu Serif',italic=True)
notes(s,'Desk research includes ORF on heritage digitisation and Public History Weekly. No interviews, user counts or adoption figures have been collected.')
# 3 — product
s=base('02 / The experience','Explore a place. See the trail.',3,'A running local interface, with sample cards clearly marked.')
text(s,.7,2.05,4.45,.85,'A question becomes\ninspectable fieldnotes.',23,INK,'DejaVu Serif')
for i,(head,body) in enumerate([('Browse nearby','Map, source link and uncertainty on every card.'),('Watch the agent','A visible history of planning, checks and recovery.'),('Decide together','Approve sharing; moderate community contributions.')]):
 y=3.24+i*.88;text(s,.71,y,.34,.23,f'0{i+1}',10,RUST,bold=True);text(s,1.12,y-.04,3.7,.29,head,16,INK,bold=True);text(s,1.12,y+.25,3.7,.35,body,12,MUTED)
# crop from full-page evidence to the workbench
im=Image.open(E/'desktop-workflow.png').crop((45,1270,1370,2200));im.save(TMP/'workbench.png')
image(s,TMP/'workbench.png',5.72,2.05,6.86,4.8);chip(s,5.95,6.43,2.65,'SAMPLE VIEW  /  LOCAL RUN',WHITE,INK)
notes(s,'Screenshot is a sample task using rules-based planning. A different recording shows a real model call and a simulated outage.')
# 4 — workflow diagram
s=prs.slides.add_slide(prs.slide_layouts[6]);s.background.fill.solid();s.background.fill.fore_color.rgb=color(CREAM)
s.shapes.add_picture(str(E/'workflow.png'), Inches(.08), Inches(.32), width=Inches(13.17), height=Inches(6.76));notes(s,'The agent is user-started. A model selects focus/order but deterministic code validates and runs tools. The user must approve publication. Read-back checks persistence, not history.')
# 5 — adaptation
s=base('03 / A demonstrated agent loop','A failure is visible. So is the recovery.',5,'Recorded on a local test server; the source outage was intentionally injected.')
image(s,E/'demo-agent.png',.7,2.05,7.25,4.18)
text(s,8.31,2.13,3.97,.40,'OBSERVED IN THE RECORDING',10,RUST,bold=True)
for i,(a,b) in enumerate([('Real structured plan','External AI selected an allowed tool.'),('Simulated outage','No claim that a real outage occurred.'),('Labelled fallback','Four sample cards, then explicit approval.'),('4 / 4 read back','Persistence verified, not factual truth.')]):
 y=2.65+i*.84;text(s,8.32,y,3.78,.30,a,15,INK,bold=True);text(s,8.32,y+.29,3.78,.33,b,12,MUTED)
notes(s,'The latest API suite separately saw rules fallback, while this recorded run used a live model. Automation clicked approval. No live two-source success is claimed.')
# 6 — architecture diagram
s=prs.slides.add_slide(prs.slide_layouts[6]);s.background.fill.solid();s.background.fill.fore_color.rgb=color(CREAM)
s.shapes.add_picture(str(E/'architecture.png'), Inches(.42), Inches(0), width=Inches(12.5), height=Inches(7.5));notes(s,'Serverpod serves the website and API, runs the bounded agent, persists task/event/story records to PostgreSQL and stores media privately. Cloud deployment is still missing.')
# 7 — people
s=base('04 / Consent and care','Community stories stay under human control.',7,'Photo and short audio are optional; publication is never automatic.')
for x,num,title,body in [(0.68,'01','Contribute','A source, permission and a place are required. Voice notes include a transcript.'),(4.83,'02','Review','Photos and WAV audio stay private until a moderator reviews and approves.'),(8.98,'03','Withdraw','The owner can unpublish and request media deletion; failed deletion can be retried.')]:
 rect(s,x,2.18,3.65,2.9,WHITE,BORDER,True);text(s,x+.24,2.46,.55,.25,num,11,RUST,bold=True);text(s,x+.24,2.92,3.1,.42,title,23,INK,'DejaVu Serif');text(s,x+.24,3.57,3.12,1.15,body,15,MUTED)
rect(s,.68,5.45,11.95,.72,WARM);text(s,.93,5.67,11.4,.30,'Limits: text and transcripts remain in private history; spoken words are not anonymised.',14,'73583F',bold=True)
notes(s,'JPEG and non-audio WAV metadata are stripped; this does not remove private speech. Storage failure retry has not been fault-injected. No real phone test.')
# 8 — benchmark
s=base('05 / Measured carefully','A policy check, not a claim of truth.',8,'The same 42 hand-designed synthetic candidates were tested against two approaches.')
text(s,.72,2.18,3.1,.32,'SYNTHETIC POLICY AGREEMENT',11,RUST,bold=True)
text(s,.72,2.90,3.0,.45,'Naive accept-all',19,INK,'DejaVu Serif');rect(s,3.76,2.9,6.6,.36,'E1E8DC');rect(s,3.76,2.9,3.14,.36,'B78056');text(s,10.63,2.82,1.45,.5,'20 / 42',22,INK,bold=True)
text(s,.72,3.89,3.0,.45,'Nishaan guard',19,INK,'DejaVu Serif');rect(s,3.76,3.89,6.6,.36,'E1E8DC');rect(s,3.76,3.89,6.6,.36,'3D684A');text(s,10.63,3.81,1.45,.5,'42 / 42',22,INK,bold=True)
rect(s,.72,5.07,11.95,.91,PALE);text(s,.96,5.30,11.4,.47,'20 positive / 22 negative cases. Labels were designed around the validator; results are not representative accuracy.',14,INK)
notes(s,'Baseline: accept the first candidate without checking; guard: the actual candidate policy. Precision and recall are reported only for this synthetic fixture. This is not real-world factual accuracy.')
# 9 — test evidence
s=base('06 / Evidence and limits','Built, exercised and corrected locally.',9,'These builder-authored checks overlap; they are not independent real-world trials.')
for x,n,label,detail in [(0.72,'104 / 104','Dart suite','103 unit + 1 scaffold integration'),(4.88,'88 / 88','API checks','Local test server, synthetic data'),(9.02,'32 / 32','Browser checks','Chromium; emulated phone sensors')]:
 rect(s,x,2.30,3.60,1.86,WHITE,BORDER,True);text(s,x+.24,2.61,3.12,.57,n,29,INK,'DejaVu Serif');text(s,x+.24,3.28,3.1,.25,label,14,INK,bold=True);text(s,x+.24,3.62,3.1,.27,detail,10,MUTED)
rect(s,.72,4.73,11.9,1.04,PALE);text(s,.98,4.98,11.35,.30,'Automated axe: 0 detected violations in 4 states; 1 incomplete category in each.',15,INK,bold=True);text(s,.98,5.34,11.4,.23,'No full accessibility, security, load or real-phone audit has been completed.',12,MUTED)
notes(s,'An earlier SPA 404 masking error, low contrast and an audio CSP issue were found and fixed. Full logs include failures and retests. Test suites should run sequentially in a constrained environment.')
# 10 — competition
s=base('07 / Competitive context','The category already exists.',10,'Differentiation is a hypothesis about workflow and trust, not a novelty claim.')
rows=[('izi.TRAVEL','GPS audio, offline tours and AI features already exist.','Scale and polish are established.'),('VoiceMap','Location-aware walking audio is established.','Nishaan has no full route planner.'),('Museum.cy','Heritage discovery with an AI assistant; prize-winning in another event.','AI plus heritage is prior art.'),('Nishaan','Visible provenance, bounded fallback, approval and moderation.','Unvalidated with real users.')]
for i,(name,what,imp) in enumerate(rows):
 y=2.08+i*.91;rect(s,.72,y,11.9,.76,WHITE if i!=3 else PALE,BORDER,True);text(s,.94,y+.2,2.0,.28,name,15,INK,bold=True);text(s,3.0,y+.15,5.2,.42,what,12,MUTED);text(s,8.45,y+.16,3.85,.40,imp,12,INK)
text(s,.72,6.17,11.8,.33,'Sources: izi.TRAVEL · VoiceMap · Museum.cy / ReInHerit. Details and links in RESEARCH.md.',10,MUTED)
notes(s,'The comparison is desk research. Public claims were not independently tested. Museum.cy was second prize in the separate 2024 ReInHerit Nicosia event.')
# 11 — next steps
s=base('08 / What remains','A promising prototype — not a finished submission.',11,'The official guide requires an accessible GitHub repository and a Serverpod Cloud deployment.')
for i,(status,title,body) in enumerate([('BLOCKED','Deploy and publish','Account holder must deploy, test Cloud, publish the repository and submit the form.'),('NOT YET VALIDATED','Test with people','Real phones, screen readers, informed consent and local field evaluation.'),('NOT YET VERIFIED','Review historical claims','Independent experts and representative cases; read-back is not fact-checking.')]):
 y=2.11+i*1.18;rect(s,.73,y,11.85,1.00,WHITE,BORDER,True);text(s,.95,y+.18,1.83,.22,status,9,RUST,bold=True);text(s,2.93,y+.14,3.18,.33,title,18,INK,'DejaVu Serif');text(s,6.23,y+.17,5.85,.55,body,13,MUTED)
text(s,.73,6.20,11.7,.34,'No verified 95/100 score, user impact, Cloud deployment or final submission is claimed.',14,INK,bold=True)
notes(s,'Post-fix model critiques were 64, 60 and 20 on an internal rubric. They were automated, shared a gateway, and one contained factual errors. They are not official human scores.')
# 12 — source appendix
s=base('Appendix / Sources','Evidence is part of the product.',12,'Public references and local artifacts; see the project documentation for full detail.')
links=[('Official LightHouse × Serverpod build guide','drive.google.com/file/d/18hU9VqRczVMDkk4Jk1Ul4Bp6UCsEou-N/view'),('Event listing and current timeline','unstop.com/hackathons/lighthouse-hackathon-chandigarh-university-cu-ajitgarh-punjab-1809486'),('Serverpod Cloud deployment guide','docs.serverpod.dev/cloud/getting-started/launch'),('Wikimedia API / data licensing','mediawiki.org/wiki/API:Geosearch  ·  wikidata.org/wiki/Wikidata:Licensing'),('Prior art and competitors','izi.travel  ·  voicemap.me  ·  devpost.com/software/museum-cy-the-ultimate-hub-for-cyprus-museums'),('Project evidence and methodology','docs/BENCHMARK.md  ·  docs/JUDGES.md  ·  docs/RESEARCH.md')]
for i,(name,url) in enumerate(links):
 y=2.03+i*.69;text(s,.74,y,4.4,.28,name,14,INK,bold=True);text(s,5.25,y+.03,7.3,.27,url,10,MUTED)
notes(s,'See the repository documents for full URLs, licence notices, datasets, critiques, test logs and the captioned demo. The official numeric judging rubric was not located.')
OUT.parent.mkdir(parents=True,exist_ok=True);prs.save(OUT)
print(f'Wrote {OUT}: {len(prs.slides)} slides, {OUT.stat().st_size} bytes')
