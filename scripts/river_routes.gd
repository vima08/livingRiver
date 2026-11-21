@tool
extends RefCounted

const Layout = preload("res://scripts/river_layout.gd")
const STEP := 25.0
static var _main := PackedFloat64Array()
static var _branch := PackedFloat64Array()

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

static func on_branch(pos: Vector2) -> bool:
	var interval := Layout.branch_interval(pos.y)
	if interval == Vector2.ZERO:
		return false
	var main_left := Layout.river_center(pos.y) - Layout.river_half_width(pos.y)
	if interval.y < main_left:
		return pos.x < (interval.y + main_left) * 0.5
	return pos.x < (Layout.branch_center(pos.y) + Layout.river_center(pos.y)) * 0.5

static func distance(from: Vector2, to: Vector2, from_branch: bool, to_branch: bool) -> float:
	if from_branch == to_branch:
		return absf(station(from.y, from_branch) - station(to.y, to_branch))
	var branch_pos := from if from_branch else to
	var main_pos := to if from_branch else from
	return station(branch_pos.y, true) + absf(station(main_pos.y) - station(Layout.BRANCH_JOIN_Y))
