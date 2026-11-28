extends SceneTree

const Layout = preload("res://scripts/river_layout.gd")
const CargoRaft = preload("res://scripts/cargo_raft.gd")
const SITE = preload("res://resources/raft_site.tres")
const BOAT_RADIUS := 18.0
const BOAT_AXIS := Vector2(0.0, 17.0)

var failures := 0

func _initialize() -> void:
	var samples: PackedVector2Array = SITE.release_samples()
	var rocks: Array[Dictionary] = Layout.build().rocks
	for rate in [30, 60, 120]:
		_check_releases(rate, samples, rocks)
		_check_sweeps(rate, samples[0], rocks)
	_check_pocket(samples, rocks)
	_check_bank(samples[0], rocks)
	_check_timeout(samples[0], rocks)
	if failures == 0:
		print("Raft motion checks passed.")
	quit(0 if failures == 0 else 1)

func _check_releases(rate: int, samples: PackedVector2Array, rocks: Array[Dictionary]) -> void:
	for lane in range(samples.size()):
		var boat_position := samples[lane]
		var raft := CargoRaft.new()
		_check(raft.launch(boat_position, BOAT_AXIS, BOAT_RADIUS, rocks), "legal release at %d Hz" % rate)
		_check(not raft.launch(boat_position, BOAT_AXIS, BOAT_RADIUS, rocks), "reject duplicate raft")
		for step in range(rate * 22):
			if raft.phase != CargoRaft.Phase.DRIFTING:
				break
			raft.advance(1.0 / rate, boat_position, boat_position, BOAT_AXIS, BOAT_RADIUS, rocks)
		var expected := CargoRaft.Phase.SECURED if lane == 0 else CargoRaft.Phase.RECOVERY
		var zone: Rect2 = SITE.capture_bounds if lane == 0 else SITE.recovery_bounds
		_check(raft.phase == expected and zone.has_point(raft.position), "distinct receiving outcome")
		_check(raft.elapsed >= 10.0 and raft.elapsed <= 20.0, "float time from 10 to 20 seconds")
		var guide: PackedVector2Array = SITE.guide_path(boat_position)
		_check(guide[-1].distance_to(raft.position) < 0.1, "guide follows actual flow")
		print("%d Hz lane %d: %0.3f seconds, %s, phase %d" % [rate, lane, raft.elapsed, raft.position, raft.phase])

func _check_sweeps(rate: int, launch_center: Vector2, rocks: Array[Dictionary]) -> void:
	var raft := CargoRaft.new()
	raft.launch(launch_center, BOAT_AXIS, BOAT_RADIUS, rocks)
	var origin := raft.position
	var start := origin - Vector2(70.0, 0.0)
	var end := origin + Vector2(70.0, 0.0)
	_check(raft.advance(1.0 / rate, start, end, BOAT_AXIS, BOAT_RADIUS, rocks), "moving boat cannot tunnel through drifting raft")
	_check(raft.phase == CargoRaft.Phase.RECOVERY and raft.position == origin, "moving boat contact ends in local recovery")
	_check(raft.advance(1.0 / rate, start, end, BOAT_AXIS, BOAT_RADIUS, rocks), "moving boat cannot tunnel through stationary raft")
	raft.reset()
	raft.launch(launch_center, BOAT_AXIS, BOAT_RADIUS, rocks)
	var blocked_rocks: Array[Dictionary] = rocks.duplicate()
	blocked_rocks.append({"pos": raft.position + Vector2.DOWN * (CargoRaft.RADIUS + 0.45), "radius": 0.4})
	raft.advance(1.0 / rate, launch_center, launch_center, BOAT_AXIS, BOAT_RADIUS, blocked_rocks)
	_check(raft.phase == CargoRaft.Phase.RECOVERY and raft.position == origin, "rock contact keeps raft on clear side")

func _check_pocket(samples: PackedVector2Array, rocks: Array[Dictionary]) -> void:
	var inner: Rect2 = SITE.launch_bounds.grow(-BOAT_RADIUS)
	for x in range(ceili(inner.position.x) + 1, floori(inner.end.x), 6):
		for y in range(ceili(inner.position.y) + 18, floori(inner.end.y) - 17, 6):
			var boat_center := Vector2(x, y)
			var raft := CargoRaft.new()
			_check(SITE.current_at(boat_center).is_zero_approx(), "stopped boat remains still in launch pocket")
			if not raft.launch(boat_center, BOAT_AXIS, BOAT_RADIUS, rocks):
				_check(false, "pocket has clear releases at %s" % boat_center)
				continue
			for step in range(30 * 20):
				if raft.phase != CargoRaft.Phase.DRIFTING:
					break
				raft.advance(1.0 / 30.0, boat_center, boat_center, BOAT_AXIS, BOAT_RADIUS, rocks)
			var in_zone: bool = SITE.capture_bounds.has_point(raft.position) or SITE.recovery_bounds.has_point(raft.position)
			_check(raft.phase != CargoRaft.Phase.DRIFTING and in_zone, "pocket leads to receiving or recovery area at %s" % boat_center)
	var outside := samples[0] - Vector2(0.0, 28.0)
	_check(not CargoRaft.new().launch(outside, BOAT_AXIS, BOAT_RADIUS, rocks), "pocket requires the full hull")
	var dock: Vector2 = Layout.build().luma_pos
	_check(SITE.current_at(dock - Vector2(0.0, 95.0)).is_zero_approx(), "Luma's mooring approach is calm")

func _check_timeout(launch_center: Vector2, rocks: Array[Dictionary]) -> void:
	var calm: Resource = SITE.duplicate()
	calm.flow_speed = 0.0
	var raft := CargoRaft.new(calm)
	raft.launch(launch_center, BOAT_AXIS, BOAT_RADIUS, rocks)
	var origin := raft.position
	for step in range(30 * 22):
		raft.advance(1.0 / 30.0, launch_center, launch_center, BOAT_AXIS, BOAT_RADIUS, rocks)
	_check(raft.phase == CargoRaft.Phase.RECOVERY and raft.position == origin, "calm obstruction settles locally at deadline")

func _check_bank(launch_center: Vector2, rocks: Array[Dictionary]) -> void:
	var bankward: Resource = SITE.duplicate()
	bankward.flow_end = Vector2(50.0, SITE.flow_end.y)
	bankward.flow_speed = 60.0
	var raft := CargoRaft.new(bankward)
	raft.launch(launch_center, BOAT_AXIS, BOAT_RADIUS, rocks)
	for step in range(30 * 20):
		if raft.phase != CargoRaft.Phase.DRIFTING:
			break
		raft.advance(1.0 / 30.0, launch_center, launch_center, BOAT_AXIS, BOAT_RADIUS, rocks)
	var clear: Vector2 = Layout.resolve_bank(raft.position, CargoRaft.RADIUS)
	_check(raft.phase == CargoRaft.Phase.RECOVERY and raft.elapsed < bankward.drift_limit and raft.position.is_equal_approx(clear),
		"bankward sweep settles on the water side before the deadline")

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: ", message)
