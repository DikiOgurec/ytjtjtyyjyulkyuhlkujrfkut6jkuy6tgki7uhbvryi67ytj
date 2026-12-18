# NAVRION — production bible 0.1

## Direction
A working harbor, understood one sound at a time. The pleasure is in learning to hear a blocked intake before the alarm goes off, and seeing the ferry you saved on the water next morning. No arbitrary repair timers. Trade an extra tide at the berth against the cost of sending a crew out with an unexplained fault. Rust orange against wet slate; company stencils and ruled logbooks. Build the score from bowed steel, distant fifths and the pulse of a four-stroke diesel. Never obscure a diagnostic sound with music.

## People
Alex Vale grew up above the ferry ticket office, drawing engines on discarded timetables. Three failed applications later, Alex has a trainee pass, borrowed sockets and $80. Mara Venn, supervisor and former salvage diver, keeps a drawer of parts she misdiagnosed and asks trainees to add to it. Electrician Olek Bryn sends his daughter recordings of ships and fears losing the night shift. Captain Iva Rook kept the island route open during the flood; she knows exactly which passengers a cancellation strands. Director Sen Holt mortgaged the yard to convert the fleet and needs a clean inspection. Apprentice Jo Pell knows the stores better than the foreman but conceals a reading difficulty. Let Jo teach the player visual identification rather than play this for laughs.

## Veyra Sound — walkable target map (north up)
```
Hill flats/home -- tram -- college/certification -- admin & dispatch
     |                       |                        |
market/tools --- foundry street --- workshop -------- dry dock
     |                       |                        |
warehouses ------ cargo cranes -- Pier 04 / Kestrel -- ferry landing
============================ channel ======================= island
```
Shift changes move crowds between gates, café and tram. Night brings reefer loads and harbor pilots. Ferry cancellations leave queues. Yard doors, gangways and ladders stream interiors. Home: rest, keep souvenirs and replay sound samples. College: practice on cutaways. Supplier: rent before buying. Warehouse: trace batches. Harbor master: weather and tide windows. Three target ships share interfaces, not layouts: supply boat Kestrel, ferry Linnet and salvage tug Nine Bells.

## Story and playable objectives (targets, not measured runtime)
1. First Shift (30 min). Meet Mara, sign out a kit, trace Kestrel's hot auxiliary to a fouled basket, test and file. Keep the blue packing fiber as evidence.
2. Second Ear (40). Record Nine Bells at idle with Olek. Isolate belt slap from bearing knock by comparing spectra. Jo recognizes the fiber from a rebuilt pump.
3. Island Rate (45). First solo ferry call. Trace a restricted fuel return, borrow or buy a gauge. Staying to verify the repair earns Iva's trust but misses the last tram.
4. Slack Water (50). Storm outage: route backup power between cold stores and the passenger terminal, then recover the other bus. Later conversations remember who waited.
5. Batch 19 (45). Trace repeated contamination to temporary transit plugs. Jo signed the manifest, not the installation. Prove it with photos and serials or accept a quiet recall and lose crew trust.
6. The Long Lift (70). Dry-dock conversion. Delegate electrical and hydraulic work based on relationships. Align the shaft, flush all branches and commission at three loads. The fibers came from a hurried flood repair by Mara herself.
7. Next Horizon (50). Present records at trials. Negotiate an island service cooperative or take Holt's lead engineer post. Both endings revisit the ferry office; the timetable now carries Alex's own maintenance windows. Free contracts continue.

## Systems and balancing
Dispatch → crew interview → reproduce under controlled conditions → isolate and verify safe → instrument → choose cause → disassemble → service → restore guards → test against spec → sign. Educational abstractions, not real procedures. Track flow resistance, pump head, heat load, pressure and temperature at fixed ticks. Fault definitions own expected readings, safe preconditions, parts, tool tags and test tolerances. Reject unsafe actions with an explanation. Beginner cards reveal tolerances, later manuals require cross-reference. A ship's **sound passport** stores baseline recordings and annotated readings; a **part genealogy** lets a cheap seal reappear across contracts. These two systems take priority over drivable vehicles.

Generate side orders from reachable vessel × certified task × compatible fault, excluding last three pairs. Examples: overnight reefer alternator, tug hose leak, battery load test, relief delivery. Pay labor + urgency + evidence bonus; reserve loaner tools so cash never blocks progression. XP thresholds 0/100/350/800/1500/2500 from trainee through lead. Certifications gate energized diagnostics and lifting. Sleep advances to shift; meals improve steady-hand assistance, never halt movement. Rain changes visibility and deck access. NPC schedules yield to mission appointments.

## Engineering / roadmap
Godot 4.8 GDScript, compatibility renderer for web; target Windows renderer after GPU profiling. React hosts browser launch/settings/saves, Godot owns simulation. Keep translated data separate. Native entry must run without browser APIs. Version snapshots; validate prior to load. Production split into streamed districts, CharacterBody controller, interactable components, fault Resources, event-driven journal, audio buses and atomic rotating saves. Batch repeated props with MultiMesh; measure frame time on integrated GPU before increasing detail. Target 60 Hz at 1080p, not yet measured.

1 preproduction: validate repair loop with engineers. 2 foundation: controls, locale, persistence. 3 first shift: contiguous yard/workshop/boat and testable report. 4 extract reusable fault graph, economy and routines. 5 author campaign and regression paths. 6 replace primitives, weather, mix, profile. 7 voice bake and localization review. 8 repeated saves, corrupt files, low-end GPUs, accessibility, Windows QA and signing. Exit each phase only after playthrough and regression review.

## Asset register and risks
First: harbor key art, custom wordmark, dock modules, crane, workshop, Mara, boat hull, bulkheads, engine, baskets, hand tools, UI glyphs, harbor loop, test tones. Next: rigged workers with PPE, 3 ship kits, 12 machinery families with cutaways, wet/dry material sets, decals, localized signage, voice contracts, machinery recordings. Record license and provenance before shipping. Risks: scope (prove one boat before scaling), unsafe instruction (expert review), browser memory/download (single-thread, on-demand), save drift (fixtures per version), voice consent/cost (offline authorized bake only), translation overflow (long-string layouts), repetition (persistent ship histories). Never ship keys. No live service required for gameplay.

## Gate log
IN PROGRESS: design, foundation and first shift. NOT STARTED: remaining campaign, production art, dynamic economy, Windows qualification. See QA.md for build-specific checks. IMPLEMENTED means present, TESTED means observed under stated conditions, POLISHED requires acceptance review.
