extends Node
## Connects the player, base, pickups, survival values and HUD.

const REACH := 3.0

var player: CharacterBody3D
var base: Node3D
var world: Node3D
var survival: Node
var hud: Control
var spawn := Vector3.ZERO
var _nearest: Node3D

func _ready() -> void:
	hud.collect_pressed.connect(collect)
	survival.died.connect(_respawn)

func _process(_delta: float) -> void:
	survival.at_base = base.contains(player.position)
	hud.base_distance = Vector2(player.position.x - base.position.x, player.position.z - base.position.z).length()
	_nearest = null
	var best := REACH
	for pickup: Node3D in get_tree().get_nodes_in_group("pickup"):
		var distance := Vector2(pickup.global_position.x - player.position.x, pickup.global_position.z - player.position.z).length()
		if distance < best and not pickup.is_queued_for_deletion():
			best = distance
			_nearest = pickup
	hud.collect_kind = _nearest.kind if _nearest else ""

func collect() -> void:
	if not is_instance_valid(_nearest) or _nearest.is_queued_for_deletion():
		return
	survival.consume(_nearest.kind)
	world.collected[_nearest.id] = true
	hud.show_message("+ " + _nearest.kind.capitalize())
	_nearest.queue_free()
	_nearest = null

func _respawn() -> void:
	player.position = spawn
	player.reset_physics_interpolation()
	player.velocity = Vector3.ZERO
	hud.show_message("You collapsed. Rescued to base.")
