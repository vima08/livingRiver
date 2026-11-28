extends CanvasLayer

const Contracts = preload("res://scripts/river_contracts.gd")
const Text = preload("res://scripts/localization.gd")
const ScoutSite = preload("res://resources/scout_site.tres")
const ScoutFlight = preload("res://scripts/scout_flight.gd")

var game: Node
var canvas: Control

func _ready() -> void:
	canvas = HudCanvas.new()
	canvas.game = game
	add_child(canvas)

class HudCanvas extends Control:
	var game: Node
	var ink := Color("102e2b")
	var cream := Color("f4eed9")
	var mint := Color("8cdbc0")
	var orange := Color("efad65")
	var font: Font = ThemeDB.fallback_font
	var styles: Dictionary = {}
	var depot_buttons: Array[Button] = []
	var load_buttons: Array[Button] = []
	var launch_button: Button
	var map_button: Button
	var _button_signature := ""
	var _survey_ramp := PackedVector2Array()
	var _survey_bypass := PackedVector2Array()

	func _ready() -> void:
		_survey_ramp = survey_points(ScoutSite.ramp_line())
		_survey_bypass = survey_points(ScoutSite.bypass_line())
		depot_buttons.append(make_button("Equip River Twin", Rect2(240, 420, 350, 34), func(): game.equip_engine("river_twin")))
		depot_buttons.append(make_button("Buy River Triple", Rect2(670, 420, 350, 34), func():
			if "river_triple" in game.profile.owned:
				game.equip_engine("river_triple")
			else:
				game.buy_engine()))
		depot_buttons.append(make_button("Reset progression", Rect2(220, 520, 230, 38), func(): game.reset_progression()))
		depot_buttons.append(make_button("Plan next trip", Rect2(580, 520, 220, 38), func(): game.open_map()))
		depot_buttons.append(make_button("Return / B", Rect2(830, 520, 220, 38), func(): game.close_depot()))
		load_buttons.append(make_button("Choose light run", Rect2(290, 399, 320, 36), func(): game.select_load("light")))
		load_buttons.append(make_button("Choose full relief", Rect2(670, 399, 320, 36), func(): game.select_load("full")))
		map_button = make_button("Back / Landing map", Rect2(390, 579, 500, 34), func(): game.back_to_map())
		launch_button = make_button("ENTER / Cast off", Rect2(390, 534, 500, 40), func(): game.start_run())

	func make_button(label: String, rect: Rect2, callback: Callable) -> Button:
		var button := Button.new()
		button.set_meta("source_text", label)
		button.text = Text.t(label)
		button.position = rect.position
		button.size = rect.size
		button.add_theme_font_size_override("font_size", 16)
		var style := StyleBoxFlat.new()
		style.bg_color = Color("27584d")
		style.set_corner_radius_all(6)
		button.add_theme_stylebox_override("normal", style)
		var hover := style.duplicate()
		hover.bg_color = Color("3d7966")
		button.add_theme_stylebox_override("hover", hover)
		button.pressed.connect(callback)
		button.visible = false
		add_child(button)
		return button

	func _process(_delta: float) -> void:
		var ui_open: bool = game.get("ui_screen") != null and str(game.get("ui_screen")) != ""
		visible = not ui_open
		var signature := "%s/%s/%s/%s/%s/%s/%s/%s" % [game.contract_id, game.state, ui_open, Text.locale, game.load_preset, game.profile.equipped, "river_triple" in game.profile.owned, game.reset_profile_pending]
		if signature != _button_signature:
			_button_signature = signature
			refresh_buttons(ui_open)
		queue_redraw()

	func refresh_buttons(ui_open: bool) -> void:
		# Hidden labels must not alternate source/selected text and force layout each frame.
		for button in depot_buttons + load_buttons + [launch_button, map_button]:
			button.text = Text.t(str(button.get_meta("source_text")))
		for button in depot_buttons:
			button.visible = game.state == "depot" and not ui_open
		for button in load_buttons:
			button.visible = game.state == "ready" and not ui_open and game.contract_id in ["base_light", "base_full"]
		launch_button.visible = game.state == "ready" and not ui_open
		map_button.visible = game.state in ["ready", "success", "partial", "failure"] and not ui_open
		map_button.position = Vector2(390, 579) if game.state == "ready" else Vector2(840, 540)
		if neri_delivery_result():
			map_button.position.y = 616
		map_button.size.x = 500 if game.state == "ready" else 350
		map_button.text = Text.t("Back / Landing map" if game.state == "ready" else "Plan next trip")
		load_buttons[0].text = Text.t("Selected: light run" if game.load_preset == "light" else "Choose light run")
		load_buttons[1].text = Text.t("Selected: full relief" if game.load_preset == "full" else "Choose full relief")
		depot_buttons[0].disabled = game.profile.equipped == "river_twin"
		depot_buttons[1].text = Text.t("Equip River Triple" if "river_triple" in game.profile.owned else "Buy / 100 credits")
		depot_buttons[1].disabled = game.profile.equipped == "river_triple"
		depot_buttons[2].text = Text.t("Confirm reset" if game.reset_profile_pending else "Reset progression")

	func box(rect: Rect2, color: Color, radius: int = 12, border: Color = Color.TRANSPARENT) -> void:
		var key := "%s/%d/%s" % [color.to_html(), radius, border.to_html()]
		if not styles.has(key):
			var fresh := StyleBoxFlat.new()
			fresh.bg_color = color
			fresh.set_corner_radius_all(radius)
			fresh.border_color = border
			fresh.set_border_width_all(1)
			styles[key] = fresh
		draw_style_box(styles[key], rect)

	func text(at: Vector2, value: String, size: int = 18, color: Color = Color("f4eed9")) -> void:
		draw_string(font, at, Text.t(value), HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

	func paragraph(at: Vector2, value: String, width: float, size: int = 16, color: Color = Color("f4eed9")) -> float:
		var line := ""
		var y := at.y
		for word in Text.t(value).split(" "):
			var candidate := word if line.is_empty() else line + " " + word
			if font.get_string_size(candidate, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > width and not line.is_empty():
				text(Vector2(at.x, y), line, size, color)
				y += size + 5
				line = word
			else:
				line = candidate
		if not line.is_empty():
			text(Vector2(at.x, y), line, size, color)
		return y - at.y + size + 5

	func resource(x: float, label: String, value: float, color: Color) -> void:
		text(Vector2(x, 39), label, 12, mint)
		text(Vector2(x + 128, 39), "%03d" % int(value), 16)
		box(Rect2(x, 50, 165, 6), Color("35524b"), 3)
		if value > 0:
			box(Rect2(x, 50, 165 * value / 100, 6), color, 3)

	func _draw() -> void:
		if not visible:
			return
		var ended: bool = game.state in ["success", "partial", "failure"]
		box(Rect2(22, 18, 1236, 58), Color(0.035, 0.12, 0.11, 0.95), 13, Color("496f5e"))
		text(Vector2(42, 44), "LIVING RIVER", 23)
		text(Vector2(43, 62), Text.t("%s / %s", [game.contract().title, "Northbound" if game.travel_sign < 0 else "Southbound"]), 10, mint)
		resource(265, "HULL", game.hull, mint)
		resource(460, "FUEL", game.fuel, orange if game.fuel > 22 else Color("ef735d"))
		for i in game.manifest.orders.size():
			var order: Dictionary = game.manifest.orders[i]
			var cargo_status := "arrived" if order.completed else "returning" if ended else "aboard"
			if cargo_status == "aboard" and game.can_raft_route() and not game.boat_has_food():
				cargo_status = "with crew" if game.raft.phase == game.CargoRaft.Phase.SECURED else "on raft"
			text(Vector2(650, 39 + i * 21), Text.t("%s: %s / %s", [order.recipient, order.cargo, cargo_status]), 12, mint if order.completed else cream)
		if game.manifest.orders.is_empty():
			text(Vector2(650, 39), "EMPTY / No cargo or reward", 12, mint)
		var next: Dictionary = game.manifest.next_order()
		var remaining: float = game.route_distance_remaining() * game.METERS_PER_WORLD_UNIT
		text(Vector2(1060, 39), "RUN COMPLETE" if game.state == "success" else "RUN ENDED" if ended else Text.t("NEXT: %s", [str(next.get("recipient", game.landing_name(game.contract().destination)))]), 12, mint)
		text(Vector2(1060, 59), Text.t("%02d:%02d elapsed", [int(game.elapsed) / 60, int(game.elapsed) % 60]) if ended else Text.t("%0.2f km / %02d:%02d", [remaining / 1000, int(game.elapsed) / 60, int(game.elapsed) % 60]), 15)
		box(Rect2(22, 660, 1236, 42), Color(0.035, 0.12, 0.11, 0.96), 10)
		if game.drone.active():
			draw_scout_flight()
			return
		text(Vector2(40, 686), Text.t("A D Screen steer   W Start cruise   S Stop   1-%d Gears   9 Reverse   Hold E Dock   R Landing map   ESC Pause   ` FPS", [game.engine.gear_count()]), 14)
		if game.scout_reveal_available():
			text(Vector2(1080, 686), "F Survey", 14, mint)
			if game.drone.overlay_visible:
				draw_survey()
		box(Rect2(22, 91, 216, 113), ink, 10)
		text(Vector2(38, 112), "ACTUAL SPEED / GEAR", 11, mint)
		text(Vector2(38, 145), "%02.0f" % game.speed_kmh(), 30)
		text(Vector2(84, 143), "km/h", 14, mint)
		text(Vector2(165, 145), "R" if game.selected_gear == 9 else str(game.selected_gear), 30, orange)
		text(Vector2(38, 168), Text.t("%s | %d + R", [game.engine.display_name, game.engine.gear_count()]), 12)
		paragraph(Vector2(38, 185), Text.t("CARGO LOG CLOSED" if ended else "HEAVY: brake earlier" if game.manifest.full_load() else "LIGHT: normal handling"), 185, 12, orange if game.manifest.full_load() and not ended else mint)
		if game.show_fps:
			box(Rect2(1142, 88, 116, 34), ink, 8)
			text(Vector2(1153, 111), Text.t("%d FPS", [Engine.get_frames_per_second()]), 18, mint)
		if game.state == "depot":
			draw_depot()
		elif game.state == "ready":
			draw_briefing()
		elif game.state == "running":
			draw_navigation()
		else:
			draw_result()
			draw_set_transform(Vector2.ZERO)
		if game.gear_notice_time > 0:
			var message: String = game.localized_notice("gear_notice")
			var long_notice := font.get_string_size(message, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x > 688
			box(Rect2(280, 148, 720, 104 if long_notice else 32), ink, 8)
			paragraph(Vector2(296, 170), message, 688, 14, orange)

	func draw_navigation() -> void:
		box(Rect2(22, 214, 216, 66), ink, 10)
		text(Vector2(38, 236), "LAST SAFE LANDING", 11, mint)
		text(Vector2(38, 261), game.landing_name(game.profile.current_landing), 16)
		var next: Dictionary = game.manifest.next_order()
		var next_name: String = str(next.get("recipient", game.landing_name(game.contract().destination)))
		var message := Text.t("%s / Next: %s", ["Upstream / north" if game.travel_sign < 0 else "Downstream / south", next_name])
		var stop: String = game.nearby_stop()
		var step_notice: String = game.waterfall_notice()
		var wildlife_notice: String = game.hippo_notice()
		var scout_message: String = game.scout_notice()
		var raft_message: String = game.raft_notice()
		var threshold: float = game.DOCK_SPEED * game.METERS_PER_WORLD_UNIT * 3.6
		if not raft_message.is_empty():
			message = raft_message
		elif not stop.is_empty():
			if game.manifest.pending_for_stop(stop).is_empty() and not (game.manifest.orders.is_empty() and stop == game.contract().destination):
				message = Text.t("%s / No matching delivery. Continue to the next stop.", [game.landing_name(stop)])
			elif game.speed_kmh() >= threshold:
				message = Text.t("STOP TO UNLOAD / Tap S and slow below %.1f km/h", [threshold])
			elif stop == "koya" and not game.manifest.pending_for_stop("luma").is_empty():
				message = "HOLD E: finish PARTIAL / Luma food will return to the depot."
			elif game.manifest.orders.is_empty():
				message = "HOLD E TO MOOR / Empty return: no support reward."
			else:
				message = Text.t("HOLD E TO UNLOAD / Engine stopped, speed below %.1f km/h", [threshold])
		elif not game.pickup_taken and absf(game.boat_pos.y - game.fuel_pickup.y) < 650:
			message = "REFUEL BUOY / Touch the orange buoy for fuel."
		elif game.boat_pos.distance_to(game.next_stop_position()) < 650:
			message = Text.t("%s / Enter the circle. Tap S to stop.", [next_name])
		elif not scout_message.is_empty():
			message = scout_message
		elif not step_notice.is_empty():
			message = step_notice
		elif not wildlife_notice.is_empty():
			message = wildlife_notice
		elif game.fuel < 22:
			message = "LOW FUEL / Watch for the refuel buoy."
		elif not game.whirlpool_notice().is_empty():
			message = game.whirlpool_notice()
		elif (game.travel_sign < 0 and game.boat_pos.y < -6400 and game.boat_pos.y > -7600) or (game.travel_sign > 0 and game.boat_pos.y > -12400 and game.boat_pos.y < -11200):
			message = "FORK / LEFT: wide, forgiving | RIGHT: stronger southward rapids"
		elif game.island_half_width(game.boat_pos.y) > 0:
			message = "RAPIDS / Strong southward flow. Keep clear of rocks." if game.boat_pos.x > game.island_center(game.boat_pos.y) else "WIDE CHANNEL / Gentle southward flow. More room."
		if stop.is_empty() and raft_message.is_empty() and step_notice.is_empty() and wildlife_notice.is_empty() and scout_message.is_empty() and (game.boat_pos.y - game.next_stop_position().y) * game.travel_sign > 250:
			message = "STOP PASSED / Brake, select 9 below 8 km/h and return to the landing."
		if stop.is_empty() and raft_message.is_empty() and not game.junction_notice().is_empty():
			message = game.junction_notice()
		var notice_width := 720.0
		if not wildlife_notice.is_empty() and message == wildlife_notice:
			notice_width = font.get_string_size(Text.t(message), HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 32.0
		var notice_y := 616.0 if not raft_message.is_empty() else 94.0
		box(Rect2(280, notice_y, notice_width, 36), Color(0.035, 0.12, 0.11, 0.94), 8)
		text(Vector2(296, notice_y + 24.0), message, 15)
		if game.raft.phase in [game.CargoRaft.Phase.DRIFTING, game.CargoRaft.Phase.RECOVERY]:
			var raft_y: float = game.raft.position.y - game.camera_y
			if raft_y < 76.0 or raft_y > 606.0:
				var arrow := "↑" if raft_y < 76.0 else "↓"
				var meters: int = roundi(game.boat_pos.distance_to(game.raft.position) * game.METERS_PER_WORLD_UNIT)
				box(Rect2(280, 579, 154, 29), ink, 8)
				text(Vector2(296, 599), Text.t("%s Raft / %d m", [arrow, meters]), 14, mint)
		if not game.unload_notice.is_empty() and game.unload_notice != game.RAFT_RECOVERED_NOTICE:
			box(Rect2(280, 198, 720, 86), ink, 8)
			paragraph(Vector2(296, 221), game.localized_notice("unload_notice"), 688, 14, orange)
		if game.raft_recovery_progress > 0 or game.unload_progress > 0:
			var progress: float = game.raft_recovery_progress / game.RAFT_RECOVERY_SECONDS if game.raft_recovery_progress > 0 else game.unload_progress / game.UNLOAD_SECONDS
			box(Rect2(505, 600, 270, 12), ink, 5)
			box(Rect2(505, 600, 270 * progress, 12), mint, 5)

	func draw_scout_flight() -> void:
		var drone: ScoutFlight = game.drone
		box(Rect2(22, 91, 216, 188), ink, 10)
		text(Vector2(38, 116), "DRONE BATTERY", 13, mint)
		text(Vector2(38, 149), Text.t("%.1f s remaining", [drone.battery]), 21)
		box(Rect2(38, 160, 184, 7), Color("35524b"), 3)
		if drone.battery > 0.0:
			box(Rect2(38, 160, 184 * drone.battery / ScoutFlight.BATTERY_SECONDS, 7), mint, 3)
		text(Vector2(38, 195), Text.t("Mooring %.0f m", [drone.position.distance_to(drone.home) * game.METERS_PER_WORLD_UNIT]), 15)
		text(Vector2(38, 216), "Boat secured", 14, mint)
		var flight_message := "Follow the arrow to the ramp marker."
		if drone.phase == ScoutFlight.Phase.RETURNING:
			flight_message = "Returning on battery reserve." if drone.automatic_return else "Returning to the boat."
		elif drone.ramp_seen and drone.bypass_seen:
			flight_message = "Survey complete. F to recall."
		elif drone.ramp_seen:
			flight_message = "Follow the right channel to the exit marker."
		elif drone.bypass_seen:
			flight_message = "Bypass surveyed. Follow the arrow to the ramp."
		if drone.phase == ScoutFlight.Phase.FLIGHT and not (drone.ramp_seen and drone.bypass_seen):
			var target: Vector2 = ScoutSite.bypass_observation() if drone.ramp_seen else ScoutSite.ramp_observation()
			var ahead := drone.position.direction_to(target)
			var side := Vector2(-ahead.y, ahead.x)
			var pointer := Vector2(205, 205)
			draw_colored_polygon(PackedVector2Array([pointer + ahead * 11.0,
				pointer - ahead * 7.0 + side * 7.0, pointer - ahead * 7.0 - side * 7.0]), mint if drone.ramp_seen else orange)
		paragraph(Vector2(38, 241), flight_message, 184, 14)
		text(Vector2(40, 686), "W A S D / Arrows Fly   F Recall   R Landing map   ESC Pause", 14)
		if game.show_fps:
			box(Rect2(1142, 88, 116, 34), ink, 8)
			text(Vector2(1153, 111), Text.t("%d FPS", [Engine.get_frames_per_second()]), 18)
		if game.scout_reveal_available():
			draw_survey()

	func survey_points(world_points: PackedVector2Array) -> PackedVector2Array:
		var points := PackedVector2Array()
		var bounds: Rect2 = ScoutSite.survey_bounds
		for point in world_points:
			points.append(Vector2(46, 343) + (point - bounds.position) / bounds.size * Vector2(167, 145))
		return points

	func draw_survey() -> void:
		box(Rect2(22, 294, 216, 290), ink, 10, Color("496f5e"))
		text(Vector2(38, 317), "WATERFALL SURVEY", 13, mint)
		box(Rect2(38, 332, 184, 165), Color("254e4c"), 5)
		if game.drone.ramp_seen:
			draw_polyline(_survey_ramp, orange, 3.0, true)
			draw_rect(Rect2(_survey_ramp[2] - Vector2(4, 4), Vector2(8, 8)), orange)
			paragraph(Vector2(38, 520), "Ramp: align with the gate floats.", 184, 13, orange)
		if game.drone.bypass_seen:
			draw_polyline(_survey_bypass, mint, 3.0, true)
			draw_circle(_survey_bypass[15], 4, mint)
			paragraph(Vector2(38, 554), "Bypass: follow the bend before merging.", 184, 13, mint)
		draw_circle(_survey_ramp[0], 4, cream)

	func draw_briefing() -> void:
		box(Rect2(250, 148, 780, 480), Color(0.025, 0.10, 0.09, 0.98), 18, Color("6b9a7b"))
		var job: Dictionary = game.contract()
		text(Vector2(280, 183), Text.t("%s → %s", [game.landing_name(job.origin), game.landing_name(job.destination)]), 24, mint)
		text(Vector2(280, 221), job.title, 28)
		text(Vector2(280, 250), Text.t("Source: %s / Support: %d", [job.source, Contracts.reward(game.contract_id)]), 17)
		var route_summary := "%s / %.2f km via bypass" if game.contract_uses_waterfall(game.contract_id) else "%s / %.2f km"
		text(Vector2(280, 279), Text.t(route_summary, ["Upstream / north" if game.travel_sign < 0 else "Downstream / south", game.route_distance_total() * game.METERS_PER_WORLD_UNIT / 1000.0]), 17, mint)
		var y := 311
		for order: Dictionary in game.manifest.orders:
			text(Vector2(280, y), Text.t("%s / %s / +%d support", [order.recipient, order.cargo, order.reward]), 17)
			y += 28
		if game.manifest.orders.is_empty():
			paragraph(Vector2(280, y), "Empty repositioning: no cargo, no reward. Hold E at Base to moor.", 710, 18, orange)
		else:
			paragraph(Vector2(280, y), "Both aboard: -20% acceleration; 15% weaker brakes until food arrives." if game.manifest.full_load() else "One cargo item: normal light handling.", 710, 16, orange)
		paragraph(Vector2(280, 466), "Free departure services: 100 hull and fuel. A/D steer screen-left/right. Tap W to cruise in the selected gear; tap S to stop.", 710, 15, mint)
		paragraph(Vector2(280, 511), Text.t("Dock below %.1f km/h and hold E. R abandons to the last safe landing map.", [game.DOCK_SPEED * game.METERS_PER_WORLD_UNIT * 3.6]), 710, 14)

	func neri_delivery_result() -> bool:
		return game.state == "success" and game.contract_id == "luma_neri"

	func draw_result() -> void:
		if neri_delivery_result():
			draw_set_transform(Vector2(448, 0))
		box(Rect2(100, 220, 700, 390), Color(0.025, 0.10, 0.09, 0.97), 18, Color("6b9a7b"))
		if game.state == "paused":
			text(Vector2(130, 259), "RIVER LOG / PAUSED", 13, mint)
			text(Vector2(130, 305), "Take a breath.", 32)
			text(Vector2(130, 353), "Boat, resources and unload progress are paused.", 18)
			paragraph(Vector2(130, 388), "ESC resumes. R abandons to the last safe landing map.", 640, 17)
			text(Vector2(130, 423), "Credits and owned engines are retained.", 17, mint)
			return
		var title := "Moored at Base." if game.state == "success" and game.manifest.orders.is_empty() else "Aid delivered." if game.state == "success" else "Partial delivery." if game.state == "partial" else "Run ended."
		text(Vector2(130, 259), Text.t("RELIEF RUN / %d OF %d REQUESTS COMPLETE", [game.manifest.completed_count(), game.manifest.total_count()]), 13, mint)
		text(Vector2(130, 305), title, 32)
		var y := 341
		if game.state == "failure":
			y += paragraph(Vector2(130, y), game.localized_notice("failure_reason"), 640, 17, orange) + 8
		for order: Dictionary in game.manifest.orders:
			var status := Text.t("+%d support saved", [int(order.reward)]) if order.completed else "undelivered / abandoned"
			text(Vector2(130, y), Text.t("%s / %s: %s", [order.recipient, order.cargo, status]), 16, mint if order.completed else orange)
			y += 27
		if game.completed_order("luma_food"):
			text(Vector2(130, y), "Luma's team stocked the community food shelter.", 16)
			y += 27
		if game.completed_order("koya_filters"):
			text(Vector2(130, y), "Koya's crew can run the filtered-water pump and clinic radio.", 16)
			y += 27
		if game.completed_order("neri_filters"):
			if game.neri_installation_acknowledged:
				box(Rect2(126, y - 9, 642, 78), Color("183d35"), 8)
				text(Vector2(142, y + 16), "RADIO / NERI CREW", 12, mint)
				paragraph(Vector2(142, y + 44), "Our water station is running.", 605, 20)
			else:
				text(Vector2(130, y), "Neri's crew stocked the replacement filters.", 16)
		text(Vector2(130, 521), Text.t("Saved this run: %d support / Balance: %d", [game.run_support, game.profile.credits]), 18, mint)
		text(Vector2(130, 553), "R: plan next trip / B: depot", 19, orange)
		text(Vector2(130, 580), Text.t("Last safe landing: %s / Committed support and engines retained.", [game.landing_name(game.profile.current_landing)]), 15)

	func draw_depot() -> void:
		box(Rect2(190, 155, 900, 440), Color(0.025, 0.10, 0.09, 0.98), 18, mint)
		text(Vector2(220, 199), "River depot", 30)
		text(Vector2(820, 199), Text.t("%d support credits", [game.profile.credits]), 18, orange)
		text(Vector2(220, 226), "Deliver aid to earn support. Engines can only change between runs.", 15, mint)
		for x in [220, 650]:
			box(Rect2(x, 245, 410 if x == 650 else 400, 216), Color("183d35"), 10)
		text(Vector2(240, 278), "River Twin", 24)
		text(Vector2(240, 309), "2 forward gears + reverse / 17-28 km/h", 15)
		paragraph(Vector2(240, 334), Text.t("Fast low-gear response. Proven relief engine."), 360, 14, mint)
		text(Vector2(240, 378), "Base fuel use / Owned", 15, orange)
		text(Vector2(240, 402), "Equipped" if game.profile.equipped == "river_twin" else "Ready to equip", 14)
		text(Vector2(670, 278), "River Triple", 24)
		text(Vector2(670, 309), "3 forward gears + reverse / 16-34 km/h", 15)
		paragraph(Vector2(670, 334), Text.t("More top speed; softer acceleration in high gear."), 370, 14, mint)
		text(Vector2(670, 378), "18% more fuel use / 100 support credits", 15, orange)
		text(Vector2(670, 402), "Equipped" if game.profile.equipped == "river_triple" else "Owned" if "river_triple" in game.profile.owned else "Available to buy", 14)
		paragraph(Vector2(220, 470), game.localized_notice("depot_notice"), 840, 14, orange)
		text(Vector2(220, 510), "R opens the last-safe-landing map. Confirmed progression reset returns to Base.", 14, mint)
