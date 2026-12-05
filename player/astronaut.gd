extends CharacterBody3D
## First-person astronaut: the camera is the helmet view.

const SPEED := 6.0
const ACCELERATION := 30.0
const GRAVITY := 12.0
const EYE_HEIGHT := 1.65
const LOOK_SPEED := 0.0042
const LOOK_SMOOTHING := 25.0

var controls: Control
var _camera := Camera3D.new()
var _target_yaw := 0.0
var _target_pitch := 0.0

func _ready() -> void:
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.4
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)
	floor_snap_length = 0.5

	# The camera follows on its own so terrain bumps can be smoothed out.
	_camera.top_level = true
	_camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_camera.fov = 70.0
	_camera.far = 200.0
	add_child(_camera)
	_camera.global_position = global_position + Vector3.UP * EYE_HEIGHT
	_camera.make_current()

# Looking runs every rendered frame so it stays smooth.
func _process(delta: float) -> void:
	var look: Vector2 = controls.take_look()
	_target_yaw -= look.x * LOOK_SPEED
	_target_pitch = clampf(_target_pitch - look.y * LOOK_SPEED, -1.3, 1.3)
	var weight := 1.0 - exp(-LOOK_SMOOTHING * delta)
	_camera.rotation.y = lerp_angle(_camera.rotation.y, _target_yaw, weight)
	_camera.rotation.x = lerpf(_camera.rotation.x, _target_pitch, weight)
	_follow(delta)

func _follow(delta: float) -> void:
	var eye := get_global_transform_interpolated().origin + Vector3.UP * EYE_HEIGHT
	var height := _camera.global_position.y
	if absf(eye.y - height) > 2.0:
		height = eye.y
	else:
		height = lerpf(height, eye.y, 1.0 - exp(-10.0 * delta))
	_camera.global_position = Vector3(eye.x, height, eye.z)

func _physics_process(delta: float) -> void:
	var stick: Vector2 = controls.move
	var wanted := Basis(Vector3.UP, _camera.rotation.y) * Vector3(stick.x, 0, stick.y) * SPEED
	velocity.x = move_toward(velocity.x, wanted.x, ACCELERATION * delta)
	velocity.z = move_toward(velocity.z, wanted.z, ACCELERATION * delta)
	velocity.y -= GRAVITY * delta
	move_and_slide()
