extends SceneTree

const Profile = preload("res://scripts/player_profile.gd")
const Site = preload("res://resources/hippo_layout.tres")
const Encounter = preload("res://scripts/hippo_encounter.gd")

var game: Node
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		failures += 1

func launch(id: String) -> void:
	var profile := Profile.new("", false)
	if id == "luma_base":
		profile.award_order(profile.begin_mission("base_full"), "luma_food")
	game.profile = profile
	game.ui_screen = "map"
	assert(game.select_contract(id))
	game.start_run()
	assert(game.select_gear(2))

func rate_checks(hz: int) -> void:
	var delta := 1.0 / float(hz)
	launch("base_full")
	# Stage a stopped boat in the animal's future path. Verify swept movement
	# waits for the hull, then clears when the player leaves for the outside lane.
	game.boat_pos = Site.crossing_position(0.58)
	for step in int(7 * hz):
		game.simulate(delta, Vector2.ZERO, true, true)
	var animal: Vector2 = game.hippo.position
	var time: float = game.hippo.elapsed
	var boat: Vector2 = game.boat_pos
	var axis := Vector2.DOWN * 17.0
	var gap := animal.distance_to(Geometry2D.get_closest_point_to_segment(animal, boat - axis, boat + axis)) - Site.body_radius - 18.0
	check(game.hippo.phase == Encounter.Phase.CROSSING and animal.distance_to(Site.start_position) > 20.0
		and gap >= Site.boat_buffer and game.hull == 100.0 and game.run_support == 0, "%d Hz hippo stops with hull buffer, cargo intact" % hz)
	game.state = "paused"
	for step in hz:
		game.simulate(delta, Vector2.ZERO, true, true)
	check(game.hippo.position == animal and game.hippo.elapsed == time and game.boat_pos == boat, "%d Hz pause freezes phase and pose" % hz)
	game.state = "running"
	game.boat_pos.x = Site.bypass_center_x
	for step in int(5 * hz):
		game.simulate(delta, Vector2.ZERO, true, false)
	check(game.hippo.phase == Encounter.Phase.CLEAR and game.hippo.position.is_equal_approx(Site.settle_position)
		and game.hull == 100.0 and game.manifest.full_load(), "%d Hz outside lane unblocks the crossing" % hz)
	game.boat_pos.y = Site.warning_y(-1.0)
	game.simulate(delta, Vector2.ZERO, true, false)
	check(game.hippo.phase == Encounter.Phase.CLEAR, "%d Hz re-entry keeps the encounter settled" % hz)
	game.open_map()
	check(game.hippo.phase == Encounter.Phase.IDLE and game.boat_pos == game.base_pos, "%d Hz R recovery returns to Base and resets the animal" % hz)

	launch("base_full")
	game.boat_pos = Site.start_position + Vector2(0, 120.0)
	game.velocity = Vector2(0, -155.0)
	game.cruise_active = true
	for step in hz:
		game.simulate(delta, Vector2(0, -1), false, false)
		if not game.cruise_active:
			break
	var stopped_y: float = game.boat_pos.y
	check(not game.cruise_active and game.velocity == Vector2.ZERO and game.hull == 100.0, "%d Hz too-close approach stops without hull damage" % hz)
	assert(game.select_gear(9))
	for step in hz / 2:
		game.simulate(delta, Vector2(0, -1), false, false)
	check(game.boat_pos.y > stopped_y + 10.0 and game.hull == 100.0, "%d Hz reverse retreats from the hippo" % hz)

func journey(id: String, wait: bool) -> void:
	launch(id)
	game.pilot_hippo_wait = wait
	var wait_time := 0.0
	var original_credits: int = game.profile.credits
	for step in 18000:
		if game.state != "running":
			break
		var controls: Array = game.pilot_controls()
		if controls[1] and not controls[2] and game.velocity.length() < 1.0:
			wait_time += 1.0 / 60.0
		game.simulate(1.0 / 60.0, controls[0], controls[1], controls[2])
	var destination := "base" if id == "luma_base" else "koya"
	var reward := 0 if id == "luma_base" else 160
	print("%s %s duration %.2f fuel %.2f hull %.2f stop %.2f saved %s reward %d" %
		[id, "wait" if wait else "outside", game.elapsed, game.fuel, game.hull, wait_time, game.profile.current_landing, game.profile.credits - original_credits])
	check(game.state == "success" and game.hull == 100.0 and game.fuel >= 5.0
		and game.profile.current_landing == destination and game.profile.credits - original_credits == reward
		and (wait_time > 0.1 and wait_time <= 6.0 if wait else is_zero_approx(wait_time)), id + " complete " + ("wait" if wait else "outside"))

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	game.set_meta("test_mode", true)
	root.add_child(game)
	game.set_physics_process(false)
	for hz in [30, 60, 120]:
		rate_checks(hz)
	for id in ["base_full", "luma_base"]:
		for wait in [true, false]:
			journey(id, wait)
	game.free()
	print("HIPPO9_CHECKS failures=", failures)
	quit(0 if failures == 0 else 1)
