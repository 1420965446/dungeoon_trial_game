extends Panel

signal resume_requested

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return

	var is_repeat: bool = event is InputEventKey and event.echo
	if event.is_action_pressed("pause") and not is_repeat:
		resume_requested.emit()
		get_viewport().set_input_as_handled()
