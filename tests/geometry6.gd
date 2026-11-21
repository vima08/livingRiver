extends SceneTree

const Layout = preload("res://scripts/river_layout.gd")
var failures := 0

func check(ok: bool, label: String) -> void:
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		failures += 1

func _initialize() -> void:
	var main_unchanged := true
	var contained := true
	var split_clearance := true
	var capsule_clear := true
	var south_current := true
	var smooth_current := true
	var previous_current := Vector2.ZERO
	for step in range(0, 27001, 10):
		var y := -float(step)
		main_unchanged = main_unchanged and is_equal_approx(Layout.river_center(y), 640.0 + sin(-y / 2300.0) * 115.0 + sin(-y / 780.0) * 28.0)
		var arm := Layout.branch_interval(y)
		if arm != Vector2.ZERO:
			contained = contained and arm.x >= 0.0 and arm.y <= 1280.0
			if y <= Layout.BRANCH_SPLIT_Y and y >= Layout.NERI_Y:
				var water := Layout.water_intervals(y)
				split_clearance = split_clearance and water.size() == 2 and water[1].x - water[0].y >= 99.99 and water[0].y - water[0].x >= 239.99
		if y >= Layout.NERI_Y and y <= Layout.BRANCH_JOIN_Y:
			for offset in [-17.0, 0.0, 17.0]:
				var point := Vector2(Layout.branch_center(y), y + offset)
				capsule_clear = capsule_clear and Layout.resolve_bank(point, 18.0).distance_to(point) < 0.01
			var flow := Layout.current_at(Vector2(Layout.branch_center(y), y))
			south_current = south_current and flow.y >= 0.0 and flow.length() <= 18.01
			smooth_current = smooth_current and previous_current.distance_to(flow) < 2.0
			previous_current = flow
	check(main_unchanged, "Original main center coordinates preserved along entire route")
	check(contained, "Every tributary cross section fits 1280-wide fixed view")
	check(split_clearance, "Separated arm has 240 water width and 100 land clearance")
	check(capsule_clear, "Capsule samples pass branch center continuously from junction to Neri")
	check(south_current, "Tributary current flows downstream and remains bounded")
	check(smooth_current, "Tributary current changes smoothly at sampled 10-unit steps")
	var y := -20500.0
	var intervals := Layout.water_intervals(y)
	var land := Vector2((intervals[0].y + intervals[1].x) * 0.5, y)
	check(not Layout.is_water(land), "Separating land is excluded from water")
	check(Layout.resolve_bank(land, 16.0).distance_to(land) > 60.0, "Separating land blocks hull instead of treating outer banks as open water")
	var head := Vector2(Layout.branch_center(Layout.BRANCH_END_Y), Layout.BRANCH_END_Y - 10.0)
	var capped := Layout.resolve_bank(head, 16.0)
	check(capped.y > Layout.BRANCH_END_Y and capped.x < Layout.river_center(capped.y) - Layout.river_half_width(capped.y), "Finite branch cap stops boat without projecting across land")
	var neri: Vector2 = Layout.build().neri_pos
	check(Layout.current_at(neri) == Vector2.ZERO and Layout.resolve_bank(neri, 16.0).distance_to(neri) < 0.01, "Neri dock approach is calm and clear")
	check(Layout.water_intervals(-9400.0).size() == 2 and not Layout.is_water(Vector2(Layout.island_center(-9400.0), -9400.0)), "Existing island remains solid")
	print("GEOMETRY6 failures=", failures)
	quit(1 if failures else 0)
