extends Node3D
## A water canister or food crate that slowly turns above the ground.

const Parts := preload("res://world/parts.gd")

var kind := "water"
var id := ""
var _model := Node3D.new()
var _time := 0.0

func _ready() -> void:
	add_to_group("pickup")
	add_child(_model)
	if kind == "water":
		_build_water()
	else:
		_build_food()
	for part: MeshInstance3D in _model.get_children():
		part.visibility_range_end = 70.0
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _process(delta: float) -> void:
	_time += delta
	_model.rotation.y = _time * 0.8
	_model.position.y = 0.08 + sin(_time * 2.0) * 0.06

func _build_water() -> void:
	var blue := Parts.material(Color(0.1, 0.5, 0.95), 0.2, 0.35)
	var steel := Parts.material(Color(0.75, 0.78, 0.82), 0.8)
	Parts.add(_model, Parts.cylinder(0.2, 0.5), Vector3.ZERO, blue)
	Parts.add(_model, Parts.cylinder(0.22, 0.07), Vector3(0, -0.26, 0), steel)
	Parts.add(_model, Parts.cylinder(0.22, 0.07), Vector3(0, 0.26, 0), steel)
	Parts.add(_model, Parts.cylinder(0.205, 0.1), Vector3.ZERO, Parts.material(Color.WHITE))
	Parts.add(_model, Parts.cylinder(0.07, 0.12, 10), Vector3(0, 0.35, 0), steel)
	var handle := TorusMesh.new()
	handle.inner_radius = 0.09
	handle.outer_radius = 0.125
	handle.rings = 12
	handle.ring_segments = 6
	Parts.add(_model, handle, Vector3(0, 0.4, 0), steel, Vector3(90, 0, 0))

func _build_food() -> void:
	var green := Parts.material(Color(0.28, 0.55, 0.25))
	var dark := Parts.material(Color(0.14, 0.17, 0.15), 0.4)
	var label := Parts.material(Color(0.95, 0.75, 0.2), 0.0, 0.4)
	Parts.add(_model, Parts.box(Vector3(0.62, 0.32, 0.42)), Vector3.ZERO, green)
	Parts.add(_model, Parts.box(Vector3(0.66, 0.07, 0.46)), Vector3(0, 0.19, 0), dark)
	Parts.add(_model, Parts.box(Vector3(0.1, 0.34, 0.44)), Vector3(-0.2, 0, 0), dark)
	Parts.add(_model, Parts.box(Vector3(0.1, 0.34, 0.44)), Vector3(0.2, 0, 0), dark)
	Parts.add(_model, Parts.box(Vector3(0.2, 0.13, 0.44)), Vector3.ZERO, label)
	Parts.add(_model, Parts.box(Vector3(0.22, 0.05, 0.08)), Vector3(0, 0.26, 0), label)
