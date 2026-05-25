extends CharacterBody2D

const DAMAGE_TEXT_SCENE := preload("res://scenes/ui/DamageText.tscn")
const DEATH_BURST_SCENE := preload("res://scenes/ui/DeathBurst.tscn")
const PICKUP_SCENE := preload("res://scenes/items/Pickup.tscn")
const ENEMY_PROJECTILE_SCENE := preload("res://scenes/enemy/EnemyProjectile.tscn")

func build_string_array(values: Array) -> Array[String]:
	var result: Array[String] = []
	for value in values:
		result.append(str(value))
	return result

signal boss_status_changed(current_health: int, max_health: int, phase_text: String)
signal boss_defeated

@export var speed: float = 120.0
@export var contact_damage: int = 1
@export var max_health: int = 3
@export var contact_range: float = 44.0

var current_health: int
var player: Node2D
var is_elite: bool = false
var is_boss: bool = false
var enemy_role: String = "melee"
var elite_pulse_time: float = 0.0
var boss_dash_cooldown: float = 0.0
var boss_dash_duration: float = 0.0
var boss_windup_duration: float = 0.0
var boss_phase_two_triggered: bool = false
var boss_dash_interval: float = 3.4
var boss_nova_cooldown: float = 0.0
var boss_nova_windup: float = 0.0
var boss_nova_interval: float = 4.8
var ranged_attack_cooldown: float = 0.0
var ranged_windup_duration: float = 0.0
var ranged_shot_direction: Vector2 = Vector2.RIGHT
var ranged_telegraph_announced: bool = false
var ranged_aim_line: Line2D = null
var preferred_distance: float = 220.0
var skirmisher_dash_cooldown: float = 0.0
var skirmisher_dash_duration: float = 0.0
var skirmisher_windup_duration: float = 0.0
var skirmisher_telegraph_announced: bool = false
var skirmisher_dash_line: Line2D = null
var bomber_trigger_distance: float = 120.0
var bomber_blast_radius: float = 96.0
var bomber_windup_duration: float = 0.0
var bomber_rearm_cooldown: float = 0.0
var bomber_telegraph_announced: bool = false
var bomber_blast_ring: Line2D = null
var boss_variant_id: String = "juggernaut"
var boss_barrage_cooldown: float = 0.0
var boss_barrage_windup: float = 0.0
var boss_ring_cooldown: float = 0.0
var boss_ring_windup: float = 0.0
var boss_orbit_direction: float = 1.0
var boss_orbit_angle: float = 0.0

@onready var body: Polygon2D = $Body
@onready var hit_timer: Timer = $HitTimer

func _ready() -> void:
	add_to_group("enemies")
	current_health = max_health
	player = get_tree().get_first_node_in_group("player")

func setup_for_wave(wave: int, elite: bool = false, boss: bool = false, role: String = "melee") -> void:
	var wave_index: int = maxi(wave - 1, 0)
	is_elite = elite
	is_boss = boss
	enemy_role = role
	boss_variant_id = "juggernaut"
	speed = 120.0 + float(wave_index) * 8.0
	max_health = 3 + int(wave_index / 2)
	contact_damage = 1 + int(wave_index / 4)
	contact_range = 44.0
	hit_timer.wait_time = max(0.7 - float(wave_index) * 0.02, 0.4)
	boss_dash_cooldown = 0.0
	boss_dash_duration = 0.0
	boss_windup_duration = 0.0
	boss_phase_two_triggered = false
	boss_dash_interval = 3.4
	boss_nova_cooldown = 1.8
	boss_nova_windup = 0.0
	boss_nova_interval = 4.8
	ranged_attack_cooldown = randf_range(0.35, 1.1)
	ranged_windup_duration = 0.0
	ranged_shot_direction = Vector2.RIGHT
	ranged_telegraph_announced = false
	clear_ranged_aim_line()
	preferred_distance = 220.0 + float(wave_index) * 8.0
	skirmisher_dash_cooldown = randf_range(0.9, 1.8)
	skirmisher_dash_duration = 0.0
	skirmisher_windup_duration = 0.0
	skirmisher_telegraph_announced = false
	clear_skirmisher_dash_line()
	bomber_trigger_distance = 118.0 + float(wave_index) * 3.0
	bomber_blast_radius = 94.0 + float(wave_index) * 4.0
	bomber_windup_duration = 0.0
	bomber_rearm_cooldown = randf_range(0.45, 1.2)
	bomber_telegraph_announced = false
	clear_bomber_blast_ring()
	boss_barrage_cooldown = 1.4
	boss_barrage_windup = 0.0
	boss_ring_cooldown = 3.4
	boss_ring_windup = 0.0
	boss_orbit_direction = -1.0 if wave % 2 == 0 else 1.0
	boss_orbit_angle = randf_range(0.0, TAU)
	if is_boss:
		boss_variant_id = role if role != "" else "juggernaut"
		speed = 132.0 + float(wave_index) * 6.0
		max_health = 18 + wave * 4
		contact_damage = 3 + int(wave_index / 3)
		contact_range = 70.0
		hit_timer.wait_time = 0.34
		if boss_variant_id == "storm_oracle":
			speed = 110.0 + float(wave_index) * 4.0
			max_health = 16 + wave * 4
			contact_damage = 2 + int(wave_index / 4)
			contact_range = 42.0
			preferred_distance = 260.0 + float(wave_index) * 10.0
			boss_barrage_cooldown = 1.0
			boss_ring_cooldown = 2.8
		elif boss_variant_id == "rift_tyrant":
			speed = 124.0 + float(wave_index) * 5.0
			max_health = 20 + wave * 5
			contact_damage = 3 + int(wave_index / 4)
			contact_range = 52.0
			boss_barrage_cooldown = 1.2
			boss_ring_cooldown = 3.0
	if enemy_role == "ranged" and not is_boss:
		speed = 96.0 + float(wave_index) * 5.0
		max_health = 2 + int(wave_index / 3)
		contact_damage = 1 + int(wave_index / 5)
		contact_range = 30.0
	if enemy_role == "skirmisher" and not is_boss:
		speed = 148.0 + float(wave_index) * 7.0
		max_health = 2 + int(wave_index / 4)
		contact_damage = 1 + int(wave_index / 4)
		contact_range = 38.0
	if enemy_role == "bomber" and not is_boss:
		speed = 116.0 + float(wave_index) * 6.0
		max_health = 3 + int(wave_index / 3)
		contact_damage = 2 + int(wave_index / 4)
		contact_range = 24.0
	if is_elite:
		speed *= 1.22
		max_health += wave + 3
		contact_damage += 1
		contact_range = 56.0
		hit_timer.wait_time = max(hit_timer.wait_time - 0.08, 0.32)
	current_health = max_health
	apply_visual_style()
	emit_boss_status()

func _physics_process(_delta: float) -> void:
	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player")
		return

	if is_boss:
		update_boss_state(_delta)
	if is_elite:
		elite_pulse_time += _delta
		var pulse: float = 1.0 + sin(elite_pulse_time * 5.5) * 0.05
		body.scale = Vector2.ONE * pulse

	var direction := player.global_position - global_position
	if is_boss and boss_variant_id == "storm_oracle":
		update_oracle_movement(direction, _delta)
	elif enemy_role == "ranged" and not is_boss:
		update_ranged_state(direction, _delta)
	elif enemy_role == "skirmisher" and not is_boss:
		update_skirmisher_state(direction, _delta)
	elif enemy_role == "bomber" and not is_boss:
		update_bomber_state(direction, _delta)
	else:
		var is_cast_locked := is_boss and (
			boss_windup_duration > 0.0
			or boss_nova_windup > 0.0
			or boss_barrage_windup > 0.0
			or boss_ring_windup > 0.0
		)
		if direction != Vector2.ZERO and not is_cast_locked:
			var current_speed := speed
			if is_boss and boss_dash_duration > 0.0:
				current_speed *= 2.15
			velocity = direction.normalized() * current_speed
			move_and_slide()
		else:
			velocity = Vector2.ZERO

	if enemy_role != "ranged" and enemy_role != "bomber" and global_position.distance_to(player.global_position) <= contact_range and hit_timer.is_stopped():
		if player.has_method("take_damage"):
			player.take_damage(contact_damage, get_player_damage_source_tag("contact"), get_player_damage_source_text("contact"))
		hit_timer.start()

func take_damage(amount: int) -> void:
	current_health -= amount
	if is_boss and not boss_phase_two_triggered and current_health <= int(max_health / 2):
		enter_boss_phase_two()
	show_damage_text(amount)
	emit_boss_status()
	if current_health <= 0:
		defeat_enemy(true)

func show_damage_text(amount: int) -> void:
	var damage_text = DAMAGE_TEXT_SCENE.instantiate()
	damage_text.global_position = global_position + Vector2(0, -24)
	get_tree().current_scene.add_child(damage_text)
	if is_boss and damage_text.has_method("setup_style"):
		damage_text.setup_style(amount, Color(0.980392, 0.843137, 0.419608, 1.0))
	elif is_elite and damage_text.has_method("setup_style"):
		damage_text.setup_style(amount, Color(1.0, 0.678431, 0.380392, 1.0))
	elif damage_text.has_method("setup"):
		damage_text.setup(amount)

func show_enemy_telegraph_text(text: String, color: Color) -> void:
	var telegraph_text = DAMAGE_TEXT_SCENE.instantiate()
	telegraph_text.global_position = global_position + Vector2(0, -38)
	get_tree().current_scene.add_child(telegraph_text)
	if telegraph_text.has_method("setup_text"):
		telegraph_text.setup_text(text, color)
	elif telegraph_text.has_method("setup_style"):
		telegraph_text.setup_style(text, color)

func ensure_ranged_aim_line() -> Line2D:
	if ranged_aim_line != null and is_instance_valid(ranged_aim_line):
		return ranged_aim_line
	ranged_aim_line = Line2D.new()
	ranged_aim_line.name = "RangedAimTelegraph"
	ranged_aim_line.width = 3.0
	ranged_aim_line.default_color = Color(0.505882, 0.87451, 1.0, 0.68)
	ranged_aim_line.z_index = 6
	ranged_aim_line.add_point(Vector2.ZERO)
	ranged_aim_line.add_point(Vector2.RIGHT * 320.0)
	add_child(ranged_aim_line)
	return ranged_aim_line

func update_ranged_aim_line(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		return
	var aim_line := ensure_ranged_aim_line()
	var aim_direction := direction.normalized()
	var pulse: float = 0.45 + absf(sin(Time.get_ticks_msec() / 85.0)) * 0.35
	aim_line.visible = true
	aim_line.default_color = Color(0.505882, 0.87451, 1.0, 0.42 + pulse)
	aim_line.set_point_position(0, aim_direction * 18.0)
	aim_line.set_point_position(1, aim_direction * (280.0 if not is_elite else 340.0))

func clear_ranged_aim_line() -> void:
	if ranged_aim_line != null and is_instance_valid(ranged_aim_line):
		ranged_aim_line.visible = false

func ensure_skirmisher_dash_line() -> Line2D:
	if skirmisher_dash_line != null and is_instance_valid(skirmisher_dash_line):
		return skirmisher_dash_line
	skirmisher_dash_line = Line2D.new()
	skirmisher_dash_line.name = "SkirmisherDashTelegraph"
	skirmisher_dash_line.width = 4.0
	skirmisher_dash_line.default_color = Color(0.560784, 0.960784, 0.729412, 0.74)
	skirmisher_dash_line.z_index = 7
	skirmisher_dash_line.add_point(Vector2.ZERO)
	skirmisher_dash_line.add_point(Vector2.RIGHT * 180.0)
	add_child(skirmisher_dash_line)
	return skirmisher_dash_line

func update_skirmisher_dash_line(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		return
	var dash_line := ensure_skirmisher_dash_line()
	var dash_direction := direction.normalized()
	var pulse: float = 0.48 + absf(sin(Time.get_ticks_msec() / 70.0)) * 0.36
	dash_line.visible = true
	dash_line.default_color = Color(0.560784, 0.960784, 0.729412, 0.42 + pulse)
	dash_line.set_point_position(0, dash_direction * 18.0)
	dash_line.set_point_position(1, dash_direction * (185.0 if not is_elite else 230.0))

func clear_skirmisher_dash_line() -> void:
	if skirmisher_dash_line != null and is_instance_valid(skirmisher_dash_line):
		skirmisher_dash_line.visible = false

func ensure_bomber_blast_ring() -> Line2D:
	if bomber_blast_ring != null and is_instance_valid(bomber_blast_ring):
		return bomber_blast_ring
	bomber_blast_ring = Line2D.new()
	bomber_blast_ring.name = "BomberBlastTelegraph"
	bomber_blast_ring.width = 4.0
	bomber_blast_ring.closed = true
	bomber_blast_ring.default_color = Color(1.0, 0.541176, 0.337255, 0.66)
	bomber_blast_ring.z_index = 5
	add_child(bomber_blast_ring)
	return bomber_blast_ring

func update_bomber_blast_ring() -> void:
	var blast_ring := ensure_bomber_blast_ring()
	var pulse: float = 0.46 + absf(sin(Time.get_ticks_msec() / 62.0)) * 0.34
	var radius := bomber_blast_radius * (0.92 + pulse * 0.08)
	blast_ring.visible = true
	blast_ring.default_color = Color(1.0, 0.541176, 0.337255, 0.34 + pulse)
	blast_ring.clear_points()
	for index in range(28):
		var angle := (TAU / 28.0) * float(index)
		blast_ring.add_point(Vector2.RIGHT.rotated(angle) * radius)

func clear_bomber_blast_ring() -> void:
	if bomber_blast_ring != null and is_instance_valid(bomber_blast_ring):
		bomber_blast_ring.visible = false

func show_death_burst() -> void:
	var burst = DEATH_BURST_SCENE.instantiate()
	burst.global_position = global_position
	get_tree().current_scene.add_child(burst)

func drop_pickup() -> void:
	var support_drop_type := get_priority_support_drop_type()
	if is_boss:
		spawn_pickup("essence", get_biased_pickup_amount("essence", 6), Vector2.ZERO)
		spawn_pickup("skill", get_biased_pickup_amount("skill", 2), Vector2(26, -12))
		spawn_pickup("healing", get_biased_pickup_amount("healing", 2), Vector2(-26, 12))
		if support_drop_type == "ward":
			spawn_pickup("ward", get_biased_pickup_amount("ward", 1), Vector2(0, -28))
		elif support_drop_type == "frenzy":
			spawn_pickup("frenzy", get_biased_pickup_amount("frenzy", 1), Vector2(0, 28))
		return

	if is_elite:
		spawn_pickup("essence", get_biased_pickup_amount("essence", 3), Vector2.ZERO)
		if not support_drop_type.is_empty() and support_drop_type != "essence":
			spawn_pickup(support_drop_type, get_biased_pickup_amount(support_drop_type, 1), Vector2(18, -10))
			return
		if randf() < 0.55 and can_benefit_from_pickup_type("skill"):
			spawn_pickup("skill", get_biased_pickup_amount("skill", 1), Vector2(18, -10))
		elif randf() < 0.35 and can_benefit_from_pickup_type("frenzy"):
			spawn_pickup("frenzy", get_biased_pickup_amount("frenzy", 1), Vector2(-16, -12))
		elif can_benefit_from_pickup_type("healing"):
			spawn_pickup("healing", get_biased_pickup_amount("healing", 1), Vector2(-18, 10))
		elif randf() < 0.4 and can_benefit_from_pickup_type("ward"):
			spawn_pickup("ward", get_biased_pickup_amount("ward", 1), Vector2(16, 12))
		return

	var drop_type := roll_drop_type()
	if drop_type.is_empty():
		return
	spawn_pickup(drop_type, get_biased_pickup_amount(drop_type, 1), Vector2.ZERO)

func roll_drop_type() -> String:
	var support_drop_type := get_priority_support_drop_type()
	if not support_drop_type.is_empty() and support_drop_type != "essence" and randf() < 0.28:
		return support_drop_type
	var roll := randf()
	if player != null and is_instance_valid(player):
		if player.current_health <= int(ceil(float(player.max_health) * 0.45)) and roll < 0.2:
			return "healing"
	if roll < 0.6:
		return "essence"
	if roll < 0.78:
		return "skill"
	if roll < 0.88:
		return "ward"
	if roll < 0.95:
		return "frenzy"
	return ""

func get_priority_support_drop_type() -> String:
	for pickup_type in get_priority_support_drop_candidates():
		if can_benefit_from_pickup_type(pickup_type):
			return pickup_type
	return ""

func get_priority_support_drop_candidates() -> Array[String]:
	var candidates: Array[String] = []
	var diagnosis_tags := RunState.get_recent_run_diagnosis_tags()
	var last_damage_source_tag := RunState.get_recent_run_last_damage_source_tag()
	var danger_window_summary := str(RunState.recent_run_summary.get("danger_window_summary", ""))
	var health_ratio := get_player_health_ratio()
	if health_ratio > 0.0 and health_ratio <= 0.45:
		return build_string_array(["healing", "ward", "skill", "essence"])
	if diagnosis_tags.has("survivability") or not danger_window_summary.is_empty():
		if last_damage_source_tag == "boss_projectile" or last_damage_source_tag == "ranged_projectile" or last_damage_source_tag == "bomber_blast" or last_damage_source_tag == "bomber_shrapnel" or last_damage_source_tag == "skirmisher_contact":
			return build_string_array(["ward", "frenzy", "healing", "essence"])
		return build_string_array(["healing", "ward", "essence", "skill"])
	if diagnosis_tags.has("damage_curve"):
		return build_string_array(["skill", "frenzy", "essence", "ward"])
	if diagnosis_tags.has("economy") or diagnosis_tags.has("reroll_dependence"):
		return build_string_array(["essence", "skill", "frenzy", "ward"])
	candidates = build_string_array(["essence", "skill", "ward", "frenzy"])
	return candidates

func can_benefit_from_pickup_type(pickup_type: String) -> bool:
	if player == null or not is_instance_valid(player):
		return pickup_type == "essence"
	if player.has_method("should_auto_collect_pickup"):
		return player.should_auto_collect_pickup(pickup_type)
	match pickup_type:
		"healing":
			return player.current_health < player.max_health
		"skill":
			return float(player.get("skill_cooldown_remaining")) > 1.0
		"ward":
			return float(player.get("damage_guard_remaining")) <= 0.4
		"frenzy":
			return float(player.get("frenzy_pickup_remaining")) <= 1.0
		_:
			return true

func get_player_health_ratio() -> float:
	if player == null or not is_instance_valid(player) or player.max_health <= 0:
		return -1.0
	return float(player.current_health) / float(player.max_health)

func get_biased_pickup_amount(pickup_type: String, base_amount: int) -> int:
	var bonus_amount := 0
	var diagnosis_tags := RunState.get_recent_run_diagnosis_tags()
	var last_damage_source_tag := RunState.get_recent_run_last_damage_source_tag()
	var health_ratio := get_player_health_ratio()
	match pickup_type:
		"essence":
			if diagnosis_tags.has("economy") or diagnosis_tags.has("reroll_dependence"):
				bonus_amount += 1
		"healing":
			if diagnosis_tags.has("survivability") or (health_ratio > 0.0 and health_ratio <= 0.35):
				bonus_amount += 1
		"skill":
			if diagnosis_tags.has("damage_curve"):
				bonus_amount += 1
		"ward":
			if last_damage_source_tag == "boss_projectile" or last_damage_source_tag == "ranged_projectile" or last_damage_source_tag == "bomber_blast" or last_damage_source_tag == "bomber_shrapnel" or last_damage_source_tag == "skirmisher_contact":
				bonus_amount += 1
		"frenzy":
			if diagnosis_tags.has("damage_curve") or last_damage_source_tag == "skirmisher_contact":
				bonus_amount += 1
	return base_amount + bonus_amount

func spawn_pickup(pickup_type: String, amount: int, offset: Vector2) -> void:
	var pickup = PICKUP_SCENE.instantiate()
	pickup.global_position = global_position + offset
	if pickup.has_method("setup"):
		pickup.setup(pickup_type, amount)
	var scene_root := get_tree().current_scene
	if scene_root != null and is_instance_valid(scene_root):
		scene_root.call_deferred("add_child", pickup)

func apply_visual_style() -> void:
	if is_boss:
		if boss_variant_id == "storm_oracle":
			body.color = Color(0.478431, 0.870588, 1.0, 1.0)
			body.scale = Vector2(1.0, 1.18)
			scale = Vector2(1.48, 1.48)
			return
		if boss_variant_id == "rift_tyrant":
			body.color = Color(0.741176, 0.494118, 0.984314, 1.0)
			body.scale = Vector2(1.18, 0.98)
			scale = Vector2(1.54, 1.54)
			return
		body.color = Color(0.94902, 0.756863, 0.309804, 1.0)
		body.scale = Vector2(1.12, 1.12)
		scale = Vector2(1.58, 1.58)
		return
	if enemy_role == "bomber":
		body.color = Color(1.0, 0.568627, 0.278431, 1.0)
		body.scale = Vector2(0.96, 0.96)
		scale = Vector2.ONE if not is_elite else Vector2(1.14, 1.14)
		return
	if enemy_role == "skirmisher":
		body.color = Color(0.470588, 0.945098, 0.564706, 1.0)
		body.scale = Vector2(0.92, 1.08)
		scale = Vector2.ONE if not is_elite else Vector2(1.12, 1.12)
		return
	if enemy_role == "ranged":
		body.color = Color(0.494118, 0.698039, 1.0, 1.0)
		body.scale = Vector2(1.0, 0.92)
		scale = Vector2.ONE if not is_elite else Vector2(1.12, 1.12)
		return
	if is_elite:
		body.color = Color(0.976471, 0.517647, 0.278431, 1.0)
		scale = Vector2(1.18, 1.18)
	else:
		body.color = Color(0.815686, 0.270588, 0.286275, 1.0)
		body.scale = Vector2.ONE
		scale = Vector2.ONE

func update_boss_state(delta: float) -> void:
	if boss_variant_id == "storm_oracle":
		update_oracle_boss_state(delta)
		return
	if boss_variant_id == "rift_tyrant":
		update_rift_tyrant_state(delta)
		return
	if boss_dash_cooldown > 0.0:
		boss_dash_cooldown = max(boss_dash_cooldown - delta, 0.0)
	if boss_nova_cooldown > 0.0:
		boss_nova_cooldown = max(boss_nova_cooldown - delta, 0.0)
	if boss_nova_windup > 0.0:
		boss_nova_windup = max(boss_nova_windup - delta, 0.0)
		var nova_flash: float = 0.5 + abs(sin(Time.get_ticks_msec() / 70.0)) * 0.5
		body.color = Color(1.0, 0.3 + nova_flash * 0.2, 0.5 + nova_flash * 0.3, 1.0)
		if boss_nova_windup <= 0.0:
			fire_boss_nova()
			body.color = Color(1.0, 0.52, 0.66, 1.0)
		return
	if boss_windup_duration > 0.0:
		boss_windup_duration = max(boss_windup_duration - delta, 0.0)
		var flash_strength: float = 0.55 + abs(sin(Time.get_ticks_msec() / 85.0)) * 0.45
		body.color = Color(1.0, 0.45 + flash_strength * 0.25, 0.22, 1.0)
		if boss_windup_duration <= 0.0:
			boss_dash_duration = 0.55
			body.color = Color(1.0, 0.88, 0.45, 1.0)
		return
	if boss_dash_duration > 0.0:
		boss_dash_duration = max(boss_dash_duration - delta, 0.0)
		if boss_dash_duration <= 0.0:
			body.color = Color(0.94902, 0.756863, 0.309804, 1.0)
	elif boss_phase_two_triggered and boss_nova_cooldown <= 0.0:
		boss_nova_windup = 0.7
		boss_nova_cooldown = boss_nova_interval
		announce_boss_warning("Boss 正在汇聚能量，准备躲避环形弹幕")
	elif boss_dash_cooldown <= 0.0:
		boss_windup_duration = 0.65
		boss_dash_cooldown = boss_dash_interval
		announce_boss_warning("Boss 正在蓄力冲锋，准备闪避")

func enter_boss_phase_two() -> void:
	boss_phase_two_triggered = true
	if boss_variant_id == "storm_oracle":
		speed += 18.0
		contact_damage += 1
		boss_barrage_cooldown = 0.8
		boss_ring_cooldown = 1.6
		body.color = Color(0.388235, 0.945098, 1.0, 1.0)
		announce_boss_warning("风暴先知进入二阶段，开始释放星潮环阵")
		return
	if boss_variant_id == "rift_tyrant":
		speed += 14.0
		contact_damage += 1
		boss_barrage_cooldown = 0.75
		boss_ring_cooldown = 1.45
		body.color = Color(0.862745, 0.6, 1.0, 1.0)
		announce_boss_warning("裂隙君王进入二阶段，开始撕开多重裂界")
		return
	speed += 24.0
	contact_damage += 1
	boss_dash_interval = 2.35
	boss_nova_interval = 4.1
	boss_nova_cooldown = 2.0
	body.color = Color(1.0, 0.4, 0.25, 1.0)
	announce_boss_warning("Boss 进入二阶段，开始使用环形弹幕")

func announce_boss_warning(message: String) -> void:
	if get_tree().current_scene != null and get_tree().current_scene.has_method("show_boss_warning"):
		get_tree().current_scene.show_boss_warning(message)

func emit_boss_status() -> void:
	if not is_boss:
		return
	var phase_text := "一阶段"
	if boss_phase_two_triggered:
		phase_text = "二阶段"
	boss_status_changed.emit(max(current_health, 0), max_health, phase_text)

func get_boss_display_name() -> String:
	if boss_variant_id == "storm_oracle":
		return "风暴先知"
	if boss_variant_id == "rift_tyrant":
		return "裂隙君王"
	return "深渊看守者"

func get_enemy_role_display_name() -> String:
	match enemy_role:
		"ranged":
			return "远程敌群"
		"skirmisher":
			return "突进敌群"
		"bomber":
			return "爆裂信徒"
		_:
			return "近战敌群"

func get_player_damage_source_tag(attack_type: String) -> String:
	if is_boss:
		return "boss_projectile" if attack_type == "projectile" else "boss_contact"
	match attack_type:
		"projectile":
			if enemy_role == "bomber":
				return "bomber_shrapnel"
			if enemy_role == "ranged":
				return "ranged_projectile"
			return "enemy_projectile"
		"detonate":
			return "bomber_blast"
		_:
			if enemy_role == "skirmisher":
				return "skirmisher_contact"
			if enemy_role == "ranged":
				return "ranged_contact"
			return "melee_contact"

func get_player_damage_source_text(attack_type: String) -> String:
	if is_boss:
		var phase_text := "二阶段" if boss_phase_two_triggered else "一阶段"
		match attack_type:
			"projectile":
				if boss_variant_id == "storm_oracle":
					return "%s·%s星潮弹幕" % [get_boss_display_name(), phase_text]
				if boss_variant_id == "rift_tyrant":
					return "%s·%s裂矢弹幕" % [get_boss_display_name(), phase_text]
				return "%s·%s环形弹幕" % [get_boss_display_name(), phase_text]
			_:
				return "%s·%s贴身压制" % [get_boss_display_name(), phase_text]
	match attack_type:
		"projectile":
			if enemy_role == "bomber":
				return "爆裂信徒·破片余波"
			if enemy_role == "ranged":
				return "远程敌群·压制弹幕"
			return "%s·投射伤害" % get_enemy_role_display_name()
		"detonate":
			return "爆裂信徒·自爆冲击"
		_:
			if enemy_role == "skirmisher":
				return "突进敌群·切入扑击"
			if enemy_role == "ranged":
				return "远程敌群·贴身补刀"
			return "近战敌群·正面撞击"

func update_ranged_state(direction: Vector2, delta: float) -> void:
	if ranged_attack_cooldown > 0.0:
		ranged_attack_cooldown = max(ranged_attack_cooldown - delta, 0.0)
	if ranged_windup_duration > 0.0:
		ranged_windup_duration = max(ranged_windup_duration - delta, 0.0)
		velocity = Vector2.ZERO
		var ranged_flash: float = 0.45 + abs(sin(Time.get_ticks_msec() / 95.0)) * 0.55
		body.color = Color(0.6 + ranged_flash * 0.25, 0.85, 1.0, 1.0)
		update_ranged_aim_line(ranged_shot_direction)
		if ranged_windup_duration <= 0.0:
			fire_ranged_volley(ranged_shot_direction)
			ranged_attack_cooldown = max(1.7 - float(max_health) * 0.04, 0.75)
			ranged_telegraph_announced = false
			clear_ranged_aim_line()
			apply_visual_style()
		return
	var distance_to_player := global_position.distance_to(player.global_position)
	if direction != Vector2.ZERO:
		if distance_to_player > preferred_distance + 18.0:
			velocity = direction.normalized() * speed
			move_and_slide()
		elif distance_to_player < preferred_distance - 42.0:
			velocity = -direction.normalized() * speed * 0.9
			move_and_slide()
		else:
			velocity = Vector2.ZERO
		body.rotation = direction.angle() + PI / 2.0
	if ranged_attack_cooldown <= 0.0 and distance_to_player <= preferred_distance + 70.0:
		ranged_shot_direction = direction
		ranged_windup_duration = 0.45 if not is_elite else 0.35
		body.color = Color(0.941176, 0.984314, 1.0, 1.0)
		if not ranged_telegraph_announced:
			show_enemy_telegraph_text("横移躲线", Color(0.505882, 0.87451, 1.0, 1.0))
			ranged_telegraph_announced = true
		update_ranged_aim_line(ranged_shot_direction)

func fire_projectile(direction: Vector2) -> void:
	if ENEMY_PROJECTILE_SCENE == null:
		return
	var projectile = ENEMY_PROJECTILE_SCENE.instantiate()
	projectile.global_position = global_position + direction.normalized() * 28.0
	get_tree().current_scene.add_child(projectile)
	if projectile.has_method("setup"):
		var projectile_damage := contact_damage
		var projectile_speed_scale := 1.0 if not is_elite else 1.15
		projectile.setup(direction, projectile_damage, projectile_speed_scale, get_player_damage_source_tag("projectile"), get_player_damage_source_text("projectile"))

func fire_ranged_volley(direction: Vector2) -> void:
	if is_elite:
		for angle_offset in [-0.18, 0.0, 0.18]:
			fire_projectile(direction.rotated(angle_offset))
		return
	fire_projectile(direction)

func update_skirmisher_state(direction: Vector2, delta: float) -> void:
	if skirmisher_dash_cooldown > 0.0:
		skirmisher_dash_cooldown = max(skirmisher_dash_cooldown - delta, 0.0)
	if skirmisher_windup_duration > 0.0:
		skirmisher_windup_duration = max(skirmisher_windup_duration - delta, 0.0)
		velocity = Vector2.ZERO
		var flash: float = 0.45 + abs(sin(Time.get_ticks_msec() / 78.0)) * 0.55
		body.color = Color(0.72, 1.0, 0.68 + flash * 0.15, 1.0)
		body.scale = Vector2.ONE * (1.0 + flash * 0.22)
		update_skirmisher_dash_line(direction)
		if skirmisher_windup_duration <= 0.0:
			skirmisher_dash_duration = 0.36 if not is_elite else 0.48
			skirmisher_telegraph_announced = false
			clear_skirmisher_dash_line()
			apply_visual_style()
		return
	if skirmisher_dash_duration > 0.0:
		skirmisher_dash_duration = max(skirmisher_dash_duration - delta, 0.0)
		if direction != Vector2.ZERO:
			velocity = direction.normalized() * speed * (2.2 if not is_elite else 2.55)
			move_and_slide()
		if skirmisher_dash_duration <= 0.0:
			skirmisher_dash_cooldown = 1.9 if not is_elite else 1.45
			body.scale = Vector2.ONE
		return
	if direction == Vector2.ZERO:
		velocity = Vector2.ZERO
		return
	var distance_to_player := global_position.distance_to(player.global_position)
	if distance_to_player > 120.0:
		velocity = direction.normalized() * speed
		move_and_slide()
	else:
		velocity = direction.normalized() * speed * 0.7
		move_and_slide()
	if skirmisher_dash_cooldown <= 0.0 and distance_to_player <= 210.0:
		skirmisher_windup_duration = 0.28 if not is_elite else 0.22
		if not skirmisher_telegraph_announced:
			show_enemy_telegraph_text("侧移躲冲", Color(0.560784, 0.960784, 0.729412, 1.0))
			skirmisher_telegraph_announced = true
		update_skirmisher_dash_line(direction)

func update_bomber_state(direction: Vector2, delta: float) -> void:
	if bomber_rearm_cooldown > 0.0:
		bomber_rearm_cooldown = max(bomber_rearm_cooldown - delta, 0.0)
	if bomber_windup_duration > 0.0:
		bomber_windup_duration = max(bomber_windup_duration - delta, 0.0)
		velocity = Vector2.ZERO
		var flash: float = 0.5 + abs(sin(Time.get_ticks_msec() / 65.0)) * 0.5
		body.color = Color(1.0, 0.46 + flash * 0.24, 0.2, 1.0)
		body.scale = Vector2.ONE * (1.0 + flash * 0.26)
		update_bomber_blast_ring()
		if bomber_windup_duration <= 0.0:
			clear_bomber_blast_ring()
			detonate_bomber()
		return
	if direction == Vector2.ZERO:
		velocity = Vector2.ZERO
		return
	var distance_to_player := global_position.distance_to(player.global_position)
	if distance_to_player > bomber_trigger_distance:
		velocity = direction.normalized() * speed
		move_and_slide()
	else:
		velocity = direction.normalized() * speed * 0.42
		move_and_slide()
	if bomber_rearm_cooldown <= 0.0 and distance_to_player <= bomber_trigger_distance:
		bomber_windup_duration = 0.48 if not is_elite else 0.36
		if not bomber_telegraph_announced:
			show_enemy_telegraph_text("拉开爆点", Color(1.0, 0.541176, 0.337255, 1.0))
			bomber_telegraph_announced = true
		update_bomber_blast_ring()

func update_oracle_movement(direction: Vector2, delta: float) -> void:
	boss_orbit_angle = wrapf(boss_orbit_angle + delta * boss_orbit_direction, 0.0, TAU)
	if boss_barrage_windup > 0.0 or boss_ring_windup > 0.0:
		velocity = Vector2.ZERO
		return
	if direction == Vector2.ZERO:
		velocity = Vector2.ZERO
		return
	var distance_to_player := global_position.distance_to(player.global_position)
	if distance_to_player > preferred_distance + 36.0:
		velocity = direction.normalized() * speed * 0.92
	elif distance_to_player < preferred_distance - 54.0:
		velocity = -direction.normalized() * speed * 1.05
	else:
		var orbit_direction := direction.normalized().orthogonal() * boss_orbit_direction
		velocity = orbit_direction * speed * 0.82
	move_and_slide()
	body.rotation = direction.angle() + PI / 2.0

func update_oracle_boss_state(delta: float) -> void:
	if boss_barrage_cooldown > 0.0:
		boss_barrage_cooldown = max(boss_barrage_cooldown - delta, 0.0)
	if boss_ring_cooldown > 0.0:
		boss_ring_cooldown = max(boss_ring_cooldown - delta, 0.0)
	if boss_ring_windup > 0.0:
		boss_ring_windup = max(boss_ring_windup - delta, 0.0)
		var ring_flash: float = 0.45 + abs(sin(Time.get_ticks_msec() / 72.0)) * 0.55
		body.color = Color(0.55, 0.78 + ring_flash * 0.18, 1.0, 1.0)
		if boss_ring_windup <= 0.0:
			fire_oracle_ring()
			apply_visual_style()
		return
	if boss_barrage_windup > 0.0:
		boss_barrage_windup = max(boss_barrage_windup - delta, 0.0)
		var barrage_flash: float = 0.55 + abs(sin(Time.get_ticks_msec() / 88.0)) * 0.45
		body.color = Color(0.74, 0.92, 1.0 - barrage_flash * 0.14, 1.0)
		if boss_barrage_windup <= 0.0:
			fire_oracle_barrage()
			apply_visual_style()
		return
	if boss_phase_two_triggered and boss_ring_cooldown <= 0.0:
		boss_ring_windup = 0.62
		boss_ring_cooldown = 3.2
		announce_boss_warning("风暴先知正在塑形星潮环阵，准备穿过弹幕缺口")
	elif boss_barrage_cooldown <= 0.0:
		boss_barrage_windup = 0.42 if not boss_phase_two_triggered else 0.34
		boss_barrage_cooldown = 1.75 if not boss_phase_two_triggered else 1.2
		announce_boss_warning("风暴先知正在引导扇形星矢，注意侧移")

func fire_oracle_barrage() -> void:
	var direction := player.global_position - global_position
	if direction == Vector2.ZERO:
		direction = Vector2.RIGHT
	var spread_angles: Array[float] = [-0.34, -0.17, 0.0, 0.17, 0.34]
	if boss_phase_two_triggered:
		spread_angles = [-0.48, -0.3, -0.15, 0.0, 0.15, 0.3, 0.48]
	for angle_offset in spread_angles:
		fire_projectile(direction.rotated(angle_offset))

func fire_oracle_ring() -> void:
	var projectile_count := 10 if not boss_phase_two_triggered else 14
	for index in range(projectile_count):
		var angle := boss_orbit_angle + (TAU / float(projectile_count)) * float(index)
		var direction := Vector2.RIGHT.rotated(angle)
		var projectile = ENEMY_PROJECTILE_SCENE.instantiate()
		projectile.global_position = global_position + direction * 28.0
		get_tree().current_scene.add_child(projectile)
		if projectile.has_method("setup"):
			projectile.setup(direction, contact_damage, 1.06 if not boss_phase_two_triggered else 1.18, get_player_damage_source_tag("projectile"), get_player_damage_source_text("projectile"))

func update_rift_tyrant_state(delta: float) -> void:
	if boss_barrage_cooldown > 0.0:
		boss_barrage_cooldown = max(boss_barrage_cooldown - delta, 0.0)
	if boss_ring_cooldown > 0.0:
		boss_ring_cooldown = max(boss_ring_cooldown - delta, 0.0)
	if boss_ring_windup > 0.0:
		boss_ring_windup = max(boss_ring_windup - delta, 0.0)
		var ring_flash: float = 0.45 + abs(sin(Time.get_ticks_msec() / 68.0)) * 0.55
		body.color = Color(0.84, 0.52 + ring_flash * 0.18, 1.0, 1.0)
		if boss_ring_windup <= 0.0:
			fire_rift_cross()
			apply_visual_style()
		return
	if boss_barrage_windup > 0.0:
		boss_barrage_windup = max(boss_barrage_windup - delta, 0.0)
		var barrage_flash: float = 0.5 + abs(sin(Time.get_ticks_msec() / 84.0)) * 0.5
		body.color = Color(0.9, 0.68, 1.0 - barrage_flash * 0.14, 1.0)
		if boss_barrage_windup <= 0.0:
			fire_rift_burst()
			apply_visual_style()
		return
	if boss_phase_two_triggered and boss_ring_cooldown <= 0.0:
		boss_ring_windup = 0.54
		boss_ring_cooldown = 2.7
		announce_boss_warning("裂隙君王正在撕开十字裂界，准备穿过安全线")
	elif boss_barrage_cooldown <= 0.0:
		boss_barrage_windup = 0.4 if not boss_phase_two_triggered else 0.32
		boss_barrage_cooldown = 1.6 if not boss_phase_two_triggered else 1.05
		announce_boss_warning("裂隙君王锁定了你的轨迹，准备规避追袭裂矢")

func fire_rift_burst() -> void:
	var direction := player.global_position - global_position
	if direction == Vector2.ZERO:
		direction = Vector2.RIGHT
	var spread_angles: Array[float] = [-0.26, -0.12, 0.0, 0.12, 0.26]
	if boss_phase_two_triggered:
		spread_angles = [-0.42, -0.24, -0.1, 0.0, 0.1, 0.24, 0.42]
	for angle_offset in spread_angles:
		fire_projectile(direction.rotated(angle_offset))

func fire_rift_cross() -> void:
	var projectile_angles: Array[float] = [0.0, PI * 0.5, PI, PI * 1.5]
	if boss_phase_two_triggered:
		projectile_angles = [0.0, PI * 0.25, PI * 0.5, PI * 0.75, PI, PI * 1.25, PI * 1.5, PI * 1.75]
	for angle in projectile_angles:
		var direction := Vector2.RIGHT.rotated(angle)
		var projectile = ENEMY_PROJECTILE_SCENE.instantiate()
		projectile.global_position = global_position + direction * 30.0
		get_tree().current_scene.add_child(projectile)
		if projectile.has_method("setup"):
			projectile.setup(direction, contact_damage, 1.12 if not boss_phase_two_triggered else 1.24, get_player_damage_source_tag("projectile"), get_player_damage_source_text("projectile"))

func detonate_bomber() -> void:
	if player != null and is_instance_valid(player):
		if global_position.distance_to(player.global_position) <= bomber_blast_radius and player.has_method("take_damage"):
			player.take_damage(contact_damage, get_player_damage_source_tag("detonate"), get_player_damage_source_text("detonate"))
	fire_bomber_blast()
	defeat_enemy(true)

func fire_bomber_blast() -> void:
	var projectile_count := 6 if not is_elite else 10
	for index in range(projectile_count):
		var direction := Vector2.RIGHT.rotated((TAU / float(projectile_count)) * float(index))
		var projectile = ENEMY_PROJECTILE_SCENE.instantiate()
		projectile.global_position = global_position + direction * 22.0
		get_tree().current_scene.add_child(projectile)
		if projectile.has_method("setup"):
			projectile.setup(direction, max(1, contact_damage - 1), 0.92 if not is_elite else 1.05, get_player_damage_source_tag("projectile"), get_player_damage_source_text("projectile"))

func defeat_enemy(show_burst: bool = false) -> void:
	clear_ranged_aim_line()
	clear_skirmisher_dash_line()
	clear_bomber_blast_ring()
	if show_burst:
		show_death_burst()
	drop_pickup()
	if is_elite and not is_boss:
		announce_elite_reward()
	if is_boss:
		boss_defeated.emit()
	if get_tree().current_scene.has_method("register_kill"):
		get_tree().current_scene.register_kill()
	queue_free()

func announce_elite_reward() -> void:
	if player == null or not is_instance_valid(player):
		return
	if player.has_method("show_status_text"):
		player.show_status_text("精英奖励", Color(1.0, 0.678431, 0.380392, 1.0))

func fire_boss_nova() -> void:
	for index in range(12):
		var direction := Vector2.RIGHT.rotated((TAU / 12.0) * float(index))
		var projectile = ENEMY_PROJECTILE_SCENE.instantiate()
		projectile.global_position = global_position + direction * 30.0
		get_tree().current_scene.add_child(projectile)
		if projectile.has_method("setup"):
			projectile.setup(direction, contact_damage, 1.18, get_player_damage_source_tag("projectile"), get_player_damage_source_text("projectile"))
