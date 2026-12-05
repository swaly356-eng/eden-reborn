extends RefCounted
## Builds the shared rock and crystal meshes and scatters them per chunk.

var rocks: Array[ArrayMesh] = []
var crystal: CylinderMesh
var _rock_material := StandardMaterial3D.new()
var _crystal_material := StandardMaterial3D.new()

func _init() -> void:
	_rock_material.albedo_color = Color(0.40, 0.22, 0.17)
	_rock_material.roughness = 0.95
	for i in 3:
		rocks.append(_make_rock(100 + i))
	_crystal_material.albedo_color = Color(0.35, 0.85, 0.9)
	_crystal_material.roughness = 0.2
	_crystal_material.emission_enabled = true
	_crystal_material.emission = Color(0.1, 0.45, 0.55)
	crystal = CylinderMesh.new()
	crystal.top_radius = 0.0
	crystal.bottom_radius = 0.25
	crystal.height = 1.4
	crystal.radial_segments = 5
	crystal.rings = 1
	crystal.material = _crystal_material

## A sphere pushed in and out by noise, with flat faces for a sharp stone look.
func _make_rock(noise_seed: int) -> ArrayMesh:
	var noise := FastNoiseLite.new()
	noise.seed = noise_seed
	noise.frequency = 0.9
	var sphere := SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	sphere.radial_segments = 8
	sphere.rings = 5
	var arrays := sphere.get_mesh_arrays()
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	for index in indices:
		var point := points[index]
		surface.add_vertex(point * (1.0 + noise.get_noise_3dv(point) * 0.7))
	surface.generate_normals()
	surface.set_material(_rock_material)
	return surface.commit()

func scatter(parent: Node3D, world: Node3D, key: Vector2i, origin: Vector2, size: float) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = hash(key)
	# Pebbles and boulders, drawn in batches to stay fast on mobile.
	for mesh in rocks:
		var small: Array[Transform3D] = []
		for i in 14:
			var at := origin + Vector2(random.randf(), random.randf()) * size
			var scale := random.randf_range(0.08, 0.3) if i > 2 else random.randf_range(0.5, 1.4)
			small.append(_place(world, random, at, Vector3(scale, scale * 0.65, scale), scale * 0.1))
		_batch(parent, mesh, small)
	# Crystal clusters.
	var shards: Array[Transform3D] = []
	for cluster in 2:
		var middle := origin + Vector2(random.randf(), random.randf()) * size
		for i in 4:
			var at := middle + Vector2(random.randf_range(-1.2, 1.2), random.randf_range(-1.2, 1.2))
			var scale := random.randf_range(0.4, 1.3)
			var shard := _place(world, random, at, Vector3.ONE * scale, scale * 0.5)
			shard.basis = Basis(Vector3(1, 0, 0), random.randf_range(-0.35, 0.35)) * shard.basis
			shards.append(shard)
	_batch(parent, crystal, shards)
	# Tall rock spires, solid, and kept away from the starting base.
	for i in 2:
		var at := origin + Vector2(random.randf(), random.randf()) * size
		var width := random.randf_range(1.2, 2.6)
		var tall := width * random.randf_range(2.0, 4.0)
		if at.length() < 30.0:
			continue
		var spire := MeshInstance3D.new()
		spire.mesh = rocks[i]
		spire.transform = _place(world, random, at, Vector3(width, tall, width), tall * 0.5)
		parent.add_child(spire)
		var collision := CollisionShape3D.new()
		var shape := CylinderShape3D.new()
		shape.radius = width * 0.8
		shape.height = tall * 1.6
		collision.shape = shape
		collision.position = spire.position
		parent.add_child(collision)

func _place(world: Node3D, random: RandomNumberGenerator, at: Vector2, scale: Vector3, lift: float) -> Transform3D:
	var basis := Basis(Vector3.UP, random.randf() * TAU) * Basis.from_scale(scale)
	return Transform3D(basis, Vector3(at.x, world.height_at(at.x, at.y) + lift, at.y))

func _batch(parent: Node3D, mesh: Mesh, transforms: Array[Transform3D]) -> void:
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = transforms.size()
	for i in transforms.size():
		multi.set_instance_transform(i, transforms[i])
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = multi
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)
