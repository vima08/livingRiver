# Living River — eighth steps: a small waterfall and boat ramp

Status: **implemented and passed technical review on November 22, 2026**. Milestone 7 passed technical review. The build has four landings, seven contracts and a whirlpool with a safe passage in both directions. Freeze that working build, including any uncommitted assets, before changing gameplay. The baseline results and their limits are in [workbench.md](workbench.md).

## Playable objective

Give the player one new boating decision. Northbound trips can climb a short marked boat ramp beside a low waterfall. Southbound trips can line up for a controlled drop. A longer, calm side channel connects the same two pools in either direction and stays usable by the starter boat with the heaviest existing cargo. A well executed crossing should save time over the bypass under comparable conditions.

Start by surveying the main channel between the end of the Neri tributary and the Koya approach. This is a candidate area. It would let Luma–Koya and Koya–Luma exercise the encounter in both directions while keeping the Neri loop and empty Luma–Base return as controls. Choose the final site after measuring width for both lanes, hull clearance, approach sightlines and room to slow down. Keep quiet water between the encounter and existing hazards, docks and junctions. Move an existing rock only if the selected reach requires it and document the change. If the geometry struggles to fit within the existing fixed-width camera, try another reach or simplify the layout.

## Layout and handling

| Route | Approach | Expected behavior |
|---|---|---|
| Upstream ramp | Follow the marked ramp lane, align the hull and enter within a forgiving speed window | A short assisted hop climbs from the lower pool into the upper pool |
| Downstream drop | Align with the marked drop lane and enter at a controlled speed | A brief continuous descent ends in the lower pool with room to steer or slow |
| Two-way bypass | Take the separate side channel around the river step | Normal steering and cruise throughout, with no launch speed requirement |

- Use foam, the lip silhouette, a visible ramp surface, directional markings and both pool edges to explain the layout. The route choice and the last safe point to slow down should be readable before the player needs to steer. Give the ramp and drop distinct visual cues. Mark the bypass with a shape or sign as well as color.
- Keep W/up to start cruise, S/down to stop drive, A/D or arrows to steer, numbered gears and gear 9 for reverse. Entering the correct lane bow-first at a suitable ground speed initiates the crossing. Check actual travel direction so reversing or drifting across a marker cannot start the wrong transition. Pick the speed window after trials with River Twin and River Triple, light and full loads. A clean crossing must be possible on the starter boat without pixel-perfect alignment. Use the existing ground-speed scale for any displayed threshold.
- Give the crossing a short, continuous world path. Lift the sprite relative to its shadow during the hop and keep the camera tracking ground position. Share the authored entry, lip, crossing corridor and landing with collision. Permit only the intended lip crossing and keep bank and rock collision active. Land inside the safe water corridor with recoverable speed. Resume the usual wake after the hull touches water.
- Respect S during the crossing by clearing cruise and removing drive while a crossing already in motion settles into its receiving pool. Pause freezes the boat, height transition, fuel and encounter animation. Resume preserves the crossing and leaves cruise off until fresh W input. Ignore new entry triggers until the boat has cleared the crossing. Out-of-range or poorly aligned approaches stay in their original pool with room to brake, retry or take the bypass. Reverse remains useful for backing away from an uncommitted approach.
- Use run-local traversal state. At each normal launch or R reset, clear pending and active crossing state. Travel through the encounter never moves the saved landing or pays support. The existing docking checks still govern delivery, with unloading unavailable during the height transition.

## Route guidance and authoring

Use one shared river definition for visible banks, collision and route geometry. A split that rejoins needs solid intervening land. Build on the existing water-interval logic where appropriate, and keep the Neri tributary behavior intact. Measure both legal choices along their navigable paths at 0.05 metres per world unit. The map and briefing can show a nominal bypass distance with a short label. If they do, keep the summary and HUD clear about the convention and avoid a jump in distance while changing lanes or backtracking. Preserve route progress to the next stop when in either arm.

Put the ramp, lip, water marks and markers in native Godot scenes with a gallery entry and a separate river-world preview. Expose placement and crossing settings together so a scene edit cannot silently move only the art. Keep the preview free of gameplay services and use localized approach cues in the running game. Reuse existing audio and consider one short water sound if it improves the transition. Preserve audio settings, bounded voices and the existing loop guard. Keep water batched, foliage cached and local waterfall visuals culled when off-screen.

## Work units

1. Freeze the milestone 7 build. Sketch and measure an isolated two-pool reach, then build a graybox with both crossing directions and the bypass. Capture actual motion with the starter boat before committing final placement or art.
2. Integrate the authored reach on an existing route. Test continuous entry and landing with a light and full starter boat, pause and S mid-crossing, reverse approaches, bad alignment, low/high speed, safe bypass and R recovery. Tune only after inspecting the largest failure.
3. Add editable scene art, quiet approaches, bilingual lane cues and compact route guidance. Verify player-facing input ownership in map, briefing, pause and Settings at both target window sizes.
4. Run the complete affected legs and the seven-contract regression. Compare paired renderer samples. Use separate fresh-context critics for geometry and handling, bilingual presentation, persistence and recovery, and performance. Record actual builds, commands, media and PASS/REWORK/BLOCKED verdicts in the workbench. Fix the largest evidenced gap and retest the affected gate until the technical bar passes or the user stops the run. The user schedules manual playtests.

## Acceptance checklist

- [x] One editable river step has a readable upstream ramp, downstream drop and continuous two-way bypass. Scene instance edits and preview geometry agree with collision and route guidance. The isolated prototype confirms the reach fits the existing camera.
- [x] Normal-clock graphical evidence shows a continuous hop and drop, control during entry and after landing, shared hull orientation and reliable wake. The light and heaviest existing starter loads can complete clean crossings. Include failed approach and retry footage with no unavoidable damage or permanent trap.
- [x] Both bypass runs keep the full hull capsule clear of terrain. Compare matched approach-to-exit times and fuel against the clean shortcut. Explain the trade-off with measured numbers. Complete an existing upstream leg and an existing downstream leg using the shortcut, then complete both legs using the bypass. Clean starter legs keep full hull and at least 5 fuel.
- [x] Capture behavior for overspeed, slow, reverse and off-center approaches, pause during transition, S during transition and R from each phase. Check finite motion at 30, 60 and 120 Hz, repeated approach triggers, safe landings and no collision tunneling. No hidden gear, engine purchase or jump button is required.
- [x] All seven contracts pass regression checks. Unloading, cargo weight, reward deduplication, last-safe-landing recovery, v3 migration and failed-write retry retain their behavior. Compare the earlier whirlpool and Neri cases with the baseline. Use isolated settings and progression.
- [x] English and Russian render readable approach information at 1280×720 and 960×540. Show both directions, with enough time to choose a lane before its split. Map and briefings stay usable, and previewing or changing settings cannot drive the boat.
- [x] Measure paired 600-frame 1280×720 sweeps at the waterfall reach and a control reach, such as the existing whirlpool. Match the paths, renderer, warmup, audio and view. Include a crossing replay to isolate the height/foam effect. Report mean, p95, max, draw calls and intervals over 33.333 ms. Retain slow samples, repeat in opposite order, and investigate reproducible added cost above 10%. Report startup separately.
- [x] Godot import and startup pass. Independent critics inspect the final artifacts. Keep manual handling and subjective listening results distinct from scripted checks and observed playback.

## Following milestones

The proposed order remains wildlife, drone scouting, cargo raft, persistent aid outcomes, then pirate evasion. Give each a separate narrow plan once the earlier build is ready. The original whirlpool is already playable and remains part of the route network. [Milestone roadmap](seventhSteps.md#proposed-milestones-after-this)

## Ready-to-use implementation task

> Build Living River's eighth milestone in `doc/eighthSteps.md`, following `AGENTS.md`. Prototype one small waterfall with a marked upstream boat ramp, a controlled downstream drop and a safe two-way bypass. Integrate it into one existing reach after verifying geometry and handling. Preserve the whirlpool, all seven contracts, progression and recovery, cruise controls, English/Russian, audio, editable assets and renderer optimizations. Use separate fresh-context critics for actual geometry and handling, bilingual presentation, persistence and recovery, and performance. Fix the largest evidenced gap until the technical bar passes or I stop the run. Keep `doc/workbench.md` current. I decide when manual playtests are needed.
