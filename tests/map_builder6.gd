extends SceneTree

const Text = preload("res://scripts/localization.gd")
var game: Node
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, message: String) -> void:
	print(("PASS " if condition else "FAIL ") + message)
	if not condition:
		failures += 1

func wait() -> void:
	await process_frame
	await process_frame
	await process_frame

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	game.set_meta("test_mode", true)
	root.add_child(game)
	await wait()
	check(not game.profile._persistence and not game.settings._persistence, "fixture isolates player data")
	for locale: String in ["en", "ru"]:
		Text.set_locale(locale)
		game.open_map()
		await wait()
		var map: Control = game.front_end.canvas.get_child(-1)
		map._select_job("base_full")
		if DisplayServer.get_name() != "headless":
			for viewport_size: Vector2i in [Vector2i(1280, 720), Vector2i(960, 540)]:
				root.size = viewport_size
				await create_timer(0.3).timeout
				await game.save_capture("map6a-" + locale + "-" + str(viewport_size.x) + ".png")
		var marker: Vector2 = map.drawing.get_node("Boat").position
		check(map.drawing.get_node("SelectedRoute").points.has(map._point("luma")), locale + " Full route includes Luma")
		check(map.drawing.get_node("LumaStop").visible, locale + " Full marks intermediate stop")
		map._inspect("koya")
		await wait()
		check(map.choose.disabled and game.profile.current_landing == "base", locale + " remote departure disabled without checkpoint mutation")
		check(map.drawing.get_node("Boat").position == marker, locale + " remote inspection preserves boat marker")
		check(map.inspected == "koya", locale + " inspected landing survives frame refresh")
		map._inspect("base")
		map._select_job("base_full")
		map.choose.pressed.emit()
		await wait()
		check(game.contract_id == "base_full" and game.ui_screen.is_empty() and game.state == "ready", locale + " Choose opens briefing without launch")
		game.open_map()
		await wait()
		game.open_settings()
		await wait()
		game.close_screen()
		await wait()
		check(game.ui_screen == "map" and game.profile.current_landing == "base", locale + " Settings Back preserves map checkpoint")
	print("MAP_BUILDER6 failures=%d" % failures)
	game.queue_free()
	await process_frame
	quit(1 if failures else 0)
