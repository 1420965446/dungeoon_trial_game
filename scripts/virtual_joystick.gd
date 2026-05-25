extends Control

signal vector_changed(input_vector: Vector2)

const BASE_RADIUS := 64.0
const KNOB_RADIUS := 24.0
const MAX_DRAG_DISTANCE := 52.0
const DEADZONE := 0.18

var active_pointer_id: int = -1
var using_mouse_pointer: bool = false
var knob_offset: Vector2 = Vector2.ZERO
var output_vector: Vector2 = Vector2.ZERO

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE
	queue_redraw()

func _input(event: InputEvent) -> void:
	if not visible:
		return
	handle_pointer_event(event)

func _gui_input(event: InputEvent) -> void:
	handle_pointer_event(event)

func handle_pointer_event(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var screen_touch := event as InputEventScreenTouch
		var local_position := viewport_to_local(screen_touch.position)
		if screen_touch.pressed:
			if active_pointer_id == -1 and Rect2(Vector2.ZERO, size).has_point(local_position):
				active_pointer_id = screen_touch.index
				using_mouse_pointer = false
				update_from_local_position(local_position)
				accept_event()
			return
		if not using_mouse_pointer and screen_touch.index == active_pointer_id:
			reset_joystick()
			accept_event()
		return

	if event is InputEventScreenDrag:
		var screen_drag := event as InputEventScreenDrag
		if not using_mouse_pointer and screen_drag.index == active_pointer_id:
			update_from_local_position(viewport_to_local(screen_drag.position))
			accept_event()
		return

	if event is InputEventMouseButton:
		var mouse_button := event as InputEventMouseButton
		if mouse_button.button_index != MOUSE_BUTTON_LEFT:
			return
		var local_position := viewport_to_local(mouse_button.position)
		if mouse_button.pressed:
			if active_pointer_id == -1 and Rect2(Vector2.ZERO, size).has_point(local_position):
				active_pointer_id = 0
				using_mouse_pointer = true
				update_from_local_position(local_position)
				accept_event()
			return
		if using_mouse_pointer and active_pointer_id == 0:
			reset_joystick()
			accept_event()
		return

	if event is InputEventMouseMotion and using_mouse_pointer and active_pointer_id == 0:
		var mouse_motion := event as InputEventMouseMotion
		update_from_local_position(viewport_to_local(mouse_motion.position))
		accept_event()

func viewport_to_local(viewport_position: Vector2) -> Vector2:
	return get_global_transform_with_canvas().affine_inverse() * viewport_position

func update_from_local_position(local_position: Vector2) -> void:
	var center := size / 2.0
	var delta := local_position - center
	if delta.length() > MAX_DRAG_DISTANCE:
		delta = delta.normalized() * MAX_DRAG_DISTANCE
	knob_offset = delta
	output_vector = compute_output_vector(delta / MAX_DRAG_DISTANCE)
	vector_changed.emit(output_vector)
	queue_redraw()

func compute_output_vector(raw_vector: Vector2) -> Vector2:
	var strength := raw_vector.length()
	if strength <= DEADZONE:
		return Vector2.ZERO
	var normalized_strength := (strength - DEADZONE) / (1.0 - DEADZONE)
	return raw_vector.normalized() * clamp(normalized_strength, 0.0, 1.0)

func reset_joystick() -> void:
	active_pointer_id = -1
	using_mouse_pointer = false
	knob_offset = Vector2.ZERO
	output_vector = Vector2.ZERO
	vector_changed.emit(Vector2.ZERO)
	queue_redraw()

func _draw() -> void:
	var center := size / 2.0
	draw_circle(center, BASE_RADIUS + 10.0, Color(0.031373, 0.047059, 0.082353, 0.24))
	draw_circle(center, BASE_RADIUS, Color(0.078431, 0.117647, 0.192157, 0.62))
	draw_circle(center, BASE_RADIUS - 8.0, Color(0.12549, 0.176471, 0.27451, 0.42))
	draw_circle(center, 18.0, Color(0.584314, 0.831373, 0.984314, 0.12))
	draw_circle(center + knob_offset + Vector2(0.0, 4.0), KNOB_RADIUS + 2.0, Color(0.019608, 0.027451, 0.05098, 0.24))
	draw_circle(center + knob_offset, KNOB_RADIUS + 4.0, Color(0.352941, 0.666667, 0.92549, 0.92))
	draw_circle(center + knob_offset, KNOB_RADIUS - 5.0, Color(0.92549, 0.964706, 1.0, 0.92))
