extends Node3D
## Starting shelter. Being near it refills oxygen. The beacon helps find home.

const RADIUS := 8.0

func _ready() -> void:
	var dome := SphereMesh.new()
	dome.radius = 2.5
	dome.height = 2.5
	dome.is_hemisphere = true
	_part(dome, Vector3(0, 0, -2), Color(0.85, 0.88, 0.92), false)
	var door := BoxMesh.new()
	door.size = Vector3(1.0, 1.6, 0.3)
	_part(door, Vector3(0, 0.8, 0.45), Color(0.15, 0.4, 0.7), false)
	var beacon := CylinderMesh.new()
	beacon.top_radius = 0.12
	beacon.bottom_radius = 0.12
	beacon.height = 14.0
	_part(beacon, Vector3(3.5, 7.0, -2), Color(0.2, 0.9, 1.0), true)

func contains(point: Vector3) -> bool:
	return Vector2(point.x - position.x, point.z - position.z).length() <= RADIUS

func _part(mesh: Mesh, at: Vector3, color: Color, glowing: bool) -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	if glowing:
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	add_child(instance)
