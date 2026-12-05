extends Node
## Survival values (0-100). Drains over time; empty supplies damage health.

signal died

const OXYGEN_DRAIN := 100.0 / 100.0
const WATER_DRAIN := 100.0 / 300.0
const FOOD_DRAIN := 100.0 / 450.0
const OXYGEN_REFILL := 25.0
const DAMAGE := 4.0
const REGEN := 2.0

var oxygen := 100.0
var water := 100.0
var food := 100.0
var health := 100.0
var at_base := false

func _process(delta: float) -> void:
	tick(delta)

func tick(delta: float) -> void:
	var change := OXYGEN_REFILL if at_base else -OXYGEN_DRAIN
	oxygen = clampf(oxygen + change * delta, 0.0, 100.0)
	water = maxf(water - WATER_DRAIN * delta, 0.0)
	food = maxf(food - FOOD_DRAIN * delta, 0.0)
	if oxygen <= 0.0 or water <= 0.0 or food <= 0.0:
		health = maxf(health - DAMAGE * delta, 0.0)
	elif minf(oxygen, minf(water, food)) > 25.0:
		health = minf(health + REGEN * delta, 100.0)
	if health <= 0.0:
		reset()
		died.emit()

func consume(kind: String) -> void:
	if kind == "water":
		water = minf(water + 40.0, 100.0)
	elif kind == "food":
		food = minf(food + 35.0, 100.0)

func reset() -> void:
	oxygen = 100.0
	water = 100.0
	food = 100.0
	health = 100.0
