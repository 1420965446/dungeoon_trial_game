extends Area2D

const DAMAGE_TEXT_SCENE := preload("res://scenes/ui/DamageText.tscn")
const CANCEL_FEEDBACK_COOLDOWN := 0.18

@export var speed: float = 520.0

static var last_cancel_feedback_msec: int = -100000

var direction: Vector2 = Vector2.RIGHT
var damage: int = 1
@onready var body: Polygon2D = $Body

func _ready() -> void:
	add_to_group("player_projectiles")
	z_index = 12
	if body != null:
		body.color = Color(1.0, 0.960784, 0.65098, 1.0)
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	$VisibleOnScreenNotifier2D.screen_exited.connect(queue_free)

func _physics_process(delta: float) -> void:
	position += direction * speed * delta

func setup(target_direction: Vector2, initial_damage: int = 1, speed_scale: float = 1.0) -> void:
	direction = target_direction.normalized()
	damage = initial_damage
	speed *= speed_scale
	rotation = direction.angle()
	if body != null:
		body.scale = Vector2.ONE * clampf(0.92 + float(damage) * 0.08, 1.0, 1.34)

func _on_body_entered(_body: Node2D) -> void:
	if _body.is_in_group("enemies") and _body.has_method("take_damage"):
		_body.take_damage(damage)
		queue_free()

func _on_area_entered(_area: Area2D) -> void:
	if _area.is_in_group("player_projectiles"):
		return
	if _area.is_in_group("enemy_projectiles"):
		show_cancel_feedback(_area.global_position)
		_area.queue_free()
	queue_free()

func show_cancel_feedback(other_position: Vector2) -> void:
	var now_msec := Time.get_ticks_msec()
	if now_msec - last_cancel_feedback_msec < int(CANCEL_FEEDBACK_COOLDOWN * 1000.0):
		return
	last_cancel_feedback_msec = now_msec
	var feedback = DAMAGE_TEXT_SCENE.instantiate()
	feedback.global_position = (global_position + other_position) * 0.5
	get_tree().current_scene.add_child(feedback)
	if feedback.has_method("setup_text"):
		feedback.setup_text("抵消", Color(0.741176, 0.909804, 1.0, 1.0))
