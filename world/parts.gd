extends RefCounted
## Small helpers to build models from simple meshes, sharing materials.

static var _materials: Dictionary = {}

static func material(color: Color, metal := 0.0, glow := 0.0) -> StandardMaterial3D:
	var key := "%s %s %s" % [color, metal, glow]
	if not _materials.has(key):
		var made := StandardMaterial3D.new()
		made.albedo_color = color
		made.metallic = metal
		made.roughness = 0.45
		if glow > 0.0:
			made.emission_enabled = true
			made.emission = color
			made.emission_energy_multiplier = glow
		_materials[key] = made
	return _materials[key]

static func add(parent: Node3D, mesh: Mesh, at: Vector3, mat: Material, turn := Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = mat
	instance.position = at
	instance.rotation_degrees = turn
	parent.add_child(instance)
	return instance

static func box(size: Vector3) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = size
	return mesh

static func cylinder(radius: float, height: float, sides := 14, top := -1.0) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = radius
	mesh.top_radius = radius if top < 0.0 else top
	mesh.height = height
	mesh.radial_segments = sides
	mesh.rings = 1
	return mesh
