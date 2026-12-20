# Three-minute Nishaan demo

The [refined local recording](evidence/nishaan-refined-demo.mp4) shows actual live source retrieval, a provider fallback, a cited disagreement, scripted approval and a separate labelled outage simulation. The [observations](evidence/refined-demo-observations.json) identify the decisions that actually ran. The [paired tool traces](evidence/paired-benchmark.json) capture real contextual model choices under source replay. Use the talk track below when the live provider is available.

| Time | On screen | Talk track |
|---|---|---|
| 0:00–0:20 | Nishaan home and workbench | “A place can have an official designation, competing historical dates, and a personal memory. Nishaan puts the source beside each claim.” |
| 0:20–0:55 | Chandigarh, 5 km. Enter “Find modernist architecture and compare founding years and World Heritage designation.” Enable **Use live AI research** and start. | “The model chooses from the tools available at each step. The service restricts network destinations and validates the choices. The timeline shows whether the model or local policy chose each action.” |
| 0:55–1:30 | Point to the actual discovery, source checks and tool outcomes. Open a Capitol Complex card if returned. | “The UNESCO record gives the inscription year for the larger listed property. We keep that distinct from the date this site was founded or built.” Show the source link and the card's evidence label. |
| 1:30–2:05 | Open a prepared New Delhi research task using “Compare construction dates for Jantar Mantar” with coordinates 28.63, 77.22 and radius 2 km. Expand **Construction year**. | “The published survey inventory attributes 1710 and 1724 to different historical accounts. The tourism ministry gives 1724. The card attributes these dates and labels this evidence as a curated reference.” |
| 2:05–2:35 | Show a recovery observed during this run if a provider fails. Otherwise show the documented refused-connection test and call it a local fault test. | “After a bounded retry for a connection failure, search continues with available evidence. Sample results are always labelled.” |
| 2:35–3:00 | Approve the live cards. Open shared archive and expand the same claim. | “A person controls publication. The backend reads the inserted rows back from PostgreSQL, and the archive still shows each claim’s citation.” |

If the model falls back, name the actual decision path. If the run has no live result, leave the timeline visible and show the saved live benchmark evidence with its date. Keep demo credentials outside the browser recording and use disposable, clearly labelled content when publishing or testing withdrawal.
