extends SceneTree

const Layout = preload("res://scripts/river_layout.gd")
const Routes = preload("res://scripts/river_routes.gd")
const Waterfall = Layout.DEFAULT_WATERFALL
const CAPSULE_RADIUS := 18.0
const HALF_AXIS := 17.0
var failures := 0

func check(success: bool, label: String) -> void:
	print(("PASS " if success else "FAIL ") + label)
	if not success:
		failures += 1

func lane_center(y: float, bypass: bool) -> Vector2:
	var x := Layout.river_center(y)
	return Vector2(Waterfall.route_x(y, x, x + Layout.river_half_width(y), bypass), y)

func terrain_gap(point: Vector2) -> float:
	if not Layout.is_water(point):
		return 0.0
	var closest := INF
	for dy in range(-155, 156, 5):
		for interval in Layout.water_intervals(point.y + dy):
			closest = minf(closest, point.distance_to(Vector2(interval.x, point.y + dy)))
			closest = minf(closest, point.distance_to(Vector2(interval.y, point.y + dy)))
	return closest - CAPSULE_RADIUS

func _initialize() -> void:
	var positions := Layout.build()
	var site: Vector2 = Waterfall.center
	var half_length: float = Waterfall.route_half_length()
	var min_rock_gap := INF
	var min_bank_gap := [INF, INF]
	var camera_bounds := Vector2(INF, -INF)
	var all_samples_clear := true
	for dy in range(-int(half_length), int(half_length) + 1, 5):
		var y := site.y + dy
		var bank := Layout.main_interval(y)
		camera_bounds = Vector2(minf(camera_bounds.x, bank.x), maxf(camera_bounds.y, bank.y))
		for arm in range(2):
			var point := lane_center(y, arm == 1)
			for angle in [-0.22, 0.0, 0.22]:
				var axis := Vector2.DOWN.rotated(angle) * HALF_AXIS
				for sample: Vector2 in [point - axis, point, point + axis]:
					all_samples_clear = all_samples_clear and Layout.resolve_bank(sample, CAPSULE_RADIUS).is_equal_approx(sample)
					min_bank_gap[arm] = minf(min_bank_gap[arm], terrain_gap(sample))
				for rock: Dictionary in positions.rocks:
					var closest := Geometry2D.get_closest_point_to_segment(rock.pos, point - axis, point + axis)
					min_rock_gap = minf(min_rock_gap, closest.distance_to(rock.pos) - CAPSULE_RADIUS - rock.radius)
	check(camera_bounds.x > 100.0 and camera_bounds.y < 1180.0, "Widest banks fit the 1280-wide view, x=%.2f…%.2f" % [camera_bounds.x, camera_bounds.y])
	check(all_samples_clear and min_bank_gap.min() > 50.0, "Both authored paths clear the tilted capsule, bank gaps %.2f / %.2f wu (5 wu samples)" % min_bank_gap)
	check(min_rock_gap > 300.0, "Both approaches are clear of rocks by at least %.2f wu" % min_rock_gap)
	var divider: Vector2 = Waterfall.divider_interval(site.y)
	var land := Vector2((divider.x + divider.y) * 0.5, site.y)
	check(Layout.water_intervals(site.y).size() == 2 and not Layout.is_water(land) and Layout.resolve_bank(land, CAPSULE_RADIUS).distance_to(land) > 70.0, "Divider is continuous solid land at the lip")
	var south := lane_center(site.y + half_length, false)
	var north := lane_center(site.y - half_length, false)
	var shortcut_length := Routes.distance(south, north, false, false, false)
	var bypass_length := Routes.distance(south, north, false, false)
	check(bypass_length > shortcut_length + 120.0 and is_equal_approx(bypass_length, Routes.distance(north, south, false, false)),
		"Authored two-way reach distances %.2f wu shortcut / %.2f wu bypass" % [shortcut_length, bypass_length])
	check(is_equal_approx(Waterfall.bypass_drive_factor(lane_center(site.y, true)), 0.72)
		and is_equal_approx(Waterfall.bypass_drive_factor(lane_center(site.y, false)), 1.0)
		and is_equal_approx(Waterfall.bypass_drive_factor(south), 1.0)
		and is_equal_approx(Waterfall.bypass_drive_factor(north), 1.0),
		"Shallow-water speed factor stays local to the bypass and does not alter either pool")
	var progress_continuous := true
	var max_step := 0.0
	for direction in [-1.0, 1.0]:
		var destination: Vector2 = positions.dock_pos if direction < 0 else positions.luma_pos
		for bypass in [false, true]:
			var previous := INF
			for i in range(0, int(half_length) * 2 + 1):
				var y: float = site.y + (i - half_length) * direction
				var remaining := Routes.remaining(lane_center(y, bypass), destination, false, false)
				if previous < INF:
					max_step = maxf(max_step, absf(previous - remaining))
					progress_continuous = progress_continuous and previous >= remaining
				previous = remaining
	check(progress_continuous and max_step < 3.0, "Arm-aware remaining distance decreases along both paths in both directions (largest 1 wu step %.3f wu)" % max_step)
	print("GEOMETRY8 failures=", failures)
	quit(1 if failures else 0)
