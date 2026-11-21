extends "res://scripts/river_view.gd"

var cost_us := {"sync": 0, "draw": 0, "banks": 0, "water": 0}

func _sync_scenes() -> void:
	var start := Time.get_ticks_usec()
	super._sync_scenes()
	cost_us.sync += Time.get_ticks_usec() - start

func _draw() -> void:
	var start := Time.get_ticks_usec()
	super._draw()
	cost_us.draw += Time.get_ticks_usec() - start

func _draw_banks() -> void:
	var mode := int(Engine.get_process_frames() / 60) % 3
	var start := Time.get_ticks_usec()
	if mode == 0:
		_baseline_banks()
	elif mode == 1:
		_candidate_banks()
	else:
		_cached_banks()
	var key: String = ["old_banks", "new_banks", "cached_banks"][mode]
	cost_us[key] = cost_us.get(key, 0) + Time.get_ticks_usec() - start
	cost_us[key + "_calls"] = cost_us.get(key + "_calls", 0) + 1

func _draw_water() -> void:
	var start := Time.get_ticks_usec()
	super._draw_water()
	cost_us.water += Time.get_ticks_usec() - start

func _candidate_banks() -> void:
	for side in [-1.0, 1.0]:
		var edge := PackedVector2Array()
		var shallow := PackedVector2Array()
		var sand := PackedVector2Array()
		for sy in range(-48, 801, 16):
			var wy: float = float(sy) + game.camera_y
			var x: float = game.river_center(wy) + side * game.river_half_width(wy)
			edge.append(Vector2(x, sy))
			shallow.append(Vector2(x - side * 16.0, sy))
			sand.append(Vector2(x + side * 12.0, sy))
		var far_x := -100.0 if side < 0 else 1380.0
		var water_shape := shallow.duplicate()
		water_shape.append(Vector2(far_x, 800))
		water_shape.append(Vector2(far_x, -48))
		draw_colored_polygon(water_shape, Color("4b9581"))
		var land := edge.duplicate()
		land.append(Vector2(far_x, 800))
		land.append(Vector2(far_x, -48))
		draw_colored_polygon(land, Color("b4ab72"))
		var forest := sand.duplicate()
		forest.append(Vector2(far_x, 800))
		forest.append(Vector2(far_x, -48))
		draw_colored_polygon(forest, Color("254e3b"))
		draw_polyline(edge, Color("d1c28b"), 3.0, true)
		var start_row := int(floor(game.camera_y / 66.0))
		for row in range(start_row - 2, start_row + 14):
			var wy := float(row) * 66.0
			var edge_x: float = game.river_center(wy) + side * game.river_half_width(wy)
			for layer in range(4):
				var seed_value: float = float(row * 11 + layer * 31) + side * 9.0
				var point := Vector2(edge_x + side * (39.0 + layer * 77.0 + _noise(seed_value) * 23.0), wy - game.camera_y + _noise(seed_value + 2) * 27.0)
				if side < 0 and _branch_visible():
					var branch := Layout.branch_interval(wy)
					if branch != Vector2.ZERO and point.x > branch.x - 65 and point.x < branch.y + 65:
						continue
				# Leave the contemporary village clearing open at the final dock.
				if side > 0 and absf(wy - game.dock_pos.y) < 235.0:
					continue
				if side < 0 and absf(wy - game.luma_pos.y) < 235.0:
					continue
				_draw_canopy(point, 29.0 + _noise(seed_value + 8) * 21.0, seed_value)
			if row % 3 == 0:
				if side < 0 and _branch_visible() and Layout.branch_half_width(wy) > 0:
					continue
				_draw_palm(Vector2(edge_x + side * 67.0, wy - game.camera_y), float(row) + side)


func _baseline_banks() -> void:
	for side in [-1.0, 1.0]:
		var edge := PackedVector2Array()
		var shallow := PackedVector2Array()
		var sand := PackedVector2Array()
		for sy in range(-48, 801, 16):
			var wy: float = float(sy) + game.camera_y
			var x: float = game.river_center(wy) + side * game.river_half_width(wy)
			edge.append(Vector2(x, sy))
			shallow.append(Vector2(x - side * 16.0, sy))
			sand.append(Vector2(x + side * 12.0, sy))
		var far_x := -100.0 if side < 0 else 1380.0
		var water_shape := shallow.duplicate()
		water_shape.append(Vector2(far_x, 800))
		water_shape.append(Vector2(far_x, -48))
		draw_colored_polygon(water_shape, Color("4b9581"))
		var land := edge.duplicate()
		land.append(Vector2(far_x, 800))
		land.append(Vector2(far_x, -48))
		draw_colored_polygon(land, Color("b4ab72"))
		var forest := sand.duplicate()
		forest.append(Vector2(far_x, 800))
		forest.append(Vector2(far_x, -48))
		draw_colored_polygon(forest, Color("254e3b"))
		draw_polyline(edge, Color("d1c28b"), 3.0, true)
		var start_row := int(floor(game.camera_y / 66.0))
		for row in range(start_row - 2, start_row + 14):
			var wy := float(row) * 66.0
			var edge_x: float = game.river_center(wy) + side * game.river_half_width(wy)
			for layer in range(4):
				var seed_value: float = float(row * 11 + layer * 31) + side * 9.0
				var point := Vector2(edge_x + side * (39.0 + layer * 77.0 + _noise(seed_value) * 23.0), wy - game.camera_y + _noise(seed_value + 2) * 27.0)
				# Leave the contemporary village clearing open at the final dock.
				if side > 0 and absf(wy - game.dock_pos.y) < 235.0:
					continue
				if side < 0 and absf(wy - game.luma_pos.y) < 235.0:
					continue
				_draw_canopy(point, 29.0 + _noise(seed_value + 8) * 21.0, seed_value)
			if row % 3 == 0:
				_draw_palm(Vector2(edge_x + side * 67.0, wy - game.camera_y), float(row) + side)


func _cached_banks() -> void:
	var branch_visible := _branch_visible()
	for side in [-1.0, 1.0]:
		var edge := PackedVector2Array()
		var shallow := PackedVector2Array()
		var sand := PackedVector2Array()
		for sy in range(-48, 801, 16):
			var wy: float = float(sy) + game.camera_y
			var x: float = game.river_center(wy) + side * game.river_half_width(wy)
			edge.append(Vector2(x, sy))
			shallow.append(Vector2(x - side * 16.0, sy))
			sand.append(Vector2(x + side * 12.0, sy))
		var far_x := -100.0 if side < 0 else 1380.0
		var water_shape := shallow.duplicate()
		water_shape.append(Vector2(far_x, 800))
		water_shape.append(Vector2(far_x, -48))
		draw_colored_polygon(water_shape, Color("4b9581"))
		var land := edge.duplicate()
		land.append(Vector2(far_x, 800))
		land.append(Vector2(far_x, -48))
		draw_colored_polygon(land, Color("b4ab72"))
		var forest := sand.duplicate()
		forest.append(Vector2(far_x, 800))
		forest.append(Vector2(far_x, -48))
		draw_colored_polygon(forest, Color("254e3b"))
		draw_polyline(edge, Color("d1c28b"), 3.0, true)
		var start_row := int(floor(game.camera_y / 66.0))
		for row in range(start_row - 2, start_row + 14):
			var wy := float(row) * 66.0
			var edge_x: float = game.river_center(wy) + side * game.river_half_width(wy)
			for layer in range(4):
				var seed_value: float = float(row * 11 + layer * 31) + side * 9.0
				var point := Vector2(edge_x + side * (39.0 + layer * 77.0 + _noise(seed_value) * 23.0), wy - game.camera_y + _noise(seed_value + 2) * 27.0)
				if side < 0 and branch_visible:
					var branch := Layout.branch_interval(wy)
					if branch != Vector2.ZERO and point.x > branch.x - 65 and point.x < branch.y + 65:
						continue
				# Leave the contemporary village clearing open at the final dock.
				if side > 0 and absf(wy - game.dock_pos.y) < 235.0:
					continue
				if side < 0 and absf(wy - game.luma_pos.y) < 235.0:
					continue
				_draw_canopy(point, 29.0 + _noise(seed_value + 8) * 21.0, seed_value)
			if row % 3 == 0:
				if side < 0 and branch_visible and Layout.branch_half_width(wy) > 0:
					continue
				_draw_palm(Vector2(edge_x + side * 67.0, wy - game.camera_y), float(row) + side)


