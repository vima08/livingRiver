@tool
extends RefCounted

const Layout = preload("res://scripts/river_layout.gd")
const Waterfall = Layout.DEFAULT_WATERFALL
const STEP := 25.0
static var _main := PackedFloat64Array()
static var _branch := PackedFloat64Array()
static var _shortcut := PackedFloat64Array()
static var _bypass := PackedFloat64Array()
static var _waterfall_geometry := Vector3(INF, INF, INF)

static func _prepare() -> void:
	if not _main.is_empty():
		return
	_main.append(0.0)
	_branch.append(0.0)
	for i in range(1, 1201):
		var y := -float(i) * STEP
		_main.append(_main[-1] + Vector2(Layout.river_center(y) - Layout.river_center(y + STEP), STEP).length())
		var by := Layout.BRANCH_JOIN_Y - float(i) * STEP
		_branch.append(_branch[-1] + Vector2(Layout.branch_center(by) - Layout.branch_center(by + STEP), STEP).length())

static func station(y: float, branch: bool = false) -> float:
	_prepare()
	var index := clampf((Layout.BRANCH_JOIN_Y - y if branch else -y) / STEP, 0.0, 1199.0)
	var table := _branch if branch else _main
	return lerpf(table[int(index)], table[int(index) + 1], index - floorf(index))

static func _prepare_waterfall(south: float, length: float) -> void:
	var geometry := Vector3(Waterfall.center.x, Waterfall.center.y, Waterfall.split_half_length)
	if geometry == _waterfall_geometry:
		return
	_waterfall_geometry = geometry
	var segments := ceili(length / STEP)
	_shortcut = PackedFloat64Array([0.0])
	_bypass = PackedFloat64Array([0.0])
	var segment_length := length / segments
	var previous_shortcut := Layout.river_center(south)
	var previous_bypass := previous_shortcut
	for i in range(1, segments + 1):
		var y := south - i * segment_length
		var center := Layout.river_center(y)
		var right := center + Layout.river_half_width(y)
		var shortcut_x: float = Waterfall.route_x(y, center, right, false)
		var bypass_x: float = Waterfall.route_x(y, center, right, true)
		_shortcut.append(_shortcut[-1] + Vector2(shortcut_x - previous_shortcut, segment_length).length())
		_bypass.append(_bypass[-1] + Vector2(bypass_x - previous_bypass, segment_length).length())
		previous_shortcut = shortcut_x
		previous_bypass = bypass_x

static func _main_station(y: float, bypass: bool) -> float:
	var half_length: float = Waterfall.route_half_length()
	var south: float = Waterfall.center.y + half_length
	if y >= south:
		return station(y)
	var length := half_length * 2.0
	_prepare_waterfall(south, length)
	var table := _bypass if bypass else _shortcut
	var last_index := table.size() - 1
	var local_length := minf(south - y, length)
	var index := local_length / length * last_index
	var lower := mini(int(index), last_index - 1)
	var site_station := lerpf(table[lower], table[lower + 1], index - lower)
	return station(south) + site_station + station(y) - station(south - local_length)

static func on_branch(pos: Vector2) -> bool:
	var interval := Layout.branch_interval(pos.y)
	if interval == Vector2.ZERO:
		return false
	var main_left := Layout.river_center(pos.y) - Layout.river_half_width(pos.y)
	if interval.y < main_left:
		return pos.x < (interval.y + main_left) * 0.5
	return pos.x < (Layout.branch_center(pos.y) + Layout.river_center(pos.y)) * 0.5

static func distance(from: Vector2, to: Vector2, from_branch: bool, to_branch: bool, bypass: bool = true) -> float:
	if from_branch and to_branch:
		return absf(station(from.y, true) - station(to.y, true))
	if not from_branch and not to_branch:
		return absf(_main_station(from.y, bypass) - _main_station(to.y, bypass))
	var branch_pos := from if from_branch else to
	var main_pos := to if from_branch else from
	return station(branch_pos.y, true) + absf(_main_station(main_pos.y, bypass) - station(Layout.BRANCH_JOIN_Y))

static func remaining(from: Vector2, to: Vector2, from_branch: bool, to_branch: bool) -> float:
	var bypass_distance := distance(from, to, from_branch, to_branch)
	var offset := absf(from.y - Waterfall.center.y)
	if from_branch or offset >= Waterfall.route_half_length():
		return bypass_distance
	var center := Layout.river_center(from.y)
	var right := center + Layout.river_half_width(from.y)
	var shortcut_x: float = Waterfall.shortcut_x(from.y)
	var bypass_x: float = Waterfall.bypass_x(from.y, right)
	var weight := smoothstep(shortcut_x, bypass_x, from.x)
	var divider: Vector2 = Waterfall.divider_interval(from.y)
	if divider != Vector2.ZERO:
		# In the connected pools the player can still change lanes. Blend there
		# and at the tips, then use the actual arm once the channel is separated.
		var separated := smoothstep(0.0, 24.0, divider.y - divider.x)
		weight = lerpf(weight, smoothstep(divider.x, divider.y, from.x), separated)
	weight = lerpf(weight, 1.0, smoothstep(Waterfall.split_half_length, Waterfall.route_half_length(), offset))
	return lerpf(distance(from, to, from_branch, to_branch, false), bypass_distance, weight)
