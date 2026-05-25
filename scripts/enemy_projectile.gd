extends Area2D

@export var speed: float = 280.0

var direction: Vector2 = Vector2.LEFT
var damage: int = 1
var source_tag: String = ""
var source_detail: String = ""
@onready var body: Polygon2D = $Body

func _ready() -> void:
	add_to_group("enemy_projectiles")
	z_index = 10
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	$VisibleOnScreenNotifier2D.screen_exited.connect(queue_free)

func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	if body != null:
		var pulse := 0.92 + absf(sin(Time.get_ticks_msec() / 90.0)) * 0.16
		body.scale = Vector2.ONE * pulse

func setup(target_direction: Vector2, initial_damage: int = 1, speed_scale: float = 1.0, initial_source_tag: String = "", initial_source_detail: String = "") -> void:
	direction = target_direction.normalized()
	damage = initial_damage
	speed *= speed_scale
	source_tag = initial_source_tag
	source_detail = initial_source_detail
	rotation = direction.angle()
	if body != null:
		body.color = get_projectile_warning_color()

func get_projectile_warning_color() -> Color:
	match source_tag:
		"boss_projectile":
			return Color(1.0, 0.705882, 0.439216, 1.0)
		"ranged_projectile":
			return Color(0.505882, 0.87451, 1.0, 1.0)
		"bomber_shrapnel", "bomber_blast":
			return Color(1.0, 0.447059, 0.270588, 1.0)
		_:
			return Color(1.0, 0.513726, 0.360784, 1.0)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(damage, source_tag, source_detail)
	queue_free()

func _on_area_entered(_area: Area2D) -> void:
	if _area.is_in_group("enemy_projectiles"):
		return
	if _area.is_in_group("player_projectiles"):
		return
	queue_free()
