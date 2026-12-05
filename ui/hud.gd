extends Control
## English HUD: survival bars, base distance, messages and the Collect button.

signal collect_pressed

const BUTTON_SIZE := Vector2(230, 90)
const BARS := [
	["Oxygen", "oxygen", Color(0.3, 0.85, 1.0)],
	["Water", "water", Color(0.2, 0.5, 1.0)],
	["Food", "food", Color(0.4, 0.8, 0.25)],
	["Health", "health", Color(0.95, 0.25, 0.25)],
]

var survival: Node
var base_distance := 0.0
var collect_kind := ""
var _message := ""
var _message_time := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func show_message(text: String) -> void:
	_message = text
	_message_time = 3.0

func button_rect() -> Rect2:
	return Rect2(Vector2(size.x - BUTTON_SIZE.x - 60, size.y - BUTTON_SIZE.y - 90), BUTTON_SIZE)

func _process(delta: float) -> void:
	_message_time = maxf(_message_time - delta, 0.0)
	queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed and collect_kind != "":
		if button_rect().has_point(event.position):
			collect_pressed.emit()
			get_viewport().set_input_as_handled()

func _draw() -> void:
	var font := ThemeDB.fallback_font
	var y := 90.0
	for bar in BARS:
		var value: float = survival.get(bar[1])
		draw_rect(Rect2(28, y, 300, 28), Color(0, 0, 0, 0.45))
		draw_rect(Rect2(28, y, 3.0 * value, 28), bar[2])
		draw_string(font, Vector2(38, y + 21), "%s %d" % [bar[0], ceili(value)], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)
		y += 38.0
	draw_string(font, Vector2(size.x - 150, 40), "FPS %d" % Engine.get_frames_per_second(), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color.WHITE)
	var home := "At base - refilling oxygen" if survival.at_base else "Base: %d m" % roundi(base_distance)
	draw_string(font, Vector2(28, y + 24), home, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color.WHITE)
	if collect_kind != "":
		var rect := button_rect()
		draw_rect(rect, Color(0, 0, 0, 0.6))
		draw_string(font, rect.position + Vector2(0, 55), "Collect " + collect_kind, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 28, Color.WHITE)
	if _message_time > 0.0:
		draw_string(font, Vector2(0, size.y * 0.25), _message, HORIZONTAL_ALIGNMENT_CENTER, size.x, 36, Color.WHITE)
