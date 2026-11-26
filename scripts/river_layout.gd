@tool
extends RefCounted

const BRANCH_JOIN_Y := -17500.0
const BRANCH_SPLIT_Y := -19400.0
const NERI_Y := -21500.0
const BRANCH_END_Y := -22100.0
const DEFAULT_WATERFALL = preload("res://resources/waterfall_layout.tres")

# Shared geography for gameplay and the save-free editor preview.
static func river_center(y: float) -> float:
	return 640.0 + sin(-y / 2300.0) * 115.0 + sin(-y / 780.0) * 28.0

static func river_half_width(y: float) -> float:
	return 285.0 + sin(-y / 1450.0) * 25.0

static func island_center(y: float) -> float:
	return river_center(y) + 45.0

static func island_half_width(y: float) -> float:
	var progress := -y
	if progress <= 7600 or progress >= 11200:
		return 0
	return sin(PI * (progress - 7600) / 3600) * 95.0

# The tributary peels west gradually while the original main channel is fixed.
# At the separated reach its right bank is 100 units west of the main bank.
static func branch_center(y: float) -> float:
	var left := river_center(y) - river_half_width(y)
	var departure := smoothstep(BRANCH_JOIN_Y, BRANCH_SPLIT_Y, y)
	return lerpf(river_center(y), left - 220.0, departure)

static func branch_half_width(y: float) -> float:
	if y >= BRANCH_JOIN_Y or y <= BRANCH_END_Y:
		return 0.0
	if y < NERI_Y - 300.0:
		var cap := (y - (NERI_Y - 300.0)) / 300.0
		return 120.0 * sqrt(maxf(0.0, 1.0 - cap * cap))
	return 120.0

static func branch_interval(y: float) -> Vector2:
	var half := branch_half_width(y)
	if half <= 0.0:
		return Vector2.ZERO
	return Vector2(branch_center(y) - half, branch_center(y) + half)

static func main_interval(y: float) -> Vector2:
	var center := river_center(y)
	var half := river_half_width(y)
	var extension := 0.0
	if DEFAULT_WATERFALL.active_at(y):
		extension = DEFAULT_WATERFALL.bank_extension(y)
	return Vector2(center - half, center + half + extension)

# Sorted disjoint water intervals; neither the old island nor the new land
# tongue is water. Both renderer and hull collision consume this cross section.
static func water_intervals(y: float) -> Array[Vector2]:
	var main := main_interval(y)
	var result: Array[Vector2] = [main]
	if DEFAULT_WATERFALL.active_at(y):
		var divider: Vector2 = DEFAULT_WATERFALL.divider_interval(y)
		if divider != Vector2.ZERO:
			return [Vector2(main.x, divider.x), Vector2(divider.y, main.y)]
	var branch := branch_interval(y)
	if branch != Vector2.ZERO:
		if branch.y >= main.x:
			result[0] = Vector2(minf(branch.x, main.x), maxf(branch.y, main.y))
		else:
			result.push_front(branch)
	var island := island_half_width(y)
	if island > 0.0:
		result = [Vector2(main.x, island_center(y) - island), Vector2(island_center(y) + island, main.y)]
	return result

static func is_water(point: Vector2) -> bool:
	for interval in water_intervals(point.y):
		if point.x >= interval.x and point.x <= interval.y:
			return true
	return false

# A circle's horizontal support at nearby cross sections keeps sloped banks
# and the rounded upstream cap solid. Main applies this to its capsule samples.
static func _safe_intervals(y: float, radius: float) -> Array[Vector2]:
	var result := water_intervals(y)
	for i in range(result.size()):
		result[i] += Vector2(radius, -radius)
	for offset in [-0.95, -0.7, -0.35, 0.35, 0.7, 0.95]:
		var dy: float = radius * offset
		var support := sqrt(maxf(0.0, radius * radius - dy * dy))
		var intersected: Array[Vector2] = []
		for a in result:
			for b in water_intervals(y + dy):
				var overlap := Vector2(maxf(a.x, b.x + support), minf(a.y, b.y - support))
				if overlap.x <= overlap.y:
					intersected.append(overlap)
		result = intersected
	return result

static func resolve_bank(point: Vector2, radius: float) -> Vector2:
	var nearest := point
	var best := INF
	for interval in _safe_intervals(point.y, radius):
		var candidate := Vector2(clampf(point.x, interval.x, interval.y), point.y)
		var distance := point.distance_squared_to(candidate)
		if distance < best:
			nearest = candidate
			best = distance
	# A boat reaching the finite branch head must stop on the cap, rather than
	# being projected sideways across the separating land into the main river.
	if point.y < NERI_Y - 300.0 and point.y > BRANCH_END_Y - 500.0:
		var cap_y := maxf(point.y, BRANCH_END_Y + radius + 2.0)
		for interval in _safe_intervals(cap_y, radius):
			var candidate := Vector2(clampf(point.x, interval.x, interval.y), cap_y)
			var distance := point.distance_squared_to(candidate)
			if distance < best:
				nearest = candidate
				best = distance
	return nearest

static func current_at(pos: Vector2) -> Vector2:
	if branch_half_width(pos.y) > 0.0 and pos.x < river_center(pos.y) - river_half_width(pos.y):
		if not is_water(pos):
			return Vector2.ZERO
		var strength := smoothstep(NERI_Y + 250.0, NERI_Y + 1000.0, pos.y)
		strength *= 1.0 - smoothstep(BRANCH_SPLIT_Y, BRANCH_JOIN_Y, pos.y)
		var main_left := river_center(pos.y) - river_half_width(pos.y)
		strength *= 1.0 - smoothstep(main_left - 80.0, main_left, pos.x)
		var tangent := Vector2(branch_center(pos.y + 5.0) - branch_center(pos.y - 5.0), 10.0).normalized()
		return tangent * (18.0 * strength)
	var progress := -pos.y
	var gentle := smoothstep(3500, 3900, progress) * (1.0 - smoothstep(5100, 5500, progress))
	var fork := smoothstep(7600, 8100, progress) * (1.0 - smoothstep(10700, 11200, progress))
	var branch := Vector2(0, 32)
	if pos.x > island_center(pos.y):
		branch = Vector2(sin(progress / 210) * 12, 48)
	return Vector2(-12, 35) * gentle + branch * fork

static func build() -> Dictionary:
	var rocks: Array[Dictionary] = []
	for i in range(1, 43):
		var y := -650.0 - i * 565.0
		var side := -1.0 if i % 2 == 0 else 1.0
		rocks.append({"pos": Vector2(river_center(y) + side * (95.0 + sin(i * 2.1) * 60.0), y), "radius": 29.0 + fmod(i * 7.0, 19.0)})
		if i % 4 == 0:
			rocks.append({"pos": Vector2(river_center(y + 140) - side * 205.0, y + 140), "radius": 30.0})
	rocks = rocks.filter(func(rock: Dictionary) -> bool: return rock.pos.y > -7000 or rock.pos.y < -11800)
	for y in [-8500.0, -9700.0, -10600.0]:
		rocks.append({"pos": Vector2(river_center(y) + river_half_width(y) - 30, y), "radius": 28.0})
	var luma := Vector2(river_center(-14500) - river_half_width(-14500) + 105, -14500)
	rocks = rocks.filter(func(rock: Dictionary) -> bool: return absf(rock.pos.y - luma.y) > 450)
	# Retain a quiet sightline and a full braking run on either side of the step.
	rocks = rocks.filter(func(rock: Dictionary) -> bool:
		return absf(rock.pos.y - DEFAULT_WATERFALL.center.y) > DEFAULT_WATERFALL.split_half_length + 340.0)
	return {"rocks": rocks,
		"neri_pos": Vector2(branch_interval(NERI_Y).y - 105.0, NERI_Y),
		"fuel_pickup": Vector2(river_center(-12400), -12400),
		"base_pos": Vector2(river_center(0) - river_half_width(0) + 105, 0),
		"dock_pos": Vector2(river_center(-26000) + river_half_width(-26000) - 105, -26000),
		"luma_pos": luma}
