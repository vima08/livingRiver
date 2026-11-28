@tool
extends Node2D

func set_pose(heading: Vector2, elapsed: float) -> void:
	$Airframe.rotation = heading.angle() + PI * 0.5
	# The short blurred blade never draws over the fixed rotor housings.
	for index in $Airframe/Rotors.get_child_count():
		var blade: Node2D = $Airframe/Rotors.get_child(index).get_node("Blade")
		var direction := 1.0 if index in [0, 3] else -1.0
		blade.rotation = elapsed * 21.0 * direction + index * 0.69
