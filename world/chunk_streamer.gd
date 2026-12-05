extends Node3D
## Loads terrain chunks around the target and frees distant ones.

const Scenery := preload("res://world/scenery.gd")
const Pickup := preload("res://world/pickup.gd")

const CHUNK_SIZE := 64.0
const CELLS := 32
const RADIUS := 2

var target: Node3D
var collected: Dictionary = {}
var _chunks: Dictionary = {}
var _noise := FastNoiseLite.new()
var _material := StandardMaterial3D.new()
var _hills := FastNoiseLite.new()
var _tint := FastNoiseLite.new()
var _scenery := Scenery.new()

func _init() -> void:
	_noise.seed = 2026
	_noise.frequency = 0.012
	_hills.seed = 77
	_hills.frequency = 0.006
	_hills.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	_tint.seed = 5
	_tint.frequency = 0.035
	var grain_noise := FastNoiseLite.new()
	grain_noise.frequency = 0.08
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.78, 0.78, 0.78))
	ramp.set_color(1, Color(1.08, 1.08, 1.08))
	var grain := NoiseTexture2D.new()
	grain.noise = grain_noise
	grain.seamless = true
	grain.color_ramp = ramp
	_material.albedo_texture = grain
	_material.uv1_triplanar = true
	_material.uv1_world_triplanar = true
	_material.uv1_scale = Vector3.ONE * 0.12
	_material.vertex_color_use_as_albedo = true
	_material.roughness = 1.0

## Gentle dunes near the base, rising into ridges farther away.
func height_at(x: float, z: float) -> float:
	var distance := Vector2(x, z).length()
	var ridge := maxf(_hills.get_noise_2d(x, z), 0.0)
	var mountains := ridge * ridge * 30.0 * smoothstep(40.0, 130.0, distance)
	return _noise.get_noise_2d(x, z) * 6.0 + mountains

func _ground_color(x: float, y: float, z: float) -> Color:
	var patch := clampf(_tint.get_noise_2d(x, z) * 1.6 + 0.5, 0.0, 1.0)
	var color := Color(0.52, 0.27, 0.17).lerp(Color(0.76, 0.49, 0.28), patch)
	return color.lerp(Color(0.34, 0.19, 0.19), smoothstep(4.0, 13.0, y))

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
			var wy := height_at(wx, wz)
			surface.set_color(_ground_color(wx, wy, wz))
			surface.add_vertex(Vector3(wx, wy, wz))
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
	_scenery.scatter(body, self, key, origin, CHUNK_SIZE)
	_add_pickups(body, key, origin)
	add_child(body)
	return body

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
