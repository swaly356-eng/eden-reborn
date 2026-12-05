extends Node3D
## Loads terrain chunks around the target and frees distant ones.

const CHUNK_SIZE := 64.0
const CELLS := 32
const RADIUS := 2

var target: Node3D
var _chunks: Dictionary = {}
var _noise := FastNoiseLite.new()
var _material := StandardMaterial3D.new()

func _init() -> void:
	_noise.seed = 2026
	_noise.frequency = 0.012
	_material.albedo_color = Color(0.66, 0.4, 0.24)
	_material.roughness = 1.0

func height_at(x: float, z: float) -> float:
	return _noise.get_noise_2d(x, z) * 7.0

func _process(_delta: float) -> void:
	if target:
		update_chunks(target.position)

func update_chunks(center: Vector3) -> void:
	var here := Vector2i(floori(center.x / CHUNK_SIZE), floori(center.z / CHUNK_SIZE))
	for x in range(here.x - RADIUS, here.x + RADIUS + 1):
		for z in range(here.y - RADIUS, here.y + RADIUS + 1):
			var key := Vector2i(x, z)
			if not _chunks.has(key):
				_chunks[key] = _build_chunk(key)
	for key: Vector2i in _chunks.keys():
		if absi(key.x - here.x) > RADIUS + 1 or absi(key.y - here.y) > RADIUS + 1:
			_chunks[key].queue_free()
			_chunks.erase(key)

func _build_chunk(key: Vector2i) -> StaticBody3D:
	var origin := Vector2(key) * CHUNK_SIZE
	var step := CHUNK_SIZE / CELLS
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in CELLS + 1:
		for x in CELLS + 1:
			var wx := origin.x + x * step
			var wz := origin.y + z * step
			surface.add_vertex(Vector3(wx, height_at(wx, wz), wz))
	for z in CELLS:
		for x in CELLS:
			var i := z * (CELLS + 1) + x
			for index in [i, i + 1, i + CELLS + 1, i + 1, i + CELLS + 2, i + CELLS + 1]:
				surface.add_index(index)
	surface.generate_normals()
	var mesh := surface.commit()

	var body := StaticBody3D.new()
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	visual.material_override = _material
	body.add_child(visual)
	var collision := CollisionShape3D.new()
	collision.shape = mesh.create_trimesh_shape()
	body.add_child(collision)
	add_child(body)
	return body
