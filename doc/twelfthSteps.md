# Living River — twelfth steps for visible aid at Neri

Status: **implemented and passed technical review**. This step gives players a reason to revisit a familiar landing by showing what its crew did with a previous delivery. [Concept](conceptEn.md) · [Roadmap](seventhSteps.md#proposed-milestones-after-this) · [Current build evidence](workbench.md)

## Playable objective

Deliver filters on the existing **Luma → Neri** contract. After the ordinary dock confirmation saves successfully, Neri's crew puts its water station into service. Show a short localized radio message from the crew and reveal the working station at the landing. Take the food return to Luma, reopen the game and revisit Neri. The station is still working. The map shows a small status icon at Neri and one short label when the player selects the landing.

Use the current Neri filter-receiving art as the starting point. Make requested and working poses distinguishable by shape or activity as well as color. Keep both poses editable and available in the save-free Godot preview or gallery. The installed station stays visible while a repeat filter contract is pending, so the job card can describe those filters as replacement stock. Each completed filter shipment still pays the existing 100 support once. Installing the station pays no separate bonus and adds no refuel, repair or cargo effects.

Use a short crew-authored text such as “Neri crew: Our water station is running.” Pair it with the existing delivery cue, with one cue per successful delivery. The radio acknowledgment appears only on the first installation during play. Revisits and reloads display the station state without replaying the acknowledgment. Keep English and Russian UI complete, including the map status and repeat job copy.

## Save behavior

- Add one persistent state for Neri's water station to the progression profile. Plan a version-4 format with a strictly validated boolean. Keep settings separate and use the existing atomic commit. In a first filter delivery, apply service state, receipt, support and checkpoint together before changing the visuals or clearing the cargo.
- Preserve credits, engines, receipt and checkpoint when migrating v3. Recover the installed state only if the validated v3 receipt explicitly contains `neri_filters`. The v3 file stores only the latest mission receipt, so profiles without that evidence can activate the station on their next filter delivery. Keep the existing v1/v2 migration behavior and start those profiles with the station awaiting filters.
- Verify a failed delivery write leaves the cargo, reward, checkpoint and service state unchanged. Retrying the dock confirmation can still commit once. Abandoning before confirmation keeps the saved service state. Returning after confirmation, starting another mission and reloading preserve it. Explicit progression reset returns the station to its initial pose and preserves language and audio preferences. Invalid and future-version saves retain their existing protection.

Leave the seven routes, map topology, controls, current, existing encounters, boat and raft cargo rules, and ordinary rewards intact. A single permanent service state is enough for this milestone. Clinic upgrades, service upkeep, reputation, expanded radio systems and pirate evasion stay on the roadmap.

## Work units

1. Freeze milestone 11 and exercise the profile change with real isolated files. Verify that v3 receipt evidence, rollback and reset lead to the right service state before connecting it to the landing.
2. Author the two Godot poses and connect the landing and selected-map status to the committed state. Add the first-installation radio text, repeat-filter copy and English/Russian presentation. Keep the existing delivery transaction and cue.
3. Complete Luma → Neri → Luma, reopen the game and revisit Neri. Give separate fresh-context critics the actual route and presentation, save/recovery and performance artifacts. Fix the largest evidenced gap until the technical checklist passes or the user stops the run.

## Acceptance checklist

- [x] The existing filter delivery first shows the waiting station, then visibly activates it on successful E confirmation. A full return and revisit after reopening the game shows the working station. The repeat contract still pays 100 support once and gives no second installation acknowledgment.
- [x] Real-file tests cover v1/v2 and v3 migration with and without an eligible receipt, exact bytes after failed save, retry, repeated E, R/End before and after commit, reset, future-file protection and fresh-process reload.
- [x] English/Russian graphical captures at 1280×720 and 960×540 show waiting and working poses, the radio acknowledgment and the selected Neri map status. The messages leave the boat and berth readable. The editor preview shows both poses without a player profile or audio.
- [x] All seven contracts still complete with current rewards and checkpoints. Regression tests cover the raft confirmation, drone, hippo, waterfall, whirlpool, cruise controls, settings, and delivery audio.
- [x] Compare matched 600-frame 1280×720 Neri approaches in waiting and working states against the frozen build, with an unaffected reach and opposite test orders. Record mean, p95, max, draws and intervals above 33.333 ms, with startup separate. Investigate repeatable mean increases above 10%.
- [x] Import and startup pass. Record actual builds, critic verdicts and evidence limits in `doc/workbench.md`. The user schedules manual playtests and listening checks.

## Ready-to-use implementation task

> Build milestone 12 in `doc/twelfthSteps.md`, following `AGENTS.md`. Make Neri's editable water station persist after the existing filter delivery. Add a first-installation English/Russian radio acknowledgment and a compact graphical map status. Commit the service state with the existing delivery transaction, migrate progress safely and preserve all seven contracts, rewards, controls, audio, encounters and renderer optimizations. Use separate fresh-context critics for actual presentation, save/recovery, route regressions and performance. Fix the largest evidenced gap until the technical checklist passes or I stop the run. Keep `doc/workbench.md` current. I decide when manual playtests are needed.
