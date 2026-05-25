extends Node2D

@export var rise_speed: float = 45.0
@export var lifetime: float = 0.55

var elapsed: float = 0.0
var amount_value: int = 1
var text_color: Color = Color(1, 0.890196, 0.470588, 1)
var display_text: String = ""

@onready var label: Label = $Label

func _ready() -> void:
	if label == null or not is_instance_valid(label):
		return
	label.text = get_display_value()
	label.add_theme_color_override("font_color", text_color)

func _physics_process(delta: float) -> void:
	elapsed += delta
	position.y -= rise_speed * delta
	modulate.a = max(1.0 - (elapsed / lifetime), 0.0)
	if elapsed >= lifetime:
		queue_free()

func setup(amount: int) -> void:
	amount_value = amount
	display_text = ""
	if is_node_ready() and label != null and is_instance_valid(label):
		label.text = get_display_value()

func setup_style(amount: int, color: Color) -> void:
	amount_value = amount
	display_text = ""
	text_color = color
	if is_node_ready() and label != null and is_instance_valid(label):
		label.text = get_display_value()
		label.add_theme_color_override("font_color", text_color)

func setup_text(text: String, color: Color) -> void:
	display_text = text
	text_color = color
	if is_node_ready() and label != null and is_instance_valid(label):
		label.text = get_display_value()
		label.add_theme_color_override("font_color", text_color)

func get_display_value() -> String:
	if display_text.is_empty():
		return str(amount_value)
	return display_text
