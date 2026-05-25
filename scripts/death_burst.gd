extends Node2D

@export var grow_speed: float = 1.8
@export var fade_speed: float = 3.2

@onready var flash: Polygon2D = $Flash

func _physics_process(delta: float) -> void:
	scale += Vector2.ONE * grow_speed * delta
	modulate.a = max(modulate.a - fade_speed * delta, 0.0)
	if modulate.a <= 0.0:
		queue_free()

func setup_style(color: Color, initial_scale: float = 1.0, growth: float = 1.8) -> void:
	scale = Vector2.ONE * initial_scale
	grow_speed = growth
	if is_node_ready():
		flash.color = color
