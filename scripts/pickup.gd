extends Area2D

const PICKUP_STYLES := {
	"essence": {
		"label": "精华",
		"color": Color(0.454902, 0.909804, 0.964706, 1.0)
	},
	"healing": {
		"label": "治疗球",
		"color": Color(0.407843, 0.87451, 0.552941, 1.0)
	},
	"skill": {
		"label": "充能球",
		"color": Color(0.996078, 0.792157, 0.392157, 1.0)
	},
	"ward": {
		"label": "护盾球",
		"color": Color(0.560784, 0.901961, 1.0, 1.0)
	},
	"frenzy": {
		"label": "狂热球",
		"color": Color(1.0, 0.580392, 0.301961, 1.0)
	}
}

@export var bob_height: float = 6.0
@export var bob_speed: float = 3.2
@export var spin_speed: float = 2.4
@export var magnet_delay: float = 0.2
@export var magnet_radius: float = 120.0
@export var magnet_speed: float = 420.0
@export var collect_radius: float = 18.0
@export var desirable_glow_alpha: float = 0.28
@export var dormant_glow_alpha: float = 0.08
@export var desirable_scale: float = 1.08
@export var dormant_scale: float = 0.92
@export var visual_response_speed: float = 8.0

var pickup_type: String = "essence"
var amount: int = 1
var base_position: Vector2
var elapsed: float = 0.0
var style_color: Color = Color.WHITE
var current_spin_multiplier: float = 1.0

@onready var sprite: Polygon2D = $Sprite
@onready var glow: Polygon2D = $Glow

func _ready() -> void:
	add_to_group("pickups")
	base_position = position
	body_entered.connect(_on_body_entered)
	apply_style()
	update_visual_state(get_player_target(), false, 1.0)

func _physics_process(delta: float) -> void:
	elapsed += delta
	var player := get_player_target()
	var magnetizing := should_magnetize_to(player)
	update_visual_state(player, magnetizing, delta)
	if magnetizing:
		global_position = global_position.move_toward(player.global_position, magnet_speed * delta)
		base_position = position
		rotation += spin_speed * current_spin_multiplier * delta
		if global_position.distance_to(player.global_position) <= collect_radius:
			collect_to_body(player)
		return
	position.y = base_position.y + sin(elapsed * bob_speed) * bob_height
	rotation += spin_speed * current_spin_multiplier * delta

func setup(initial_pickup_type: String, initial_amount: int = 1) -> void:
	pickup_type = initial_pickup_type
	amount = initial_amount
	if is_node_ready():
		apply_style()

func apply_style() -> void:
	var style: Dictionary = PICKUP_STYLES["essence"]
	if PICKUP_STYLES.has(pickup_type):
		style = PICKUP_STYLES[pickup_type]
	style_color = style.get("color", Color.WHITE)
	sprite.color = style_color
	glow.color = Color(style_color.r, style_color.g, style_color.b, desirable_glow_alpha)

func can_auto_collect_to(player: Node2D) -> bool:
	if player == null or not is_instance_valid(player):
		return pickup_type == "essence"
	if player.has_method("should_auto_collect_pickup"):
		return bool(player.call("should_auto_collect_pickup", pickup_type))
	return true

func update_visual_state(player: Node2D, magnetizing: bool, delta: float) -> void:
	var desirable := can_auto_collect_to(player)
	var pulse: float = 0.5 + 0.5 * sin(elapsed * 6.0)
	var target_glow_alpha := dormant_glow_alpha
	var target_sprite_scale := dormant_scale
	var target_glow_scale := dormant_scale
	var target_spin_multiplier := 0.7
	if desirable:
		target_glow_alpha = lerp(desirable_glow_alpha, desirable_glow_alpha + 0.08, pulse)
		target_sprite_scale = desirable_scale
		target_glow_scale = desirable_scale + 0.08
		target_spin_multiplier = 1.05
	if magnetizing:
		target_glow_alpha += 0.08
		target_sprite_scale += 0.08
		target_glow_scale += 0.12
		target_spin_multiplier = 1.5
	var weight: float = clampf(delta * visual_response_speed, 0.0, 1.0)
	sprite.color = sprite.color.lerp(style_color, weight)
	glow.color = glow.color.lerp(Color(style_color.r, style_color.g, style_color.b, target_glow_alpha), weight)
	sprite.scale = sprite.scale.lerp(Vector2.ONE * target_sprite_scale, weight)
	glow.scale = glow.scale.lerp(Vector2.ONE * target_glow_scale, weight)
	current_spin_multiplier = lerpf(current_spin_multiplier, target_spin_multiplier, weight)

func get_player_target() -> Node2D:
	for candidate in get_tree().get_nodes_in_group("player"):
		if candidate == null or not is_instance_valid(candidate):
			continue
		if not (candidate is Node2D):
			continue
		if bool(candidate.get("is_dead")):
			continue
		return candidate
	return null

func get_pickup_magnet_radius() -> float:
	match pickup_type:
		"essence":
			return magnet_radius + 36.0
		"skill", "healing", "ward", "frenzy":
			return magnet_radius + 18.0
		_:
			return magnet_radius

func should_magnetize_to(player: Node2D) -> bool:
	if player == null or not is_instance_valid(player):
		return false
	if elapsed < magnet_delay:
		return false
	if not can_auto_collect_to(player):
		return false
	return global_position.distance_to(player.global_position) <= get_pickup_magnet_radius()

func collect_to_body(body: Node2D) -> void:
	if body == null or not is_instance_valid(body):
		return
	if body.has_method("collect_pickup"):
		body.call("collect_pickup", pickup_type, amount)
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	collect_to_body(body)
