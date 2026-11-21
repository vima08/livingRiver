# Living River — seventh steps: a river that changes how you steer

Status: **implemented and passed technical review on November 21, 2026**. Milestone 6 is accepted by the player. See [workbench.md](workbench.md) for milestone 7 builds and actual evidence.

## Goal and scope

Add one authored, readable whirlpool encounter to an existing main-river reach, with a safe outside passage. Make the same geography produce distinct upstream and downstream steering decisions while preserving the familiar cruise controls and short relief contracts. Do not add a village, contract, save version, new engine, drone, raft, animal or pirate in this milestone.

Choose a calm main-channel reach crossed by existing trips after inspecting actual geometry. Keep it away from docks, the refuel buoy, the island split and the tributary junction. Freeze its final coordinates, visible radius, force bounds and bypass clearance after a small graphical prototype; do not commit an arbitrary location before checking both directions. The bypass must fit the starter boat's full collision capsule with a steering margin.

## Encounter behavior

- Use a bounded tangential water velocity with a mild inward component and a calm core/escape rule. No singularity, unbounded suction, instant rotation or automatic sinking. Blend the field smoothly at its outer boundary and compose it explicitly with the existing southbound current, with a documented total bound.
- Current affects world motion; it must not change trip heading, select gears, latch cruise or rotate the boat independently of its shared collision representation. Preserve current-driven drift when the engine is stopped and world-velocity wake direction.
- Draw the influence using restrained rotating water marks and a readable outer flow. Keep a visible safe route around it. Use shape/motion as well as color. A short localized approach hint can explain the first encounter; no modal tutorial or repeated paragraph.
- The player can bypass it, leave its outer flow, stop/restart cruise, or recover with R under existing rules. Crossing it cannot deliver cargo, change checkpoint, grant support or reset fuel/hull.
- An editable native encounter scene exposes position, radius and visual direction. Physics and art share the same authored definition; previews create no progression, settings or audio services. Keep water/foliage batching intact and use bounded cached visuals rather than many antialiased draw calls.
- Do not add a new looping sound unless it materially improves readability. If added, keep voices bounded, honor effects volume/pause and preserve existing PCM loop guards; label unperformed listening checks honestly.

## Work units and independent review

1. Freeze the accepted build and isolated profiles. Record the chosen reach, water width and existing journey/performance baselines. Prototype only the force field, visible bounds and bypass.
2. Integrate the shared definition with physics-step movement and editable art. Record normal-clock upstream/downstream approaches, a bypass, deliberate entry and escape using starter gears and the heaviest existing load. Revise the largest handling gap before decorating.
3. Add concise English/Russian cues and map hazard marking only where useful. Verify both target window sizes, pause/settings transitions, R recovery, cargo delivery and saved-arrival behavior.
4. Compare complete affected trips and matched renderer samples. Obtain fresh-context critics for geometry/handling, bilingual presentation, progression/recovery and performance. Update the workbench with PASS/REWORK/BLOCKED, actual commands/media and remaining limits. A builder cannot approve its own work.

These are small reviewable units, not a fixed number of gauntlet rounds. Continue fixing the largest evidenced gap until the technical bar passes or the user stops the work. The user schedules manual playtests; do not automatically request one at the end or claim unheard/unperformed checks passed.

## Acceptance checklist

- [x] One real bounded encounter matches its editable art and has a clear safe bypass; no new destinations or forced purchases.
- [x] Actual normal-clock graphical evidence shows upstream/downstream bypass and intentional entry/escape with starter equipment and the heaviest existing cargo. Full runs retain at least 5 fuel and no unavoidable hull loss; record duration, fuel, hull and any changed route costs.
- [x] Forces remain finite and delta-aware at center, edge, pause/resume and different physics sampling rates. No bank penetration, velocity spike or indefinite trap. Steering, reverse, cruise, collision orientation and wake remain consistent.
- [x] All seven contracts remain viable; affected main-channel trips are completed in both directions, with original reward/cargo/checkpoint semantics. New encounter state cannot mutate progression. Existing migration, corrupt/future-file protection and failed-write retry checks still pass in isolated profiles.
- [x] English/Russian presentation is readable at 1280×720 and 960×540. Map/menu/briefing controls do not leak into cruise or gear selection.
- [x] Editor scenes/previews remain usable without gameplay services. Audio/settings and cached renderer optimizations remain intact.
- [x] Freeze a baseline and compare identical 600-frame 1280×720 paths at the affected reach and unchanged control regions, with the same language, audio and layers. Record mean/p95/max, draw calls and >33.333 ms tails, retain slow samples and opposite-order repeats, and investigate repeatable added cost above 10%. Keep startup and steady-state results distinct; milestone 6's unresolved short-warmup Luma discrepancy is not a new regression or a claimed fix.
- [x] Import, launch and relevant state/journey checks pass; fresh critics inspect actual artifacts. Workbench distinguishes technical results, player acceptance already received for milestone 6, and any unperformed human/listening checks.

## Proposed milestones after this

This sequence is a roadmap, not authorization to build all features. Write a focused acceptance plan before each implementation; change the order if actual evidence warrants it.

| Milestone | Bounded addition | What it should prove |
|---|---|---|
| **8 — small waterfall and ramp** | One low river step, marked upstream ramp, downstream drop and a two-way safe bypass; prototype on an isolated reach before placing it on a contract | A short visual height transition feels continuous; starter/heavy-load approaches, missed attempts and landings are recoverable, with no hidden upgrade gate or new jump button |
| **9 — living river** | One wildlife encounter, initially a hippo crossing with a signaled waiting/avoidance lane | Stopping cruise and giving space create a different decision from accelerating through water hazards; no harm incentive, unavoidable collision or indefinite blockage |
| **10 — drone scouting** | One bounded scouting flight from a safe launch area, limited battery and a useful hazard/channel reveal | The drone informs a real route decision without abandoning a drifting boat or granting delivery rewards; pause/input and return behavior are explicit |
| **11 — cargo raft** | One authored downstream launch/receiving pair using existing aid cargo, visible float and bounded simulation | Choosing the release point matters; success is committed once, failure/retry is understandable, and the player is never stranded without a valid next departure |
| **12 — aid with a visible result** | One persistent community-service improvement and a short localized radio cue | Later visits visibly acknowledge a committed delivery; migration/reset/retry remain safe and the improvement is not a repeatable payout exploit |
| **13 — pirates and escape** | One warned blockade or short pursuit with a fair nonviolent evasion route | Navigation remains the main skill; encounter reset, cargo consequences and escape are clear before considering weapons or combat |

After these, assemble a short multi-encounter showcase across existing landings. Mix quiet travel, one navigation challenge, one community interaction and a delivery tool rather than placing every mechanic in every run. Revisit drone urgent-package delivery, raft towing, sandbars, cross-currents, movable debris/vegetation, cleanup and refrigerated medicine separately. More villages, procedural generation and a campaign should follow evidence that the authored network is enjoyable to revisit.

## Ready-to-use implementation task

> Build Living River's seventh milestone in `doc/seventhSteps.md`, following `AGENTS.md`. Add one bounded, editable whirlpool encounter with a safe bypass and distinct upstream/downstream handling. Preserve all seven contracts, progression/recovery, cruise controls, English/Russian, sound, editable assets and measured renderer optimizations. Waterfalls/ramps, wildlife, drone, raft and pirates are future planning context. Choose small work units, use separate fresh-context critics for actual geometry/handling, bilingual presentation, persistence/recovery and performance evidence, and fix the largest evidenced gap until the technical bar passes or I stop the run. Keep `doc/workbench.md` current. I decide when manual playtests are needed; do not routinely request one or claim unperformed human/listening checks passed.
