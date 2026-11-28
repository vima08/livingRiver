# Living River — tenth steps: scout the waterfall

Status: **implemented and passed technical review**. Milestone 9 provides the baseline. Players can already make deliveries through a river with a whirlpool, waterfall and hippo crossing. Scouting should help them choose a line through an encounter before committing the boat. [Build and review evidence](workbench.md)

## Playable objective

Add one short drone flight from a marked mooring on the approach to the waterfall. Survey the northbound approach below the split first. An upstream Koya delivery should be able to stop there safely and scout before choosing between the ramp and the two-way bypass. Choose the exact mooring only after checking the hull clearance, current and sightline. Existing route signs still give enough information to complete the trip without a flight.

Give the drone a low, top-down reconnaissance view. The player can fly ahead to find the bypass bend and the ramp's approach and landing alignment in the actual river. Reveal only features the drone reaches, with a compact comparison graphic that relates the observed lines to the boat's approach. Test whether this adds actionable information beyond “ramp left, bypass right.” Retain the revealed lines as an optional overlay through this reach for the current leg. Use the existing world geometry and keep intended terrain and hazards visible.

Limit scope to one authored launch area, one bounded flight and one existing route choice. This milestone covers reconnaissance. Cargo transport, drone upgrades, other launch sites and wider reconnaissance belong in later plans.

## Flight and boat rules

| Stage | What the player does | What the game does |
|---|---|---|
| Moor | Stop cruise and bring the full hull inside the marked calm pocket | Offer launch only at low ground speed with cruise off. Keep the existing E action for deliveries. |
| Launch | Press F when the prompt is available | Secure the stopped boat at its actual position. Switch camera and W/A/S/D or arrow input to the drone. Show battery, range and the return key. |
| Scout | Fly to the route features and compare them | Limit the flight to a visible survey area. Reveal each feature on approach and record it for this leg. |
| Return | Press F again, or keep flying until the return reserve is reached | Fly the drone back to the moored boat. Show return progress and restore the boat camera and controls on arrival. Start with cruise off. |

- Use a small battery budget that includes the trip home. Start tuning around a 10–14-second total flight. Trigger automatic return before the remaining charge falls below the cost of getting home, with a safety margin. Returning from the farthest permitted point must work at 30, 60 and 120 Hz. If an interrupted flight cannot continue, restore the player to the same moored boat without a reward or checkpoint change.
- The boat stays at its mooring throughout flight and return. The stopped boat consumes no fuel while secured for this one flight. Contract time continues at its normal rate, and the drone spends battery. Pause and Settings freeze time, battery, camera motion and both actors. Keep standard fuel behavior before launch and after return.
- Make input ownership explicit. W/A/S/D and arrows fly the drone in screen directions. F starts recall. Boat gear and docking inputs stay inactive until return completes. Held flight keys must be released before they can affect the boat, and cruise requires a fresh W. Escape follows the existing pause and Settings flow. R and ending the run use the usual last-safe-landing recovery and clear the local flight and reveal state.
- Charge and reveals reset per leg. Launching, recalling or discovering a line never changes cargo, support, profile bytes or a saved landing. Only the existing delivery and mooring transactions commit progression.
- Use an editable native drone scene, takeoff marker and save-free gallery or river preview. The first camera design should reuse the main river renderer with one active view. Keep the transition smooth, show the departure position and make the boundary readable with shape as well as color. Preserve the waterfall meshes, foliage, water batching and hippo body cache. Keep audio within the existing settings and voice limits.

## Work units

1. Survey one northbound mooring and prototype a full launch, reveal and return in an isolated fixture. Choose the flight budget and range only after measuring the route and camera framing. Review the value of the two revealed lines before adding art.
2. Integrate an editable drone, the launch marker, and English/Russian scouting and return cues. Test the camera and input handoff in both directions between boat and drone, including pause, Settings, R and pressed keys across transitions.
3. Complete the affected contract after manual recall, automatic recall and skipping scouting. Compare all seven contracts, progression and renderer performance against the frozen milestone 9 baseline. Use separate fresh-context critics for flight and gameplay, bilingual presentation, recovery, and performance. Record their evidence and limits in the workbench. Fix the largest evidenced gap until the technical checklist passes or the user stops the run.

## Acceptance checklist

- [x] Normal-clock graphical evidence shows launch from a stationary, safely placed hull, a clear boundary, both useful reveals, manual recall and automatic return. Reject launch while moving, outside the marked area, or after the flight has been used. Record elapsed time, minimum return reserve and what route decision the reveal supports.
- [x] At 30, 60 and 120 Hz, the boat stays at the mooring and the drone can return from every permitted edge. Pause/Settings freeze progression. Check repeated launch attempts, recall at the reserve, interrupted flight, held movement or gear keys and R during launch, scouting, return and after landing. The boat remains stopped until fresh input.
- [x] Complete a Koya delivery after each return mode and without launching. Record time, fuel, hull, cargo, support and saved landing. Clean starter paths keep full hull and at least 5 fuel. Verify all seven contracts, failed-save retry and v3 migration. Compare profile bytes during flight and confirm any reward comes from an actual delivery.
- [x] Native EN/RU captures at 1280×720 and 960×540 show launch conditions, battery, return warning and the route reveal without masking the boat or hazard. The editable preview opens without creating saves or starting audio.
- [x] Compare matched 600-frame 1280×720 runs at the mooring and an unaffected control. Add a replay of launch, flight and return with the same camera positions on the baseline where possible. Report mean, p95, max, draw calls and intervals over 33.333 ms. Report startup separately, retain both test orders and investigate repeatable mean increases above 10%.
- [x] Import, startup, and independent technical reviews pass. Record the limits of staged motion and audio evidence. The user schedules manual playtests.

Milestone 11 plans an optional cargo raft handoff at Luma. Persistent community improvements and pirate evasion follow. [Cargo raft plan](eleventhSteps.md) · [Roadmap](seventhSteps.md#proposed-milestones-after-this)

## Ready-to-use implementation task

> Build milestone 10 in `doc/tenthSteps.md`, following `AGENTS.md`. Add one editable drone scouting flight from a safe mooring below the waterfall. Let the player survey the ramp and bypass, with a bounded battery, manual recall and automatic return. Preserve the seven contracts, existing encounters, saves, boat controls, English/Russian, audio and renderer optimizations. Use separate fresh-context critics for flight and gameplay, bilingual presentation, recovery and performance. Fix the largest evidenced gap until the checklist passes or I stop the run. Keep `doc/workbench.md` current. I decide when manual playtests are needed.
