extends Node3D
## Composition root: creates the systems and connects them.

const Astronaut := preload("res://player/astronaut.gd")
const ChunkStreamer := preload("res://world/chunk_streamer.gd")
const TouchControls := preload("res://input/touch_controls.gd")
const Survival := preload("res://survival/survival.gd")
const SurvivalGame := preload("res://survival/survival_game.gd")
const Base := preload("res://world/base.gd")
const Hud := preload("res://ui/hud.gd")

func _ready() -> void:
	_build_sky_and_sun()
	get_viewport().scaling_3d_scale = 0.65
	var world := ChunkStreamer.new()
	add_child(world)

	var layer := CanvasLayer.new()
	add_child(layer)
	var controls := TouchControls.new()
	layer.add_child(controls)

	var player := Astronaut.new()
	player.controls = controls
	player.position = Vector3(0, world.height_at(0, 0) + 2.0, 0)
	world.target = player
	world.update_chunks(player.position)
	add_child(player)

	var title := Label.new()
	title.text = "EDEN REBORN - Build 6: Models and speed\nLeft: move   Right: look"
	title.position = Vector2(32, 24)
	layer.add_child(title)
	title.position = Vector2(28, 16)

	var base := Base.new()
	base.position = Vector3(0, world.height_at(0, -6), -6)
	add_child(base)

	var survival := Survival.new()
	add_child(survival)
	var hud := Hud.new()
	hud.survival = survival
	layer.add_child(hud)

	var game := SurvivalGame.new()
	game.player = player
	game.base = base
	game.world = world
	game.survival = survival
	game.hud = hud
	game.spawn = player.position
	add_child(game)

func _build_sky_and_sun() -> void:
	var sky_material := ShaderMaterial.new()
	sky_material.shader = preload("res://world/sky.gdshader")
	var sky := Sky.new()
	sky.sky_material = sky_material

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.42, 0.55)
	env.ambient_light_energy = 0.7
	env.fog_enabled = true
	env.fog_light_color = Color(0.82, 0.52, 0.40)
	env.fog_density = 0.007
	env.fog_sky_affect = 0.0
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-28, 40, 0)
	sun.light_color = Color(1.0, 0.84, 0.66)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 30.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	add_child(sun)
