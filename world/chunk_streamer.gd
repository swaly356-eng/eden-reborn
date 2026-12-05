extends Node3D
## Loads terrain chunks around the target and frees distant ones.

const Pickup := preload("res://world/pickup.gd")

const CHUNK_SIZE := 64.0
const CELLS := 32
const RADIUS := 2

var target: Node3D
var collected: Dictionary = {}
var _chunks: Dictionary = {}
var _noise := FastNoiseLite.new()
var _material := StandardMaterial3D.new()
var _rock_material := StandardMaterial3D.new()
var _rock_mesh := SphereMesh.new()

func _init() -> void:
	_noise.seed = 2026
	_noise.frequency = 0.012
	_material.albedo_color = Color(0.66, 0.4, 0.24)
	_material.roughness = 1.0
	_rock_material.albedo_color = Color(0.36, 0.2, 0.14)
	_rock_material.roughness = 1.0
	_rock_mesh.radius = 1.0
	_rock_mesh.height = 1.4
	_rock_mesh.radial_segments = 7
	_rock_mesh.rings = 3

func height_at(x: float, z: float) -> float:
	return _noise.get_noise_2d(x, z) * 7.0

func _process(_delta: float) -> void:
	if target:
		update_chunks(target.position, 1)

## budget limits how many chunks are built per call, to avoid frame hitches.
func update_chunks(center: Vector3, budget := 100) -> void:
	var here := Vector2i(floori(center.x / CHUNK_SIZE), floori(center.z / CHUNK_SIZE))
	for x in range(here.x - RADIUS, here.x + RADIUS + 1):
		for z in range(here.y - RADIUS, here.y + RADIUS + 1):
			var key := Vector2i(x, z)
			if budget > 0 and not _chunks.has(key):
				budget -= 1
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
	_add_rocks(body, key, origin)
	_add_pickups(body, key, origin)
	add_child(body)
	return body

## Rocks give a sense of motion. The same chunk always gets the same rocks.
func _add_rocks(parent: Node3D, key: Vector2i, origin: Vector2) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = hash(key)
	for i in 12:
		var x := origin.x + random.randf() * CHUNK_SIZE
		var z := origin.y + random.randf() * CHUNK_SIZE
		var size := random.randf_range(0.2, 1.1)
		var rock := MeshInstance3D.new()
		rock.mesh = _rock_mesh
		rock.material_override = _rock_material
		rock.position = Vector3(x, height_at(x, z) + size * 0.2, z)
		rock.scale = Vector3.ONE * size
		rock.rotation.y = random.randf() * TAU
		parent.add_child(rock)

## Two supplies per chunk, plus two beside the start. Collected ones stay gone.
func _add_pickups(parent: Node3D, key: Vector2i, origin: Vector2) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = hash(key) + 1
	var spots: Array[Vector2] = []
	for i in 2:
		spots.append(origin + Vector2(random.randf(), random.randf()) * CHUNK_SIZE)
	if key == Vector2i.ZERO:
		spots.append(Vector2(6, 4))
		spots.append(Vector2(9, 4))
	for i in spots.size():
		var id := "%d,%d,%d" % [key.x, key.y, i]
		if collected.has(id):
			continue
		var pickup := Pickup.new()
		pickup.id = id
		pickup.kind = "water" if i % 2 == 0 else "food"
		pickup.position = Vector3(spots[i].x, height_at(spots[i].x, spots[i].y) + 0.45, spots[i].y)
		parent.add_child(pickup)
