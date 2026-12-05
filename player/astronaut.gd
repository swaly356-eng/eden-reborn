extends CharacterBody3D
## Third-person astronaut built from simple shapes (placeholder art).

const SPEED := 6.0
const GRAVITY := 12.0

var controls: Control
var _model := Node3D.new()
var _pivot := Node3D.new()
var _yaw := 0.0
var _pitch := -0.3

func _ready() -> void:
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.4
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)

	var suit := Color(0.92, 0.92, 0.95)
	var body := CapsuleMesh.new()
	body.radius = 0.35
	body.height = 1.2
	_part(body, Vector3(0, 0.85, 0), suit)
	var helmet := SphereMesh.new()
	helmet.radius = 0.3
	helmet.height = 0.6
	_part(helmet, Vector3(0, 1.6, 0), suit)
	var visor := BoxMesh.new()
	visor.size = Vector3(0.34, 0.2, 0.1)
	_part(visor, Vector3(0, 1.62, -0.27), Color(0.1, 0.45, 0.8))
	var pack := BoxMesh.new()
	pack.size = Vector3(0.5, 0.65, 0.25)
	_part(pack, Vector3(0, 1.0, 0.4), Color(0.95, 0.5, 0.15))
	var leg := CylinderMesh.new()
	leg.top_radius = 0.13
	leg.bottom_radius = 0.13
	leg.height = 0.5
	_part(leg, Vector3(-0.17, 0.25, 0), suit)
	_part(leg, Vector3(0.17, 0.25, 0), suit)
	add_child(_model)

	_pivot.position.y = 1.6
	add_child(_pivot)
	var arm := SpringArm3D.new()
	arm.spring_length = 5.0
	arm.margin = 0.2
	arm.add_excluded_object(get_rid())
	_pivot.add_child(arm)
	var camera := Camera3D.new()
	camera.far = 200.0
	arm.add_child(camera)
	camera.make_current()

func _part(mesh: Mesh, at: Vector3, color: Color) -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.6
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	_model.add_child(instance)

func _physics_process(delta: float) -> void:
	var look: Vector2 = controls.take_look()
	_yaw -= look.x * 0.005
	_pitch = clampf(_pitch - look.y * 0.004, -1.1, 0.35)
	_pivot.rotation = Vector3(_pitch, _yaw, 0)

	var stick: Vector2 = controls.move
	var direction := Basis(Vector3.UP, _yaw) * Vector3(stick.x, 0, stick.y)
	velocity.x = direction.x * SPEED
	velocity.z = direction.z * SPEED
	velocity.y -= GRAVITY * delta
	if direction.length() > 0.1:
		_model.rotation.y = lerp_angle(_model.rotation.y, atan2(-direction.x, -direction.z), 10.0 * delta)
	move_and_slide()
