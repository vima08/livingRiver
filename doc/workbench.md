# Living River workbench

## Milestone 11 — technical review passed

One optional raft handoff on Koya–Luma with a recoverable miss and the existing saved food delivery as the only reward authority. The comparison uses the milestone 10 source snapshot in `tmp/m11-baseline` from HEAD `61cec1599feed9288135afcc34f792df1bbfe795` with local plan edits. Separate builders prototyped the reach and authored native art. Independent critics reviewed motion, bilingual presentation, recovery and performance.

The standalone geometry prototype passed at 30, 60 and 120 Hz. Releases from the sampled west/east launch lines led to x≈460 (crew) and x≈538 (recovery) at y=−14704 in 13.58–13.60 seconds. The sweep covers bank, rock and boat contacts, repeated and outside launches, and the drift deadline. Site geometry and current are shared by the boat, raft and editor previews. The current ends 68 units before the Luma docking circle starts. Drift, catch and a pending recovery each reserve the single manifest food item. The existing dock transaction commits it. Pausing freezes drift and returning to the map resets the raft. [Native preview](evidence/raft11-builder-preview-launch.png)

The first full 60 Hz test overshot the recovery pocket. Moving its braking point upstream let the starter approach through the outer lane and retrieve from calm water below the pocket. Recovery uses the existing low dock-speed limit with cruise off, so a raft blocked mid-flow can also be reached while drifting alongside. Final fixed-step full legs from Koya finished with hull 100, +60 support, no pending cargo and Luma saved: direct 77.47 s / 47.20 fuel, catch 92.93 s / 38.65 fuel, and recover 94.93 s / 37.45 fuel. These scripted trips use normal boat simulation and stage no in-leg positions. [Full raft trips](evidence/raft11-journeys.json)

The frozen and candidate builds both complete the 15-case route regression, including all seven jobs, both island choices and a partial delivery. Twelve rows match exactly. The new bounded current shortens direct Koya–Luma and two Neri–Luma variants by 0.25–0.45 s and retains 0.22–0.30 more fuel. Hull, rewards and checkpoints match for all 15. [Route comparison](evidence/raft11-journey-comparison.txt)

The 30/60/120 Hz physical-input suite passed out-of-pocket and moving G, E+G, duplicate G, pause/Settings and R/End in all four phases. Independent normal-clock motion **PASS** at 1280×720, with staged approaches and physical keys. Catch and miss each took 13.60 simulation seconds (13.58/13.51 wall seconds). The minimum surface clearance was 7 units at release and 141.76/62.30 while following. Following on the east side, calm-water retrieval below the pocket, and direct docking all finished with hull 100 and +60 support. An initial west-side attempt hit the existing bank. The drift prompt now recommends passing right, and raft notices sit above the footer to clear the recovery view. An offscreen arrow shows the raft bearing and distance. [Motion review and CSV](evidence/raft11-motion-review.md)

The editor import and 120-frame headless startup exited 0 with only the known certificate-store diagnostic. Normal-clock cruise, localization, settings, the offline audio mixer, drone, waterfall, whirlpool, hippo and standalone raft suites passed. No human handling or listening review has been performed for this milestone.

Independent bilingual presentation **PASS** at native 1280×720 and 960×540 in both languages. The 212 runtime and 45 final recheck assertions cover launch alignment, drift, bearing, crew catch, miss, pickup and dock confirmation. The first pass showed that the inherited recovery confirmation box hid the boat. The final recheck confirms that the bottom banner and early bearing leave the nearby boat and cargo visible. The launch prompt names the visible left arrows. Part of the crew sign enters the view only after following. Profile-free editor preview poses and the standalone native gallery passed without starting audio. [Bilingual review](evidence/bilingual11-review.md) · [Russian recovery confirmation](evidence/bilingual11-recheck-ru-960-11-recovered.png)

Independent save and recovery **PASS** on 72 isolated real-file checks and a fresh-process reload. Drift, catch, miss, recovery, R and End leave the expected exact profile bytes. A deliberately blocked write retains the secured raft and pending food. Retrying E commits one authorized 60-support receipt and the Luma checkpoint. The final direct, catch and recovered profile files hash identically. Valid v1/v2 migration and future-save protection also pass. The critic staged positions for the transaction checks. [Save and recovery review](evidence/raft11-save-recovery.md)

Independent renderer review **PASS**. Opposite test orders on the native 1280×720 Compatibility renderer compare the static raft reach, unaffected whirlpool, and matching release-to-catch camera replay. Across 7,200 steady intervals, the maximum was 26.465 ms, with zero intervals over 33.333 ms. The whirlpool control matched every draw count and measured 1.90% lower pooled mean frame time. The raft reach added 13.88 mean draws and 0.71 ms (+11.04%) pooled mean frame time. The two orders measured +20.83% and +1.06%. The replay added 0.59 ms (+9.25%) pooled mean, and its p95 improved in both orders. The same-process layer probe isolated a 0.75–1.00 ms local cost from the new visible art, with zero intervals over 33.333 ms. The shipping build retains the full cues, native art, and existing renderer caches. Each benchmark process recorded one first-frame startup spike above 33.333 ms. These uncapped measurements cover one NVIDIA MX150 and matched paths. The replay measures frame rendering using recorded production poses and excludes live collision cost. [Performance review and raw measurements](evidence/performance11-review.md)

## Milestone 10 — technical review passed

Objective: one optional drone flight from a secure mooring below the waterfall. The milestone 9 working source was frozen in `tmp/m10-baseline` from HEAD `1ed3043de3c8914f164a0562b7c836ee22dff339` and local planning edits. Separate builders survey the real reach and author editable scenes. The lead owns flight, boat and input handoff, and localized survey UI. A fresh performance critic prepares matched sweeps. User playtest timing remains at the user's discretion.

The surveyed mooring is centered at (510, −22800) and measures 144×156 units. It sits below the southern divider tip in zero current, with at least 150.45 units of bank clearance and 477.00 of rock clearance in the surveyed braking strip. Heavy starter and upgraded stops from 155/190 units/s pass at 30, 60 and 120 Hz. A staged normal-clock graphical W/S approach in Luma–Koya stops the capsule inside the box with full hull. [Mooring capture](evidence/scout10-staged-mooring.png)

The graphical graybox preceded gameplay integration. It reached both original survey points, returned in 5.57 s manually and 11.65 s automatically with 0.35 s reserve. The independent flight critic found the original sketch cut off the far bend, so both lines now extend to the actual north rejoin, and the bypass scan point sits past the divider tip. The mooring and waterfall geometry are unchanged. Geometry and return tests pass on the expanded bounds. The 12 corner tests at 30/60/120 Hz reach every edge with positive charge and return at 0.33 s or more.

Flight state is local to a leg. The boat keeps its exact moored position, fuel and gear while the drone flies. Contract time and battery advance while running and freeze during pause/Settings. Returning restores the boat camera, with release guards for flight, gear and docking inputs. A reachable scan creates the corresponding route line and a navigation cue. F toggles the revealed schematic after return within the reach. The native drone and mooring scenes and three save-free preview poses are available in Godot. [Native preview](evidence/scout10-preview-1.png)

Root fixed-step full Luma–Koya runs on the expanded site pass skip, manual recall and automatic return. All finish with hull 100, exactly +100 support and Koya saved. Runs take 77.88, 86.48 and 90.33 s, with 46.91, 46.40 and 46.40 fuel at arrival. Return reserves are 4.200 s manual and 0.350 s automatic. The pause, Settings, unsafe/used launch and southbound guards pass in the focused run. Logs: `tmp/m10-scout10_checks.log`, `tmp/m10-scout_site10.log`. Normal-clock product and bilingual reviews are underway.

First graphical bilingual review found that the scan targets begin offscreen, and the bypass's existing diamond could look like the more distant scan marker. The HUD now points toward the next scan with a bearing arrow and names the ramp or bypass exit. After both scans it prompts F recall.

The frozen baseline and no-flight candidate emitted 15 complete journey rows each, with zero differences in their recorded route, timing, fuel, hull, support or checkpoints. This includes all seven jobs, both island alternatives and a partial delivery. [Journey comparison](evidence/scout10-journey-comparison.txt) · [Candidate runs](evidence/journey10-viability.json). Headless geometry, catalog localization, cruise, settings, audio and offline loop suites also passed. No listening judgment was made.

Independent bilingual presentation: **PASS** after rework. Both EN/RU cases passed at native 1280×720 and 960×540, with 42 final captures. The arrow directs players to out-of-view targets, and the completion prompt changes to F recall. The actual view shows both routes rejoin beyond the divider. Manual and battery-reserve return text, battery, Settings/pause freeze, and retained F overlay are legible. The reviewer staged the initial approach and used normal-clock Input Map events from there. [Bilingual review](evidence/bilingual10-review.md) · [Russian survey](evidence/bilingual10-ru-960-05-both.png)

Independent flight's first normal-clock integration trace returned home precisely, in 8.067 s manual and 11.650 s automatic with positive charge. Held W/D/E/9/F remained suppressed through return. Fresh W, phase-specific physical R and ending a paused return behaved as planned. Two fixture assertions sampled too early or treated a rendered-frame skip as a physics step. The critic retained that run and is correcting the sampling before a final verdict. The renderer critic is benchmarking the frozen source in the meantime.

The flight critic found a separate production camera issue during telemetry review. If F recalled a hovering drone at the mooring, the old flight-only camera lead had already moved the framing. Immediate touchdown snapped it back by 160 units. Both phases now use distance-dependent lead, and stationary recall moves the camera by 0.00 units. The initial performance rows and old regression captures are retained by source revision.

Independent flight/gameplay: **PASS**. The final normal-clock fixture exits 0 with 46 graphical checks, using a staged approach and physical input events. Manual recall after both surveys takes 8.050 s and lands with 3.950 s of battery. Automatic recall from the far northeast corner takes 11.650 s and lands with 0.350 s. The critic verified the actual route rejoin, pause, input handoff, short stationary recall, and all three full fixed-step Koya delivery variants. The 32 home/edge combinations at each of 30/60/120 Hz return with at least 0.3333 s. [Flight review](evidence/flight10-review.md)

Independent persistence and recovery: **PASS** after 398 assertions. The isolated fixture checked exact profile bytes through all flight phases, F toggles, reserve loss, R and End run. A failed Koya dock write retained cargo and the Luma checkpoint. Its retry committed exactly +100 and reloaded at Koya in a fresh process. Existing all-contract persistence, v1/v2 to v3 migration, adversarial profiles and Neri recovery also pass. [Recovery review](evidence/recovery10-review.md)

Camera-fixed headless import, 120-frame startup, focused scout and localization checks passed before the interruption. The renderer critic resumed the held control and replay comparisons after renewal. Original mooring/control/flight measurements remain under their original source label.

Independent renderer review: **PASS** for the measured scope after investigation. The first mooring sweeps add seven draws and have paired mean differences of −18.7%/+10.6%. The control's initial +13.5%/+26.8% means reverse to −9.87%/−10.36% with identical per-frame draw counts on the repeated camera-fixed control. The corrected replay averages 7.520/6.570 ms versus 5.137/5.133 ms, an extra 1.39–2.38 ms and 35.51 draws. The same-process diagnostic attributes 18.480 draws to the native drone, 11.468 to survey world art, and 5.565 to the remaining changes including the HUD. Whole-layer timing in that probe adds 0.303–0.594 ms with process variation retained. All 12,000 production and 3,600 diagnostic steady intervals recorded across the series are at or below 19.972 ms. Startup data and the local replay cost are reported separately. [Performance review](evidence/performance10.md)

A final low-fuel probe found that fuel exhaustion immediately after landing could leave the input release guard set on the result screen. Failure now clears the guard so normal result inputs resume. This only changes the terminal failure branch, which the matched renderer runs never enter. The focused probe and its rerun are recorded in `tmp/m10-failure-handoff-before.log` and `tmp/m10-failure-handoff-after.log`.

Final isolated Godot import, 120-frame startup and all 29 focused scout assertions passed after the terminal fix. The technical checklist is complete. Full deliveries use fixed-step piloting, local graphical reviews use staged approaches and normal-clock input, and audio checks cover the mixer and settings. Player handling and listening remain on the user's schedule.

## Milestone 9 — technical review passed, November 27, 2026

Objective: one readable hippo crossing, calm waiting areas, and a marked outside lane open throughout the encounter. The working milestone 8 source was frozen in `tmp/m9-baseline` from HEAD `e373780933a21e196f5b65afee2d3b3f4397aa81` plus the local planning documents. Separate builders survey the shared geometry and prepare editable art. The lead owns encounter motion, boat integration and bilingual HUD cues. A fresh performance critic is preparing matched controls. Manual playtests remain at the user's discretion.

The isolated graphical graybox passed both choices in both directions before integration, with the boat stopped for 3.27 seconds in each waiting case. It used the production encounter helper and actual hull capsule dimensions. Log: `tmp/m9-prototype.log`. [Wait](evidence/hippo9-prototype-0.png) · [Outside lane](evidence/hippo9-prototype-1.png)

The site is y=−2500 with an east-to-west swim and settle, 1.6 seconds of warning, and a 3.4-second swim when the path is clear. The shared geometry survey passed nine checks. The 50-unit boat-center bypass interval stays at least 11.66 units from banks, 11.13 from rocks and 30.29 past the hippo's buffered envelope with the raised hull tilt allowance. Both waiting pockets have zero current. The fastest upgraded approach gets at least 1.49 seconds before a possible buffered overlap. The full hull geometry shares the authored animal radius. Existing terrain is retained.

The normal scene advances the one-shot encounter only during a running leg. The hippo waits for the swept boat capsule to clear its movement path. An unsafe boat approach stops drive without damage, and steering away remains possible. The editor and gallery use native art and the same shared resource. The six builder captures cover early, crossing and clear for both headings. [Native crossing preview](evidence/hippo9-native-preview-south-crossing.png)

Initial full regressions showed the evidence pilot hitting terrain while joining or leaving the outside lane. The first adjustment still steered into old rocks at y≈−1704 and y≈−2980. The current pilot aligns to the outside lane earlier and merges only clear of those rocks. This was a pilot correction. Terrain, player controls and animal motion stayed the same. Logs: `tmp/m9-journeys.log`, `tmp/m9-journeys-revised.log`.

The focused `tests/hippo9_checks.gd` run passed all 25 checks. It covers obstruction, stop without hull damage, reverse retreat, re-entry, paused pose/timer and R at 30, 60 and 120 Hz. Four full fixed-step trips retained full hull, with wait/outside fuel at arrival of 11.15/13.50 for Base Full and 45.57/47.81 for Luma–Base. The waiting cases stopped for 3.28 and 3.30 seconds. Support and checkpoint commits matched each contract. The independent graphical checks and broader regression are in progress.

The final 15-run journey regression exits 0 with all seven contracts, both island channels and the skipped-Luma partial outcome. Starter runs finish with full hull and at least 11.06 fuel. The upgraded Base Full pilot still has its old rapids impact around y=−7405. The independent motion critic also completed the four wait/bypass runs with isolated persistent commits and fresh reloads. A maximum-speed straight pass can get through before the animal reaches the direct line if there is room. The measured staged clearance was at least 75.3 units on that trajectory. A fast approach aimed at the animal instead stopped drive with full hull, and gear 9 provided retreat. The first prompt advised braking at the waiting marker. It now asks the player to brake before it, matching the observed stopping distance.

The first independent bilingual render flagged two presentation issues even though its input and state assertions passed. The Russian lane sign overflowed its plaque, and the fixed-width wildlife message covered the hippo at the first northbound warning. The sign now uses the shorter Russian label “Обход”, and only wildlife banners size to their localized text. The bilingual critic is retesting both sizes. The first staged graphical motion fixture hit an existing rock before the downstream bypass cue and attempted to shift out of reverse while still moving. The critic adjusted the staged entry and uses S before shifting. The fixture issues and early captures are retained.

Independent bilingual presentation: **PASS** after rework. The final run reviewed 24 captures across English/Russian, both directions, three phases, and native 1280×720 and 960×540. The hippo is visible at first warning, the plaque text fits, and the waiting brackets disappear once clear. The outside diamonds remain visible. The normal-clock input fixture also covered map launch, A/S, pause and live locale switching through Settings, fresh W after resume and R. A distant sign can pass partly under a HUD ribbon once the boat is already in the waiting pocket. The closer lane markers remain visible. [Early Russian cue](evidence/hippo9-ui-final-540-ru-north-early.png) · [Crossing](evidence/hippo9-ui-final-540-ru-south-crossing.png) · [Clear](evidence/hippo9-ui-final-720-ru-south-clear.png)

Independent motion: **PASS**. The corrected Windows Compatibility run passed 48 graphical assertions in 68.264 seconds at the normal clock, and the 30/60/120 Hz edge sweep passed 24 more. Both waiting runs kept full hull and stopped for 3.183 s upstream and 3.250 s downstream, with physical hull-to-animal clearances of 70.00 and 52.77 units. The outside passes cleared the animal by at least 227.41 and 256.16 units and terrain by at least 10.74 and 33.99 units. The obstruction case held the animal with 12.60 units of physical hull clearance and preserved phase across pause/Settings. Both 190-unit/s pocket approaches and physical R in idle, warning, crossing and clear passed. The 190-unit/s probe that braked at the center overran the pocket by 44.79–54.91 units and remained safe, supporting the revised cue. [Review](evidence/handling9-review.md) · [Normal-clock recording](evidence/handling9-motion.mp4)

Final baseline comparison uses all 15 console journey rows retained from the frozen milestone 8 tree. Its fixture ran the journeys with zero failed assertions, then could not write the JSON because the frozen copy lacked its evidence folder. The lead recovered the emitted JSON rows and stopped that fixture. All six Neri and Luma/Koya rows are value-for-value equal. Affected starter bypass runs took at most 0.02 seconds longer and retained 0.10–0.13 more fuel. The known upgraded rapids hull result is 84.65 versus 84.67. Logs: `tmp/m9-baseline-journeys.log`, `tmp/m9-journeys-final.log`. [Baseline rows](evidence/hippo9-baseline-journey-rows.json) · [Candidate rows](evidence/journey9-viability.json)

Godot import, 120-frame startup, geometry, localization, cruise, settings, audio and offline loop checks passed in isolated application data. The Windows certificate-store warning remains.

Independent persistence/recovery: **PASS** across 413 assertions in isolated profiles. The focused 52-assertion fixture exercises physical R from four encounter phases in both headings, fuel failure, pause/Settings/menu, full deliveries, empty mooring, forced writes, exact bytes and retry. The other suites cover the prior waterfall, v3 migration, corrupt/future-file protections, receipts, and separate-process reload. [Recovery verdict](evidence/recovery9-review.md)

Independent renderer verdict on the original uncached body: **REWORK**. The static encounter averages rose by 32.76% and 32.96%, with 38.437 added draws. Control draws match per frame, with means varying by +19.45% and −3.87%. The first moving replay averaged 23.161 ms with 15 intervals above 33.333 ms. The reverse-order candidate averaged 6.624 ms with zero such intervals. Keep all samples. The same-process wildlife-layer probe attributes 15.482 average draws per frame to the static body alone. Body-visible timing rose 14.23% and 5.97% compared with body-hidden blocks. [Performance report, raw results and runner](evidence/performance9.md)

The current runtime revision changes only `scripts/art/hippo_art.gd` after the original renderer freeze. It builds one cached transparent sprite from the same native editable body at graphical startup. Ripples still animate separately and the Godot editor still shows the source polygons. An initial probe used the wrong transparent-viewport property and a second probe set a canvas transform before attachment. Both are corrected. The final cached preview uses `transparent_bg` and a correctly positioned child inside the viewport. It exited 0 and produced all six pose/direction captures and the gallery without script or canvas errors. The southbound crossing was visually inspected. [Cached preview](evidence/hippo9-cached-preview-south-crossing.png) · Log: `tmp/m9-cached-preview-final.log`.

The cached performance suite resumed November 27 with the frozen `tmp/m9-baseline`, the same production trace and an exclusive graphical slot. The 12-run comparison exits 0. All 7,200 steady intervals are at or below 30.916 ms. The cache removes 14.497 mean draws in the encounter sweep and 14.653 in the moving replay compared with the original candidate. Whole-path candidate means relative to baseline are −52.03%/+5.33% at the encounter and −6.64%/+5.68% in the replay, in opposite orders. The first encounter baseline run was much slower than the reversed baseline. The unaffected control matches draw counts every frame. Comparing the [original](evidence/performance9-replay-2-candidate-final.png) and [cached](evidence/performance9-replay-2-candidate-cached.png) moving captures confirms the animal, ripple and marker placement match. The 204 moving ticks still show a local mean cost of +17.05%/+27.30% with zero intervals above 33.333 ms and a 22.416 ms maximum. The critic ran a focused same-process layer isolation to investigate this subset. [Renderer evidence](evidence/performance9.md)

Independent renderer verdict for the cached build: **PASS** within the measured scope. In the cached same-process probe, visible wildlife added 0.618 and 0.397 ms to the moving subset in opposite orders. The cached body draws once per moving frame. Signs, wait markers and ripples account for another 29.417 draws on average. With the wildlife layer hidden for the diagnostic, frame-by-frame draw counts match the baseline. The shipped build keeps every layer. All 3,600 diagnostic intervals are below 33.333 ms, with a 27.633 ms maximum. The separate-process local cost remains recorded alongside the full-path and startup measurements. The matched images show only mild edge resampling from caching. [Final performance review](evidence/performance9.md)

Final isolated editor import, 120-frame startup and `git diff --check` exit 0. No script, parse or resource-load errors were reported. Logs: `tmp/m9-cached-import.log` and `tmp/m9-cached-startup.log`. The technical checklist is complete. Player handling and subjective listening remain on the user's schedule.

## Milestone 8 — technical review passed, November 22, 2026

Objective: one low river step with an upstream ramp, a downstream drop and a navigable two-way bypass. The untouched working build was copied to `tmp/m8-baseline` from HEAD `0105d50cba9f12c07a4b98c59e24b18fb5caa0e3` plus the local documentation changes. Geometry and visual builders own separate work units. The lead owns crossing motion, input integration and bilingual cues. The candidate site is the existing main channel above the Neri cap and below Koya. Geometry and handling must earn the site before final integration. User playtest timing remains at the user's discretion.

The isolated graphical graybox ran before main-scene integration at the proposed site (510, −23500). Both scripted directions used the real crossing helper and landed in clear water. The 200-unit gate-to-gate paths each reached a 24-unit visual lift. Exit velocities were −125 units/s upstream and +65 units/s downstream with drive stopped. Log: `tmp/m8-prototype.log`. Captures: [ramp](evidence/waterfall8-prototype-up.png) and [drop](evidence/waterfall8-prototype-down.png). This was a staged prototype with the native starter hull.

Integrated candidate: shared `resources/waterfall_layout.tres`, sampled reach and distances, native art and preview, run-local crossing, and localized lane and speed cues. The bypass takes a longer route through clearly marked shallow water with smoothly reduced forward drive. The first full regression clipped the downstream bypass bank at y=−23973. A shorter evidence-pilot lookahead and a wider divider entrance cleared it in the next 15-case run. The seven contracts remain viable, with all starter cases at full hull and at least 10.93 fuel. The earlier upgraded Base Full/rapids impact still occurs outside the new reach. Logs: `tmp/m8-journeys.log` and `tmp/m8-journeys-revised.log`.

The [geometry builder's survey](evidence/waterfall8-geometry.md) measured 96.40 m along the shortcut and 106.03 m along the bypass. The minimum sampled capsule clearance to a bank is 78.09 units on the shortcut and 52.39 on the bypass. Five local rocks were removed for approach clearance, with exact positions recorded in the survey. The fixed-width view fits both arms. The map and briefing show the nominal bypass distance. The running HUD interpolates between the available paths in the connected pools and uses the current arm inside the split.

Root fixed-step verification (`tests/waterfall8_checks.gd`, exit 0) exercises staged heavy entry and unpowered settling at 30, 60 and 120 Hz, slow/fast/off-center/reverse rejection, pause and R, and four complete starter jobs from their respective landings. Within the same 1,920-unit comparison window, Luma–Koya took 12.68 s / 8.56 fuel via the ramp and 13.67 s / 9.28 fuel via bypass. Koya–Luma took 12.68 s / 8.55 fuel via the drop and 13.68 s / 9.24 fuel via bypass. All four arrived with full hull and 46.91–47.63 fuel. These are fixed-step runs. Independent graphical checks are underway.

Native art is visible in the [upstream preview](evidence/waterfall8-native-preview-north.png), [downstream preview](evidence/waterfall8-native-preview-south.png) and [asset gallery](evidence/waterfall8-native-gallery.png). These captures use the data-only preview. The crossing sets an adjustable sprite lift while the native shadow stays on the ground and the ground wake resumes on landing.

Independent bilingual review: **PASS** after rework. The first capture showed that the missed-stop banner hid the approach cue on the valid Base Full choice to skip optional Luma food. The waterfall cue now takes priority during the approach, then the ordinary destination reminder resumes. The Windows Compatibility logs record 104 passed assertions each at true 1280×720 and 960×540 in English and Russian. Captures show early cues, both lanes, recovery, the map and briefing. The fixture also exercised menu and Settings input ownership, pause, and R. See `doc/evidence/bilingual8-final-*`. Headless localization, cruise, settings and audio checks passed. The audio loop test used the offline mixer.

Resumed November 22 after the usage interruption. The independent staged graphical handling rerun had finished and passed all 22 assertions. At normal 60 Hz, both directions reached 24 units of lift with a maximum sampled physics step of 2.57 units, settled at 65 units/s after stopping drive, and retained full hull. The northbound run used the heaviest existing load. Physical input checks covered S, pausing mid-crossing, steering after landing, a rejected slow approach, backing away in gear 9, successful retry, and R during a crossing. A first continuity probe had skipped physics samples while taking screenshots. The corrected fixture samples every physics tick and retains the earlier artifacts.

The final recovery cue recommends gear 9 after a rejected forward approach and gear 1 after a rejected backward approach. This fixes an instruction that previously directed a reversing boat back toward the lip. The focused suite follows the advised gear for each rejected approach and verifies the boat can leave the gate. The final bilingual rerun passed 128 assertions at each window size. It includes both new messages, both directions and both languages, plus rechecks of the map, briefing, Settings and optional Luma skip. Logs: `tmp/m8-waterfall-heavy-final.log` and `tmp/m8-localization-final.log`. [Final bilingual review](evidence/bilingual8-review.md)

Independent persistence and recovery: **PASS**, 457 assertions across isolated focused checks, seven-contract journeys, legacy migration/recovery and a separate-process reload. Physical R recovers the committed landing before, during, and after a crossing and after a rejected approach. The focused fixture compared exact save bytes, manifest and receipt state, including a Base Full trip after Luma food commits. A blocked Koya or Luma delivery retains the existing checkpoint and cargo. Retrying through held E commits once. The seven unaffected Neri and empty return journey rows match the frozen build. See the [persistence review](evidence/recovery8-review.md).

Independent [geometry and handling review](evidence/handling8-review.md): **PASS**. All four graphical runs started at the actual contract landing and used normal-clock gameplay input. Each reached the intended dock with hull 100 and the expected support. The table uses wall time for complete journeys and the same entrance/exit boundaries for reach measurements.

| Leg and choice | Wall time | Reach seconds / fuel used | Minimum sampled hull clearance | Fuel at arrival |
|---|---:|---:|---:|---:|
| Luma–Koya ramp | 77.54 s | 12.68 / 8.56 | 82.0 units | 47.44 |
| Luma–Koya bypass | 78.44 s | 13.67 / 9.28 | 66.0 units | 46.72 |
| Koya–Luma drop | 77.50 s | 12.68 / 8.55 | 82.0 units | 47.42 |
| Koya–Luma bypass | 78.49 s | 13.68 / 9.24 | 63.6 units | 46.73 |

The staged [normal-clock video](evidence/handling8-staged-motion.mp4) and trace show entry, lift and unpowered landing. The heavy staged bypass works in both directions. A separate 20-case fixed-step engine trial found that Twin and Triple gears 1 and 2 cross cleanly in both headings with both loads. Triple gear 3 at 190 units/s is rejected without damage in each case.

Final isolated editor import, 120-frame startup and localization checks exit 0. Logs: `tmp/m8-final-import.log`, `tmp/m8-final-smoke.log` and `tmp/m8-localization-final.log`. The existing Windows certificate-store warning remains.

Initial matched 600-frame renderer results at the waterfall versus the milestone 7 baseline are +34.4% then +6.5% mean frame time in opposite orders, with no steady frames above 33.333 ms. Mean draw count rises from 206.948 to 227.757. The unaffected whirlpool control differs by −0.5% and −0.8% with identical per-frame draw counts. The performance critic is retaining both orders and testing repeatability and the crossing animation before issuing a verdict.

Performance **REWORK** before caching. The additional BAAB comparisons reproduced a local mean penalty in both chronological orders across the full set (+34.4%, +6.5%, +12.8%, +6.4%). The shared diagnostic measured view drawing at 2.166 ms versus 1.589 ms in the baseline. Work outside the bank and water passes accounted for 0.406 ms of that 0.577 ms difference. The sampled GPU difference was 0.025 ms. Both static waterfall polygons were being triangulated whenever the world view redrew. They now reuse indexed meshes built when the shared geometry changes. The original points, colors, shoreline, vegetation, native parts and animation are retained. Both [cached north preview](evidence/waterfall8-cached-preview-north.png) and [cached south preview](evidence/waterfall8-cached-preview-south.png), gallery, import and 120-frame startup exit 0. The critic is comparing the cached build on identical paths and retaining the pre-cache series.

In the matched post-cache diagnostic, world-view drawing dropped from 2.166 ms to 1.869 ms. The work outside banks and water dropped from 0.573 ms to 0.271 ms, removing about 74% of that portion's increase over the milestone 7 baseline. Draw counts were unchanged by the cache. The diagnostic isolates renderer work. The plain-build whole-frame results follow.

Independent renderer review: **PASS** for the measured scope after investigation and the cache fix. The final 16-run sequence used identical 600-frame paths, 1280×720 Compatibility, 10-second warmup, production HUD and audio, and opposite-order pairs. All 9,600 steady samples were at or below 28.597 ms. At the waterfall, mean frame time was 7.325 vs 5.790 ms and 6.363 vs 5.746 ms, a retained local cost of +26.5% and +10.7%. The p95 differences were −4.7% and +19.8%. The waterfall reach adds 20.81 mean draw calls. The control at the whirlpool has identical per-frame draw counts and candidate means 4.9% and 5.5% lower. The diagnostic replay finds no repeatable added cost from crossing presentation in either direction. Startup samples and all pre-cache runs are retained separately. These numbers describe the sampled paths and replay, with renderer timing variation retained. [Performance review and raw tables](evidence/performance8.md)

The technical checklist is complete. The graphical evidence uses staged approaches or scripted input at the normal clock. Audio checks cover playback and the offline mixer. Player handling and subjective listening remain on the user's schedule.

## Milestone 7 — technical review passed, November 21, 2026

Objective: one editable whirlpool with a safe bypass, upstream/downstream steering and preservation of the seven contracts and existing save format. The accepted working tree was frozen in the ignored `tmp/m7-baseline/` before runtime edits, including uncommitted milestone 6 assets. The encounter builder handled native art, field and editor wiring. The lead integrated movement and cues and compared complete journeys. The four independent verdicts below cover graphical handling, bilingual presentation, persistence/recovery and matched performance. Player testing remains at the user's discretion.

Candidate: one native whirlpool scene centered at (837, −6250), radius 125 world units, east of the navigable passage between the gentle current and island fork. The clockwise field adds at most 65.12 world units/s at this site, where the base current is zero. It eases to zero at the outer edge and calm core. The field feeds the existing ground velocity calculation and the visible swirl uses the same radius and direction. The scene gallery and river world's Whirlpool preview expose the art without gameplay services.

Fixed-step baseline and candidate both finish all 15 cases in the existing `tests/journey_checks6.gd` fixture, including all seven jobs, both island passages, and the skipped-Luma partial run. The candidate copy only changes the JSON output name. Every duration, hull, reward and saved destination matches the baseline. Affected fuel changes range from −0.02 to −0.11 points and the minimum starter reserve is 11.79. Unaffected reaches match exactly. The upgraded Full/Rapids hull of 84.67 already occurs in the baseline. Artifacts: `tmp/m7-baseline-journeys.log`, `tmp/m7-journeys.log`, and `doc/evidence/journey7-viability.json`. These scripted tests do not establish normal-clock handling.

Godot 4.7.2 editor import and 120-frame startup exit 0 using workspace-local APPDATA and LOCALAPPDATA. The certificate store warning also occurs on the baseline. The candidate passes `localization_checks`, `cruise_controls`, `settings_checks`, `audio_checks` and `audio_loop_checks`. The last check uses the offline mixer. Logs are in `tmp/m7-*.log`. Native art previews in both travel directions and the standalone gallery ran at 1280×720 with Compatibility rendering. See the [upstream preview](evidence/whirlpool7-preview-upstream.png), [downstream preview](evidence/whirlpool7-preview-downstream.png) and [gallery](evidence/whirlpool7-asset-gallery.png). These are builder artifacts. Independent motion and visual reviews provide separate evidence.

First [bilingual review](evidence/bilingual7-review.md) returned **REWORK** after 52 input checks passed at each target size. “Keep left” could direct a boat already aligned with the bypass toward the rock. Both localized cues now identify the gap between the rock and whirlpool. The HUD uses short localized heading labels to give the hull bar clearance, and the Russian map names the same action as the briefing button. The [second bilingual review](evidence/bilingual7-final-review.md) returned **PASS** with 60 checks each at 1280×720 and 960×540, and inspected the eight English/Russian approach captures. The existing Russian Luma detail pane at 960×540 still needs scrolling or keyboard focus to reach Choose. Performance runs label the initial and revised builds separately.

The handling critic's polar sampling measured a 65.112 world-unit/s peak and no abrupt edge change. The full field stays in water, with at least 14.8 units of east-bank clearance. The west-side bypass is the intended lane. Fixed-step entry and escape at 30, 60 and 120 Hz end within 10 units. An initial staged reverse steered too far west before backing into an existing rock. The trace shows reverse itself engaged and reached the intended heading-relative speed before impact. The critic retained the original artifacts and is checking a corrected route that brakes once the capsule clears the field.

Independent [renderer review](evidence/performance7.md): **PASS** for the measured steady-state scope. Final serial 1280×720 Compatibility sweeps sampled the same 600-frame path with normal audio in baseline/candidate and candidate/baseline order at each reach, following 10 seconds of warmup.

| Reach | Candidate mean change, first / reversed order | Mean draws, baseline → candidate |
|---|---:|---:|
| Whirlpool | −2.4% / +12.4% | 203.708 → 207.220 |
| Lower river control | −1.9% / −19.5% | 213.168 → 213.168 |
| Luma control | −10.0% / −2.3% | 227.302 → 227.302 |

The whirlpool p95 changed +4.4% / −2.6% and the >10% mean difference did not repeat in the opposite order or earlier wording build. No final steady interval exceeded 33.333 ms across 7,200 samples. Maximum was 26.672 ms on the Luma baseline. Each run had one longer startup interval. Raw timing, tails, render counters and captures are in `doc/evidence/performance7-*`. Milestone 6's short-warmup Luma finding remains documented below. The renderer benchmark does not measure sound as heard by a player.

Independent [persistence/recovery review](evidence/recovery7-review.md): **PASS**, 320 assertions across the focused fixture, separate-process reload and three existing migration/adversarial suites. Field drift and holding E preserved save bytes, cargo, receipts and checkpoint in both directions. Physical R restored the correct landing. Forced Luma and Base writes retained the previous safe landing until retry. Luma then paid exactly 60 and removed only the food cargo. The empty arrival paid zero and reloaded at Base without another commit. These persistence checks use isolated profiles and fixed-step or staged headless motion.

Independent [geometry and handling review](evidence/handling7-review.md): **PASS**. The corrected staged graphical tests show deliberate entry, drift after S, pause and resume, steering out with fresh W, opposite-direction movement in gear 9, and R recovery in both directions. Gear 9 reaches +100 world units/s on the northbound trip and −100 on the southbound trip along the ground Y axis, with the hull facing the trip heading and wake following ground velocity. Hull remains 100.

The two complete normal-clock graphical runs used input events and the production route pilot from departure to final docking. Both used the starter engine. Initial capture failures and the earlier rock impact were retained by the critic.

| Leg | Wall time | Fuel at arrival | Hull | Support | Saved landing | Minimum capsule clearance to field / terrain |
|---|---:|---:|---:|---:|---|---:|
| Base Full | 181.73 s | 14.03 | 100 | 160 | Koya | 28.9 / 37.1 units |
| Luma empty return | 91.27 s | 47.69 | 100 | 0 | Base | 29.2 / 38.1 units |

The [northbound bypass capture](evidence/handling7-base_full-bypass-1.png) shows the full boat in the intended passage. The complete-run trace and staged mechanics evidence measure scripted handling under the normal clock. Manual handling and subjective listening remain on the user's schedule.

Final Godot import, 120-frame startup and localization rerun exit 0. Logs: `tmp/m7-final-import.log`, `tmp/m7-final-smoke.log` and `tmp/m7-final-localization.log`. `git diff --check` passes. Milestone 7's technical checklist is complete.

## Milestone 6 — accepted by the player

Current build: editable graphical departure map; one real west-bank tributary and native Neri Landing; Luma–Neri filters/100-support and Neri–Luma food/60-support jobs. Existing five jobs, saved recovery/progression, cruise controls, English/Russian, audio loop guards and cached renderer layers remain. `doc/sixthSteps.md` retains the acceptance checklist.

November 18, 2026 player feedback: “everything is ok” in response to the requested map/branch/docking/FPS/sound playtest. Record milestone 6 as successful and accepted by the player. This broad feedback is not an exhaustive performance guarantee or an individually documented listening test; the measured startup-relative discrepancy below remains unexplained. The user also specified that they decide when manual playtests are needed and may test after several implementation steps. Do not routinely request another test or block each step on human feedback. This update changes documentation only; no new engine or listening checks were performed.

| Review | Final scope and evidence |
|---|---|
| Map/bilingual | PASS; actual mouse/physical-key tests, 49 assertions per target window size, both languages; initial focus defect fixed |
| Geometry/art | PASS; one persistent normal-clock delivery/return loop, both hull100, 49.58/46.07 seconds, correct disk recovery and +160 support; native art/cargo/receiving states and wrong-arm R recovery inspected |
| Persistence | PASS; 121 progression, 28 journey-profile, 148 adversarial and 23 independent scene checks, plus separate-process arrivals; failed writes retain cargo and waiting art |
| Original/new viability | PASS; all15 complete fixed-step cases; original11 timings/resources unchanged; upgraded new pair also clean |
| Audio/settings/controls | Relevant automated checks pass: settings20, audio45, actual offline-decoder loop7, localization, cruise41; no new agent hearing claim |
| Performance | PASS for investigated steady-state river scope with retained variation; original short-warmup Luma comparison remains REWORK/unexplained, described below |
| Integration | Fresh scoped PASS for functional integration and investigated steady-state behavior; player acceptance now received, with startup-relative timing and unmeasured conditions retained as limits |

Final performance review retains **all16 original/post-cache acceptance sweeps (9,600 intervals)**, focused CPU/GPU and same-process controls, plus **four preregistered steady-state sweeps (2,400 intervals)**. Same-process whole-view old/new costs were equal with timing measurement enabled or disabled; plain-production repeated-path controls made the candidate approximately1.9% faster in either measurement mode. The ten-real-second warmup then executes the original monotonic600-frame path with identical plain production fixtures in both projects:

| Execution order | Mean / p95 frame time |
|---|---:|
| Baseline steady1 | 4.719 / 5.634 ms |
| Candidate steady2 | 5.680 / 7.365 ms |
| Candidate steady3 | 5.302 / 6.237 ms |
| Baseline steady4 | 6.492 / 9.965 ms |

First pair+20.4%, reverse pair−18.3%: an added steady-state cost above10% does not repeat across these orders. All2,400 steady intervals remain below33.333 ms, with identical227.302 mean draws and ordinary audio output. These controls satisfy the investigation requirement without proving a universal speedup. They do **not** erase the original short-warmup Luma penalties or establish their cause. The only measured production optimization is the small per-draw visibility cache (~0.055 ms bank-work saving), not a claimed2–3 ms fix. No locked-FPS, controlled thermal/background, full-route performance or heard-quality guarantee. See [performance review](evidence/performance6.md), [raw steady samples](evidence/performance6-steady.json), [all original sweeps](evidence/performance6-sweeps.json), and [integration review](evidence/integration-review6.md).

Final root verification on November18: editor import,120-frame headless startup, and actual graphical `tests/final_geometry6.gd -- --art-only` all exit0. The latter passes six post-cache native waiting/received and data-only preview assertions. Logs: `tmp/m6-final/import.log`, `startup.log`, `art.log`. Only the known certificate-store warning remains; no script/resource/canvas/shutdown error. `git diff --check` passes. Existing player processes and real saves/preferences were preserved; tests used isolated profiles.

Human check requested after all review processes finished: restart F5, reach Luma using an available job, deliver filters through the left tributary to Neri, then carry food back; report map clarity, branch/docking comfort, FPS and sound. **Player feedback received: everything is okay.** No further manual test is scheduled; the user will decide when one is needed. Evidence files remain under the existing ignored `doc/evidence/`; this tracked summary records exact results and material limitations. Earlier dated entries below retain the review status at the time they were written.

## November 18 — resumed final milestone-6 review

Resumed after a usage-limit interruption; no production changes occurred during the interruption. Saved integration report is scoped PASS for inspected map/save/geometry/cargo/editor boundaries, explicitly excluding unfinished performance and human gates. The performance critic recovered all 12 completed 600-frame sweeps, including the opposite-order Luma repeat, rather than rerunning or discarding them.

Initial matched performance verdict is **REWORK**: Luma mean baseline/candidate5.700/7.615 ms (+33.6%), opposite-order candidate/baseline9.577/6.714 ms (+42.6%), with p95 penalties retained. Draw count is identical227.302 and all7200 sampled frames are below33.333 ms; these facts do not waive the explicit10% investigation bar. Original/fork/Koya mean changes were−15.6%/−2.2%/−36.5%; new junction/Neri candidate-only means7.420/7.709 ms. Frozen baselineHEAD`290e3a04b50a4f9b2dc72a77cf0b0bb8c20fa20e`; all raw samples/commands/source identities are in `evidence/performance6.md` and `performance6-sweeps.json`. Existing player Godot processes were preserved; no competing critic graphical process ran during sweeps, while desktop load/clocks/thermals remained uncontrolled.

Largest remaining technical gap: identify the repeated Luma cost. A focused CPU/render profile is authorized within this task; no speculative production optimization or diagnostic layer removal is shipped. Human map clarity, branch/dock/return comfort and new listening feedback remain pending. Milestone6 is not accepted at this point.

Focused investigation measured baseline/candidate GPU0.680/0.711 ms, render CPU1.745/2.358 ms and view drawing1.412/1.950 ms; remaining-distance work0.0064/0.0285 ms is too small to explain the original gap. Same-process alternating bank implementations isolated a real additional visibility-check cost: 300 calls each over five cycles, original0.82180 ms/new0.89203 ms/cached0.83659 ms. Root cached `_branch_visible()` once per `_draw_banks()` instead of repeating it for each tree/palm. This retains all foliage, textures, water and geometry and saves about0.05544 ms in that controlled function comparison. It does **not** explain or claim to fix the earlier2–3 ms slowdown by itself. The nearly unchanged instrumented candidate also later measured4.929 ms overall, below the earlier frozen-baseline Luma means, demonstrating substantial run-to-run CPU timing variability. Final unchanged-harness opposite-order post-cache Luma pairs are being checked before closing the performance gate; every slow sample remains retained.

## November 17 — milestone 6 implementation in progress

Authorized build: graphical departure map first, then a real west tributary/Neri and local filter/food return pair, following `sixthSteps.md`. Existing uncommitted planning documents are preserved. Frozen pre-runtime project from HEAD: `tmp/m6-baseline/`. Separate builders own map/front-end, shared geometry prototype, and contracts/profile/manifest; root owns gameplay integration, renderer, HUD, localization and Neri art. Fresh critics will inspect actual map/bilingual, geometry/handling, persistence and performance artifacts. Human/listening acceptance remains distinct.

Initial geometry audit found the original main river leaves too little room for a safe 240-unit branch at y=-23000. Prototype chooses Neri y=-21500, with a finite rounded cap above it, and a gradual confluence north of Luma. Main bank coordinates remain unchanged. This is a geometry proposal being checked, not a passed navigation gate.

Builder artifacts: native `scenes/map/departure_map.tscn` and screen adapter replace the text board, with 15 builder assertions in headless/graphical fixtures (pressed-handler setup, not physical-input approval); initial bilingual captures precede final translations and need fresh review. Shared layout adds disjoint water intervals, solid separating land, finite branch cap, 240-unit channel/100-unit gap, bounded blended current and Neri at -21500. Eleven focused capsule/geometry checks pass. Data/profile/manifest builder adds two jobs and pending cargo-by-type, retaining v3 shape and strict legacy rules: 121 checks, 8 separate-process assertions and 28 existing journey-profile assertions pass. One old `profile_checks.gd` assertion fails identically on HEAD because it requests a Base job while saved at Koya; both failing logs are retained under `tmp/progression6/`.

Root integrates branch-region collision while retaining original bank/island logic elsewhere, branch rendering with existing cached textures, connected-route station distances, type-based cargo visuals, junction/wrong-channel guidance and Russian keys. `tests/journey_checks6.gd` runs 15 complete fixed-step cases with no in-leg resource/position edits: zero failures (`tmp/m6-journey-prototype.log`, `evidence/journey6-viability.json`). Original 11 cases retain exact prior timing/resource outcomes, including the previously recorded upgraded relief impact. New starter Luma–Neri: 49.40 s, hull100, fuel66.57, support100/Neri; return45.95 s, hull100, fuel68.90, support60/Luma. Upgraded40.88/38.52 s, hull100, fuel66.06/68.00. These shorter measured legs replace provisional 1–2 minute estimates; no empty river is added for duration. Main-route display distances now include centreline bends at the same scale; boat physics/timing are unchanged.

Initial import/startup and localization checks pass. The normal-clock geometry critic found empty branch-stroke arrays submitted as the branch entered view; root added a guard. Initial erroneous logs remain evidence; graphical recheck is pending. Persistence critic's scoped data/staged-arrival review passes 121+28+148+18 checks and separate-process Neri/Luma relaunch; receiving-appearance coupling awaits the native Neri scene. Actual map/bilingual, prototype handling and final performance reviews are in progress; no milestone acceptance claim.

Fresh geometry prototype review now **PASS** after the empty-draw fix and clean entry recheck. Actual normal-clock input-driven independent legs: upstream49.52 s/hull100/fuel66.40, downstream46.09 s/hull100/fuel68.70, with correct support/checkpoints. Solid land and finite cap block the boat; cruise, stop, reverse and screen-relative steering pass. The initial A-left threshold failed because the probe did not allow enough reversal time; a longer safe control segment passes unchanged movement code. Initial failure and diagnosis are retained in `evidence/geometry-handling6.md` and recheck logs; no human comfort claim. Following this gate, root added native `neri_landing.tscn` with solar workshop/water tank, waiting/received state, gallery variants and safe Junction/Neri editor previews. Final normal-time sequential loop, wrong-arm recovery and receiving-art review pending.

Fresh map critic found a real Tab/Shift-Tab traversal gap across the Node2D diagram. Builder added explicit native focus links across landings, jobs, enabled Choose and footer; actual event recheck passes at 1280, with remaining bilingual/960 checks ongoing. Initial failing transcripts are retained. Root inspected Russian Luma–Neri map pixels: readable graph, branch flow, fixed saved marker, compact local jobs, selected route/card and footer. Six connected-route distance assertions pass, including wrong-arm return through the confluence. Settings20/audio45/offline-decoder-loop7 checks all pass (expected corrupt-settings parse diagnostic and environmental certificate-store warning recorded; no hearing inference).

Final [map/bilingual review](evidence/map-review6.md): scoped **PASS**, 49 actual mouse/physical-key assertions at each of 1280×720 and 960×540, covering English and Russian. Full ordered-stop highlighting, local/remote controls, Tab/Shift-Tab/Enter/Escape, mouse Choose/Cast off, settings/depot boundaries and result boat-marker updates pass. Initial focus failures remain archived. Final [persistence review](evidence/persistence-review6.md): **PASS**, expanded 23 independent scene assertions plus fresh 148 adversarial checks. Actual failed writes retain Boat/Filters and Neri Waiting; successful commit hides filters and shows Received. Fresh scene restores Neri/support but its service returns to Waiting, as intended for a run-only effect. No player data was touched.

Final [geometry/art review](evidence/final-geometry6.md): scoped **PASS**. One continuous isolated persistent profile completed Luma–Neri–Luma at normal 60-Hz physics, time scale1 and default audio output. Upstream49.58 wall seconds/hull100/fuel66.39; return46.07/hull100/fuel68.70. The loop earned160 support; both checkpoints/receipts survive disk reload. Actual wrong-main-arm drive shows EN/RU recovery cues, connected-path remaining distance and no unintended arrival; R returns to saved Luma. This deliberate wrong-arm probe clips an existing main-channel rock (hull88), retained as staged recovery evidence, not a clean-route claim. Clear waiting/received Neri art captures were made in a fresh process at both languages/sizes; root tightened its yard to local120..190 to fit dry land exactly. Junction/Neri previews have boats in water, data-only models, no audio and no player-file timestamp changes. All review commands exit0; ordinary certificate-store warnings remain. Final root cruise suite passes41 assertions/zero failures (`tmp/m6-cruise-final.log`).

Remaining gate: performance comparison is finishing, followed by a final integration evidence audit. Human at-a-glance map clarity, branch/docking comfort and heard quality remain unperformed for milestone6. They are not inferred from these technical passes. Evidence remains under the existing ignored `doc/evidence/`; this tracked workbench preserves the results and limitations.

## November 17 — sixth-step planning

Created [sixthSteps.md](sixthSteps.md) from the player-accepted fifth milestone, current cruise controls, native scene conversion and concept feedback about excessive map text and linear geography. Proposed two gated increments: an editable graphical three-landing departure map with concise selected-job details, followed by one real tributary between Luma/Koya and a fourth landing, Neri. Proposed Luma filters → Neri and Neri food → Luma reuse current cargo, sources and support rules. Persistent village services/radio become possible follow-ups; wider systems stay deferred.

Inspected actual main-channel geometry, map construction, contract/order registry, profile validation, cargo depiction and editor-scene integration. The plan explicitly addresses multiple water regions and intervening land collision, bounded confluence currents, physical signposting, route distance, strict new-ID/reward validation, old-save preservation, failed-save retry and new-destination cargo visibility. Native scenes, batching, loop guards, bilingual UI and cruise controls are preserved requirements. Runtime changes and new Godot tests are not part of this documentation-only task. Fresh planning review pending.

Fresh-context [planning critic](evidence/sixth-plan-review.md): **PASS for the planning artifact**, after comparison with actual geometry/collision/contracts/profile/manifest/map/render and native previews. Largest unresolved implementation question is safe, comfortable tributary geometry within the fixed viewport; the plan gates a prototype before decoration. Incorporated the critic's distance clarification: total/remaining distances follow connected water, with wrong-arm guidance returning through the confluence or explicitly showing off-route rather than projecting across land. Updated concept, previous follow-up, README and agent guidance. All local Markdown links in the six changed documents resolve; `git diff --check` passes. No new gameplay, graphical, performance or listening result is claimed by this planning task.

## November 17 — editable visual scenes, scoped independent PASS

Objective: expose the existing original visual assets as native editable Godot scenes, provide a safe 2D river preview and gallery, and use the same scenes during gameplay. Keep saves, audio, cruise controls and batched dense scenery unchanged. Frozen pre-change project: `tmp/scene-baseline/` from HEAD. Separate asset/gallery builders own disjoint files; fresh artifact review and graphical/performance checks will follow integration. Editor previews must never initialize player profiles, preferences or audio.

Implemented native scene parts in `scenes/art/` for the boat, rock, buoy, house, three landings, canopy, palm and two current markers. Original foliage/current SVG sources now live in `assets/visual/`; the gameplay renderer shares them instead of constructing image assets at startup. Main serializes `RiverWorld`; live visual instances follow the existing simulation. `river_layout.gd` extracts identical geography for gameplay and the data-only editor preview. The river keeps batched water/foliage draws. `asset_gallery.tscn` presents native instances and state variants; `doc/editingArt.md` explains authoritative sources and what remains procedural. The explicit migration script cannot run without `--replace` and never runs automatically.

Verification so far: editor import and 120-frame headless startup exit 0, known environmental certificate-store warning only. `tests/journey_checks5.gd` passes all 72 assertions/11 cases with the same timings/resources as the baseline; `tests/cruise_controls.gd` finishes with zero failures. One attempted invocation used nonexistent `cruise_checks.gd`, exited 1, then was corrected to the real suite; it is not counted as a passing check. Logs: `tmp/scenes-import.log`, `tmp/scenes-smoke.log`, `tmp/scenes-journey.log`, `tmp/scenes-cruise.log`.

Fresh visual critic: 23 actual graphical assertions and 12 instrumented true-editor assertions pass, with real captures in `doc/evidence/visual-scenes-*.png`. The initial gallery captions intersected landing geometry: **REWORK**. Root moved captions and separated the received-state row; independent graphical recheck pending. Instrumented editor captures exercise `Engine.is_editor_hint()` and all five regions without initializing the mission services; they are not manual editor dragging or human playtests. The custom editor fixture emits editor teardown/progress-dialog/leak diagnostics; ordinary graphical checks do not. A builder's desktop screenshot attempt failed on an invalid Windows capture handle, so that attempt provides no editor pixel evidence. No new listening claim.

Final fresh [visual review](evidence/visual-scene-review.md): **PASS** after fixes. Repeated graphical fixture has 23 passes/zero failures; true-editor fixture now has 13 passes/zero failures, including fork island clearance. Root noticed the preview boat originally sat on the fork island, moved that preview position into the left channel, and the critic inspected the corrected actual pixels. Gameplay coordinates were not changed. Gallery captions now remain clear. Manual polygon dragging was not recorded; native scene child geometry and actual editor-hint execution were verified. Final evidence: `visual-scenes-gallery.png`, `visual-scenes-editor-preview-0.png` through `-4.png`, bilingual landing and north/south cruise frames, plus check transcripts.

Fresh [performance review](evidence/scene-performance.md): scoped **PASS**. Six actual graphical, uncapped 600-frame sweeps at 1280×720 Compatibility/MX150, full layers and normal audio output, against the frozen HEAD baseline. Region 5000 mean frame baseline/candidate 6.111/6.144 ms (+0.54%), p95 10.392/9.907 ms, draw calls 230.8/213.2. Luma initial means 7.682/5.286 ms; opposite-order repeat 6.319/5.237 ms. Luma p95 baseline/candidate 17.157/6.173 ms initially and 8.928/6.528 ms on repeat, draws 247.5/227.3. All commands exit 0 and no sample exceeds 33.333 ms; every frame and source identity is retained in `evidence/scene-performance-samples.json`. One baseline shutdown reported four leaked instances, subsequent baseline/candidate sweeps did not. Background/thermal conditions are uncontrolled; this establishes no observed added regression in these short sweeps, not a universal speedup or sustained FPS guarantee. The final fork-position fix affects only `_update_preview()` and is disclosed after the measured runtime source freeze. Review media remain in the existing ignored evidence folder; this workbench retains the verification summary.

Usage: open `scenes/asset_gallery.tscn` in Godot's 2D workspace to browse; open `scenes/art/*.tscn` to edit individual parts. Open `scenes/river_world.tscn` and select its root for Preview Region / Preview Southbound. F6 previews the opened scene; F5 launches gameplay. Dense water/forest stay batched/procedural, with the same sources visible in the editor. UI/audio remain in their existing scripts as documented.

## Cruise controls — implemented, independent review PASS

Player feedback accepts milestone 5 as a successful, playable step. The player wants a more graphical map and non-linear rivers with side streams; these directions are added to the concept only. No map/network expansion is implemented in this change.

Implemented tap W/up to latch cruise at the chosen gear and tap S/down to stop engine demand and decelerate. Space's gameplay action is removed. Pause, reset, failure and terminal arrival cancel cruise; pause resume requires a new W press. The engine audio fades out after S, while music and PCM loop guards remain intact. Scripted pilots retain explicit drive demand. English/Russian HUD, docking/briefing hints and README/agent controls are updated.

Fresh [independent cruise review](evidence/cruise-review.md): scoped **PASS**, final actual graphical run exits 0 with 41 physical-key assertions across both headings, gear changes/reverse, tap/release persistence, inert Space, simultaneous W/S, pause/reset/menu guards and W/S → E docking. Additional current-zone evidence verifies silent engine demand after S while the unpowered boat still drifts. Actual EN/RU briefing/footer pixels were inspected and fit without Space hints. Reproduce with `--path . --script tests/cruise_controls.gd`; fixtures isolate preferences/progression.

The initial critic fixture emitted a shutdown ObjectDB warning; its cleanup was corrected to release keys/free the scene before quit. The final combined graphical run and root's final 120-frame headless startup are clean, with no resource/ObjectDB warning. Root editor import, audio controls suite (45 assertions), localization/updated footer metrics and startup all exit 0. The environmental certificate-store warning remains. The existing historical handling fixture now uses S in place of Space; no rerun of that old full fixture is claimed. No new human comfort/listening result is invented for these changed controls; milestone-5 playability acceptance remains the player's actual result.

## Milestone 5 — accepted by the player as a successful playable step

Implemented [fifthSteps.md](fifthSteps.md). Root integrated shared contract definitions, manifest and two-way navigation/camera/collision/rendering; separate builders supplied version-3 progression/arrival transactions and map/HUD/Russian UI. Fresh critics reviewed actual persistence/recovery, bilingual graphical flow, handling and performance artifacts. Final [integration review](evidence/integration-review5.md) recorded technical **PASS**, then pending human feedback. The player has now tested the game, reports it is playable and explicitly requests recording this step as a success: **milestone 5 accepted**. This supersedes its pending overall acceptance status without inventing exhaustive native-layout, listening or controlled-performance checks.

Frozen pre-runtime-change baseline: commit `e47d8643d3ec19b3932996cdbff366b4df609ce6`, full archived project at local `tmp/m5-baseline-177101f6` (path recorded in `tmp/m5-baseline-path.txt`). Existing planning-document edits are preserved. Settings, audio loop guards, cached HUD labels, water batching and palm cache remain baseline constraints. Tests must isolate player progress/preferences.

### Implemented artifacts and evidence so far

- `river_contracts.gd` defines five fixed jobs (Base Light/Full, Koya food to Luma, Luma filters to Koya, empty Luma–Base), three landings and authoritative order rewards. `relief_manifest.gd` supports these jobs, strict ordered cargo validation, empty manifests and weight based on remaining cargo count.
- `player_profile.gd` stores strict version 3: last-safe landing, latest contract and terminal status alongside bounded existing receipts. Invalid/future originals are protected against automatic overwrite; explicit reset remains available. Valid versions 1/2 migrate without spending credits or reactivating paid receipts. Arrival/reward/checkpoint writes commit before cargo/visual changes.
- Profile builder: 28 disk assertions plus 8 separate-process migration/checkpoint runs pass. Fresh [persistence/recovery critic](evidence/save-review5.md): scoped **PASS**, 148 independently executed disk/scene assertions and 11 separate processes. Includes write obstruction/rollback/retry, stale Luma after partial Koya, intermediate Luma recovery, empty-arrival idempotency, 30 repeated bounded journeys, backup recovery, invalid/future preservation and unchanged settings. Abrupt process/power loss during filesystem rename was not injected.
- Root navigation changes use one route heading for drive, camera, visible hull and collision capsule, while wake follows world velocity. Same north-up geography; stronger right rapids now flow south (48 units/s rather than the old -55 northward), wide channel remains 32 southward. Added a culled minimal Base depot/landing marker. R and Plan next trip recover to the committed landing's map; failed launch saves stay in the briefing.
- Initial viability attempts completed but hit existing rocks when the pilot kept its branch offset too long after the fork. Impact telemetry located northbound exits near y=-11,750/-11,930 and a downstream exit near -6,840. Fixed only direction-specific pilot exit timing; no rocks or layers were removed. Initial failures remain in `tmp/journey5-first.log` and `tmp/journey5-impacts.log`.
- `journey_checks5.gd`: final 72 assertions / 11 complete fixed-step cases pass (`tmp/journey5-pilot-fix.log`, [raw routes](evidence/journey5-viability.json)). No position/resource edits after launch. All starter routes/preset/channel combinations finish at hull 100 and reserve ≥5. Base Light 178.27/181.95 seconds, fuel 16.37/13.92; Full 181.15/184.83, fuel 14.26/11.82 (wide/rapids). Empty return 90.60/89.27, fuel 47.75/48.56, zero support. Koya–Luma food 76.62 seconds/47.76 fuel/60 support; Luma–Koya filters 76.60/47.76/100. Upgraded Full/rapids 150.25 seconds/11.79 fuel/hull 84.53 (one impact retained); upgraded empty return 74.62/47.18/hull 100. Skipped-Luma partial saves Koya/100 support. These are scripted simulation, not graphical/human/performance acceptance.
- Fresh map critic initially returned **REWORK**: actual screenshots showed new Russian strings corrupted to literal question marks, missing arrow-key translations, a stale northbound banner and obsolete pause instructions. Root repaired the UTF-8 catalog and exact keys, generalized navigation destinations/direction, corrected the route separator and R text, and made each map entry inspect the current landing by default. Added catalog regression checks against replacement characters/question-mark loss and missing actual map/contract keys. Fresh [graphical re-review](evidence/map-review5.md): scoped **PASS**, 138 assertions at 1280×720 and 144 at 960×540, both exit 0. Actual pixels confirm readable Russian, correct downstream/empty destinations, wrapped protected-save launch errors, sources/services/rewards, Tab/Enter/Escape, physical R recovery and isolated confirmed reset. Initial failing captures remain archived. Root also inspected the actual RU 540 map and protected-error pixels.
- Refreshed headless localization, settings 20, audio 45 and actual-decoder loop 7 checks all pass, exit 0. Settings intentionally logs one corrupt ConfigFile parse diagnostic; the certificate-store warning is environmental. No new hearing gate is inferred. Separate graphical handling and matched performance/normal-time journey critics are active, with exclusive sequential GPU use.
- Fresh [handling review](evidence/handling-review5.md) and [fork recheck](evidence/handling-review5-fork-recheck.md): scoped **PASS**. 27 physical-key drive/dock assertions plus both continuous staged southbound fork passages at hull 100. Covers W in each heading, screen-relative A/D, low-speed reverse gate, S/Space braking and Koya/Luma/Base E commits. Initial fork fixture began near an existing rock and took damage; its failures were retained and the explicit pre-segment staging moved to safe y=-12,800. This is staged graphical motion, not a complete human/real-time journey. The corrected downstream HUD was inspected in a fresh process.

Resumed after a usage-limit interruption using existing artifacts. All 12 initial same-path performance sweeps had completed and are retained. Six further fork samples investigate the first +23.6% penalty and a later 1,096-ms stall; the last two opposite-order pairs instead improve candidate mean by 14.5%/13.4%. The slowdown does not remain stable across those controls; all slow samples are retained. One owned benchmark process hung awaiting a post-timing screenshot and was stopped by its exact known test PID. Only that post-timing wait was removed from the shared harness in both projects, leaving the 600-frame timing code unchanged; both harness identities are recorded. No production optimization was inferred from this fixture fix. No original player Godot process was stopped.

### Completed real-time journey and remaining gates

Fresh [performance review](evidence/performance5.md): scoped **PASS with retained variability/stalls**. All 18 comparable 600-frame sweeps, source hashes, complete frame arrays, background snapshots and fixture limitations are retained. Initial original/Luma/Koya/south-fork/south-Luma mean changes versus frozen baseline are -6.3%/-16.9%/-1.2%/-2.8%/+2.0%; the contradictory fork results above remain visible. Three additional ordinary HUD draws and changed current-arrow geometry are disclosed; water batching/palm caching/layers remain intact. Timing variation and the 1,096-ms sweep stall are unexplained and are not erased by the following faster journey.

The actual continuous Base Full → Koya food → empty Base return completed in one isolated profile at normal 60-Hz physics, time scale 1 and **default unattenuated audio**. Local map APIs issue each next contract only after real committed arrival. No in-leg position/resource/cargo/credit edits. Departure services are ordinary gameplay. The test exited 0; final saved landing Base, total earned support 220.

| Leg | Wall / simulation seconds | Hull | Fuel left | Support | Saved landing | Mean FPS | p95 / maximum frame |
|---|---|---:|---:|---:|---|---:|---|
| Base Full → Koya | 181.165 / 181.150 | 100 | 14.257 | 160 | Koya | 59.835 | 17.332 / 37.307 ms |
| Koya food → Luma | 76.574 / 76.617 | 100 | 47.758 | 60 | Luma | 60.034 | 16.973 / 20.814 ms |
| Empty Luma → Base | 90.566 / 90.600 | 100 | 47.750 | 0 | Base | 60.034 | 17.012 / 20.019 ms |

Base Full's intermediate Luma checkpoint commits at 104.300 simulated seconds with 60 support before continuing to Koya. Upstream has two frames above 33.333 ms; neither measured downstream leg does. No locked-60-FPS, controlled desktop/thermal, human comfort or heard-quality claim. Raw journey: `tmp/performance5-runtime-a.json`; actual result PNGs: `doc/evidence/performance5-a-*-result.png`. No competing critic/root graphical run occurred during its GPU reservation; unrelated user/background processes were preserved.

Final root editor import and 120-frame headless startup after all production changes exit 0, with no script/resource/shutdown error; only the known certificate-store warning. All new source UID files were generated. Current README and agent/concept guidance describe implemented version-3/map/R behavior, keeping the historical milestones separately identifiable.

Final fresh integration critic independently reran the current 72-assertion/11-case journey suite and 148-check persistence adversarial suite, both exit 0 with no failures (`tmp/integration5-journey.log`, `tmp/integration5-save.log`). It inspected actual bilingual pixels, all three real-time terminal outcomes, source identities and the retained slow performance samples. No concrete implementation defect remained in that technical review. Player saves/settings were isolated throughout. Local documentation links resolve and `git diff --check` passes; no new runtime check is implied by documentation edits.

Human test requested after automated graphical/audio processes finished: restart F5, drive upstream relief and downstream food/empty-return jobs (the Base Full → Koya → Luma → Base loop is about six minutes), report map/departure/R recovery clarity, W-forward/A-D steering, docking, FPS and sound. User replied **“I’ll try it and send feedback.”** This is pending feedback, not an acceptance result. Native OS-layout and full listening/handling gates remain explicitly unavailable. Next action is to assess that feedback and fix the largest concrete issue; no further content expansion or unneeded repeated benchmarks are required before it.

## November 15 — fifth-step planning

Created [fifthSteps.md](fifthSteps.md) from the actual milestone-4 state and concept extension. Proposed scope: Base–Luma–Koya map, location-specific aid contracts, an explicitly empty Luma → Base return, version-3 last-safe-landing migration/transactions and forward-driven return travel. The empty trip also tests the fork downstream; Koya → Luma alone never crosses it. Named departure supplies and free pre-departure services avoid silently adding an inventory/repair economy.

Plan defines intermediate Luma recovery, atomic support/checkpoint/receipt updates, idempotent zero-reward mooring, failed-save retry and no incidental-dock checkpoint change. New R/Play/map behavior is specified for future implementation; current controls and version-2 progression are unchanged. Runtime geometry, current, camera/boat/collision assumptions and measured performance were read to ground the plan. Fresh-context independent critic `fifth_plan_critic`: **PASS for the planning artifact**, after comparing it with actual route/profile/manifest/view/audio code. Added its suggested adversarial case: skip Luma, commit partial Koya, reject a stale Luma callback without reward or checkpoint rollback. Largest remaining gap is future v3 transaction/relaunch and actual southbound handling evidence, not a claimed implementation pass. No new gameplay is implemented or tested by this documentation work; prior open handling/listening/native-layout/performance gates remain open. Russian and the engine-click fix retain the player's actual positive feedback below.

Updated concept, agent guidance, README and the previous milestone's follow-up link. Local Markdown links resolve in all six changed documents; `git diff --check` passes. No Godot runtime checks were needed for this documentation-only change. The plan ends with a ready-to-use implementation task and an unchecked acceptance checklist.

## Milestone 4 — implemented; recurring clicks fixed, human acceptance pending

Implemented [fourthSteps.md](fourthSteps.md) with separate settings/front-end, translation/HUD/world-text and audio builders plus fresh independent critics. Root integrated screen/input boundaries, live-localized notices and review fixes. Initial technical integration passed; subsequent human-reported recurring engine clicks were reproduced, fixed and human-confirmed resolved. Milestone 5 map/location/return travel remains out of scope. Existing third-milestone human handling and user-machine performance feedback remain pending; Russian is human-confirmed as good, while full audible-quality acceptance is not passed.

Preserve the current version-2 progression schema and renderer optimizations. Tests isolate settings as well as progression, including pre-scene initialization. Record builds, review findings, fixes, exact evidence and unavailable verification here as work proceeds.

### Implemented artifacts and actual verification

- `game_settings.gd` stores validated locale/three volumes in a separate version-1 ConfigFile with temporary/backup replacement. Missing/corrupt settings default safely; failed writes keep the session choice and show a localized notice. No progression schema change. `front_end.gd` supplies language/menu/settings/credits, pause controls, GUI focus and bounded screen transitions; root gates mission input and prevents the Enter that activates Play from also casting off.
- `localization.gd` and `resources/translations/ru.json` use complete English source messages as stable keys, Russian fallback-safe translations and checked typed placeholders. HUD/world/profile/save messages translate without changing IDs; root keeps English raw notices plus template arguments so paused language changes refresh existing dynamic notices. Cyrillic uses the engine's built-in fallback font; no external font asset was introduced.
- `river_audio.gd`, `assets/audio/` and offline `tools/generate_audio.gd` supply original cached 2-second engine / 32-second music loops and six cues. Two continuous players, four bounded cue voices, real bus mute and drive-demand-based pitch/volume; no per-frame waveform generation. Provenance is recorded in the audio folder.
- Integration import exited 0, followed by a clean 90-frame headless smoke. An initial headless-only audio teardown leak was traced to Godot Dummy playback objects; headless output is now explicitly disabled while buffers/players/control state remain testable. Refreshed smoke and audio checks have no leaks; actual graphical playback was independently verified below. The known environment certificate-store warning persists.
- Existing delivery suite 35/35 and gearbox 19/19 passed after integration, with the same five complete route measurements as milestone 3. Their first runs predated the headless playback teardown fix; functional assertions passed but their shutdown warnings are not hidden. Later clean smoke and the independent actual-graphical tests verify the corrected teardown path.
- Settings suite: 20 passing assertions. Localization suite: catalog/placeholder/fallback/profile-message inventory/Cyrillic and layout metrics pass. Audio builder suite: 45 buffer/control checks pass; no inferred listening approval.
- Fresh [settings review](evidence/settings-review4.md): scoped **PASS** after actual graphical physical-key/mouse boundaries, pause/cargo/mission snapshot invariants and separate-process quit/relaunch. New process restores Russian, all volume levels and committed 100 support without issuing a mission. Player data/preferences are isolated.
- Fresh [localization review](evidence/localization-review4.md): scoped **PASS** after agent bilingual meaning review and 21 actual captures, including English/Russian at 1280×720 and 960×540, both docks, partial/full/fuel/hull outcomes, depot and nested save errors. Found an over-width Russian hull-failure message; root fixed paragraph wrapping and row advance. Synthetic physical W plus Russian logical/Unicode input works; actual OS-layout/human review remains open.
- Fresh [audio review](evidence/audio-review4.md): functional/control/playback **PASS**, heard-quality **BLOCKED**. 45 existing + 12 independent headless + 60 actual graphical checks pass. Normal-speed 114-second mixer capture observes three music wraps, fixed players, four concurrent cue voices and pause/mute transitions, with no shutdown leaks. Actual runtime WAV is local evidence, not proof of hearing. Its Master tap is before Master volume/mute; nonzero muted-master recording is not a physical-output verdict.

- Fresh [performance review](evidence/performance4.md) retains all 25 graphical samples against frozen pre-milestone commit `33cf9b50e14304af516235130c5a29d1566ac94d`, exact source hashes, frame-time tails and background-process limitations. Initial English Luma cost repeated above 10%; root found unchanged hidden button labels assigned twice per frame and cached button state/locale instead. Final C2 Luma comparisons in both orders measured 11.364/11.236 ms versus baseline 13.005/13.734 ms (12.6–18.2% lower); p95 also improved. Earlier slower results remain. Water batching/palm caching and visual layers are preserved.
- Complete real-time graphical Full/Wide starter route on pre-cache C1: 181.099 wall seconds / 180.833 simulated, hull 100, fuel 14.628, support 160; 58.84 FPS overall, p95 19.721 ms, worst frame 310.137 ms. Luma 59.13 FPS. Real WASAPI playback/normal physics remained active; optional test-only `--quiet-output` attenuated Master to avoid competing with the user's listening session. This is not an unattenuated listening run, a final-C2 full-route measurement or a locked-60-FPS claim. Separate default-gain 114-second audio runtime review exists. Unknown background load, including another user Godot process, remains uncontrolled; no player process was stopped.
- Final [integration review](evidence/integration-review4.md): scoped technical **PASS**, overall **BLOCKED** on human/listening/native-layout feedback. Independent actual graphical C2 checks passed 32/32: pointer-to-zero, keyboard adjustment and drag-to-maximum on all three sliders verify mute/unmute, settings readback and paused mission preservation. Cached HUD labels refresh across locale, load, run, depot purchase/equip/reset and briefing transitions.

Human feedback subsequently reports **Russian is good** and **engine gives clicks**, clarified as regular clicks approximately every half-second regardless of acceleration or steady operation. Russian readability is now human-confirmed within that reported scope; native keyboard layout and exhaustive dynamic-message coverage were not explicitly certified. Engine sound is **REWORK**: root resumed focused audio work with separate builder and independent critic. Listening quality is not passed. Handling and user-machine performance feedback remain open. The offline 102-second preview is only a review aid, not runtime or heard-quality approval.

### Engine-click follow-up

Reproduced actual mixer spikes at the engine's 2-second source-loop wraps (2.353 seconds at idle / 1.379 seconds at throttle). The WAV source boundary was smooth; Godot's decoder reached the inclusive loop-end frame beyond its PCM data. Runtime loop copies now append the first PCM frame as a guard, preserving source assets and original loop periods. No per-frame work or extra players were added. The user's approximate half-second timing was not treated as an exact match without replay.

Independent before/after 23.861-second engine-only graphical captures: maximum adjacent-sample jump falls from 0.124573 to 0.002960; sharp steps above 0.005 fall from 79 to zero across the entire fixed recording, including stable and changing demand. Updated adversarial checks pass 14/14; new actual-decoder loop regressions pass 7/7 (root independently reran them cleanly). See [audio review](evidence/audio-review4.md) and the integrated follow-up. These captures are staged audio evidence, not a complete route or hearing by an agent.

Human retry initially reported **“it fixed, maybe 1 click on stop of whole record”**, then clarified **“now don't hear - looks like fully fixed”**. The reported click issue is now human-confirmed resolved; no remaining stop-click defect is asserted. Overall acceptance still awaits remaining listening/mix, handling, native-layout and user-machine performance evidence. Final import and 120-frame headless smoke after the guard fix exit 0 with no script/resource/teardown errors; the existing certificate-store warning remains environmental.

Refreshed legacy graphical regression after the guard/HUD changes: 11/11 PASS, exit 0, covering three complete accelerated routes plus actual Buy, Equip, Plan next run and starter re-equip mouse clicks. Updated its stale hardcoded depot coordinates to actual button centers because Russian text wrapping moved those buttons. This is scripted gameplay/UI evidence, not human handling or real-time performance. Log: `tmp/m4-legacy-depot-final.log`; reproduced with `--path . --script tests/milestone2_graphical.gd --fixed-fps 30` and isolated settings/progression.

## November 15 — fourth-step planning

Created [fourthSteps.md](fourthSteps.md) from the current build and the user's new concept directions. Proposed milestone 4: start menu, complete English/Russian UI, separate persistent language/audio settings, engine loop and quiet looping music. Following milestone 5: a small Base–Luma–Koya map, departure from the last committed safe landing, and upstream/downstream legs. Location/reward consistency, migration, direction-aware camera/boat/docking and rebalanced current/fuel need their own later implementation gate. The current north-assisting rapids cannot simply be relabeled as a consistent downstream river.

Updated the active concept and document links; AGENTS now permits explicitly requested Russian UI translations while keeping code/docs/keys English. This is documentation only: no menu, translation catalog, audio loop or location persistence has been built. No previous pending human handling/performance feedback is marked accepted. Fresh independent planning critic: **PASS**, after inspecting the plan against actual profile, HUD, audio and direction assumptions. Incorporated the recommendation to isolate menu/settings input from global mission actions. Milestone 5 must still settle non-contract docking/checkpoint and contract/service rules in its own implementation-ready plan. Local Markdown links resolve in all five changed documents; `git diff --check` passes. No new gameplay test or implemented-milestone pass is claimed.

## November 15 — investigate reported FPS drops

User reports occasional drops to 30 FPS in actual play. Prior variable renderer benchmarks did not establish acceptable sustained play performance; this report reopens performance work. Root optimized the largest costs found by a separate probe agent; a fresh independent critic reviewed actual motion and a complete real-time route. Preserve gameplay, profile data, current arrows, wake direction and visual readability. Final scoped [performance-fix review](evidence/performance-fix-review.md): **PASS with retained frame-time spikes**. Third-milestone human handling acceptance remains pending; this scoped pass does not certify the user's next run or perfectly stable 60 FPS.

User clarified drops occur throughout the river run. Fork ablations against a frozen exact pre-fix working renderer: baseline 24.044 ms / 609.4 draws; water off 16.039 ms / 345.4 draws; palms off 15.271 ms / 449.3 draws; canopy off 18.341 ms / 498.5 draws (180 measured frames each). These diagnostic removals locate cost; no scenery is removed in the product. Sequential timings have system variance and do not add linearly.

Implemented in `scripts/river_view.gd`: batch the same animated water stroke/glint points into two antialiased multiline submissions using reusable buffers; rasterize the original seven palm fronds once at startup and rotate the cached image at each existing crown. Keep trunks, palette, frond variation, current arrows, wake, geometry, collisions and physics. First 600-frame fork comparison: baseline 47.46 FPS / 21.072 ms mean / 27.083 ms p95 / 609.5 draws; optimized 83.65 FPS / 11.954 ms mean / 18.182 ms p95 / 221.7 draws. Mean frame time improves 43.3%, p95 32.9%, draw calls 63.6%. Other regions and a real-time run also passed below; no sustained-60-FPS claim.

### Same-path before/after results

[Probe report](evidence/performance-probe.md) retains all 12 sequential graphical runs, exact frozen working-tree baseline/hash, source snapshot, logs and reproduction. Godot 4.7.2 Compatibility, NVIDIA MX150, 1280×720; uncapped renderer sweeps use 31 warmup + 600 measured frames per long sample and identical frame-index coordinates/animation. Physics is disabled in these comparisons. Prior slow readings are retained in the historical sections below.

| Region | FPS before → after | Mean frame before → after | p95 before → after | Draws before → after |
|---|---:|---:|---:|---:|
| Original river | 46.05 → 80.80 | 21.718 → 12.376 ms | 27.853 → 16.194 ms | 616.4 → 228.8 |
| Fork | 47.46 → 83.65 | 21.072 → 11.954 ms | 27.083 → 18.182 ms | 609.5 → 221.7 |
| Luma | 42.30 → 60.36 | 23.641 → 16.566 ms | 33.333 → 21.667 ms | 632.1 → 245.5 |
| Koya | 43.87 → 76.00 | 22.795 → 13.158 ms | 33.333 → 20.390 ms | 636.2 → 249.6 |

All four regions improve mean frame time by 29.9–43.3% and p95 by 32.9–41.9%, removing approximately 387 draw calls per frame without removing visible layers. Luma's 21.667 ms p95 remains above the 16.667 ms budget for uniform 60 FPS; these samples do not certify a locked frame rate. No OS/GPU-specific exclusive timing or thermal stability claim. Candidate images still show the expected cached-raster versus vector antialiasing differences at palm edges; shape/colors/veins are preserved.

Fresh independent critic inspected actual before/after pixels for all four regions and passed 16/16 normal-speed physical-key/actual-button scenarios through both docks and replay. The complete real-time Full/Wide/Twin run used default VSync/window settings, unchanged 60 Hz physics and time scale 1, one real simulation step per physics tick, an isolated profile and no route staging. It passed in 181.185 wall-clock / 180.833 simulated seconds, with 10,850 physics steps, hull 100, fuel 14.628 and both deliveries / 160 support. This separates runtime performance from the uncapped renderer diagnostic.

### Actual real-time frame intervals

| Region | Mean FPS | p95 frame time | Maximum frame time | Frames above 33.333 ms |
|---|---:|---:|---:|---:|
| Overall, 10,739 frames | 59.27 | 18.815 ms | 328.600 ms | 0.10% |
| Original river | 59.73 | 17.799 ms | 189.927 ms | 0.10% |
| Fork | 58.49 | 20.326 ms | 328.600 ms | 0.05% |
| Luma | 58.20 | 20.940 ms | 200.413 ms | 0.24% |
| Koya | 59.50 | 17.393 ms | 219.841 ms | 0.16% |

No tails were discarded after the initial 30-frame warmup. Rare long stalls remain; first-entry PNG readback/saving is included and may contribute to maxima, but their cause is not established. Other Godot processes were present: root observed two Living River DEBUG windows during the one intentional runtime test. Our diagnostic launches were sequential; total background game/editor/OS load was not controlled. Unknown processes were not closed. No matching pre-fix real-time route was captured, so the full-run average is not presented as a before/after pair. The uncapped four-region comparisons independently establish the renderer improvement; their timings must not be directly compared with this VSync-enabled run.

Reusable source harnesses: `tests/performance_probe.gd` (ablation/current renderer, validates modes and normalizes Windows source line endings), `tests/performance_route.gd` (normal-speed complete route with per-region frame statistics). Frozen baseline is archived in local ignored evidence. Actual runtime report/log: `tmp/performance-fix-runtime.md` and `.log`; retained metrics and commands also appear in the independent review. Reproduce the complete run with the verified executable:

```powershell
& $godotExe --path . --script tests/performance_route.gd --log-file "$PWD/tmp/performance-fix-runtime.log"
```

Use isolated APPDATA/LOCALAPPDATA as in the probe report; do not add `--fixed-fps`, `--write-movie` or `--demo`. Editor import and 120-frame headless smoke were also refreshed after the change. The known certificate-store warning remains environmental; no script/resource errors or shutdown leaks occurred in the reviewed graphical runs. Next action: restart the game to load the renderer changes and check actual user feedback before certifying their throughout-route drops resolved.

## Milestone 3 — implemented, human acceptance pending

Implemented [thirdSteps.md](thirdSteps.md). Work split: root builder owns order state, cargo handling and integration; separate builder owns version-1 migration and bounded per-order receipts; separate visual builder owns load selection, manifest/results UI and the second village. Fresh independent critics inspected persistence, gameplay, actual graphical motion/UI and performance. No complete third-milestone pass claimed: required human load-choice/handling feedback is pending.

Final fresh [integration review](evidence/integration-review3.md): **BLOCKED solely on required human feedback**. Automated technical scopes pass and no remaining concrete implementation defect was observed after the notice fix. The integration critic inspected temporal captures and input/state traces, not continuous AVI playback; neither this nor scripted steering establishes human handling comfort. The unchecked meaningful-load-choice and human-playtest gates remain open.

Baseline before edits: the existing mission suite passed 20/20, starter wide-channel run 178.02 seconds, hull 100 / fuel 16.6. Initial short graphical sample: 46.7 FPS / 605.3 draws over 180 frames, 3.85 seconds. Longer paired comparisons are recorded below. A short sample does not establish sustained performance. Existing fork performance variation and historical harness shutdown warnings remain visible limitations. New tests use isolated profiles and preserve player data.

### Implemented artifacts and actual checks

- `relief_manifest.gd` separates fixed matching orders from run outcome. `main.gd` adds Luma after the buoy, validates/locks cargo, applies smooth weight-dependent acceleration/braking, and commits support before removing cargo. Full, partial and failed outcomes retain committed rewards; R returns to cargo selection.
- `player_profile.gd` uses version 2 with at most two receipts for the latest issued run. Valid version 1 data migrates preserving credits, ownership, equipment and mission-counter safety. Failed reward writes retain cargo and allow safe E retry.
- `hud.gd` adds actual load-card/launch buttons, two-item manifest, next destination, weight and matching unload prompts, missed-Luma warning and itemized outcomes. `river_view.gd` adds an original procedural Luma food shelter/team/crates; Koya pump/radio now follow the filter order. Completed food disappears from the boat and appears in the shelter.
- Delivery checks 35/35 PASS, including launch rejection for capacity, duplicate orders and non-finite reward, plus the notice regression below. Weight measurement: after equal 0.333-second gear 2 throttle, light 70.0 versus full 56.0 units/s; braking from 155 gives 29.52 versus 34.95 units stopping distance (18.4% farther). Food removal does not rescale velocity or position.
- Independent persistence [review](evidence/save-review3.md): scoped **PASS**, 35 profile + 119 order-profile + 12 actual-scene adversarial checks, all exit 0. Real obstructed temporary paths exercise rollback/retry. Backup recovery and valid-v1 migration tested. Sudden hardware power loss and concurrent game processes are not certified.
- Independent gameplay [review](evidence/delivery-review3.md): functional scoped **PASS**, 12 adversarial checks independently passed and root reran them. Physical lateral/combined velocity docking threshold, paused dwell, stop-switch dwell reset, R briefing, lightening without jumps and depot guards covered. Integrated acceptance remains pending graphical motion and human feedback.
- Refreshed baseline regression checks: critic 15/15, profile adversarial 18/18, gearbox 19/19, river adversarial 30/30 PASS. Updated old restart/depot assertions for the intentional briefing transition rather than weakening gameplay behavior.
- Visual builder imported successfully, inspected six staged `step3_staged_*.png` captures and exercised actual mouse Light/Full/Cast off plus physical R through engine input. Root inspected actual Luma and full-result pixels. These are staged scenarios, not route or human handling evidence.
- Fresh visual and integration critics found an actual feedback defect in normal-speed motion: held E overwrote Luma's receipt with a generic no-matching notice, which persisted into Koya's approach despite filters aboard. Fixed by keeping completed-stop confirmation and clearing stop-specific notices on stop change/departure. Added two passing regression assertions; integration critic independently ran five further passing actual-scene checks and inspected corrected Koya pixels. The first motion attempt also stopped just outside Koya's 95-unit circle due to staged approach setup; the harness start offset was corrected from 210 to 195 units. This setup failure was not treated as a game-physics defect or a passing delivery.
- Final editor import and 120-frame headless smoke exited 0 with no script/resource errors. Environment emitted the known certificate-store warning. Import/smoke are not graphical or human-play acceptance.
- Fresh [visual/motion review](evidence/visual-review3.md): scoped **PASS**, 16/16 normal-speed physical-key/actual-button checks and 2/2 complete graphical route assertions. Actual UI covers both load cards, Enter, weight comparison, no matching filters at Luma, both approaches/unloads, next destination, pause, R briefing, depot B, actual Plan next run click and Enter replay, and failure after food. Full, partial and failed result pixels were inspected; aid and support agree. Root also inspected corrected Koya approach and failed-after-food pixels.
- Final original physical-input playback: 19/19 PASS, exit 0. FPS toggle, unavailable gear, reverse, steering, braking, collision, docking, R briefing and both failure states preserved. No ObjectDB shutdown warnings in this run or the new graphical harnesses. Historical milestone-2 motion warnings were not reproduced by these new runs; their exact old cause remains unestablished.

### Graphical media and reproduction

Normal-speed [movie](evidence/step3_motion.avi) / [checks](evidence/step3_critic_motion.md): controlled physical-input scenarios, with positions staged at the start of each named example. Equal-duration acceleration measured full 67.2 versus light 84.0 units/s; food removal restores light handling. These are not a continuous human or full-route run. Separate accelerated [complete route movie](evidence/step3_route.avi) / [checks](evidence/step3_critic_route.md): starter Full/Wide, 24 fixed 1/60-second simulation steps per rendered frame, no position/resource staging within the route; 180.83 seconds, hull 100, fuel 14.63, support 160. The critic fixed a deferred-capture/teardown race in its harness and regenerated the final terminal frame; obsolete failed-attempt evidence is not the final verdict.

```powershell
$env:APPDATA = Join-Path $PWD 'tmp/appdata'
$env:LOCALAPPDATA = Join-Path $PWD 'tmp/localappdata'
$godotExe = 'C:\Users\PC\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe'
& $godotExe --headless --path . --editor --import --log-file "$PWD/tmp/final_import3.log"
& $godotExe --headless --path . --script tests/delivery_checks.gd --log-file "$PWD/tmp/delivery_notice_fix3.log"
& $godotExe --path . --script tests/milestone3_graphical.gd --fixed-fps 30 --write-movie doc/evidence/step3_motion.avi -- --motion
& $godotExe --path . --script tests/milestone3_graphical.gd --fixed-fps 30 --write-movie doc/evidence/step3_route.avi
& $godotExe --path . --script tests/input_playback.gd --fixed-fps 30 --log-file "$PWD/tmp/input-playback3-final.log"
```

Persistence and adversarial suites are listed in README; scoped reports retain exact independent commands. Performance reproduction requires its pinned local renderer snapshot; see the performance report below. Do not run graphical benchmark/movie processes concurrently. All harnesses isolate progression; normal editor play retains the player's real profile.

### Complete scripted routes

`tests/delivery_checks.gd`: fixed 1/60-second real simulation, isolated in-memory profile; no position/resource staging within these full routes. Both engines and both starter channels succeed. Fuel balance and the 38-unit refuel buoy are unchanged.

| Load | Channel | Engine | Seconds | Hull | Fuel left | Support |
|---|---|---|---:|---:|---:|---:|
| Light | Wide | River Twin | 178.02 | 100 | 16.7 | 100 |
| Light | Rapids | River Twin | 167.57 | 100 | 23.7 | 100 |
| Full | Wide | River Twin | 180.83 | 100 | 14.6 | 160 |
| Full | Rapids | River Twin | 170.37 | 100 | 21.7 | 160 |
| Full | Rapids | River Triple | 140.72 | 84.5 | 19.9 | 160 |

The full starter pilot adds only 2.8 seconds, below the provisional 3:10–3:20 target; fuel viability takes priority and duration was not artificially extended. Pilot steering is analog and anticipatory, so the table does not establish novice comfort or a meaningful human cargo trade-off. The upgraded pilot suffers 15.5 hull damage; it proves completion, not a clean passage.

### Longer performance comparison

Independent [performance report](evidence/performance3.md): scoped **PASS** for measurement/investigation. Ten sequential graphical runs used Godot 4.7.2 Compatibility, NVIDIA MX150, 1280×720, uncapped FPS, 31 warmup + 600 measured frames each (12.5–19.7 seconds), deterministic same-coordinate sweeps. Snapshot renderer is pinned to milestone-2 commit `1d156063602e6b1a8b9276f55e3187c6e4d72d71`; gameplay/HUD remain identical in each pair. These are renderer comparisons, not complete historical-build or gameplay-physics benchmarks.

| Region | Current mean frame | Milestone-2 renderer | Additional frame time |
|---|---:|---:|---:|
| Original | 27.688 ms | 32.780 ms | -15.5% |
| Fork | 22.617 ms | 20.835 ms | +8.6% |
| Luma, first pair | 29.998 ms | 25.485 ms | +17.7% |
| Luma, reversed-order repeat | 22.650 ms | 21.875 ms | +3.5% |
| Koya dock | 23.490 ms | 31.006 ms | -24.2% |

Luma adds a stable 50.1 mean draw calls (632.1 versus 582.0). The initial >10% timing difference did not repeat; source inspection confirms bounded/cullable settlement geometry and preserved canopy/current caches, with no new per-frame texture generation or detail growth with total route length. No repeatable additional >10% frame-time regression was established. Retain the first slow Luma pair and historical 36.5-versus-45.9 FPS fork comparison. Sustained 60 FPS, thermal stability, background OS load and performance across devices remain unverified. No renderer rewrite was justified by the inconsistent timing alone.

### Remaining gates

Human third-milestone test requested: choose Full relief, food at Luma then filters at Koya, report weight/gear/channel trade-off, delivery/reward clarity and handling. User replied “I’ll try it and send feedback.” This is a pending test, not acceptance. Independent graphical, performance and final integration work is complete; next action is to address the largest problem in actual human feedback and repeat review as needed. Existing milestone-2 human acceptance is not reused for new cargo behavior. New evidence remains ignored by repository policy; reproducible test sources are retained.

## Third-step planning — proposed, not implemented

Created [thirdSteps.md](thirdSteps.md) from the completed second milestone and original concept. Proposed scope: two fixed cargo loads, one new intermediate village, food plus existing filters, weight-dependent acceleration/braking, matching deliveries, per-order support and explicit partial outcomes. Preserve existing engines, depot and version-1 player progress through a tested compatibility migration if the schema changes. The plan retains performance investigation, actual route/input evidence, fresh critics and human playtesting as acceptance gates. Updated the concept and document links. This planning change does not modify gameplay, profiles, controls or prior milestone verdicts.

Fresh-context planning critic: **PASS**, with a fuel-budget clarification incorporated. The original proposed four-minute upper bound would nearly exhaust the 138 available fuel on idle consumption alone; the plan now targets a modest extra stop time and prioritizes measured starter viability with a small reserve. Documentation links and whitespace checks pass. No gameplay tests or third-milestone acceptance are claimed for this documentation-only change.

## Milestone 2 — complete, integrated review PASS

Implemented [secondSteps.md](secondSteps.md): readable currents, one safe/rapids fork, and a complete delivery-support / engine-purchase / replay loop. **Final independent integrated verdict: PASS**, with the performance and evidence qualifications below. The first milestone remains accepted. The user completed the requested second-milestone playtest and reported: “everithing is clear, bought 2nd boat and done new run. streams are clear with arrows”. This supports clear controls/current information and an actual purchase/replay. The current product sells an engine upgrade, not a second hull; no human completion time, branch choice or sustained-FPS measurement is inferred.

### Implemented build

- `scripts/main.gd`: one ground-velocity integration model with smooth bounded currents; a wide, opposing-current channel and narrower assisting rapids around a collidable island; still water at dock; explicit between-run depot integration and support rewards.
- `scripts/river_view.gd`: exact shared island cross-sections, animated directional marks and rapid chevrons, cached original glyph textures, cached foliage and offscreen culling.
- `scripts/boat_engine.gd`: validated finite, increasing speed curves, matching acceleration curves, reverse parameters, 1–8 forward gears, engine ID and fuel multiplier.
- `resources/engines/river_triple.tres`: three forward gears (90/155/190), softer top-gear acceleration and 18% higher matched-input fuel consumption. Starter remains fully viable.
- `scripts/player_profile.gd`: versioned local profile, atomic replacement/recovery, credits, ownership and equipped engine; mission IDs prevent repeat rewards. Transaction failures roll back and display notices. Invalid/missing data falls back to the starter profile.
- `scripts/hud.gd`: depot opened with B between runs; actual Buy/Equip/Launch buttons; engine comparisons; two-click progression reset separate from R; support balance and delivery reward; flow and route-choice prompts.
- R resets run state while preserving credits, ownership and equipment. Purchase/equip callbacks refuse changes during active play. Resetting progression clears the prior mission's ability to grant another reward.
- Test scenes set `test_mode` before tree entry so simulation and graphical checks use isolated in-memory progression. Disk-persistence suites use isolated workspace files and exercise actual reloads, leaving the player's profile alone.

### Measured complete scripted runs

| Engine | Channel | Simulated time | Hull | Fuel left |
|---|---|---:|---:|---:|
| River Twin | Wide / safe | 178.02 s | 100 | 16.6 |
| River Twin | Rapids | 167.57 s | 100 | 23.7 |
| River Triple | Rapids, gear 3 | 137.58 s | 100 | 22.5 |

Both starter branches finish with the same cargo and destination. The assisting rapids save 10.45 seconds and approximately 7.1 fuel but offer less lateral clearance and bank rocks; the wide channel avoids those hazards. The upgrade changes actual travel time; matched gear/throttle/time consumes 18% more fuel. Scripts establish viability, not human comfort or first-try completion.

### Final checks and review rounds

- `tests/river_checks.gd`: 24/24 PASS (flow direction, single integration, speedometer drift, freeze, smooth boundaries, delta comparison, island contacts, both starter routes, upgraded route, fuel trade-off).
- `tests/profile_checks.gd`: 34/34 PASS, independently rerun, including corrupt saves, reload, duplicate rewards, insufficient funds, repeated purchase, invalid engines and transaction rollback.
- `tests/profile_adversarial.gd`: 18/18 independent PASS; actual button callbacks, staged delivery repeated, mid-run guards, reset boundaries and measured engine differences.
- `tests/river_adversarial.gd`: 30/30 independent PASS; invalid engine data, all stopped states, boundaries, step sizes, reverse escape, poor approaches, speed and restart.
- Reviewer found a briefing regression: starting a run reset a preselected gear. Fixed by preserving valid briefing gear when applying the equipped engine. Updated old test-only engine injection to acquire/equip through the actual depot API. Starter gearbox suite passes 19/19 after the fix.
- Initial integrated HUD import exposed one inferred-Variant type error. Added explicit String annotation and reran headless smoke; no script or resource errors remain. Tests that ran despite the failed HUD dependency were discarded as integrated-build evidence.
- Refreshed prior suites: mission 20/20 PASS, original critic regressions 15/15 PASS, starter gearbox 19/19 PASS. Editor import and headless smoke complete without script/resource errors.
- Physical-key graphical playback: 19/19 PASS, including briefing-selected gear, unavailable 3, native Escape pause, reverse, first-gear docking, terminal outcomes and restart.
- Full graphical sequence: 11/11 PASS, three complete accelerated routes and real mouse Buy/Equip/Launch interactions. No route teleports within these runs. Report: [milestone2_graphical.md](evidence/milestone2_graphical.md).
- Normal-speed staged motion: 1/1 recovery check PASS, 360 frames at 30 fps / 12 seconds. Includes opposing flow, assisting rapids, reverse wake, braking and unloading. [Motion report](evidence/milestone2_motion.md), [recording](evidence/milestone2_motion.avi). Later example positions are explicitly staged; this is not a full route. The integration critic independently reran graphical recovery and inspected actual current/dock frames.
- Unique asserted checks across the retained suites: 191 passed. This count excludes repeated independent reruns and benchmarks.
- Scope reviews: [profile-independent-review.md](evidence/profile-independent-review.md) PASS for economy/profile plus recorded graphical UI/replay; [river-independent-review.md](evidence/river-independent-review.md) PASS for gear/current/fork gates after refreshed physical inputs and user feedback.
- Final fresh integration review: [milestone2-integration-review.md](evidence/milestone2-integration-review.md), **PASS with documented variable fork performance**. The critic inspected actual code/pixels and independently reran river/profile adversarial and core tests plus normal-speed graphical recovery. No integrated gameplay defect remains evidenced.

### Performance investigation

Pre-change local cached benchmark: root 61.6 FPS / 608.7 mean draw calls; visual builder 61.0 FPS / 608.8. Initial per-frame arrow primitives produced variable fork regressions above the plan's 10% investigation threshold. Investigated and replaced them with two cached original glyph textures. Paired post-cache builder samples were current 55.7 FPS / 612.8 draws versus preceding renderer 45.4 FPS / 592.6, and current 45.6 FPS / 613.2 versus preceding renderer 40.3 FPS / 591.6.

Final root pair in the original region: preceding renderer 52.9 FPS / 606.2 draws, current 50.1 FPS / 607.6 draws (about 5.6% more frame time). Final fork pair: preceding renderer 45.9 FPS / 595.1 draws, current 36.5 FPS / 616.4 draws (about 25.8% more frame time). A separate final current-only sample was 51.7 FPS / 607.7 draws. These contradictory short samples show substantial scene/system variance; **the slower fork sample is retained as a performance limitation, not hidden or certified resolved**. Investigation is complete for this milestone; sustained target-device FPS is not guaranteed. The integration critic accepted this qualification under the plan's investigation requirement. Full graphical routes display the FPS overlay, but accelerated simulation and fixed-fps evidence do not establish real-time sustained performance. Future river effects must be compared against these same-region samples before expansion.

`tests/render_benchmark.gd -- --precurrent` compares against the ignored preceding renderer snapshot; `--fork` samples the fork region. The snapshot is a local comparison artifact, not a required game dependency. Measurements use the same current gameplay/HUD and viewport while substituting only the renderer.

### Commands and limitations

Console engine and sandbox APPDATA overrides remain documented below. Latest commands include `--script tests/river_checks.gd`, `tests/profile_checks.gd`, `tests/profile_adversarial.gd`, `tests/river_adversarial.gd`, and graphical `--script tests/milestone2_graphical.gd --fixed-fps 30`. Screenshots/reports live under ignored `doc/evidence/`; descriptive test harnesses are retained in the repository. Godot's existing sandbox certificate-store warning is recorded; it is not a script/resource error and the game uses no network services.

All planned gates have evidence and the final integrated review passes. Remaining limitations: reviewers inspected selected motion frames and harness/logs rather than uninterrupted AVI playback; automated full routes use analog scripted steering and acceleration; user feedback is qualitative and does not identify branch or timing; sustained FPS varies by region/device. Godot's staged graphical-motion harness also reports two ObjectDB instances leaked at shutdown; this did not prevent recording or exit 0 and was reproduced by the integration critic. It is recorded as a harness shutdown warning, not asserted absent from every future game run. No GDScript/resource/runtime gameplay error was observed in final checks.

## Historical status — first step accepted; second-step foundation and plan

At this earlier stage, the user accepted the first playable milestone and [secondSteps.md](secondSteps.md) was prepared. The foundation and measurements below are historical; the completed second-milestone build and current verdict are recorded above. [conceptEn.md](conceptEn.md) separates confirmed direction from optional later proposals.

### Implemented foundation — speedometer and starter gearbox

- Actual ground-speed HUD in km/h, selected gear, engine name and gear count.
- Starter River Twin engine: two forward gears (95 and 155 world units/s) plus reverse (100). Starts in first; select second for the main delivery run.
- Confirmed controls: number-row or keypad **1/2** select forward gears, **9** reverse; **W/up** applies throttle, **S/down** or Space brakes, A/D or left/right steers. Keys 3–8 report unavailable gears on this engine. Releasing throttle coasts to rest.
- Direction changes require speed below 45 world units/s (about 8 km/h); forward-to-forward shifts remain available while moving. Invalid selection and unsafe changes preserve the current gear and show feedback.
- `scripts/boat_engine.gd` and `resources/engines/river_twin.tres` define the starter without engine-specific movement code. A test-only three-gear Resource proves additional gears; no purchase/profile UI or unlocked upgraded engine is claimed.
- World scale is now documented as **0.05 meters per world unit**. Speed uses actual velocity magnitude, including lateral travel. Route distance was corrected from unscaled 26 km to **1.3 km**, preserving geometry and approximately three-minute timing.
- Independent critic identified phantom speed at the route's longitudinal clamps. Clamping now clears blocked longitudinal velocity, so stationary boundary contact reports zero, stops the wake and permits gear recovery. Added start/far-boundary regressions.
- README, briefing, pause screen, footer and agent instructions describe the new controls. Historical notes below retain previous implementation rounds.

### Latest checks and review

- Starter gearbox suite: **19/19 PASS**, including both boundary stops and direction recovery; fresh critic independently reran all 19 checks.
- Mission suite: **20/20 PASS** after boundary correction; complete run remains 169.90 simulated seconds in second gear, hull100/fuel23.2.
- Critic regression suite: **15/15 PASS** with updated explicit brake / 9 / W recovery controls.
- Graphical key playback: **16/16 PASS**, exit 0. Current input frames show readable speed/gear panel, correct 1.3 km briefing, gear2 travel and gearR reverse. The visual test stages later scenarios explicitly and does not measure a full route.
- Fresh critic verdict **PASS for starter gears, speedometer and second-step planning**, recorded at `doc/evidence/gears-plan-review.md`. Initial REWORK for the boundary mismatch is preserved with the fix and independent recheck. Graphical captures were inspected at 1280 × 720.
- Known sandbox certificate-store warning persists. Human enjoyment and long-run performance of future milestone systems are not inferred from these checks.

## Latest update — manual controls, FPS counter, and renderer performance

User feedback: poor performance, wake stays at stern during reverse, and preference for manual acceleration instead of automatic cruising. Implemented W/up to accelerate north, S/down to slow then reverse, A/D or left/right to steer. With no throttle the boat coasts to rest. This interprets the user's ambiguous “steer on S” as slowing/reversing; the interpretation was disclosed in the progress update.

- Backtick / grave accent toggles a top-right FPS counter. Hidden on application startup, available in the briefing, running, paused and terminal states. Display preference persists across mission restart.
- Wake is drawn opposite actual velocity, including reverse and lateral travel; no wake at rest.
- Renderer creates 64 original procedural canopy textures once, draws one textured rectangle per visible canopy, and culls offscreen canopies. HUD and renderer reuse rounded style boxes rather than allocating them every draw.
- Boat movement uses independent steering/throttle axes, so steering does not reduce forward throttle. The scripted evidence pilot now supplies forward throttle explicitly.
- On-screen instructions and README match the new controls.

### Verification of the latest update

- `tests/mission_checks.gd`: **20/20 PASS**, including no automatic motion, W acceleration, coasting to rest, and the unchanged complete route of **169.90 seconds** with full hull and 23.2 fuel.
- `tests/critic_regressions.gd`: **15/15 PASS**, also independently rerun by a fresh critic.
- Graphical `tests/input_playback.gd --fixed-fps 30`: **15/15 PASS**, including physical backtick show/hide, Enter without automatic movement, W travel, steering, braking, reverse, collision, docking and restart. Exit 0. Updated screenshots include `input_fps_visible.png` and the existing ordered input frames.
- Renderer builder inspected staged north, reverse, lateral and stationary screenshots `render_canopy_*.png`; the fresh critic independently inspected them and updated input frames.
- Fresh critic: **PASS for the scoped FPS, controls, wake and rendering changes**. Report: [controls-render-review.md](evidence/controls-render-review.md). Human enjoyment and sustained route-wide FPS are not certified.
- Graphical launch succeeds on NVIDIA MX150 / OpenGL Compatibility. The pre-existing sandbox certificate-store warning remains; no script/resource errors observed.

### Performance comparison

`tests/render_benchmark.gd` disables VSync and the FPS cap, warms up 30 frames and measures 180 rendered frames while scrolling the same river region. The old renderer is loaded from a local ignored snapshot of the original `HEAD:scripts/river_view.gd` with its class name removed. It uses the same current game/HUD. Baseline mode requires that snapshot at `tmp/river_view_baseline.gd`; ordinary benchmark mode tests the current renderer.

| Renderer | Measured FPS | Mean draw calls per frame |
|---|---:|---:|
| Original procedural geometry | 6.6 | 4,340.3 |
| Cached canopy textures, first sample | 56.5 | 600.7 |
| Cached canopy textures, confirmation | 50.4 | 601.7 |

These are short local uncapped measurements, not a sustained-performance guarantee. They show roughly an eightfold frame-rate improvement and an 86% reduction in draw calls in this scene. An initial baseline attempt accidentally captured the already-updated renderer due to overlapping file edits; that 64.2 FPS result was discarded and the original source was retrieved from Git before measuring the valid baseline above.

Commands: `--path . --script tests/render_benchmark.gd -- --baseline` and `--path . --script tests/render_benchmark.gd`. Local reports are under `tmp/benchmark_*.txt`; screenshots are `doc/evidence/performance_baseline.png` and `performance_cached.png`. Review media remains ignored according to the user's existing `evidence/` rule. The earlier `handling.avi` is historical evidence for the original controls; it was not regenerated for this update. Current screenshots, input checks, and scoped critic review supersede it for the revised controls.

## Historical first-milestone implementation

First playable three-minute humanitarian delivery run. Implementation started November 14, 2026. Acceptance criteria: [firstSteps.md](firstSteps.md). Reference: [conceptArt.jpg](conceptArt.jpg).

## Build 1 — integrated playable prototype

- Root builder: gameplay, mission state, controls, HUD, focused simulation checks.
- Separate visual builder: original procedural river, foliage, boat, hazards, and village.
- Toolchain: verified Godot 4.7.2, GDScript, Compatibility renderer, 1280 × 720.
- Planned evidence: import and launch output, automated scenario results, graphical captures, independent functional and visual reviews.
- Status: **accepted by the user as complete** after independent functional and visual-readability passes and subsequent control/performance refinements. The following evidence describes the original build; latest behavior and checks are recorded above.
- Actual route result: **169.90 simulated seconds**, full hull, 23.2 fuel, midpoint buoy collected. Scripted navigation through the real simulation, not a human playthrough.

## Artifacts

- `project.godot` / `scenes/main.tscn`: Godot project and entry scene.
- `scripts/main.gd`: controls, movement, capsule collisions, authored route, mission and resource state, optional evidence pilot.
- `scripts/river_view.gd`: original procedural jade river, jungle, rocks, boat, village, collision pulse, pump and radio beacon.
- `scripts/hud.gd`: briefing, resource bars, navigation guidance, docking instructions, unloading progress, pause and outcomes.
- `tests/mission_checks.gd`: complete route and mission-state checks.
- `tests/critic_regressions.gd`: independently authored adversarial checks.
- `tests/input_playback.gd`: physical-key event playback through the running engine and graphical evidence capture.
- `README.md`: launch instructions, controls and check commands.

## Gauntlet rounds

1. Builder's first route experiment failed at 102.75 seconds: the evidence pilot assumed center water was always safe and hit protruding rocks. Updated the pilot to steer around actual rock positions; the full route then passed in 169.90 seconds. Normal gameplay never runs this pilot.
2. Independent functional critic returned REWORK: overshooting the dock was unrecoverable because the boat could only move north; the original circular boat collider omitted its bow. Added S/down reverse, updated controls, and replaced the circle with a tilted capsule. Critic independently verified dock overshoot recovery, bow impact, restart input and terminal freezing, then returned scoped functional PASS.
3. Independent visual critic passed graybox readability but marked complete approval BLOCKED on missing motion evidence. Also identified the promised but absent radio beacon. Added a visible radio mast/beacon, wider village clearing, and collision pulse. Created normal-speed graphical keyboard playback and ordered scenario captures. Revised critic verdict is PASS for visible graybox criteria, explicitly excluding human handling enjoyment and video playback.
4. First keyboard playback exposed an overly strict test expectation: reversing lateral inertia from +205 to below -100 was expected in 1.16 seconds despite acceleration of 210 units/s². The actual required behavior is reversal into leftward travel, so the assertion now checks negative velocity and reports the value. Regenerated recording and report pass all 11 checks, including measured leftward velocity of -40.0.

## Checks actually performed

Using the console executable documented in `AGENTS.md`:

```powershell
$env:APPDATA = Join-Path $PWD 'tmp/appdata'
$env:LOCALAPPDATA = Join-Path $PWD 'tmp/localappdata'
& $godotExe --headless --path . --editor --import --log-file 'C:/Users/PC/Desktop/gitProjects/livingRiver/tmp/import.log'
& $godotExe --headless --path . --quit-after 120 --log-file 'C:/Users/PC/Desktop/gitProjects/livingRiver/tmp/smoke.log'
& $godotExe --headless --path . --script tests/mission_checks.gd
& $godotExe --headless --path . --script tests/critic_regressions.gd
& $godotExe --path . --script tests/input_playback.gd --fixed-fps 30 --write-movie doc/evidence/handling.avi
```

Create those temporary directories before using the sandbox environment override. It is needed only because this session cannot write Godot editor/user data to the normal Windows profile. All temporary data is ignored. `doc/.gdignore` keeps documentation and review media out of game imports.

- Import and headless smoke run: exit 0; no script or missing-resource errors.
- Full mission checks: 17/17 passed.
- Critic regression checks: 15/15 passed independently.
- Final root rerun of the independent regressions after renderer revisions: 15/15 passed, exit 0.
- Final graphical keyboard playback: 11/11 passed, exit 0; 17.67-second AVI finalized, all ordered screenshots inspected by the visual critic.
- Graphical run: launched successfully on NVIDIA MX150, OpenGL Compatibility renderer. Accelerated route reached delivery success and saved screenshots.
- Graphical keyboard playback: real engine input dispatch, first eight seconds at the normal starting position. Later collision, docking and failures use explicit staged setup. Recording is 530 frames / 30 fps (17.67 seconds), encoded slower than real time by Movie Maker. Staged elapsed time is not full-route timing.
- Known environment output: Godot reports `Failed to read the root certificate store` in this sandbox. The game uses no network connections; imports and game checks complete. This is recorded rather than presented as a clean platform log.

## Evidence and independent reports

- [Mission checks](evidence/mission-checks.md)
- [Functional critic report](evidence/functional-review.md)
- [Visual critic report](evidence/visual-review.md)
- [Graphical input checks](evidence/input-checks.md)
- [Normal-speed control and outcome recording](evidence/handling.avi)
- `evidence/demo_00.png`–`demo_04.png`: accelerated full-route snapshots from the earlier integrated build.
- `evidence/input_00_briefing.png`–`input_11_hull_failure.png`: updated normal-speed input scenarios; include turn reversal, brake, reverse, collision, docking, success, restart, and both failures.

## Historical verification limits

The automated route and recorded keyboard playback establish working controls, traversability, timing, docking and outcomes. They do not establish whether a new human player enjoys steering or completes the route on a first attempt. Human playtesting and target-device performance testing remain limitations. Keep final milestone approval separate from the scoped functional/visual evidence until independent review is complete.

The user subsequently accepted the first playable step and approved planning the second. Historical reviewers inspected rendered scenario frames but did not play the AVI, hear audio, or perform a human run. Preserve those evidence limits while treating the first step as accepted. Current missed-dock recovery uses S to brake, 9 to select reverse, then W to move south; the earlier S-only reverse controls were superseded.
