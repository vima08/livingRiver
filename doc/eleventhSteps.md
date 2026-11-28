# Living River — eleventh steps: send a cargo raft downstream

Status: **implemented and passed technical review**. Milestone 10 provides the baseline. The scouting drone helps choose a boat route. The cargo raft adds a different skill: lining up a release so the current carries aid to a receiving crew. [Build and review evidence](workbench.md)

## Playable objective

Add one optional raft delivery to the existing **Koya → Luma food contract**. Carry the usual food downriver by boat, then use a marked launch pocket near Luma to float it the last short distance to a crew at the landing. The player follows in the boat and moors to confirm the handoff. Delivering directly at the usual dock remains available for the same food order and 60 support. The raft offers a different way to approach the landing without creating a new job or payout.

Survey the main channel just upstream of Luma first. Choose a site only after checking both hulls, the boat's stopping distance, the receiving approach and visibility in the current camera. Aim for a **10–20 second visible float** that the starter boat can comfortably follow. Keep the reach clear of existing encounters, route splits and the landing's braking area. If the reach needs current, prototype a shallow, bounded southward flow that clearly guides the raft. Show the same flow the simulation uses and check its effect on boats passing through. Leave Luma's mooring calm.

## Launch and recover

| Stage | Player action | Expected behavior |
|---|---|---|
| Line up | Tap S to stop cruise, bring the hull into the marked pocket and line up with the visible current | The launch cue appears only with the matching food on board and the full hull inside the pocket at low ground speed. The current and receiver line are readable before committing. |
| Release | Press **G**, the proposed launch key | Spawn one raft at a clear point next to the actual boat. That release position determines its path. The player keeps the boat controls and can use fresh W to follow. |
| Receive | Follow the raft downstream and moor at Luma | The crew catches the raft inside its marked capture area. Once the raft is secured and the player holds E at the matching dock, use the existing delivery transaction. |
| Recover | If the raft misses, approach its marked recovery pocket and hold E to retrieve the food | The player can retry or deliver the recovered food directly. R remains available for returning to the last saved landing. |

- Make launch position matter. Prototype two legal release positions inside the pocket: one follows the flow into the catch and the other reaches a reachable recovery area. Use the same deterministic current for hints and motion. Give the player enough information to line up without relying on a narrow pixel target or random drift.
- Use one shared authored geometry for launch clearance, flow, raft collision and receiving areas. Drive the raft with fixed-step motion. It needs no motor and accepts no steering input. Check swept collision against banks, rocks and the boat, with gentle resolution and a visible end state. A blocked or missed raft must reach a bounded recovery state. No endless drift, invisible catch or teleport across land.
- Keep the ordinary camera on the boat. Show raft position or direction when briefly offscreen and make catch, miss and recovery visually distinct. Add an editable native raft, launch marker and crew receiving marker with a save-free gallery or river preview. Use short EN/RU prompts and show the G binding at the launch site. Preserve existing W/S, A/D, gears, E, drone F and pause behavior.
- Keep one authority for the order. On release, reserve the pending food on the raft and remove its visual from the boat. E at Luma cannot unload it while it is afloat or awaiting recovery. Retrieval returns the same pending food to the boat, with no reward and no duplicate cargo. A crew catch leaves the order pending until the player's dock confirmation succeeds.
- Use the existing v3 delivery transaction. Failed writes keep the raft secured, cargo pending, and last safe landing unchanged so E can retry. A successful commit records the normal receipt, Koya–Luma reward and Luma checkpoint exactly once. R or End run before a commit discards the local raft and recovers at the existing checkpoint under current cargo rules. Pause and Settings freeze drift and catch timers. The raft, its state and release position stay local to the leg.

Towing, remote simulation, extra cargo capacity, upgrade costs, and persistent receiving infrastructure can be considered separately after the first delivery works.

## Work units

1. Freeze milestone 10 and survey one reach. Prototype a correct release, a miss, and recovery before making the art. Demonstrate the intended float time, safe following distance and an unchanged direct approach.
2. Integrate the shared raft geometry and order reservation with the existing Luma delivery path. Add editable scenes, world cues and EN/RU prompts. Keep the existing landing controls and verify the dock retry with real save writes and isolated profiles.
3. Complete the contract using a raft catch, a miss and recovery, and direct delivery. Use separate fresh-context critics for motion, bilingual presentation, save/recovery and performance. Record evidence and limits in the workbench. Fix the largest evidenced gap until the technical checklist passes or the user stops the run.

## Acceptance checklist

- [x] Normal-clock graphical evidence shows a release into the catch and a different release into recovery, with the launch and crew indications visible. Measure float time and hull clearance. Show that the starter boat can follow and moor without hull loss. Verify the raft cannot be lost behind terrain, or set adrift indefinitely.
- [x] At 30, 60 and 120 Hz, test swept contact, repeated G, a moving or out-of-pocket launch, pause/Settings, simultaneous E/G, and R or End run in every raft phase. Confirm direct delivery remains available before launch and after recovery.
- [x] Complete full Koya–Luma trips using a successful raft handoff, a missed release and retrieval, and direct delivery. Record time, fuel, hull, cargo, support and checkpoint. Clean starter legs retain full hull and at least 5 fuel. Regress all seven contracts and the drone, waterfall, whirlpool and hippo behaviors.
- [x] Verify exact profile bytes before the dock commit, one authorized receipt, failed-save retry, separate-process reload, migration and no duplicate reward or cargo. The crew catch alone must leave the old checkpoint in place.
- [x] Actual EN/RU captures at 1280×720 and 960×540 show launch alignment, drifting, crew catch, recovery and dock confirmation. Confirm the preview and gallery open without loading a player profile or starting audio.
- [x] Compare matched 600-frame 1280×720 sweeps at the raft reach and an unaffected control, and replay launch, drift and catch with matching camera positions. Preserve both test orders. Record mean, p95, max, draws and intervals above 33.333 ms, with startup separate. Investigate repeatable mean increases above 10%. Preserve existing renderer caches and batching.
- [x] Import and startup pass. Independent critics review actual evidence. Record limits of scripted motion and audio checks. The user schedules manual playtests.

The next milestone gives Neri a persistent water service after the existing filter delivery. Pirate evasion remains later on the roadmap. [Milestone 12 plan](twelfthSteps.md) · [Roadmap](seventhSteps.md#proposed-milestones-after-this)

## Ready-to-use implementation task

> Build milestone 11 in `doc/eleventhSteps.md`, following `AGENTS.md`. Add one editable downstream cargo raft on the existing Koya–Luma food contract. Make the release position matter, let the crew catch a well-launched raft, and provide a recoverable miss. Commit the existing food order at Luma exactly once and preserve direct delivery, all seven contracts, saves, controls, bilingual UI, audio, existing encounters and renderer optimizations. Use separate fresh-context critics for motion, bilingual presentation, recovery and performance. Fix the largest evidenced gap until the checklist passes or I stop the run. Keep `doc/workbench.md` current. I decide when manual playtests are needed.
