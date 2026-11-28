@tool
extends RefCounted

# A data-only model for the editor. It never creates the game controller or services.
const Layout = preload("res://scripts/river_layout.gd")
const HippoGeometry = preload("res://resources/hippo_layout.tres")
const HippoEncounter = preload("res://scripts/hippo_encounter.gd")
const ScoutSite = preload("res://resources/scout_site.tres")
const RaftSite = preload("res://resources/raft_site.tres")
const CargoRaft = preload("res://scripts/cargo_raft.gd")

class PreviewCargo:
	extends RefCounted

	var show_filters := true

	func has_cargo(cargo: String) -> bool:
		return cargo == "Food" or (cargo == "Water filters" and show_filters)

	func pending_for_stop(stop: String) -> Array:
		return [stop] if stop in ["koya", "luma"] else []

class PreviewHippo:
	extends RefCounted

	var position := Vector2.ZERO
	var heading := Vector2.LEFT
	var phase := HippoEncounter.Phase.WARNING
	var elapsed := 0.0

class PreviewDrone:
	extends RefCounted

	var home := Vector2.ZERO
	var position := Vector2.ZERO
	var heading := Vector2.UP
	var elapsed := 0.0
	var ramp_seen := false
	var bypass_seen := false
	var flying := false

	func active() -> bool:
		return flying

class PreviewRaft:
	extends RefCounted

	var phase := CargoRaft.Phase.IDLE
	var position := Vector2.ZERO
	var velocity := Vector2.ZERO

var camera_y := -520.0
var boat_pos := Vector2(640, 0)
var elapsed := 0.0
var velocity := Vector2.ZERO
var travel_sign := -1.0
var hull := 100.0
var impact_flash := 0.0
var pickup_taken := false
var rocks: Array = []
var fuel_pickup := Vector2.ZERO
var dock_pos := Vector2.ZERO
var luma_pos := Vector2.ZERO
var base_pos := Vector2.ZERO
var neri_pos := Vector2.ZERO
var neri_working := false
var manifest := PreviewCargo.new()
var hippo := PreviewHippo.new()
var drone := PreviewDrone.new()
var show_scout_mooring := false
var raft := PreviewRaft.new()
var show_raft_reach := false

func _init() -> void:
	var route: Dictionary = Layout.build()
	rocks = route.rocks
	fuel_pickup = route.fuel_pickup
	dock_pos = route.dock_pos
	luma_pos = route.luma_pos
	base_pos = route.base_pos
	neri_pos = route.neri_pos
	set_hippo_preview(0)

func set_hippo_preview(pose: int) -> void:
	var progress: float = [0.0, 0.56, 1.0][pose]
	hippo.phase = [HippoEncounter.Phase.WARNING, HippoEncounter.Phase.CROSSING, HippoEncounter.Phase.CLEAR][pose]
	hippo.position = HippoGeometry.crossing_position(progress)
	hippo.heading = HippoGeometry.crossing_direction(progress)
	hippo.elapsed = float(pose)

func set_scout_preview(enabled: bool, pose: int) -> void:
	show_scout_mooring = enabled
	drone.flying = enabled and pose > 0
	drone.ramp_seen = pose == 2
	drone.bypass_seen = pose == 2
	drone.home = ScoutSite.mooring_center
	drone.position = ScoutSite.bypass_observation() + Vector2(48.0, 80.0)
	drone.elapsed = float(pose) * 3.0
	if enabled:
		boat_pos = drone.home
		camera_y = drone.position.y - 360.0 if drone.flying else boat_pos.y - 520.0

func can_scout_route() -> bool:
	return show_scout_mooring

func set_raft_preview(enabled: bool, pose: int) -> void:
	show_raft_reach = enabled
	manifest.show_filters = not enabled
	raft.phase = CargoRaft.Phase.IDLE
	if not enabled:
		return
	var samples: PackedVector2Array = RaftSite.release_samples()
	boat_pos = samples[0]
	travel_sign = 1.0
	if pose > 0:
		var path: PackedVector2Array = RaftSite.guide_path(samples[1 if pose == 3 else 0])
		raft.phase = [CargoRaft.Phase.IDLE, CargoRaft.Phase.DRIFTING, CargoRaft.Phase.SECURED, CargoRaft.Phase.RECOVERY][pose]
		raft.position = path[floori(path.size() * 0.5)] if pose == 1 else path[-1]
		raft.velocity = RaftSite.current_at(raft.position) if pose == 1 else Vector2.ZERO
		boat_pos = raft.position + Vector2(90.0, -82.0)
	camera_y = boat_pos.y - 200.0

func can_raft_route() -> bool:
	return show_raft_reach

func boat_has_food() -> bool:
	return raft.phase == CargoRaft.Phase.IDLE

func river_center(y: float) -> float:
	return Layout.river_center(y)

func river_half_width(y: float) -> float:
	return Layout.river_half_width(y)

func island_center(y: float) -> float:
	return Layout.island_center(y)

func island_half_width(y: float) -> float:
	return Layout.island_half_width(y)

func current_at(pos: Vector2) -> Vector2:
	return Layout.current_at(pos)

func completed_order(_id: String) -> bool:
	return false

func neri_station_active() -> bool:
	return neri_working

func boat_angle() -> float:
	return PI if travel_sign > 0.0 else 0.0

func crossing_active() -> bool:
	return false

func crossing_height() -> float:
	return 0.0
