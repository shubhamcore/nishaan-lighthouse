#!/usr/bin/env python3
"""Create the project report PDF from verified local evidence."""
from pathlib import Path
from reportlab.platypus import SimpleDocTemplate,Paragraph,Spacer,PageBreak,Table,TableStyle,Image,KeepTogether
from reportlab.lib import colors
from reportlab.lib.styles import getSampleStyleSheet,ParagraphStyle
from reportlab.lib.enums import TA_CENTER,TA_LEFT
from reportlab.lib.units import inch
from reportlab.lib.pagesizes import A4
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.utils import ImageReader
from PIL import Image as PImage,ImageOps
root=Path(__file__).resolve().parents[1]; assets=root/'nishaan_server/web/site/assets/fonts'; ev=root/'docs/evidence'; out=root/'docs/Nishaan_Project_Report.pdf'
pdfmetrics.registerFont(TTFont('DMSans',str(assets/'dm-sans-normal-400.ttf')));pdfmetrics.registerFont(TTFont('DMSansBold',str(assets/'dm-sans-normal-700.ttf')));pdfmetrics.registerFont(TTFont('DMSerif',str(assets/'dm-serif-display-normal-400.ttf')))
pdfmetrics.registerFontFamily('DMSans',normal='DMSans',bold='DMSansBold',italic='DMSans',boldItalic='DMSansBold')
ink=colors.HexColor('#20362b');muted=colors.HexColor('#4f6355');rust=colors.HexColor('#a96e46');pale=colors.HexColor('#edf3e9');warm=colors.HexColor('#f6e9dd');border=colors.HexColor('#d8e2d4')
styles={
 'k':ParagraphStyle('K',fontName='DMSansBold',fontSize=9,leading=13,textColor=rust,spaceAfter=8),
 'title':ParagraphStyle('TitleX',fontName='DMSerif',fontSize=32,leading=37,textColor=ink,spaceAfter=13),
 'h':ParagraphStyle('HeadX',fontName='DMSerif',fontSize=22,leading=27,textColor=ink,spaceAfter=9),
 'sub':ParagraphStyle('SubX',fontName='DMSansBold',fontSize=11,leading=15,textColor=ink,spaceBefore=8,spaceAfter=4),
 'body':ParagraphStyle('BodyX',fontName='DMSans',fontSize=9.5,leading=14.5,textColor=muted,spaceAfter=8),
 'small':ParagraphStyle('SmallX',fontName='DMSans',fontSize=8,leading=11.5,textColor=muted,spaceAfter=4),
 'cell':ParagraphStyle('CellX',fontName='DMSans',fontSize=8.5,leading=12,textColor=ink),
 'cellb':ParagraphStyle('CellBoldX',fontName='DMSansBold',fontSize=8.3,leading=11.5,textColor=ink),
 'big':ParagraphStyle('BigX',fontName='DMSerif',fontSize=16,leading=22,textColor=ink,spaceAfter=9),
}
def P(v,kind='body'):return Paragraph(v,styles[kind])
def section(k,title,intro=None):
 flow.extend([P(k,'k'),P(title,'h')]);
 if intro:flow.append(P(intro))
def tbl(rows,widths,header=True):
 data=[]
 for ri,row in enumerate(rows):data.append([P(str(v),'cellb' if header and ri==0 else 'cell') for v in row])
 t=Table(data,colWidths=widths,repeatRows=1 if header else 0,hAlign='LEFT')
 t.setStyle(TableStyle([('BACKGROUND',(0,0),(-1,0),pale if header else colors.white),('GRID',(0,0),(-1,-1),.5,border),('VALIGN',(0,0),(-1,-1),'TOP'),('LEFTPADDING',(0,0),(-1,-1),8),('RIGHTPADDING',(0,0),(-1,-1),8),('TOPPADDING',(0,0),(-1,-1),7),('BOTTOMPADDING',(0,0),(-1,-1),7)]));return t
def box(t,fill=pale):
 a=Table([[P(t,'body')]],colWidths=[486]);a.setStyle(TableStyle([('BACKGROUND',(0,0),(-1,-1),fill),('LEFTPADDING',(0,0),(-1,-1),12),('RIGHTPADDING',(0,0),(-1,-1),12),('TOPPADDING',(0,0),(-1,-1),9),('BOTTOMPADDING',(0,0),(-1,-1),2)]));return a
def footer(canvas,doc):
 canvas.saveState();w,h=A4;canvas.setStrokeColor(border);canvas.line(54,43,w-54,43);canvas.setFont('DMSansBold',7);canvas.setFillColor(muted);canvas.drawString(54,29,'NISHAAN  /  LIGHTHOUSE TRACK 03  /  LOCAL PROTOTYPE');canvas.drawRightString(w-54,29,str(doc.page));canvas.restoreState()
doc=SimpleDocTemplate(str(out),pagesize=A4,rightMargin=54,leftMargin=54,topMargin=48,bottomMargin=55,title='Nishaan Project Report',author='Nishaan contributors')
flow=[]
# Cover
flow += [P('LIGHTHOUSE 2026  /  TRACK 03','k'),P('Every place has a story.','title'),P('Nishaan is a source-aware heritage discovery agent that keeps its sources, uncertainty and human decisions visible.','big')]
hero=PImage.open(root/'nishaan_server/web/site/assets/heritage-illustration.jpg').convert('RGB');hero=ImageOps.fit(hero,(1200,400),method=PImage.Resampling.LANCZOS,centering=(.5,.47));hp=Path('/home/user/.cache/nishaan/report-hero.jpg');hp.parent.mkdir(parents=True,exist_ok=True);hero.save(hp,quality=90)
flow += [Image(str(hp),width=486,height=162),Spacer(1,4),P('Conceptual AI-generated illustration — not a photograph of a real place.','small'),Spacer(1,10),box('<b>STATUS:</b> Working local prototype. Serverpod Cloud deployment, an accessible GitHub repository and the final submission remain incomplete.',warm),Spacer(1,12),P('20 December 2026 IST  ·  Evidence and implementation report','small'),PageBreak()]
# Product and context
section('01  /  PROBLEM AND POSITION','A product hypothesis, not a proven impact','Local heritage may be distributed across structured data, articles and community memories. A fluent narrative can sound more certain than its source. Nishaan makes the research path and limits visible. No users or experts were interviewed for this project.')
flow += [P('Track and requirements','sub'),P('The official guide’s Track 03 asks for location-tied stories, sources, permission, a map, community contributions and Serverpod media storage. The prototype uses a responsive web interface, not native Flutter. The guide mandates meaningful Serverpod use and deployment to Serverpod Cloud.'),P('Prior art is real','sub'),tbl([
 ['Comparator','What it establishes'],
 ['izi.TRAVEL','GPS-triggered audio, downloadable tours and AI-related features already exist.'],
 ['VoiceMap','Location-aware walking audio tours are an established category.'],
 ['Museum.cy','A separate smart-tourism project combines museum discovery with AI; it won second prize in the 2024 ReInHerit Nicosia event.'],
 ['Nishaan','Proposed distinction: a bounded, source-labelled research and consent workflow. This has not been validated with users.']],[115,371]),Spacer(1,11),P('Sources: official <link href="https://drive.google.com/file/d/18hU9VqRczVMDkk4Jk1Ul4Bp6UCsEou-N/view">build guide</link>; <link href="https://izi.travel/en/app?lang=en&amp;locale=en">izi.TRAVEL</link>; <link href="https://voicemap.me/walking-tour-app">VoiceMap</link>; <link href="https://reinherit-hub.eu/hackathonnicosia/">ReInHerit organizer</link>.','small'),PageBreak()]
# architecture
section('02  /  SYSTEM AND WORKFLOW','A bounded agent with a person in control','A user starts a research task. The optional AI planner proposes one read-only tool call; deterministic code validates it, retrieves source data, evaluates candidates, adapts to failures and waits for explicit publication approval.')
flow += [Image(str(ev/'architecture.png'),width=486,height=291.6),Spacer(1,9),P('The backend is Serverpod 4.2 and PostgreSQL; tasks, histories and records persist. Private Serverpod storage holds community photos and short WAV files. Opt-in device proximity remains in the browser.','body'),box('<b>What verification means:</b> after approval, a separate database read compares saved URLs and coordinates. This confirms persistence, not historical truth.'),PageBreak()]
# evidence
section('03  /  TESTS AND BENCHMARK','Evidence, carefully scoped','The latest checks ran locally on builder-authored synthetic data. They overlap and are not independent real-world trials.')
flow += [tbl([['Suite','Result','Scope'],['Dart','104 / 104','103 unit tests plus one scaffold greeting integration test'],['HTTP API','88 / 88','Test-mode Serverpod; malformed inputs, byte limits, moderation, media and withdrawal'],['Browser','32 / 32','Chromium desktop/mobile; emulated location and microphone'],['Automated axe','0 detected','Four browser states, each with one incomplete category; not a full accessibility audit']],[100,95,291]),Spacer(1,12),P('42 synthetic policy cases','sub'),tbl([['Method','True positive','True negative','False positive','Agreement'],['Naive accept-all','20','0','22','20 / 42'],['Nishaan guard','20','22','0','42 / 42']],[140,90,90,90,76]),Spacer(1,9),P('The case labels were hand-designed around the policy: 20 supported and 22 unsupported. This demonstrates agreement with those labels, not representative performance or historical accuracy. The baseline is deliberately simple.'),P('In a recorded run, a real model call preceded a simulated source outage, four sample cards and 4/4 database read-back. A separate live run reached Wikipedia but not Wikidata enrichment. A later model request fell back to rules.','body'),PageBreak()]
# safety and review
section('04  /  SAFETY AND CRITICAL REVIEW','Consent, limitations and candid feedback')
flow += [P('What is implemented','sub'),P('Publication requires task-owner approval. Community stories need consent, a place and an HTTPS reference; the URL is not automatically fact-checked. A moderator reviews private photos and voice notes with contributor-supplied transcripts. JPEG metadata and non-audio WAV chunks are removed, but spoken content is not anonymised.'),P('Withdrawal and data boundaries','sub'),P('The owner can unpublish a community contribution and request deletion of both media files; a retry is available on failure. Text and transcripts remain in private task history. There is no complete erasure, abuse-reporting or retention workflow, and storage deletion failures were not fault-injected.'),P('Three separate AI critiques','sub'),tbl([['Reviewer','Before fixes','After fixes'],['Upstage Solar Mini','59 / 100','64 / 100'],['NVIDIA Nemotron Super VL','54 / 100','60 / 100'],['NVIDIA Nemotron Lightning','50 / 100','20 / 100']],[260,113,113]),Spacer(1,10),P('These are automated reviews on an internal rubric, not official human scores; all calls used one gateway and two models share a family. The post-fix Lightning response incorrectly claimed that sources, consent and a map/location trigger were absent. Scores therefore cannot be treated as reliable measures of improvement.'),box('<b>Unresolved across the reviews:</b> no Cloud deployment, accessible repository, real-phone/user study, independent historical review, production security audit or durable distributed queue.',warm),PageBreak()]
# handoff
section('05  /  HANDOFF','What must happen before submission','The account holder must complete the mandatory deployment and repository steps; this report is not evidence that the project was submitted.')
flow += [P('1. Confirm participation and timing','sub'),P('Confirm team registration, member details, organizer deadlines and time zone using the live <link href="https://unstop.com/hackathons/lighthouse-hackathon-chandigarh-university-cu-ajitgarh-punjab-1809486">Unstop listing</link>. The guide’s suggested pre-start steps and disclosure rules should be checked directly.'),P('2. Deploy and verify','sub'),P('Authenticate to Serverpod Cloud outside this conversation; follow the <link href="https://docs.serverpod.dev/cloud/getting-started/launch">official launch guide</link>. Verify migrations, storage, permissions, media, moderation and read-back on the actual HTTPS deployment. Do not enable test mode or use a dummy curator key publicly.'),P('3. Publish and submit','sub'),P('Create an accessible GitHub repository, exclude local databases and secrets, verify the repository and Cloud links while signed out, then complete the <link href="https://tally.so/r/Dq1zMl">official submission form</link> with real details and retain confirmation. No form has been submitted here.'),P('4. Validate beyond the prototype','sub'),P('Test real Android/iOS devices and assistive technology, obtain consented user feedback, commission independent historical review, and add identity, retention, abuse controls, distributed limiting, queue recovery and security review before production use.'),Spacer(1,12),box('<b>Honest conclusion:</b> a tested local prototype exists; 95% completion or a 95/100 contest score is not supported by current evidence.',warm),Spacer(1,15),P('Full source, diagrams, test logs, demo script and 30 judge questions are in the accompanying project folder.','small')]
doc.build(flow,onFirstPage=footer,onLaterPages=footer);print('Wrote',out,'bytes',out.stat().st_size)
