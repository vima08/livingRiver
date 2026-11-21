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
	var start := Time.get_ticks_usec()
	super._draw_banks()
	cost_us.banks += Time.get_ticks_usec() - start

func _draw_water() -> void:
	var start := Time.get_ticks_usec()
	super._draw_water()
	cost_us.water += Time.get_ticks_usec() - start
