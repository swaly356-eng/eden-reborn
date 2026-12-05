extends Node3D
## Starting habitat. Being near it refills oxygen. The beacon helps find home.

const Parts := preload("res://world/parts.gd")
const RADIUS := 8.0

func _ready() -> void:
	var hull := Parts.material(Color(0.82, 0.84, 0.86), 0.3)
	var dark := Parts.material(Color(0.2, 0.22, 0.27), 0.6)
	var orange := Parts.material(Color(0.95, 0.45, 0.1))
	var window := Parts.material(Color(0.35, 0.85, 1.0), 0.0, 0.9)
	var panel := Parts.material(Color(0.06, 0.12, 0.32), 0.7)
	var center := Vector3(0, 0, -2.5)

	# Deck, drum, trim rings and domed roof.
	Parts.add(self, Parts.cylinder(3.1, 0.7, 20), center + Vector3(0, 0.05, 0), dark)
	Parts.add(self, Parts.cylinder(2.6, 1.9, 20), center + Vector3(0, 1.3, 0), hull)
	Parts.add(self, Parts.cylinder(2.68, 0.16, 20), center + Vector3(0, 0.65, 0), orange)
	Parts.add(self, Parts.cylinder(2.68, 0.16, 20), center + Vector3(0, 2.25, 0), dark)
	var dome := SphereMesh.new()
	dome.radius = 2.55
	dome.height = 1.5
	dome.is_hemisphere = true
	dome.radial_segments = 20
	dome.rings = 6
	Parts.add(self, dome, center + Vector3(0, 2.3, 0), hull)
	Parts.add(self, Parts.cylinder(0.6, 0.25), center + Vector3(0, 3.8, 0), dark)

	# Windows around the drum, leaving the front for the airlock.
	for angle in [-130.0, -80.0, -42.0, 42.0, 80.0, 130.0, 180.0]:
		var direction := Vector3(sin(deg_to_rad(angle)), 0, cos(deg_to_rad(angle)))
		Parts.add(self, Parts.box(Vector3(0.7, 0.5, 0.12)), center + direction * 2.6 + Vector3(0, 1.55, 0), window, Vector3(0, angle, 0))

	# Airlock with frame, door and light.
	Parts.add(self, Parts.box(Vector3(1.7, 1.9, 1.3)), center + Vector3(0, 1.15, 2.8), hull)
	Parts.add(self, Parts.box(Vector3(1.25, 1.65, 0.1)), center + Vector3(0, 1.05, 3.47), dark)
	Parts.add(self, Parts.box(Vector3(0.9, 1.45, 0.08)), center + Vector3(0, 0.98, 3.53), orange)
	Parts.add(self, Parts.box(Vector3(0.4, 0.2, 0.06)), center + Vector3(0, 1.3, 3.59), window)
	Parts.add(self, Parts.box(Vector3(0.8, 0.1, 0.1)), center + Vector3(0, 1.98, 3.5), window)

	# Oxygen tanks and a solar panel.
	for z in [-0.7, 0.2]:
		Parts.add(self, Parts.cylinder(0.38, 1.7), center + Vector3(-3.0, 1.15, z), orange)
		Parts.add(self, Parts.cylinder(0.22, 0.2, 10), center + Vector3(-3.0, 2.1, z), dark)
	Parts.add(self, Parts.cylinder(0.08, 1.8, 8), center + Vector3(4.3, 0.8, 0), dark)
	Parts.add(self, Parts.box(Vector3(2.4, 0.08, 1.5)), center + Vector3(4.3, 1.75, 0), panel, Vector3(32, -20, 0))

	# Beacon mast.
	Parts.add(self, Parts.cylinder(0.05, 9.0, 6), center + Vector3(0, 8.3, 0), dark)
	var light := Parts.material(Color(0.2, 0.9, 1.0), 0.0, 2.0)
	for height in [8.0, 10.5, 13.0]:
		Parts.add(self, Parts.cylinder(0.2, 0.35, 8), center + Vector3(0, height, 0), light)

func contains(point: Vector3) -> bool:
	return Vector2(point.x - position.x, point.z - position.z).length() <= RADIUS
