extends SceneTree
## Runs the main scene, then checks standing, touch movement and touch look.

func _initialize() -> void:
	var main: Node = load("res://core/main.tscn").instantiate()
	root.add_child(main)
	for i in 120:
		await physics_frame
	var player: CharacterBody3D
	var controls: Control
	for child in main.get_children():
		if child is CharacterBody3D:
			player = child
	controls = player.controls
	var ok := _check(player.is_on_floor(), "stands on ground")
	ok = _check(controls.size.x > 0.0, "touch area has a size") and ok

	var start := player.position
	var left := Vector2(controls.size.x * 0.2, controls.size.y * 0.7)
	_touch(controls, 0, left, true)
	_drag(controls, 0, left + Vector2(0, -110), Vector2(0, -110))
	for i in 60:
		await physics_frame
	ok = _check(start.z - player.position.z > 3.0, "left stick walks forward") and ok
	_touch(controls, 0, left, false)

	var right := Vector2(controls.size.x * 0.8, controls.size.y * 0.5)
	var camera := root.get_camera_3d()
	_touch(controls, 1, right, true)
	_drag(controls, 1, right + Vector2(100, 0), Vector2(100, 0))
	for i in 30:
		await process_frame
		await physics_frame
	ok = _check(camera.rotation.y < -0.2, "right drag turns the view") and ok

	# Finger 1 is never released; a new finger must still be able to look.
	var before := camera.rotation.y
	_touch(controls, 2, right, true)
	_drag(controls, 2, right + Vector2(100, 0), Vector2(100, 0))
	for i in 30:
		await process_frame
		await physics_frame
	ok = _check(camera.rotation.y < before - 0.2, "look recovers from a lost release") and ok

	print("SMOKE OK" if ok else "SMOKE FAILED")
	quit(0 if ok else 1)

func _check(passed: bool, name: String) -> bool:
	print(("PASS " if passed else "FAIL ") + name)
	return passed

func _touch(controls: Control, index: int, at: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = at
	event.pressed = pressed
	controls._input(event)

func _drag(controls: Control, index: int, at: Vector2, relative: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = index
	event.position = at
	event.relative = relative
	controls._input(event)
