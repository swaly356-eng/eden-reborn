extends MeshInstance3D
## A water canister (blue) or food pack (green) lying on the ground.

var kind := "water"
var id := ""

func _ready() -> void:
	add_to_group("pickup")
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if kind == "water":
		var can := CylinderMesh.new()
		can.top_radius = 0.25
		can.bottom_radius = 0.25
		can.height = 0.8
		mesh = can
		material.albedo_color = Color(0.15, 0.6, 1.0)
	else:
		var box := BoxMesh.new()
		box.size = Vector3(0.65, 0.45, 0.65)
		mesh = box
		material.albedo_color = Color(0.35, 0.85, 0.3)
	material_override = material
