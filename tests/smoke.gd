extends SceneTree
## Runs the main scene briefly and checks the astronaut stays on the ground.

func _initialize() -> void:
	var main: Node = load("res://core/main.tscn").instantiate()
	root.add_child(main)
	for i in 120:
		await physics_frame
	var ok := false
	for child in main.get_children():
		if child is CharacterBody3D:
			ok = child.is_on_floor()
	print("SMOKE OK" if ok else "SMOKE FAILED")
	quit(0 if ok else 1)
