# Living River — ninth steps: give wildlife room

Status: **implemented and passed technical review on November 27, 2026**. The technically reviewed milestone 8 build is the baseline. Its four landings and seven contracts already let players choose between current, a whirlpool, and a waterfall shortcut. Wildlife should add a different decision: ease off the engine, watch a moving animal, and pass when there is clear water. [Build and review evidence](workbench.md)

## Playable objective

Add one hippo that crosses part of an existing river reach, then settles near the opposite shore of its crossing area. The player can stop cruise in a calm waiting pocket or use a marked outside lane that stays clear throughout the encounter. Use the existing W, S, A/D and gears. The animal responds only by pausing or giving space when a boat is too near its planned movement. Passing safely takes no new equipment or button and pays the normal delivery reward.

Survey a calm stretch below the first current zone near y=−2,500. This is a candidate, pending hull clearance, rock positions, sightlines and both approach tests. A site there lets Base Light and Base Full meet the hippo upstream and the Luma–Base empty return meet it downstream. Keep the encounter separate from the whirlpool, strong current, docks and route splits. Leave Koya and Neri village legs as comparisons. Prefer an existing wide section with calm water over changing the river geometry.

## Encounter and presentation

| Phase | What the player sees and can do |
|---|---|
| Approach | A visible head/back and ripples establish where the hippo is. A marker indicates where to slow and which side has a clear lane. |
| Crossing | The hippo swims along one authored path. The direct line needs space or a short wait. The outside lane stays open to the full boat hull. |
| Clear | The hippo settles out of the direct line and the warning clears. Cruise, steering and the delivery continue normally. |

- Use one deterministic crossing per leg. The first approach from either direction starts a readable warning interval before the animal moves. Confirm warning distance using the upgraded engine's fastest approach and the heaviest starter load's stopping distance. Keep a visible waiting pocket before the path on both sides, including enough margin for any local drift.
- Give the hippo an authored water path with an independent clearance corridor for the bypass. Before each move, check the hippo's swept footprint against the boat's hull and a small buffer. If a boat obstructs the path, the hippo waits or holds position while the outside lane stays available. A compliant player waiting in the pocket sees the straight line clear within six seconds of arrival as an initial tuning target. A boat already in the way can back out. Repeatedly entering the approach area, reversing or blocking the animal must never retrigger the crossing or strand the player.
- Keep one shared geometry for the animal silhouette, collision, ripples, warning distance, waiting pocket and bypass. At close contact, stop or gently separate the boat using existing collision conventions. Check that the resolution cannot push either body onto a bank, drain hull repeatedly while stationary or cause a surprise collision from underwater. Scoring comes from the deliveries.
- Keep the warning short and localized in English and Russian. Shape and motion should establish the route even without sound or color. Review the HUD alongside other alerts, including the missed-stop warning. Give the art an editable native scene, gallery entry and save-free river preview with early, crossing and clear poses. Reuse existing audio settings and bounded voices if a brief sound improves readability.
- Keep animal phase and timing local to the leg. Pause and Settings freeze motion and timers and preserve the phase on resume. R, failure, or abandoning the run recovers at the last committed landing. The encounter neither completes an order nor changes a cargo manifest or save.

## Work units and acceptance

1. Survey a calm site and prove the crossing, waiting pocket, and both approaches to the outside lane in an isolated graybox. Measure the entire hull envelope and how much warning time both directions get before choosing placement.
2. Add the run-local encounter and integrate it on one reach. Verify wait, bypass and missed-approach recovery with the starter boat and upgraded engine, including the heaviest cargo. Add editable art, localized cues and preview after reviewing motion.
3. Compare complete affected trips and unchanged controls. Use separate fresh-context critics for movement and safety, bilingual presentation, persistence and recovery, and performance. Record actual builds, commands, verdicts and limitations in the workbench. Fix the largest evidenced gap and retest until the technical bar passes or the user stops the run.

- [x] Normal-clock captures show waiting and passing on the outside in each direction. Both are viable with the full hull envelope and adequate warning. Record the actual waiting delay, minimum separation, and why the outside lane stays available in every phase.
- [x] A fast or poorly aligned approach, a stopped boat in the path, reversal, repeated entry, pause/Settings and R at each phase leave a clear recovery. Verify contact and state transitions at 30, 60 and 120 Hz. No collision or reward encourages chasing the animal.
- [x] Complete an upstream relief leg and the downstream empty return using each choice. Record time, fuel, hull, support and saved landing. Clean starter legs keep full hull and at least 5 fuel. Verify all seven contracts, failed-save retry and migration. Compare the whirlpool, waterfall, and Neri results against the frozen baseline.
- [x] Real EN/RU captures at 1280×720 and 960×540 show an early readable cue, the outside lane and the clear phase. Confirm the player can see what's happening while steering. The native scene and preview support editing without opening a save or starting audio.
- [x] Compare matched 600-frame 1280×720 renderer sweeps at the encounter and at an unaffected control, using identical view, warmup, language and audio. Include one moving-animal replay. Record mean, p95, max, draw calls and intervals above 33.333 ms, with startup separate. Retain both orders and investigate repeatable mean increases above 10%. Keep existing water batching, cached foliage and waterfall meshes.
- [x] Import and launch successfully and obtain actual critic verdicts. The user schedules manual playtests. Record the limits of scripted motion and audio checks.

Milestone 10 plans one drone scouting flight from below the waterfall. Cargo rafts, persistent community improvements and pirate evasion follow. [Drone plan](tenthSteps.md) · [Roadmap](seventhSteps.md#proposed-milestones-after-this)

## Ready-to-use implementation task

> Build milestone 9 in `doc/ninthSteps.md`, following `AGENTS.md`. Add one editable hippo crossing with a calm waiting area and a continuously available outside lane. Preserve all seven contracts, existing river encounters, saves, cruise controls, English/Russian, audio, and renderer optimizations. Use separate fresh-context critics for actual motion, bilingual presentation, recovery, and performance. Fix the largest evidenced gap until the technical checklist passes or I stop the run. Keep `doc/workbench.md` current. I decide when manual playtests are needed.
