extends Control
## Left half: floating joystick. Right half: drag to look.

const STICK_RADIUS := 110.0
const MAX_LOOK_STEP := 180.0

var move := Vector2.ZERO
var _look := Vector2.ZERO
var _move_finger := -1
var _look_finger := -1
var _origin := Vector2.ZERO
var _knob := Vector2.ZERO
var _look_last := Vector2.ZERO

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func take_look() -> Vector2:
	var value := _look
	_look = Vector2.ZERO
	return value

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			# The newest touch on a side takes over, so a lost release cannot lock it.
			if event.index == _move_finger:
				_release_move()
			if event.index == _look_finger:
				_look_finger = -1
			if event.position.x < size.x * 0.5:
				_move_finger = event.index
				_origin = event.position
				_knob = event.position
				move = Vector2.ZERO
			else:
				_look_finger = event.index
				_look_last = event.position
		elif event.index == _move_finger:
			_release_move()
		elif event.index == _look_finger:
			_look_finger = -1
		queue_redraw()
	elif event is InputEventScreenDrag:
		if event.index == _move_finger:
			var offset: Vector2 = (event.position - _origin).limit_length(STICK_RADIUS)
			_knob = _origin + offset
			move = offset / STICK_RADIUS
			queue_redraw()
		elif event.index == _look_finger:
			# Measure from our own last position and drop impossible jumps, which
			# can appear when browsers mix up two fingers.
			var step: Vector2 = event.position - _look_last
			_look_last = event.position
			if step.length() <= MAX_LOOK_STEP:
				_look += step

func _release_move() -> void:
	_move_finger = -1
	move = Vector2.ZERO

## Releases can be lost when the app is interrupted, so drop all fingers then.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_release_move()
		_look_finger = -1
		queue_redraw()

func _draw() -> void:
	if _move_finger != -1:
		draw_circle(_origin, STICK_RADIUS, Color(1, 1, 1, 0.15))
		draw_circle(_knob, 45.0, Color(1, 1, 1, 0.5))
