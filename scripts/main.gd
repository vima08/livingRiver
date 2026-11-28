extends Node2D

const Layout = preload("res://scripts/river_layout.gd")
const Routes = preload("res://scripts/river_routes.gd")
const Hud = preload("res://scripts/hud.gd")
const ROUTE_LENGTH := 26000.0
const BOAT_RADIUS := 18.0
const BOAT_HALF_AXIS := 17.0
const DOCK_SPEED := 45.0
const UNLOAD_SECONDS := 2.0
const METERS_PER_WORLD_UNIT := 0.05
const STARTER_ENGINE = preload("res://resources/engines/river_twin.tres")
const UPGRADE_ENGINE = preload("res://resources/engines/river_triple.tres")
const Profile = preload("res://scripts/player_profile.gd")
const Manifest = preload("res://scripts/relief_manifest.gd")
const Settings = preload("res://scripts/game_settings.gd")
const Text = preload("res://scripts/localization.gd")
const FrontEnd = preload("res://scripts/front_end.gd")
const Audio = preload("res://scripts/river_audio.gd")
const Contracts = preload("res://scripts/river_contracts.gd")
const Whirlpool = preload("res://scripts/art/whirlpool_art.gd")
const Crossing = preload("res://scripts/waterfall_crossing.gd")
const Waterfall = Layout.DEFAULT_WATERFALL
const HippoEncounter = preload("res://scripts/hippo_encounter.gd")
const HippoSite = preload("res://resources/hippo_layout.tres")
const ScoutSite = preload("res://resources/scout_site.tres")
const ScoutFlight = preload("res://scripts/scout_flight.gd")
const CargoRaft = preload("res://scripts/cargo_raft.gd")
const RaftSite = CargoRaft.DEFAULT_SITE
const RAFT_RECOVERY_DISTANCE := 92.0
const RAFT_RECOVERY_SECONDS := 1.0
const RAFT_RECOVERED_NOTICE := "FOOD RECOVERED / Deliver at Luma or return to the launch."
const SCOUT_HANDOFF_ACTIONS := [&"steer_left", &"steer_right", &"accelerate", &"slow_down", &"deliver", &"scout"]

@onready var whirlpool: Whirlpool = $RiverWorld/Whirlpool

var boat_pos := Vector2(640, 0)
var velocity := Vector2.ZERO
var camera_y := -520.0
var fuel := 100.0
var hull := 100.0
var elapsed := 0.0
var delivered := false
var pickup_taken := false
var state := "ready"
var failure_reason := ""
var unload_progress := 0.0
var impact_cooldown := 0.0
var impact_flash := 0.0
var rocks: Array = []
var fuel_pickup := Vector2.ZERO
var dock_pos := Vector2.ZERO
var hud: CanvasLayer
var audio: Node
var low_fuel_warned := false
var demo := false
var demo_captures := 0
var show_fps := false
var engine: Resource = STARTER_ENGINE
var selected_gear := 1
var gear_notice := ""
var gear_notice_time := 0.0
var profile: RefCounted
var mission_id := 0
var reward_received := false
var depot_return_state := "ready"
var depot_notice := ""
var reset_profile_pending := false
var pilot_branch := "safe"
var pilot_waterfall_bypass := true
var pilot_hippo_wait := false
var load_preset := "light"
var manifest: RefCounted = Manifest.new()
var luma_pos := Vector2.ZERO
var unload_notice := ""
var run_support := 0
var unload_stop := ""
var pilot_skip_luma := false
var settings: RefCounted
var front_end: CanvasLayer
var ui_screen := ""
var screen_return := ""
var engine_throttle := 0.0
var cruise_active := false
var _input_guard_until := -1
var _notice_templates: Dictionary = {}
var contract_id := "base_light"
var travel_sign := -1.0
var base_pos := Vector2.ZERO
var neri_pos := Vector2.ZERO
var depot_return_screen := ""
var waterfall_crossing := Crossing.new()
var _waterfall_reject_time := 0.0
var _waterfall_recovery_gear := 9
var hippo := HippoEncounter.new(HippoSite)
var drone := ScoutFlight.new(ScoutSite)
var _scout_input_locked := false
var raft := CargoRaft.new()
var raft_recovery_progress := 0.0
var neri_installation_acknowledged := false

func contract() -> Dictionary:
	return Contracts.job(contract_id)

func neri_station_active() -> bool:
	return profile.neri_water_station_active

func can_raft_route() -> bool:
	return contract_id == "koya_luma"

func boat_has_food() -> bool:
	return raft.phase == CargoRaft.Phase.IDLE and manifest.has_cargo("Food")

func can_launch_raft() -> bool:
	if not can_raft_route() or raft.phase != CargoRaft.Phase.IDLE or state != "running" or not ui_screen.is_empty():
		return false
	if cruise_active or drone.active() or crossing_active() or velocity.length_squared() > RaftSite.launch_speed_limit ** 2:
		return false
	return RaftSite.launch_bounds.has_point(boat_pos) and boat_has_food() and RaftSite.contains_hull(boat_pos, raft_hull_axis(), BOAT_RADIUS)

func raft_hull_axis() -> Vector2:
	return Vector2.DOWN.rotated(boat_angle()) * BOAT_HALF_AXIS

func launch_raft() -> bool:
	if not can_launch_raft() or not raft.launch(boat_pos, raft_hull_axis(), BOAT_RADIUS, rocks):
		return false
	velocity = Vector2.ZERO
	engine_throttle = 0.0
	unload_progress = 0.0
	unload_notice = ""
	return true

func can_recover_raft() -> bool:
	return raft.phase == CargoRaft.Phase.RECOVERY and not cruise_active \
		and velocity.length_squared() < DOCK_SPEED ** 2 \
		and raft.position.distance_squared_to(boat_pos) <= RAFT_RECOVERY_DISTANCE ** 2

func raft_blocks_delivery(stop: String) -> bool:
	return stop == "luma" and raft.phase in [CargoRaft.Phase.DRIFTING, CargoRaft.Phase.RECOVERY]

func raft_notice() -> String:
	match raft.phase:
		CargoRaft.Phase.DRIFTING:
			return "RAFT DRIFTING / Follow on the right, clear of the raft."
		CargoRaft.Phase.SECURED:
			if nearby_stop() == "luma":
				return "HOLD E / Confirm the food delivery." if can_deliver() else "TAP S TO STOP / Moor and hold E to confirm."
			return "CREW CAUGHT RAFT / Moor at Luma, then hold E."
		CargoRaft.Phase.RECOVERY:
			if can_recover_raft():
				return "HOLD E / Recover the raft food."
			if raft.position.distance_squared_to(boat_pos) <= RAFT_RECOVERY_DISTANCE ** 2:
				return "TAP S TO STOP / Hold E to recover the food."
			if RaftSite.recovery_bounds.has_point(raft.position):
				return "RAFT MISSED / Approach the marker from the calm water below."
			return "RAFT STOPPED / Follow the marker to recover the food."
	if can_launch_raft():
		return "RAFT LAUNCH / Line up with the left arrows. G to release."
	if can_raft_route() and boat_has_food() and boat_pos.y >= RaftSite.launch_bounds.position.y - 380.0 and boat_pos.y < RaftSite.launch_bounds.end.y:
		return "RAFT LAUNCH AHEAD / Stop inside the marked pocket."
	if unload_notice == RAFT_RECOVERED_NOTICE:
		return RAFT_RECOVERED_NOTICE
	return ""

func can_scout_route() -> bool:
	return travel_sign < 0.0 and contract().get("destination") == "koya"

func can_launch_scout() -> bool:
	if state != "running" or not ui_screen.is_empty() or drone.phase != ScoutFlight.Phase.READY or not can_scout_route():
		return false
	if cruise_active or crossing_active() or velocity.length_squared() > ScoutSite.launch_speed_limit * ScoutSite.launch_speed_limit:
		return false
	return ScoutSite.contains_hull(boat_pos, Vector2.DOWN.rotated(boat_angle()) * BOAT_HALF_AXIS, BOAT_RADIUS)

func launch_scout() -> bool:
	if not can_launch_scout() or not drone.launch(boat_pos):
		return false
	velocity = Vector2.ZERO
	cruise_active = false
	engine_throttle = 0.0
	unload_progress = 0.0
	return true

func scout_reveal_available() -> bool:
	if state not in ["running", "paused"]:
		return false
	return (drone.ramp_seen or drone.bypass_seen) and (drone.active() \
		or (boat_pos.y >= ScoutSite.survey_bounds.position.y - 350.0 and boat_pos.y <= ScoutSite.mooring_center.y + 220.0))

func scout_notice() -> String:
	var ahead: float = (ScoutSite.mooring_center.y - boat_pos.y) * travel_sign
	if ahead > 360.0 or ahead < -120.0 or not can_scout_route():
		return ""
	if drone.phase == ScoutFlight.Phase.SPENT:
		return "SCOUT MOORING / Flight used for this leg."
	if can_launch_scout():
		return "SCOUT MOORING / F to launch drone."
	return "SCOUT MOORING AHEAD / Stop inside the marked pocket."

func advance_scout(delta: float, direction: Vector2) -> void:
	if state != "running" or not ui_screen.is_empty() or not drone.active():
		return
	elapsed += delta
	drone.advance(delta, direction)
	var camera_lead := lerpf(520.0, 360.0, clampf(drone.position.distance_to(drone.home) / 500.0, 0.0, 1.0))
	camera_y = move_toward(camera_y, drone.position.y - camera_lead, 880.0 * delta)
	if not drone.active():
		camera_y = boat_pos.y - 520.0
		_scout_input_locked = true

func _scout_physics(delta: float) -> void:
	if Input.is_action_just_pressed("restart"):
		open_map()
		return
	if Input.is_action_just_pressed("pause_run"):
		if state == "running":
			state = "paused"
		else:
			resume_run()
		return
	if state != "running":
		return
	if drone.active():
		if Input.is_action_just_pressed("scout"):
			drone.recall()
		advance_scout(delta, Input.get_vector("steer_left", "steer_right", "accelerate", "slow_down"))
		return
	_scout_input_locked = _scout_keys_held()
	simulate(delta, Vector2.ZERO, true, false)

func _scout_keys_held() -> bool:
	for action in SCOUT_HANDOFF_ACTIONS:
		if Input.is_action_pressed(action):
			return true
	for gear in range(1, 10):
		if Input.is_action_pressed("gear_%d" % gear):
			return true
	return false

func landing_name(id: String) -> String:
	return str(Contracts.LANDINGS.get(id, id))

func landing_position(id: String) -> Vector2:
	return {"base": base_pos, "luma": luma_pos, "koya": dock_pos, "neri": neri_pos}.get(id, base_pos)

func route_distance_total() -> float:
	return contract_distance(contract_id)

func contract_distance(id: String) -> float:
	var job := Contracts.job(id)
	if job.is_empty():
		return 0.0
	return Routes.distance(landing_position(job.origin), landing_position(job.destination), job.origin == "neri", job.destination == "neri")

func route_distance_remaining() -> float:
	var order: Dictionary = manifest.next_order()
	var target := str(order.get("stop", contract().destination))
	return Routes.remaining(boat_pos, landing_position(target), Routes.on_branch(boat_pos), target == "neri")

func contract_uses_waterfall(id: String) -> bool:
	var job := Contracts.job(id)
	return job.get("origin") == "koya" or job.get("destination") == "koya"

func crossing_height() -> float:
	return waterfall_crossing.height()

func crossing_active() -> bool:
	return waterfall_crossing.active

func hippo_notice() -> String:
	if absf(boat_pos.y - HippoSite.center_y()) > HippoSite.warning_distance:
		return ""
	match hippo.phase:
		HippoEncounter.Phase.WARNING:
			return "HIPPO AHEAD / Brake before the wait marker (S), or pass left."
		HippoEncounter.Phase.CROSSING:
			return "HIPPO CROSSING / Give it room. The left lane is clear."
		HippoEncounter.Phase.CLEAR:
			return "CROSSING CLEAR / Continue when ready."
	return ""

func waterfall_notice() -> String:
	if _waterfall_reject_time > 0.0:
		return Text.t("RIVER STEP / Move away with %d + W, then retry or take the bypass.", [_waterfall_recovery_gear])
	var to_gate := (Waterfall.entry_y(travel_sign) - boat_pos.y) * travel_sign
	if to_gate < -25.0 or to_gate > Waterfall.route_half_length() + 90.0:
		return ""
	var scale := METERS_PER_WORLD_UNIT * 3.6
	var limit := Waterfall.max_entry_speed * scale
	if travel_sign < 0.0:
		return Text.t("RAMP LEFT / %.1f–%.1f km/h. Bypass right.", [Waterfall.min_upstream_speed * scale, limit])
	return Text.t("DROP LEFT / %.1f–%.1f km/h. Bypass right.", [Waterfall.min_downstream_speed * scale, limit])

func boat_angle() -> float:
	return (PI if travel_sign > 0 else 0.0) - travel_sign * clampf(velocity.x / 750.0, -0.22, 0.22)

func junction_notice() -> String:
	if boat_pos.y < Layout.BRANCH_SPLIT_Y and boat_pos.y > Layout.BRANCH_END_Y:
		var expected_branch: bool = contract_id in ["luma_neri", "neri_luma"]
		if Routes.on_branch(boat_pos) != expected_branch:
			return "WRONG CHANNEL / Stop with S, reverse with 9/W, or R to recover."
	if travel_sign < 0 and boat_pos.y < Layout.BRANCH_JOIN_Y + 800.0 and boat_pos.y > Layout.BRANCH_SPLIT_Y:
		return "JUNCTION / LEFT: Neri | RIGHT: Koya"
	return ""

func whirlpool_notice() -> String:
	var distance_ahead := (whirlpool.world_center().y - boat_pos.y) * travel_sign
	if distance_ahead < -whirlpool.radius or distance_ahead > 530.0:
		return ""
	if travel_sign < 0:
		return "WHIRLPOOL / Pass between rock and swirl. Watch for drift."
	return "WHIRLPOOL / Pass between rock and swirl. The west rim flows upstream."

func open_map() -> void:
	if ui_screen in ["language", "settings", "credits"]:
		return
	ui_screen = ""
	var jobs := Contracts.available(profile.current_landing)
	contract_id = jobs[0]
	reset_run()
	if is_instance_valid(front_end):
		front_end.inspected_landing = profile.current_landing
	ui_screen = "map"
	_guard_ui_transition()

func back_to_map() -> void:
	open_map()

func select_contract(id: String) -> bool:
	if ui_screen != "map" or id not in Contracts.available(profile.current_landing):
		return false
	contract_id = id
	ui_screen = ""
	reset_run()
	_guard_ui_transition()
	return true

func set_notice(kind: String, source: String, values: Array = []) -> void:
	var raw: String = source % values if not values.is_empty() else source
	set(kind, raw)
	_notice_templates[kind] = {"source": source, "values": values.duplicate(), "raw": raw}

func localized_notice(kind: String) -> String:
	var raw := str(get(kind))
	var entry: Dictionary = _notice_templates.get(kind, {})
	if not entry.is_empty() and entry.raw == raw:
		return Text.t(entry.source, entry.values)
	return Text.t(raw)

func _guard_ui_transition() -> void:
	# The Enter that activates Play/Back must not also cast off behind that screen.
	_input_guard_until = Engine.get_process_frames() + 1

func choose_language(code: String) -> void:
	if ui_screen not in ["language", "settings"] or code not in ["en", "ru"]:
		return
	settings.set_locale(code)
	Text.set_locale(settings.locale)
	if ui_screen == "language":
		ui_screen = "menu"
	_guard_ui_transition()

func play_from_menu() -> void:
	if ui_screen != "menu":
		return
	open_map()

func open_settings() -> void:
	if ui_screen not in ["", "menu", "map"] or state == "running":
		return
	screen_return = ui_screen
	ui_screen = "settings"
	_guard_ui_transition()

func close_screen() -> void:
	if ui_screen == "settings":
		ui_screen = screen_return
	elif ui_screen == "credits":
		ui_screen = "menu"
	elif ui_screen == "map":
		ui_screen = "menu"
	elif ui_screen.is_empty() and state == "ready":
		open_map()
	_guard_ui_transition()

func resume_run() -> void:
	if ui_screen.is_empty() and state == "paused":
		state = "running"
		_guard_ui_transition()

func return_to_menu() -> void:
	if ui_screen == "language":
		return
	demo = false
	Engine.time_scale = 1.0
	ui_screen = ""
	reset_run()
	ui_screen = "menu"
	_guard_ui_transition()

func quit_game() -> void:
	if ui_screen == "menu":
		get_tree().quit()

func select_load(preset: String) -> bool:
	if not ui_screen.is_empty() or state != "ready" or preset not in ["light", "full"] or contract().origin != "base":
		return false
	contract_id = "base_" + preset
	load_preset = preset
	manifest.configure(preset)
	return true

func completed_order(id: String) -> bool:
	return manifest.completed_order(id)

func nearby_stop() -> String:
	if boat_pos.distance_to(neri_pos) < 95:
		return "neri"
	if boat_pos.distance_to(base_pos) < 95:
		return "base"
	if boat_pos.distance_to(luma_pos) < 95:
		return "luma"
	if boat_pos.distance_to(dock_pos) < 95:
		return "koya"
	return ""

func next_stop_position() -> Vector2:
	var order: Dictionary = manifest.next_order()
	return landing_position(str(order.stop) if not order.is_empty() else str(contract().destination))

func complete_order(stop: String) -> bool:
	if not ui_screen.is_empty() or state != "running" or drone.active() or crossing_active() or nearby_stop() != stop or velocity.length() >= DOCK_SPEED:
		return false
	if raft_blocks_delivery(stop):
		return false
	var order: Dictionary = manifest.pending_for_stop(stop)
	var empty_arrival: bool = manifest.orders.is_empty() and stop == contract().destination
	if order.is_empty() and not empty_arrival:
		return false
	var first_neri_installation: bool = order.get("id") == "neri_filters" and not neri_station_active()
	var committed: bool = profile.commit_arrival(mission_id) if empty_arrival else profile.award_order(mission_id, order.id)
	if not committed:
		set_notice("unload_notice", "Delivery not saved. Cargo retained. Hold E to retry. %s", [profile.load_notice])
		return false
	if not empty_arrival:
		manifest.mark_completed(order.id)
		neri_installation_acknowledged = neri_installation_acknowledged or first_neri_installation
		if stop == "luma" and raft.phase == CargoRaft.Phase.SECURED:
			raft.reset()
	run_support = manifest.earned_support()
	reward_received = run_support > 0
	if empty_arrival:
		unload_notice = "Moored at Base. No cargo or support reward. Location saved."
	else:
		set_notice("unload_notice", "%s delivered to %s. +%d support saved.", [order.cargo, order.recipient, order.reward])
	unload_progress = 0
	play_tone(880, 0.35)
	if stop == contract().destination:
		delivered = manifest.completed_count() == manifest.total_count()
		state = "success" if delivered else "partial"
		if delivered and stop == "neri":
			# Keep the station's yard above the controls at any valid dock position.
			camera_y = neri_pos.y - 470.0
		velocity = Vector2.ZERO
		cruise_active = false
		engine_throttle = 0.0
	return true

func apply_equipped_engine() -> void:
	engine = UPGRADE_ENGINE if profile.equipped == "river_triple" else STARTER_ENGINE
	if not engine.valid_data():
		engine = STARTER_ENGINE
	selected_gear = 1

func open_depot() -> void:
	if ui_screen not in ["", "map"] or state not in ["ready", "success", "partial", "failure"]:
		return
	depot_return_screen = ui_screen
	ui_screen = ""
	depot_return_state = state
	state = "depot"
	depot_notice = profile.load_notice
	reset_profile_pending = false

func close_depot() -> void:
	if not ui_screen.is_empty():
		return
	if state == "depot":
		state = depot_return_state
		ui_screen = depot_return_screen
	_guard_ui_transition()
	reset_profile_pending = false

func buy_engine() -> void:
	if not ui_screen.is_empty() or state != "depot":
		return
	if profile.try_purchase("river_triple"):
		depot_notice = "River Triple purchased. Equip it to use third gear next run."
	else:
		depot_notice = profile.load_notice if not profile.load_notice.is_empty() else "Need 100 support credits. Complete a delivery first."

func equip_engine(id: String) -> void:
	if not ui_screen.is_empty() or state != "depot":
		return
	if profile.equip_engine(id):
		apply_equipped_engine()
		set_notice("depot_notice", "%s equipped for the next run.", [engine.display_name])
	else:
		depot_notice = profile.load_notice if not profile.load_notice.is_empty() else "Purchase this engine before equipping it."

func reset_progression() -> void:
	if not ui_screen.is_empty() or state != "depot":
		return
	if not reset_profile_pending:
		reset_profile_pending = true
		depot_notice = "Reset removes credits and engine ownership. Click Confirm reset to continue."
		return
	if profile.reset_profile():
		contract_id = "base_light"
		reset_run()
		state = "depot"
		depot_return_state = "ready"
		depot_return_screen = "map"
		apply_equipped_engine()
		depot_notice = "Progress reset. River Twin is ready."
		# Terminal delivery state cannot issue another reward after a reset.
		mission_id = 0
		reward_received = false
		run_support = 0
	else:
		depot_notice = profile.load_notice
	reset_profile_pending = false

func island_center(y: float) -> float:
	return Layout.island_center(y)

func island_half_width(y: float) -> float:
	return Layout.island_half_width(y)

func current_at(pos: Vector2) -> Vector2:
	var current := Layout.current_at(pos) + RaftSite.current_at(pos)
	if is_instance_valid(whirlpool):
		current += whirlpool.get_velocity(pos)
	return current

func speed_kmh() -> float:
	return velocity.length() * METERS_PER_WORLD_UNIT * 3.6

func select_gear(gear: int) -> bool:
	if drone.active() or _scout_input_locked:
		return false
	if not ui_screen.is_empty() or state not in ["ready", "running"]:
		return false
	if not engine.supports_gear(gear):
		set_notice("gear_notice", "This engine has %d forward gears. 9 selects reverse.", [engine.gear_count()])
		gear_notice_time = 2.5
		return false
	if (gear == 9) != (selected_gear == 9) and velocity.length() >= DOCK_SPEED:
		gear_notice = "Brake below 8 km/h before changing direction."
		gear_notice_time = 2.5
		return false
	selected_gear = gear
	if is_instance_valid(audio):
		audio.play_event("gear")
	gear_notice = ""
	gear_notice_time = 0.0
	return true

func river_center(y: float) -> float:
	return Layout.river_center(y)

func river_half_width(y: float) -> float:
	return Layout.river_half_width(y)

func _ready() -> void:
	var fixture := bool(get_meta("test_mode", false))
	settings = Settings.new("user://settings.cfg", not fixture)
	settings.load_settings()
	Text.set_locale(settings.locale)
	profile = Profile.new("user://profile.json", not fixture)
	profile.load_profile()
	apply_equipped_engine()
	setup_inputs()
	build_route()
	var view := get_node("RiverWorld")
	view.game = self
	hud = Hud.new()
	hud.game = self
	add_child(hud)
	audio = Audio.new()
	audio.game = self
	add_child(audio)
	if not fixture or bool(get_meta("show_frontend", false)):
		ui_screen = "menu" if settings.language_chosen else "language"
	front_end = FrontEnd.new()
	front_end.game = self
	add_child(front_end)
	demo = "--demo" in OS.get_cmdline_user_args()
	if demo:
		ui_screen = ""
		start_run()
		select_gear(2)
		Engine.time_scale = 8.0

func setup_inputs() -> void:
	if InputMap.has_action("brake"):
		InputMap.erase_action("brake")
	var bindings := {
		"steer_left": [KEY_A, KEY_LEFT], "steer_right": [KEY_D, KEY_RIGHT],
		"accelerate": [KEY_W, KEY_UP], "slow_down": [KEY_S, KEY_DOWN],
		"deliver": [KEY_E], "restart": [KEY_R],
		"start_run": [KEY_ENTER], "pause_run": [KEY_ESCAPE],
		"toggle_fps": [KEY_QUOTELEFT], "depot": [KEY_B], "scout": [KEY_F], "release_raft": [KEY_G]
	}
	for gear in range(1, 10):
		bindings["gear_%d" % gear] = [KEY_0 + gear, KEY_KP_0 + gear]
	for action: String in bindings:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for key: int in bindings[action]:
			var event := InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(action, event)

func build_route() -> void:
	var layout := Layout.build()
	rocks = layout.rocks
	fuel_pickup = layout.fuel_pickup
	base_pos = layout.base_pos
	dock_pos = layout.dock_pos
	luma_pos = layout.luma_pos
	neri_pos = layout.neri_pos

func reset_run() -> void:
	if not ui_screen.is_empty():
		return
	if contract().origin != profile.current_landing:
		contract_id = Contracts.available(profile.current_landing)[0]
	travel_sign = Contracts.direction(contract_id)
	boat_pos = landing_position(str(contract().origin))
	velocity = Vector2.ZERO
	camera_y = boat_pos.y - (520.0 if travel_sign < 0 else 200.0)
	fuel = 100.0
	hull = 100.0
	elapsed = 0.0
	delivered = false
	pickup_taken = false
	state = "ready"
	failure_reason = ""
	unload_progress = 0.0
	impact_cooldown = 0.0
	impact_flash = 0.0
	low_fuel_warned = false
	selected_gear = 1
	gear_notice = ""
	gear_notice_time = 0
	mission_id = 0
	reward_received = false
	manifest.configure_contract(contract_id)
	load_preset = manifest.preset
	unload_notice = ""
	run_support = 0
	unload_stop = ""
	engine_throttle = 0
	cruise_active = false
	waterfall_crossing.reset()
	hippo.reset()
	drone.reset()
	raft.reset()
	raft_recovery_progress = 0.0
	neri_installation_acknowledged = false
	_scout_input_locked = false
	_waterfall_reject_time = 0.0
	_notice_templates.clear()
	apply_equipped_engine()

func start_run() -> void:
	if not ui_screen.is_empty() or state != "ready":
		return
	if contract().origin != profile.current_landing or manifest.contract_id != contract_id or not manifest.valid_data() or manifest.completed_count() != 0:
		gear_notice = "Choose a valid relief load before launch."
		gear_notice_time = 4
		return
	var briefing_gear := selected_gear
	apply_equipped_engine()
	if engine.supports_gear(briefing_gear):
		selected_gear = briefing_gear
	mission_id = profile.begin_mission(contract_id)
	if mission_id == 0:
		set_notice("gear_notice", "Launch not saved. Stay at the landing and retry. %s", [profile.load_notice])
		gear_notice_time = 6
		return
	state = "running"
	cruise_active = false

func _physics_process(delta: float) -> void:
	if not ui_screen.is_empty():
		if ui_screen == "map" and Input.is_action_just_pressed("depot"):
			open_depot()
		if Input.is_action_just_pressed("toggle_fps"):
			show_fps = not show_fps
		if Input.is_action_just_pressed("pause_run"):
			close_screen()
		return
	if Engine.get_process_frames() <= _input_guard_until:
		return
	gear_notice_time = maxf(0, gear_notice_time - delta)
	if Input.is_action_just_pressed("toggle_fps"):
		show_fps = not show_fps
	if drone.active() or _scout_input_locked:
		_scout_physics(delta)
		return
	if Input.is_action_just_pressed("scout") and state == "running" \
			and not Input.is_action_just_pressed("restart") and not Input.is_action_just_pressed("pause_run"):
		if launch_scout():
			return
		if drone.phase == ScoutFlight.Phase.SPENT and scout_reveal_available():
			drone.overlay_visible = not drone.overlay_visible
	for gear in range(1, 10):
		if Input.is_action_just_pressed("gear_%d" % gear):
			select_gear(gear)
	if Input.is_action_just_pressed("depot"):
		if state == "depot":
			close_depot()
		else:
			open_depot()
	if Input.is_action_just_pressed("restart"):
		open_map()
		return
	if Input.is_action_just_pressed("start_run") and state == "ready":
		start_run()
	if Input.is_action_just_pressed("pause_run"):
		if state == "depot":
			close_depot()
		elif state == "ready":
			open_map()
			return
		elif state == "running":
			state = "paused"
			engine_throttle = 0
			cruise_active = false
		elif state == "paused":
			state = "running"
	if Input.is_action_just_pressed("release_raft") and not Input.is_action_pressed("deliver") \
			and not Input.is_action_just_pressed("pause_run") and launch_raft():
		return
	# Independent axes preserve forward speed while steering diagonally.
	if state == "running":
		if Input.is_action_just_pressed("accelerate"):
			cruise_active = true
		if Input.is_action_pressed("slow_down"):
			cruise_active = false
	var steering := Vector2(Input.get_axis("steer_left", "steer_right"), -1.0 if cruise_active else 0.0)
	if demo:
		var controls := pilot_controls()
		simulate(delta, controls[0], controls[1], controls[2])
		capture_demo()
	else:
		var braking := not cruise_active
		simulate(delta, steering, braking, Input.is_action_pressed("deliver"))

func simulate(delta: float, steering: Vector2, braking: bool, unloading: bool) -> void:
	if not ui_screen.is_empty() or state != "running" or drone.active():
		return
	elapsed += delta
	impact_cooldown = maxf(0, impact_cooldown - delta)
	impact_flash = maxf(0, impact_flash - delta * 2.5)
	_waterfall_reject_time = maxf(0.0, _waterfall_reject_time - delta)
	var throttle := maxf(0, -steering.y)
	var direction := travel_sign * (-1.0 if selected_gear == 9 else 1.0)
	var north_speed: float = direction * throttle * engine.speed_for(selected_gear)
	north_speed *= Waterfall.bypass_drive_factor(boat_pos)
	var target := Vector2(steering.x * 205, north_speed)
	var slowing := braking or steering.y > 0
	if slowing:
		target = Vector2.ZERO
	engine_throttle = 0.0 if slowing else throttle
	var drive_target := target
	# Current is incorporated once in target ground velocity, never in camera scroll.
	target += current_at(boat_pos)
	# Physical W/S latch cruise in the input layer; pilots supply explicit demand.
	var acceleration: float = engine.acceleration_for(selected_gear)
	var heavy: bool = manifest.full_load()
	acceleration *= 0.8 if heavy else 1.0
	var deceleration := 390.0 * (0.85 if heavy else 1.0)
	var powered_forward := not slowing and throttle > 0.0 and selected_gear != 9
	var previous_position := boat_pos
	if crossing_active():
		waterfall_crossing.advance(delta, powered_forward)
		boat_pos = waterfall_crossing.position
		velocity = waterfall_crossing.velocity
	else:
		velocity = velocity.move_toward(target, (deceleration if slowing else acceleration) * delta)
		var next := boat_pos + velocity * delta
		var entry := waterfall_crossing.approach(boat_pos, next, velocity, travel_sign, powered_forward)
		if entry == Crossing.Entry.NONE:
			boat_pos = next
		else:
			if entry == Crossing.Entry.REJECTED:
				_waterfall_recovery_gear = 1 if velocity.y * travel_sign < 0.0 else 9
			boat_pos = waterfall_crossing.position
			velocity = waterfall_crossing.velocity
			_waterfall_reject_time = 3.0 if entry == Crossing.Entry.REJECTED else 0.0
			if entry == Crossing.Entry.REJECTED:
				cruise_active = false
				engine_throttle = 0.0
				drive_target = Vector2.ZERO
	var bounded_y := clampf(boat_pos.y, -ROUTE_LENGTH - 150, 90)
	if bounded_y != boat_pos.y:
		boat_pos.y = bounded_y
		velocity.y = 0.0
	resolve_collisions()
	var near_hippo := absf(boat_pos.y - hippo.position.y) < 125.0
	var hull_axis := Vector2.ZERO
	if near_hippo or hippo.phase == HippoEncounter.Phase.CROSSING:
		hull_axis = Vector2.DOWN.rotated(boat_angle()) * BOAT_HALF_AXIS
	if near_hippo and hippo.blocks_boat(previous_position, boat_pos, hull_axis, BOAT_RADIUS + 4.0):
		boat_pos = previous_position
		velocity = Vector2.ZERO
		cruise_active = false
		engine_throttle = 0.0
		drive_target = Vector2.ZERO
		hull_axis = Vector2.DOWN.rotated(boat_angle()) * BOAT_HALF_AXIS
	hippo.advance(delta, boat_pos, hull_axis, BOAT_RADIUS)
	if raft.phase != CargoRaft.Phase.IDLE and raft.advance(delta, previous_position, boat_pos, raft_hull_axis(), BOAT_RADIUS, rocks):
		boat_pos = previous_position
		velocity = Vector2.ZERO
		cruise_active = false
		engine_throttle = 0.0
		drive_target = Vector2.ZERO
	camera_y = boat_pos.y - (520.0 if travel_sign < 0 else 200.0)
	fuel = maxf(0, fuel - delta * (0.55 + drive_target.length() * 0.0008) * engine.fuel_multiplier)
	if not pickup_taken and boat_pos.distance_to(fuel_pickup) < 53:
		pickup_taken = true
		fuel = minf(100, fuel + 38)
		play_tone(660, 0.16)
	if fuel < 22 and not low_fuel_warned:
		low_fuel_warned = true
		play_tone(240, 0.3)
	if fuel <= 0:
		finish_failure("Fuel exhausted. The relief crew is safe; plan your refuel stop.")
		return
	if hull <= 0:
		finish_failure("Hull damaged. The relief crew is safe; take a wider line.")
		return
	var stop := nearby_stop()
	if stop != unload_stop:
		unload_progress = 0
		unload_stop = stop
		unload_notice = ""
	if unloading and can_recover_raft():
		raft_recovery_progress += delta
		if raft_recovery_progress + 0.00001 >= RAFT_RECOVERY_SECONDS:
			raft.reset()
			raft_recovery_progress = 0.0
			unload_notice = RAFT_RECOVERED_NOTICE
		return
	raft_recovery_progress = 0.0
	if can_deliver() and unloading:
		unload_progress = minf(UNLOAD_SECONDS, unload_progress + delta)
		if unload_progress >= UNLOAD_SECONDS:
			complete_order(stop)
			unload_progress = 0
	else:
		unload_progress = 0
		var already_delivered := false
		for order: Dictionary in manifest.orders:
			if order.stop == stop and order.completed:
				already_delivered = true
		var mooring: bool = manifest.orders.is_empty() and stop == contract().destination
		if unloading and not stop.is_empty() and manifest.pending_for_stop(stop).is_empty() and not already_delivered and not mooring:
			unload_notice = "No matching cargo for this landing. Continue to the next request."

func can_deliver() -> bool:
	var stop := nearby_stop()
	var matching: bool = not manifest.pending_for_stop(stop).is_empty() or (manifest.orders.is_empty() and stop == contract().destination)
	return state == "running" and not drone.active() and not crossing_active() and not raft_blocks_delivery(stop) and matching and velocity.length() < DOCK_SPEED

func resolve_collisions() -> void:
	var axis := Vector2.DOWN.rotated(boat_angle()) * BOAT_HALF_AXIS
	if Waterfall.active_at(boat_pos.y) or (boat_pos.y < Layout.BRANCH_JOIN_Y + 60.0 and boat_pos.y > Layout.BRANCH_END_Y - 80.0):
		for endpoint: Vector2 in [axis, Vector2.ZERO, -axis]:
			var sample := boat_pos + endpoint
			var resolved: Vector2 = Layout.resolve_bank(sample, BOAT_RADIUS)
			if not resolved.is_equal_approx(sample):
				boat_pos += resolved - sample
				take_impact(velocity.length())
				velocity.x *= -0.35
				if resolved.y != sample.y:
					velocity.y *= -0.25
	else:
		for endpoint: Vector2 in [axis, -axis]:
			var sample := boat_pos + endpoint
			var center := river_center(sample.y)
			var limit := river_half_width(sample.y) - BOAT_RADIUS
			if absf(sample.x - center) > limit:
				boat_pos.x += clampf(sample.x, center - limit, center + limit) - sample.x
				take_impact(velocity.length())
				velocity.x *= -0.35
		# Sample the same island cross sections used by the renderer with hull support.
		for endpoint: Vector2 in [axis, Vector2.ZERO, -axis]:
			var sample := boat_pos + endpoint
			var half := island_half_width(sample.y)
			if half <= 0:
				continue
			var center := island_center(sample.y)
			if absf(sample.x - center) < half + BOAT_RADIUS:
				var side := -1.0 if sample.x < center else 1.0
				boat_pos.x += center + side * (half + BOAT_RADIUS) - sample.x
				take_impact(velocity.length())
				velocity.x = side * 35

	for rock: Dictionary in rocks:
		var segment_start := boat_pos - axis
		var nearest := Geometry2D.get_closest_point_to_segment(rock.pos, segment_start, boat_pos + axis)
		var offset: Vector2 = nearest - rock.pos
		var separation: float = BOAT_RADIUS + rock.radius
		if offset.length_squared() < separation * separation:
			var normal := offset.normalized() if offset.length() > 0.01 else Vector2.DOWN
			boat_pos += normal * (separation - offset.length())
			take_impact(velocity.length())
			velocity = velocity.slide(normal) + normal * 40

func take_impact(speed: float) -> void:
	if impact_cooldown > 0 or speed < 20:
		return
	hull = maxf(0, hull - clampf(speed * 0.075, 6, 19))
	impact_cooldown = 1.1
	impact_flash = 1
	play_tone(110, 0.12)

func finish_failure(reason: String) -> void:
	_scout_input_locked = false
	if drone.active():
		drone.reset()
		camera_y = boat_pos.y - 520.0
	state = "failure"
	failure_reason = reason
	velocity = Vector2.ZERO
	engine_throttle = 0
	cruise_active = false
	waterfall_crossing.reset()
	hippo.reset()
	unload_progress = 0
	play_tone(160, 0.4)

func play_tone(frequency: float, _duration: float) -> void:
	if not is_instance_valid(audio):
		return
	var event := {880: "delivery", 660: "refuel", 240: "low_fuel", 110: "collision", 160: "failure"}
	audio.play_event(event.get(int(frequency), "gear"))

func pilot_controls() -> Array:
	var target_x := river_center(boat_pos.y + travel_sign * 160)
	if contract_id in ["luma_neri", "neri_luma"] and boat_pos.y < Layout.BRANCH_JOIN_Y:
		target_x = Layout.branch_center(boat_pos.y + travel_sign * 160)
	# This opt-in evidence pilot steers the same simulation as keyboard input.
	# Look ahead around protruding rocks instead of assuming center water is safe.
	for rock: Dictionary in rocks:
		if contract_id in ["luma_neri", "neri_luma"] and boat_pos.y < Layout.BRANCH_JOIN_Y:
			break
		var ahead: float = (rock.pos.y - boat_pos.y) * travel_sign
		if ahead > -90 and ahead < 350 and absf(target_x - rock.pos.x) < rock.radius + 75:
			var side := signf(river_center(rock.pos.y) - rock.pos.x)
			target_x = rock.pos.x + side * (rock.radius + 85)
	var whirlpool_center := whirlpool.world_center()
	if absf(boat_pos.y - whirlpool_center.y) < whirlpool.radius + 145.0:
		target_x = minf(target_x, whirlpool_center.x - whirlpool.radius - 48.0)
	var approach_start := -7000.0 if travel_sign < 0 else -7300.0
	var approach_end := -11600.0 if travel_sign < 0 else -11800.0
	if boat_pos.y < approach_start and boat_pos.y > approach_end:
		# Begin choosing a passage before the island reaches the bow.
		target_x = river_center(boat_pos.y + travel_sign * 160) + (185.0 if pilot_branch == "rapids" else -155.0)
	if not pickup_taken and absf(boat_pos.y - fuel_pickup.y) < 450:
		target_x = fuel_pickup.x
	if Waterfall.pilot_active_at(boat_pos.y):
		var lookahead_y := boat_pos.y + travel_sign * Waterfall.PILOT_LOOKAHEAD
		target_x = Waterfall.pilot_x(boat_pos.y, travel_sign, pilot_waterfall_bypass, river_center(lookahead_y) + river_half_width(lookahead_y))
	var waiting_for_hippo := false
	var hippo_offset := boat_pos.y - HippoSite.center_y()
	var lane_weight := 0.0
	if pilot_hippo_wait and absf(hippo_offset) < HippoSite.warning_distance + 95.0:
		var pocket: Vector2 = HippoSite.pocket_center(travel_sign)
		lane_weight = 1.0 - smoothstep(HippoSite.warning_distance - 50.0, HippoSite.warning_distance + 95.0, absf(hippo_offset))
		target_x = lerpf(target_x, pocket.x, lane_weight)
		var to_pocket := (pocket.y - boat_pos.y) * travel_sign
		var braking_rate := 331.5 if manifest.full_load() else 390.0
		var approach_speed := maxf(0.0, velocity.y * travel_sign)
		waiting_for_hippo = hippo.phase != HippoEncounter.Phase.CLEAR and to_pocket > -40.0 \
			and to_pocket <= approach_speed * approach_speed / (2.0 * braking_rate) + 6.0
	elif not pilot_hippo_wait:
		# Join the surveyed west lane before the upstream rock and stay west
		# until the downstream rock is astern. Blend the approach for heavy hulls.
		lane_weight = smoothstep(-1040.0, -730.0, hippo_offset) * (1.0 - smoothstep(1200.0, 1730.0, hippo_offset))
		target_x = lerpf(target_x, HippoSite.bypass_center_x, lane_weight)
	var destination := next_stop_position()
	if pilot_skip_luma and contract_id == "base_full":
		destination = dock_pos
	if absf(boat_pos.y - destination.y) < 600:
		target_x = destination.x
	var horizontal := clampf((target_x - boat_pos.x) * lerpf(0.025, 0.016, lane_weight) - velocity.x * lerpf(0.004, 0.006, lane_weight), -1, 1)
	var near_dock := boat_pos.distance_to(destination) < 75
	return [Vector2(horizontal, -1), near_dock or waiting_for_hippo, near_dock]

func capture_demo() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var milestones := [1.0, 35.0, 81.0, 145.0, 168.0]
	if demo_captures < milestones.size() and elapsed >= milestones[demo_captures]:
		save_capture.call_deferred("demo_%02d.png" % demo_captures)
		demo_captures += 1
	if state == "success":
		save_capture.call_deferred("delivery_success.png")
		demo = false
		Engine.time_scale = 1

func save_capture(filename: String) -> void:
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute("res://doc/evidence")
	get_viewport().get_texture().get_image().save_png("res://doc/evidence/" + filename)
