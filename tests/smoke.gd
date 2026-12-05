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

	var survival: Node
	var game: Node
	for child in main.get_children():
		if "oxygen" in child:
			survival = child
		if child.has_method("collect"):
			game = child
	player.position = Vector3(60, 15, 60)
	survival.oxygen = 50.0
	for i in 30:
		await process_frame
		await physics_frame
	ok = _check(survival.oxygen < 50.0, "oxygen drains away from base") and ok
	player.position = game.spawn
	var low: float = survival.oxygen
	for i in 30:
		await process_frame
		await physics_frame
	ok = _check(survival.oxygen > low, "oxygen refills at base") and ok

	player.position = Vector3(6, game.spawn.y, 4)
	survival.water = 10.0
	for i in 5:
		await process_frame
	var button: Vector2 = game.hud.button_rect().get_center()
	var press := InputEventScreenTouch.new()
	press.pressed = true
	press.position = button
	game.hud._input(press)
	ok = _check(survival.water > 45.0, "collect button gives water") and ok

	survival.oxygen = 0.0
	survival.health = 0.01
	player.position = Vector3(60, 15, 60)
	survival.at_base = false
	survival.tick(1.0)
	ok = _check(survival.health == 100.0 and player.position == game.spawn, "death returns to base") and ok

	var yaw := camera.rotation.y
	_touch(controls, 3, right, true)
	_drag(controls, 3, right + Vector2(-400, 300), Vector2(-400, 300))
	for i in 20:
		await process_frame
	ok = _check(absf(camera.rotation.y - yaw) < 0.05, "impossible finger jump is ignored") and ok
	_touch(controls, 3, right, false)

	for i in 60:
		await process_frame
		await physics_frame
	var gap := camera.global_position - player.global_position
	ok = _check(Vector2(gap.x, gap.z).length() < 0.2 and absf(gap.y - 1.65) < 0.2, "camera stays at the head") and ok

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
