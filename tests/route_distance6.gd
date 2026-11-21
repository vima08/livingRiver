extends SceneTree

const Layout = preload("res://scripts/river_layout.gd")
const Routes = preload("res://scripts/river_routes.gd")
var failures := 0

func check(ok: bool, label: String) -> void:
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		failures += 1

func _initialize() -> void:
	var positions := Layout.build()
	var direct: float = Routes.distance(positions.luma_pos, positions.neri_pos, false, true)
	check(direct > 7000.0 and direct < 7500.0, "Branch length includes bends at original world scale")
	check(is_equal_approx(direct, Routes.distance(positions.neri_pos, positions.luma_pos, true, false)), "Return uses the same authored physical distance")
	var wrong_arm := Vector2(Layout.river_center(Layout.NERI_Y), Layout.NERI_Y)
	var wrong_distance := Routes.distance(wrong_arm, positions.neri_pos, false, true)
	check(wrong_distance > 8000.0 and wrong_distance > wrong_arm.distance_to(positions.neri_pos) * 10.0, "Wrong-arm remaining distance goes through confluence, never across land")
	check(not Routes.on_branch(wrong_arm) and Routes.on_branch(positions.neri_pos), "Separated arms classified by actual water reach")
	check(is_zero_approx(Routes.distance(positions.neri_pos, positions.neri_pos, true, true)), "Arrival distance reaches zero without negative progress")
	var near_neri := Vector2(Layout.branch_center(Layout.NERI_Y + 100), Layout.NERI_Y + 100)
	check(Routes.distance(near_neri, positions.neri_pos, true, true) < 110.0, "Distance decreases along branch approach")
	print("ROUTE_DISTANCE6 failures=", failures)
	quit(1 if failures else 0)
