# Research, track selection and competitive context

**Checked:** 20 Dec 2026, Asia/Kolkata. This is desk research, not a user study. No interviews, users, adoption numbers or market-size estimates are claimed.

## Official sources and constraints

- [LightHouse × Serverpod participant build guide](https://drive.google.com/file/d/18hU9VqRczVMDkk4Jk1Ul4Bp6UCsEou-N/view) defines three challenges, requires **meaningful Serverpod use** and **Serverpod Cloud deployment**, and lists an accessible GitHub repository and Cloud URL/project ID for final submission. Its suggested demo is three minutes. It asks participants to open the Gnani voice platform before starting; it does **not clearly state that a Gnani integration is mandatory**. Nishaan does not integrate Gnani.
- The [Unstop listing](https://unstop.com/hackathons/lighthouse-hackathon-chandigarh-university-cu-ajitgarh-punjab-1809486), updated 17 Dec, describes an online agentic-AI event, teams of **2–5**, and a profile form completed by every member with their Unstop email. It displays a **16–25 Dec build/research window**, a **1–10 Jan 2027 demo window with exact time TBA**, and a **30 Dec registration deadline**. The page renders some times in EST, while an older search index showed different stage dates; confirm exact dates and time zone with organizers. Registration is not proven by this work.
- The same listing describes **₹10,000 cash** and **₹5,00,000 in-kind** benefits, not ₹5.1 lakh cash. Eleccio is named as presenter, Chandigarh University is the listing institution, Serverpod is the named technology partner, and Gnani is named in the guide. A complete authoritative sponsor list was not found; do not infer additional sponsorships.
- The [final-project form](https://tally.so/r/Dq1zMl) was viewable at its introduction and requests accurate team/project links and evaluator access. It was not submitted.
- No official numeric judging rubric was found in the accessed material. The 25/25/15/15/10/10 rubric used here is an **internal assessment**, not an organizer claim.

## All three official challenges

| Track | What the guide asks for | Representative guide ideas | Fit and trade-off |
|---|---|---|---|
| **01 Here, Together** | Several devices share a live experience, with rooms, persisted state and Serverpod streams; demo two devices. | CrowdPulse, TogetherDraw, LiveQuiz Arena, CrowdQuest | Strong visual multiplayer effect, but live synchronization and two-device reliability dominate the build; generic polls and quizzes are crowded. |
| **02 Superpowers in Your Pocket** | One or two meaningful phone sensors, Serverpod-backed outcomes, appropriate permissions and a real-phone demo. | PlantVision, ShakeQuest, SoundCanvas, RealityLens | Sensor-first differentiation, but hardware, permissions and on-device tests are critical; no real phone was available here. |
| **03 Hidden in Plain Sight** | Place-tied history or memory, coordinates, location trigger and map, sources, permissions, community stories and media storage. | MemoryMap, CampusChronicles, HeritageWalk, Echoes of India | A bounded research agent, attribution and consent address a credible information-quality gap. Location trigger can also be demonstrated honestly with simulation. |

**Selected: track 03.** This is a design judgment, not a validated ranking or official scoring. The prototype implements source-labelled places, a map, an opt-in browser proximity trigger, community submissions and private photo storage. It now supports consent-based photo and short WAV voice-note storage. It does **not** include native Flutter, Gnani voice, a real-phone test or Cloud deployment. Microphone testing used an emulated browser device.

## Problem hypothesis and evidence limits

Local history can be fragmented across structured datasets, article pages and community memories. Source attribution and local context matter, while automatically generated narratives can imply certainty that the underlying records do not support. These are **product hypotheses**, supported by general reporting and scholarship rather than interviews for Nishaan: [ORF on urban heritage digitisation](https://www.orfonline.org/expert-speak/digitising-urban-heritage-conservation-in-india), [Public History Weekly on public history and tourism in India](https://public-history-weekly.org/11-2023-4/public-history-tourism-india/), and [Indian Express on heritage walks](https://indianexpress.com/article/lifestyle/art-and-culture/is-the-profile-of-delhis-heritage-walks-changing-9361628/). They do not establish demand, causal impact or a measured market size for this prototype.

Nishaan's narrow proposition is **a transparent, source-linked research and moderation workflow**, not the claim that it invented GPS tours, AI itineraries, narration, local history or offline travel. Wikipedia and Wikidata can be incomplete, correlated or wrong. A direct link and a coordinate comparison are not a historian's independent verification.

## Comparators and prior art

| Comparator | Evidence | Implication for Nishaan |
|---|---|---|
| [izi.TRAVEL](https://play.google.com/store/apps/details?id=travel.opas.client&hl=en_US) | Its listing describes GPS-triggered audio, downloadable tours and AI itinerary/story features. | GPS audio, AI and offline features already exist; do not claim these as novelty. Nishaan is smaller and lacks established content/network reach. |
| [VoiceMap](https://voicemap.me/walking-tour-app) | Existing location-aware walking audio tours. | User expectations for polished narration and routing are high; Nishaan currently uses browser text-to-speech and no route planner. |
| [Museum.cy](https://devpost.com/software/museum-cy-the-ultimate-hub-for-cyprus-museums) | Museum discovery with an AI assistant; the [ReInHerit organizer](https://reinherit-hub.eu/hackathonnicosia/) identifies it as the 2024 second-prize winner. | AI plus heritage discovery alone is prior art. Emphasize visible provenance, uncertainty, approval and measurable recovery rather than novelty by association. |
| [Nicosia Light Festival](https://reinherit-hub.eu/hackathonnicosia/) | Organizer identifies it as the 2024 first-prize winner in a different smart-tourism event. | A compelling place-based experience and clear cultural framing can matter; no inference about LightHouse scoring. |
| [CrowdPulse repository](https://github.com/Kabirroy12345/LightHouse_Hackathon) | A publicly visible LightHouse track-01 repository **claims** Serverpod Cloud, live multiplayer, an AI co-pilot and Gnani voice. We did not independently test all claims or find evidence it won. | Competing entries may already show stronger deployment and multi-device polish. Nishaan cannot claim an advantage merely from using Serverpod. |
| [Golconda Fort interactive tour research](https://openaccess.thecvf.com/content_ICCV_2017_workshops/papers/w42/Chelaramani_An_Interactive_Tour_ICCV_2017_paper.pdf) | Earlier work described an interactive personalized heritage tour. | Personalization is prior art; any differentiation must be demonstrated in workflow and trustworthy handling. |

## Validation plan — proposed, not completed

1. With informed consent, observe residents and visitors completing a source-checking task and a proximity-trigger task; record failures and permission confusion.
2. Ask local historians/community stewards to inspect a sampled set of cards against **independent primary or institutional sources**, including contested names and coordinates.
3. Compare a representative unfiltered retrieval baseline with the guarded workflow using pre-registered case labels and report false rejections as well as false acceptances.
4. Test on real Android/iOS devices, low connectivity, screen readers and multilingual settings; capture consent and withdrawal expectations.
5. Do not claim impact or statistical significance until a suitable sample and methodology exist.
