@tool
extends Control

const Text = preload("res://scripts/localization.gd")
const Contracts = preload("res://scripts/river_contracts.gd")
signal landing_inspected(id: String)

var game: Node
var inspected := "base"
var selected_job := ""
var landing_buttons: Dictionary = {}
@onready var graph: Control = $Margin/Layout/Body/Map/Graph
@onready var drawing: Node2D = $Margin/Layout/Body/Map/Graph/Drawing
@onready var jobs: VBoxContainer = $Margin/Layout/Body/Details/Scroll/Content/Jobs
@onready var details: VBoxContainer = $Margin/Layout/Body/Details/Scroll/Content
@onready var heading: Label = $Margin/Layout/Body/Details/Scroll/Content/Heading
@onready var service: Label = $Margin/Layout/Body/Details/Scroll/Content/Service
@onready var card: Label = $Margin/Layout/Body/Details/Scroll/Content/Card
@onready var choose: Button = $Margin/Layout/Body/Details/Scroll/Content/Choose
@onready var notice: Label = $Margin/Layout/Notice

func _ready() -> void:
	graph.resized.connect(_fit_graph)
	_fit_graph()

func configure(owner_game: Node, initial_landing: String) -> void:
	game = owner_game
	inspected = initial_landing
	for node: Node in find_children("*", "Label"):
		node.text = Text.t(node.text)
	for node: Node in find_children("*", "Button"):
		node.text = Text.t(node.text)
	for id: String in ["base", "luma", "koya", "neri"]:
		var button: Button = drawing.get_node(id.capitalize())
		button.theme = theme
		var available := Contracts.LANDINGS.has(id)
		button.visible = available
		if not available:
			continue
		landing_buttons[id] = button
		button.text = Text.t(game.landing_name(id))
		button.pressed.connect(_inspect.bind(id))
	drawing.get_node("Tributary").visible = Contracts.LANDINGS.has("neri")
	drawing.get_node("BranchFlow").visible = Contracts.LANDINGS.has("neri")
	drawing.get_node("NeriService").visible = Contracts.LANDINGS.has("neri")
	drawing.get_node("NeriService/Waiting").visible = not game.neri_station_active()
	drawing.get_node("NeriService/Working").visible = game.neri_station_active()
	$Margin/Layout/Footer/Depot.pressed.connect(game.open_depot)
	$Margin/Layout/Footer/Settings.pressed.connect(game.open_settings)
	$Margin/Layout/Footer/Menu.pressed.connect(game.return_to_menu)
	choose.pressed.connect(func():
		if inspected == game.profile.current_landing and not selected_job.is_empty():
			game.select_contract(selected_job))
	$Margin/Layout/Status.text = Text.t("Last safe landing: %s / Support: %d", [game.landing_name(game.profile.current_landing), game.profile.credits])
	$Margin/Layout/Services.text = Text.t("Free fuel and repairs before departure. Recovery: %s.", [game.landing_name(game.profile.current_landing)])
	_inspect(inspected)
	landing_buttons[inspected].call_deferred("grab_focus")

func _process(_delta: float) -> void:
	if is_instance_valid(game):
		notice.text = Text.t(game.settings.notice)
		notice.visible = not notice.text.is_empty()

func _fit_graph() -> void:
	var factor := minf(graph.size.x / 520.0, graph.size.y / 440.0)
	drawing.scale = Vector2.ONE * factor
	drawing.position = (graph.size - Vector2(520, 440) * factor) / 2.0

func _inspect(id: String) -> void:
	inspected = id
	landing_inspected.emit(id)
	for old: Node in jobs.get_children():
		jobs.remove_child(old)
		old.queue_free()
	heading.text = Text.t(game.landing_name(id))
	service.visible = id == "neri"
	service.text = Text.t("Water station running" if game.neri_station_active() else "Water station awaiting filters")
	$Margin/Layout/Body/Details/Scroll/Content/Availability.text = Text.t("Available departures" if id == game.profile.current_landing else "Remote landing / inspection only")
	var available := Contracts.available(id)
	if selected_job not in available:
		selected_job = available[0] if not available.is_empty() else ""
	for contract_id: String in available:
		var button := Button.new()
		button.name = contract_id
		button.custom_minimum_size.y = 48
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.toggle_mode = true
		button.text = Text.t("%s / %d support", [Text.t(Contracts.job(contract_id).title), Contracts.reward(contract_id)])
		var row_cargo: Array[String] = []
		for order_id: String in Contracts.job(contract_id).orders:
			row_cargo.append(Text.t(Contracts.ORDERS[order_id].cargo))
		button.text += "\n" + (Text.t("Cargo: %s", [", ".join(row_cargo)]) if not row_cargo.is_empty() else Text.t("No cargo"))
		button.pressed.connect(_select_job.bind(contract_id))
		jobs.add_child(button)
	_select_job(selected_job)

func _select_job(id: String) -> void:
	selected_job = id
	for button: Button in jobs.get_children():
		button.button_pressed = button.name == id
	for landing: String in landing_buttons:
		var button: Button = landing_buttons[landing]
		button.button_pressed = landing == inspected
		button.text = Text.t(game.landing_name(landing))
		if landing == game.profile.current_landing:
			button.text = "◆ " + button.text
	var boat: Polygon2D = drawing.get_node("Boat")
	boat.position = _point(game.profile.current_landing) + Vector2(-38, 0)
	choose.disabled = inspected != game.profile.current_landing or id.is_empty()
	_link_focus()
	var route: Line2D = drawing.get_node("SelectedRoute")
	var points := PackedVector2Array()
	if id.is_empty():
		card.text = ""
		route.points = points
		return
	var job: Dictionary = Contracts.job(id)
	points.append(_point(job.origin))
	var stops: Array[String] = []
	var cargo: Array[String] = []
	for order_id: String in job.orders:
		var order: Dictionary = Contracts.ORDERS[order_id]
		stops.append(Text.t(game.landing_name(order.stop)))
		cargo.append(Text.t(order.cargo))
	points = _route_points(job.origin, job.destination)
	route.points = points
	if stops.is_empty():
		stops.append(Text.t(game.landing_name(job.destination)))
	var distance: float = game.call("contract_distance", id) if game.has_method("contract_distance") else absf(float(Contracts.LANDING_Y[job.destination]) - float(Contracts.LANDING_Y[job.origin]))
	var direction := "Upstream / north" if Contracts.direction(id) < 0 else "Downstream / south"
	card.text = Text.t("%s → %s", [game.landing_name(job.origin), game.landing_name(job.destination)]) + "\n"
	if id != "luma_neri":
		card.text += Text.t("Stops: %s", [" → ".join(stops)]) + "\n"
	if id == "luma_neri" and game.neri_station_active():
		cargo.assign([Text.t("Replacement water filters")])
	card.text += Text.t("Cargo: %s", [", ".join(cargo)]) if not cargo.is_empty() else Text.t("Empty repositioning: no cargo, no reward. Hold E at Base to moor.")
	var route_summary := "%s / %.2f km / %d support"
	if game.has_method("contract_uses_waterfall") and game.contract_uses_waterfall(id):
		route_summary = "%s / %.2f km via bypass / %d support"
	card.text += "\n" + Text.t(route_summary, [Text.t(direction), distance * game.METERS_PER_WORLD_UNIT / 1000.0, Contracts.reward(id)])
	card.text += "\n" + Text.t("Source: %s", [Text.t(job.source)])
	if id == "base_full":
		card.text += "\n" + Text.t("Luma is optional: skipping food leaves a partial delivery at Koya.")
	for stop: String in ["luma", "koya", "base", "neri"]:
		drawing.get_node(stop.capitalize() + "Stop").visible = stop in [job.destination] or (id == "base_full" and stop == "luma")

func _link_focus() -> void:
	# Native automatic traversal stops at the Node2D used for editable geometry.
	# Explicit links bridge the landing canvas, scrolling jobs and shared footer.
	var controls: Array[Control] = []
	for button: Button in landing_buttons.values():
		if button.visible:
			controls.append(button)
	for button: Button in jobs.get_children():
		controls.append(button)
	if not choose.disabled:
		controls.append(choose)
	for button: Button in $Margin/Layout/Footer.get_children():
		controls.append(button)
	for i: int in controls.size():
		var before := controls[(i - 1 + controls.size()) % controls.size()]
		var after := controls[(i + 1) % controls.size()]
		controls[i].focus_previous = controls[i].get_path_to(before)
		controls[i].focus_next = controls[i].get_path_to(after)
		controls[i].focus_neighbor_top = controls[i].get_path_to(before)
		controls[i].focus_neighbor_bottom = controls[i].get_path_to(after)

func _point(id: String) -> Vector2:
	return {"base": Vector2(290, 384), "luma": Vector2(290, 202), "koya": Vector2(290, 48), "neri": Vector2(100, 60)}.get(id, Vector2.ZERO)

func _route_points(origin: String, destination: String) -> PackedVector2Array:
	var main := PackedVector2Array([Vector2(290, 48), Vector2(287, 110), Vector2(290, 125), Vector2(300, 155), Vector2(290, 202), Vector2(291, 238), Vector2(260, 258), Vector2(240, 285), Vector2(258, 315), Vector2(291, 333), Vector2(290, 384)])
	var start := main.find(_point(origin))
	var end := main.find(_point(destination))
	var branch := PackedVector2Array([Vector2(100, 60), Vector2(140, 80), Vector2(205, 96), Vector2(290, 125)])
	if origin == "neri":
		var result := branch
		result.append_array(main.slice(3, main.find(_point(destination)) + 1))
		return result
	if destination == "neri":
		var result := _route_points("neri", origin)
		result.reverse()
		return result
	var result := main.slice(mini(start, end), maxi(start, end) + 1)
	if start > end:
		result.reverse()
	return result
