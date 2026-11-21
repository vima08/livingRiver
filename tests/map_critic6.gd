extends SceneTree

# Independent scoped map review: genuine viewport mouse/key events, isolated services.
const Text = preload("res://scripts/localization.gd")
const Profile = preload("res://scripts/player_profile.gd")
var game: Node
var failures := 0
var rows: Array[String] = []
var suffix := "1280"

func _initialize() -> void:
	create_timer(100.0).timeout.connect(func(): quit(2))
	call_deferred("review")

func check(ok: bool, label: String) -> void:
	var line := ("PASS " if ok else "FAIL ") + label
	rows.append(line)
	print(line)
	if not ok: failures += 1

func settle() -> void:
	await create_timer(0.10).timeout

func key(code: int, shift := false, held := false) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.keycode = code
	e.shift_pressed = shift
	e.pressed = true
	Input.parse_input_event(e)
	await settle()
	if not held:
		e = e.duplicate()
		e.pressed = false
		Input.parse_input_event(e)
		await settle()

func map_node() -> Control:
	return game.front_end.canvas.get_child(-1)

func click(b: Control) -> void:
	if b == null:
		check(false, "missing mouse target")
		return
	var p := b.get_global_rect().get_center() * (Vector2(root.size) / Vector2(1280, 720))
	var motion := InputEventMouseMotion.new()
	motion.position = p
	motion.global_position = p
	Input.parse_input_event(motion)
	await settle()
	var e := InputEventMouseButton.new()
	e.position = p
	e.global_position = p
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	Input.parse_input_event(e)
	await settle()
	e = e.duplicate()
	e.pressed = false
	Input.parse_input_event(e)
	await settle()

func button(source: String, node: Node = null) -> Button:
	if node == null: node = game
	if node is Button and node.is_visible_in_tree() and node.text == Text.t(source): return node
	for child in node.get_children():
		var found := button(source, child)
		if found != null: return found
	return null

func capture(label: String) -> void:
	if DisplayServer.get_name() != "headless":
		await game.save_capture("map6-critic-%s-%s-%s.png" % [suffix, Text.locale, label])

func select_with_tabs(target: Control) -> void:
	for i in range(12):
		if root.gui_get_focus_owner() == target:
			if target.name == "Choose":
				await capture("details-scrolled-" + map_node().selected_job)
			await key(KEY_ENTER)
			return
		await key(KEY_TAB)
	check(false, "Tab reaches " + str(target.name))
	# Continue the review after a traversal defect; never count this fallback as keyboard pass.
	target.grab_focus()
	await settle()
	await key(KEY_ENTER)

func stage(origin: String) -> void:
	var p := Profile.new("", false)
	if origin == "luma": p.award_order(p.begin_mission("base_full"), "luma_food")
	if origin == "neri":
		p.award_order(p.begin_mission("base_full"), "luma_food")
		p.award_order(p.begin_mission("luma_neri"), "neri_filters")
	game.profile = p
	game.open_map()
	await settle()

func review() -> void:
	suffix = "960" if "--small" in OS.get_cmdline_user_args() else "1280"
	game = load("res://scenes/main.tscn").instantiate()
	game.set_meta("test_mode", true)
	root.add_child(game)
	root.grab_focus()
	await settle()
	print("MAP_CRITIC6 viewport=", root.size, " scale=", root.content_scale_size, " display=", DisplayServer.get_name())
	check(not game.profile._persistence and not game.settings._persistence, "player progression/preferences isolated")
	for locale: String in ["en", "ru"]:
		Text.set_locale(locale)
		game.settings.set_locale(locale)
		await stage("base")
		var m := map_node()
		var first := root.gui_get_focus_owner()
		await key(KEY_TAB)
		var next := root.gui_get_focus_owner()
		await key(KEY_TAB, true)
		check(root.gui_get_focus_owner() == first and first != next, locale + " physical Tab and Shift-Tab reverse focus")
		await select_with_tabs(m.jobs.get_node("base_full"))
		check(m.selected_job == "base_full", locale + " keyboard selects Full without launch")
		check(m.drawing.get_node("LumaStop").visible and m.drawing.get_node("KoyaStop").visible, locale + " Full marks both stops")
		check(m.card.text.contains(Text.t("Luma is optional: skipping food leaves a partial delivery at Koya.")), locale + " optional food/partial explanation")
		await capture("base-full")
		var snapshot := [game.boat_pos, game.profile.current_landing, game.profile.next_mission_id, game.profile.credits]
		var marker: Vector2 = m.drawing.get_node("Boat").position
		await click(m.landing_buttons.neri)
		check(m.inspected == "neri" and m.choose.disabled, locale + " mouse Neri remote inspection disables departure")
		check(snapshot == [game.boat_pos, game.profile.current_landing, game.profile.next_mission_id, game.profile.credits] and marker == m.drawing.get_node("Boat").position, locale + " remote preview preserves save/boat")
		await capture("remote-neri")
		await click(m.landing_buttons.base)
		await select_with_tabs(m.jobs.get_node("base_full"))
		await select_with_tabs(m.choose)
		check(game.ui_screen.is_empty() and game.state == "ready" and game.contract_id == "base_full" and game.mission_id == 0, locale + " Enter Choose opens unissued Full briefing")
		await key(KEY_ESCAPE)
		check(game.ui_screen == "map" and game.mission_id == 0, locale + " Escape briefing returns map without launch")
		m = map_node()
		await click(button("Settings"))
		await key(KEY_W)
		await key(KEY_B)
		check(game.ui_screen == "settings" and not game.cruise_active and game.mission_id == 0, locale + " Settings owns W/B")
		await key(KEY_ESCAPE)
		check(game.ui_screen == "map" and not game.cruise_active, locale + " Settings Escape returns map")
		await key(KEY_B)
		check(game.state == "depot", locale + " map B opens depot")
		await key(KEY_W)
		await key(KEY_ENTER)
		check(not game.cruise_active and game.mission_id == 0 and game.state == "depot", locale + " depot W/Enter cannot launch")
		await key(KEY_ESCAPE)
		check(game.ui_screen == "map" and game.state == "ready", locale + " depot Escape restores map")
		await stage("luma")
		m = map_node()
		await click(m.jobs.get_node("luma_neri"))
		check(m.selected_job == "luma_neri", locale + " local mouse selects tributary job")
		await capture("luma-neri")
		await click(m.jobs.get_node("luma_base"))
		check(m.card.text.contains(Text.t("Empty repositioning: no cargo, no reward. Hold E at Base to moor.")), locale + " empty return explicit zero cargo/reward")
		await select_with_tabs(m.choose)
		check(game.contract_id == "luma_base" and game.manifest.orders.is_empty() and game.mission_id == 0, locale + " empty-return briefing unissued")
		await key(KEY_ENTER)
		check(game.state == "running" and game.mission_id > 0 and not game.cruise_active, locale + " separate Cast off Enter launches exactly once without cruise")
		# Staged docking tests result/map wiring, not complete journey handling.
		game.boat_pos = game.base_pos
		game.velocity = Vector2.ZERO
		game.camera_y = -200
		await key(KEY_E, false, true)
		await create_timer(2.6).timeout
		var release := InputEventKey.new()
		release.physical_keycode = KEY_E
		release.keycode = KEY_E
		Input.parse_input_event(release)
		await settle()
		check(game.state == "success" and game.profile.current_landing == "base", locale + " staged normal E mooring commits result")
		await click(button("Plan next trip"))
		await settle()
		m = map_node()
		check(game.ui_screen == "map" and m.inspected == "base" and m.drawing.get_node("Boat").position == m._point("base") + Vector2(-38, 0), locale + " result opens updated saved boat map")
		await stage("neri")
		m = map_node()
		check(m.inspected == "neri" and m.selected_job == "neri_luma" and not m.choose.disabled, locale + " saved Neri owns local food departure")
		await capture("neri-local")
		await click(m.choose)
		check(game.ui_screen.is_empty() and game.state == "ready" and game.contract_id == "neri_luma" and game.mission_id == 0, locale + " mouse Choose opens local Neri briefing only")
		await click(button("ENTER / Cast off"))
		check(game.state == "running" and game.mission_id > 0 and not game.cruise_active, locale + " mouse Cast off launches Neri food return stopped")
		await key(KEY_R)
		check(game.ui_screen == "map" and game.profile.current_landing == "neri", locale + " R recovers Neri after mouse launch")
		await key(KEY_ESCAPE)
		check(game.ui_screen == "menu", locale + " map Escape returns menu")
	var f := FileAccess.open("res://doc/evidence/map6-critic-" + suffix + ".txt", FileAccess.WRITE)
	f.store_string("\n".join(rows) + "\nFailures: %d\n" % failures)
	print("MAP_CRITIC6 failures=%d" % failures)
	quit(1 if failures else 0)
