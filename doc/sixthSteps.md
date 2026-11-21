# Living River — sixth steps: a readable map and a real tributary

Status: **accepted by the player as successful on November 18, 2026**. The player answered “everything is ok” to the map/branch/docking/FPS/sound playtest request. This is reported player acceptance, not an exhaustive measurement of every condition. The original short-warmup Luma performance comparison remains unexplained/REWORK despite successful steady-state controls; it is retained as a limitation, not a fixed regression claim. This document retains the design and acceptance gates; actual results and limitations are in [workbench.md](workbench.md).

## Goal

Make the next departure a visual choice: see the river, identify the current landing and available jobs, then navigate a real side stream to a fourth community and return. Keep aid delivery, familiar handling and short authored trips central.

Deliver this in two independently reviewable increments. **6A replaces the existing text-heavy map for the three working landings. 6B adds one playable tributary, one landing and two contracts.** Complete both for milestone 6. A passing 6A alone is useful progress, not acceptance of the full milestone. The user has now explicitly authorized implementation of this plan.

## Starting point and preserved behavior

- Base, Luma and Koya already support five authoritative local jobs, intermediate food delivery, an empty Luma–Base return, saved last-safe landing and upstream/downstream navigation. Preserve all five jobs and their rewards.
- Version-3 progression persists support, engines, receipts and landing; valid v1/v2 migration, invalid/future-file protection, failed-write retry and confirmed reset already exist. Settings are separate.
- Tap W/up starts cruise at the selected gear; tap S/down stops drive and decelerates; release keeps the chosen state. Space has no action. A/D stay screen-relative, 9 remains reverse, pause cancels cruise, E unloads and R abandons to the committed landing.
- English/Russian, engine/music loops and their PCM guard frame, settings, depot, cargo weight, speedometer and FPS toggle remain intact.
- World artwork is editable in `scenes/art/`, with a gallery and safe `@tool` preview. Keep scene edits authoritative. Dense forest and water stay batched; do not automatically rerun the migration bake tool.
- The current renderer still assumes one main water interval at each y, plus an island. Adding a true side stream requires deliberate shared geometry/collision work; drawing a branch on the map alone cannot satisfy 6B.

## 6A — graphical departure map

Create a dedicated, editor-visible map scene using native Controls and editable paths/icons. Use a compact schematic of the actual river rather than geographic realism or a node editor UI. North is up. Recognizable landing icons connect through waterways with flow arrows; distinguish the saved boat marker, inspected landing and selected route using shape/outline as well as color. Show the existing island passage as a local split that rejoins, distinct from a destination-bearing tributary.

Initially show only Base, Luma and Koya. Add Neri only when its real route and contracts work. Do not ship selectable placeholder locations or unexplained locked features.

Keep the map and contract panel separate:

| Area | Information |
|---|---|
| River canvas | Landing names/icons, connecting water, southward flow, boat at last safe landing, selected route |
| Local jobs | Compact rows: destination, cargo icon/name, support; selecting one changes the preview |
| Selected job | One concise card: origin/destination, ordered stops, cargo, upstream/downstream, route distance, support and Choose contract |
| Shared footer | Free departure fuel/repair, recovery location, depot/settings/menu access; avoid repeating services on every row |

Selecting Base Full highlights **Base → Luma → Koya**, rather than implying a direct skip of Luma. Its card retains the optional-stop/partial-outcome explanation. The empty return visibly has no cargo and zero support. Inspecting a remote landing never moves the boat or enables its departures. The selected job is a preview; choosing it opens the existing briefing, and only Cast off launches.

Use real selectable/focusable controls for landing nodes and jobs. Mouse selection and Tab/Shift-Tab/Enter must work with visible focus. Escape follows the existing menu boundary. A focus rebuild must not discard the inspected landing or selected job on every frame. Preserve screen/input ownership: map keys cannot start cruise, buy engines or cast off behind another screen.

Inspect English and Russian at 1280×720 and 960×540. Keep the map visible while job details scroll if needed. No clipped labels, obscured buttons, compulsory hover text or full-screen paragraphs. The map should answer “where am I?”, “where can I depart?” and “which way does water flow?” without reading the briefing.

Scope exit: actual bilingual mouse/keyboard map → chosen briefing → run → result → updated boat marker, including settings/depot/back transitions and a remote inspection with no save mutation.

## 6B — one authored tributary and Neri Landing

Proposed fictional name: **Neri Landing**, stable ID `neri`. Add a west-bank tributary joining the existing main river **between Luma and Koya**. Its upstream end serves Neri; downstream flow joins the main river toward Luma and Base. This is a new navigable branch with its own destination, distinct from the old island's two passages.

Conceptual topology (not a coordinate specification):

```text
        Neri          Koya
           \          /
            Junction
                |
              Luma
                |
        existing island fork
                |
              Base
```

Keep the original main channel, island, buoy and three landings recognizable. Choose final junction coordinates, branch width and Neri dock in a small geometry prototype before decorating. The initial branch should fit the existing 1280-wide game view with readable navigable widths; do not introduce camera zoom, sideways scrolling or a full free-heading boat controller in this milestone. Its path should progress north/south without hairpins so existing forward gears and screen-relative steering remain appropriate. If safe geometry cannot fit, return REWORK at this gate rather than silently expanding the control/camera scope.

The actual confluence must allow continuous player steering between connected water regions. No scene-change portal, invisible lane selector or teleport at the fork. Bank collision, boat capsule, rendered edges, currents, pilot and editor preview must use the same authored geometry. Represent multiple water intervals/land boundaries where required; remove the obsolete assumption that every x between the outermost banks is water. The land separating the tributary and main river must collide.

Keep currents bounded and readable: tributary water flows toward the junction, main water stays southbound, and the blend at the junction must not produce a sudden force spike. Leave Neri's approach calm. Mark the Neri/Koya split before the steering decision, using clear destination cues in both languages and matching map topology. Wrong-channel entry must not complete a delivery, switch the contract or change the checkpoint. Provide a clear recovery hint using S/9/W or R; no softlock or automatic arrival at another landing.

Use an editable Neri landing scene with a distinct silhouette and small locally run water service that visibly receives filters after a successful commit in that run. This is not persistent village-service simulation. Add it to the gallery and editor river preview, including a confluence preview with the boat visibly in water. Previewing must not create settings/progression/audio services.

### Two local jobs, existing cargo only

| Contract ID | Departure/source | Destination | Cargo/order | Support |
|---|---|---|---|---:|
| `luma_neri` | Luma regional supply cache | Neri | Water filters / `neri_filters` | 100 |
| `neri_luma` | Neri cooperative | Luma | Food / existing `luma_food` | 60 |

Luma now offers Koya filters, Neri filters or the existing empty Base return. Neri offers food to Luma, ensuring a usable departure after arrival. No Koya–Neri shortcut contract, new cargo type, shop item, resource carry-over or additional empty-return job is needed. Prototype supplies replenish; free departure services remain explicit.

The new loop is **Luma → Neri with filters → Luma with food**, with forward gears driving both the upstream departure and downstream return. Aim for roughly 1–2 minutes per new leg, with no padding to match Base's approximately three-minute run. Final measured times replace these provisional estimates.

Distance must come from the authored navigable route at the existing 0.05 metres per world unit, including branch bends; never from decorative map pixels or a direct line across land. State whether existing main-route distance labels change when adopting a shared path-distance calculation, and check HUD/map/briefing agreement.

At the geometry gate, define both total route length and remaining distance to the next pending stop. Associate the boat with its actual water reach before measuring along connected paths. A wrong-arm position must include the journey back through the confluence, or explicitly mark the boat off route; never project onto a nearby path across the separating land or display negative progress. Distance guidance cannot commit an arrival or silently change the chosen job.

## Shared data, cargo and saved recovery

Keep IDs, contract sources, orders, stops and rewards authoritative in the contract definitions. Generalize only concrete three-landing assumptions needed for the fourth location. Existing code has fixed stop lookup, landing positions, map iteration, profile reward validation and boat cargo visibility tied to Koya/Luma; audit all of them. Filters bound for Neri must remain visible on the boat and appear correctly in the manifest, weight model, HUD, receipt and terminal outcome. Cargo depiction should follow cargo type, not the old recipient name.

Prefer retaining the v3 save shape if only valid landing/contract/order IDs are extended. Use a new version with an explicit migration only if the payload structure actually changes; do not add a schema solely for a static map selection. Existing valid v1/v2/v3 profiles must preserve credits, engines, receipt safety, settings and their established landing. Old v1/v2 migration still starts at Base. Add current definitions for the new IDs without relaxing strict validation or trusting save-supplied rewards.

Neri delivery atomically commits its 100 support, receipt and Neri checkpoint before removing cargo or changing its service appearance. Food return commits 60 and Luma identically. A failed write retains cargo and the previous checkpoint for retry. Relaunch immediately after either arrival opens the correct map location without another payout. Failure/R/menu/quit before arrival recovers at the saved landing; incidental docking or selecting a map node cannot move it. Repeated branch loops must keep receipts bounded. Preserve protection of corrupt/future originals and explicit reset to Base/starter with settings retained.

Do not persist map hover/focus, a boat coordinate or an unfinished route as gameplay progress. A saved landing remains the checkpoint; there is no mid-river resume or network fast travel.

## Small work units and review gates

1. Freeze the current build and isolated profile fixtures. Build the graphical map scene for the three existing landings, wire the existing jobs and review actual EN/RU interactions (6A).
2. Prototype the physical junction/tributary with shared render/collision/current geometry, two-way movement and a calm placeholder Neri dock. Review recorded normal-speed steering before art or progression integration.
3. Add the two authoritative contracts, Neri arrival/recovery, strict save validation and type-based cargo visuals. Run isolated arrival/relaunch/failure tests.
4. Add native Neri art, receiving state, signposting, graph branch and editor previews; complete bilingual contract/HUD/error strings. No duplicate branch visible before it is playable.
5. Measure complete routes and compare renderer performance; conduct a player branch/return attempt. Fix the largest evidenced gap and rerun the affected review until the bar passes or the user stops.

Use fresh-context critics for actual map/bilingual interaction, geometry/graphical handling, persistence/recovery, and performance/integration. A builder cannot approve its own output. Give critics criteria and actual artifacts, not the builder's explanation. Record PASS/REWORK/BLOCKED, commands, source identities, captures and limits in the workbench. A passing screenshot cannot establish traversability; a simulation cannot establish human comfort or heard quality.

## Verification and acceptance

- [x] The map is primarily graphical and editable in Godot. Saved position, selection, river connectivity, flow, local jobs and ordered stops are clear in actual EN/RU pixels at both target sizes.
- [x] Keyboard and mouse complete selection/briefing/run/result/map transitions; remote inspection, settings, depot and Back cannot move the checkpoint or leak controls. Detailed source/service information is available without repetitive map prose.
- [x] Neri exists in the map, real river, contract registry, saved checkpoint and editable scene/preview. The confluence is continuously navigable in both directions and visually matches collision/current geometry, including the intervening land.
- [x] Clean starter pilots complete both new legs with hull 100 and at least 5 fuel left; record duration, fuel, hull, support and checkpoint. Repeat an upgraded-engine pair. No resource/position edits after launch in complete-journey checks.
- [x] All five original contracts remain viable, including Base Light/Full in both island passages and empty return. Preserve prior timing/resource baselines or document and justify any actual changes. New branch signage does not imply the old island passages lead to different villages.
- [x] Actual normal-clock graphical evidence covers entering/leaving the tributary, choosing either junction arm, wrong-channel recovery, steering/cruise/reverse/wake/collision agreement and Neri docking. Run the new delivery/return pair continuously with ordinary audio output, distinguishing complete journeys from staged checks.
- [x] Old-save preservation, strict new-ID validation, both post-arrival relaunches, failed-save retry, duplicate/stale callbacks, incidental docking, R recovery, bounded repeated loops and confirmed reset pass isolated tests. Corrupt/future originals remain protected.
- [x] Food and filter cargo are visible by type at all destinations; unloading, weight, support and receiving-state updates occur only after committed matching delivery. English/Russian include all new notices and error paths.
- [x] Shared native assets remain authoritative, previewing creates no player data/audio, and dense foliage/water stay batched. New map/art can be opened and inspected without playing the game.
- [x] Freeze a pre-change baseline and compare 600-frame matched 1280×720 original/fork/Luma/Koya sweeps with identical viewport, path, language, audio and layers. Review mean/p95/max and >33.333-ms tails. Investigate repeatable added cost above 10%; retain slow samples and opposite-order repeats where needed. Profile the new junction/Neri separately rather than claiming a baseline comparison for nonexistent old content.
- [x] Audio settings, bounded voices, loop guards and pause/menu/cruise behavior pass relevant regression checks. Player feedback received: “everything is ok” in response to the map/branch/docking/FPS/sound request. This broad acceptance does not imply individually documented listening or performance measurements. Prior Russian/click-fix and milestone-5 acceptance remain valid within their reported scope.

The requested player attempt covered map clarity, branch selection, docking, FPS and sound; the player accepted the result. Future manual playtests are scheduled by the user, who may choose to test after several implementation steps. Continue technical verification without routinely requesting another playtest.

The performance checkbox records completed measurement/investigation, not an all-scenarios performance pass. Sixteen short-warmup sweeps retain a repeated Luma penalty. CPU/GPU profiling, same-process whole-view comparisons and four preregistered ten-second-warmup monotonic sweeps did not establish an added steady-state renderer cost; the latter's opposite orders give +20.4% and −18.3%. Independent reviewers pass that steady-state scope with retained variation and keep the startup-relative discrepancy REWORK/unexplained. Audio/settings/control checks pass automatically, and player acceptance is now recorded separately. See the workbench for exact artifacts, commands and limits.

## Following this milestone

The latest navigation-variety direction supersedes the earlier service-first suggestion: [seventhSteps.md](seventhSteps.md) plans a bounded whirlpool next, then small waterfalls/ramps, wildlife, drone scouting, a cargo raft, persistent aid outcomes and pirates in separate milestones. These are planning proposals, not simultaneous implementation scope.

Defer further villages, procedural networks/contracts, seasons, campaign/reputation, maintenance costs, refrigeration, drones, rafts, wildlife encounters and combat. Keep the original showcase ideas as options; they are not simultaneous next tasks.

## Ready-to-use implementation task

> Build Living River's sixth milestone in `doc/sixthSteps.md`, following `AGENTS.md`. First replace the text-heavy departure map with an editable graphical map, then add one real tributary, Neri Landing and the Luma–Neri filter/food return pair. Preserve existing contracts, progression/recovery, cruise controls, English/Russian, sound, editable assets and measured renderer optimizations. Choose small work units, use separate fresh-context critics for actual map/bilingual, geometry/handling, persistence/recovery and performance evidence, and fix the largest evidenced gap until the criteria pass or I stop the run. Keep `doc/workbench.md` current; do not claim unperformed human/listening gates passed.
