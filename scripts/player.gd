extends CharacterBody2D

const DAMAGE_TEXT_SCENE := preload("res://scenes/ui/DamageText.tscn")
const DEATH_BURST_SCENE := preload("res://scenes/ui/DeathBurst.tscn")

signal health_changed(current_health: int, max_health: int)
signal died

const PICKUP_OPPORTUNITY_RADIUS := 260.0
const COMBAT_CUE_PRIORITIES := {
	"low_health_critical": 100,
	"low_health_warning": 84,
	"guard_fade": 72,
	"resource_combo": 64,
	"frenzy_fade": 56,
	"ready_window": 46,
	"skill_ready": 42
}
const COMBAT_CUE_ARCHETYPE_PRIORITY_BONUS := {
	"warden": {
		"low_health_warning": 4,
		"guard_fade": 10,
		"resource_combo": 2,
		"skill_ready": -4
	},
	"ranger": {
		"frenzy_fade": 6,
		"ready_window": 4,
		"resource_combo": 6,
		"skill_ready": 2
	},
	"arcanist": {
		"ready_window": 5,
		"resource_combo": 8,
		"skill_ready": 6
	},
	"tempest": {
		"frenzy_fade": 4,
		"ready_window": 6,
		"resource_combo": 7,
		"skill_ready": 4
	}
}

func build_string_array(values: Array) -> Array[String]:
	var result: Array[String] = []
	for value in values:
		result.append(str(value))
	return result

@export var speed: float = 220.0
@export var bullet_scene: PackedScene
@export var max_health: int = 5

var current_health: int
var is_dead: bool = false
var current_archetype_id: String = "warden"
var archetype_data: Dictionary = {}
var bullet_damage: int = 1
var skill_cooldown_remaining: float = 0.0
var skill_cooldown_duration: float = 8.0
var skill_power_bonus: int = 0
var active_skill_evolution_level: int = 0
var warden_retaliation_level: int = 0
var ranger_momentum_level: int = 0
var ranger_momentum_charge: int = 0
var arcanist_spellweave_level: int = 0
var spellweave_shots_remaining: int = 0
var tempest_conductor_level: int = 0
var tempest_conductor_charge: int = 0
var multishot_level: int = 0
var projectile_build_kill_feedback_count: int = 0
var kill_heal_interval: int = 0
var kill_heal_progress: int = 0
var phoenix_relic_owned: bool = false
var revive_charges: int = 0
var damage_guard_remaining: float = 0.0
var titan_relic_level: int = 0
var tempo_relic_level: int = 0
var echo_prism_level: int = 0
var mirror_sigil_owned: bool = false
var mirror_burst_remaining: int = 0
var rift_heart_owned: bool = false
var rift_heart_charge: int = 0
var mirror_stride_remaining: float = 0.0
var mirror_stride_bonus: float = 0.0
var frenzy_pickup_remaining: float = 0.0
var frenzy_speed_bonus: float = 0.0
var frenzy_fire_rate_bonus: float = 0.0
var virtual_move_vector: Vector2 = Vector2.ZERO
var virtual_attack_pressed: bool = false
var low_health_cue_level: int = 0
var skill_ready_window_announced: bool = false
var guard_fade_announced: bool = false
var frenzy_fade_announced: bool = false
var rift_ready_announced: bool = false
var conductor_ready_announced: bool = false
var momentum_ready_announced: bool = false
var combat_resource_cue_signature: String = ""
var priority_resource_cue_suppression_remaining: float = 0.0

@onready var body: Polygon2D = $Body
@onready var facing: Polygon2D = $Facing
@onready var muzzle: Marker2D = $Muzzle
@onready var shoot_timer: Timer = get_node_or_null("ShootTimer") as Timer

func _ready() -> void:
	add_to_group("player")
	apply_archetype(RunState.selected_archetype_id)
	current_health = max_health
	call_deferred("_apply_initial_meta_blessings")

func _apply_initial_meta_blessings() -> void:
	apply_meta_blessings()
	health_changed.emit(current_health, max_health)

func _physics_process(_delta: float) -> void:
	if is_dead:
		velocity = Vector2.ZERO
		return

	if damage_guard_remaining > 0.0:
		damage_guard_remaining = max(damage_guard_remaining - _delta, 0.0)
		modulate.a = 0.55 if int(Time.get_ticks_msec() / 90.0) % 2 == 0 else 1.0
	else:
		modulate.a = 1.0

	if skill_cooldown_remaining > 0.0:
		skill_cooldown_remaining = max(skill_cooldown_remaining - _delta, 0.0)

	if mirror_stride_remaining > 0.0:
		mirror_stride_remaining = max(mirror_stride_remaining - _delta, 0.0)
		if mirror_stride_remaining <= 0.0 and mirror_stride_bonus > 0.0:
			speed = max(speed - mirror_stride_bonus, 120.0)
			mirror_stride_bonus = 0.0

	if frenzy_pickup_remaining > 0.0:
		frenzy_pickup_remaining = max(frenzy_pickup_remaining - _delta, 0.0)
		if frenzy_pickup_remaining <= 0.0:
			expire_frenzy_pickup()

	if priority_resource_cue_suppression_remaining > 0.0:
		priority_resource_cue_suppression_remaining = max(priority_resource_cue_suppression_remaining - _delta, 0.0)

	process_combat_state_cues()

	var keyboard_input_vector := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var input_vector := virtual_move_vector if virtual_move_vector.length() > 0.001 else keyboard_input_vector
	velocity = input_vector * speed
	move_and_slide()
	update_aim()

	if Input.is_action_pressed("attack") or virtual_attack_pressed:
		shoot()

func _unhandled_input(event: InputEvent) -> void:
	if is_dead:
		return
	if event.is_action_pressed("skill") and not event.is_echo():
		use_active_skill()
		get_viewport().set_input_as_handled()

func update_aim() -> void:
	var aim_direction := get_effective_aim_direction()
	if aim_direction == Vector2.ZERO:
		return

	facing.rotation = aim_direction.angle() + PI / 2.0
	muzzle.position = aim_direction.normalized() * 34.0

func set_virtual_move_vector(input_vector: Vector2) -> void:
	virtual_move_vector = input_vector.limit_length(1.0)

func set_virtual_attack_pressed(is_pressed: bool) -> void:
	virtual_attack_pressed = is_pressed

func trigger_virtual_skill() -> void:
	use_active_skill()

func shoot() -> void:
	if is_dead or bullet_scene == null or not shoot_timer.is_stopped():
		return

	var direction := get_effective_aim_direction(muzzle.global_position)
	if direction == Vector2.ZERO:
		direction = Vector2.UP

	var shot_damage := bullet_damage
	var shot_speed_scale := 1.0
	if arcanist_spellweave_level > 0 and spellweave_shots_remaining > 0:
		shot_damage += arcanist_spellweave_level
		shot_speed_scale += float(arcanist_spellweave_level) * 0.08
		spellweave_shots_remaining -= 1

	spawn_bullet(direction, shot_damage, shot_speed_scale)
	for angle_offset in get_multishot_angles():
		spawn_bullet(direction.rotated(angle_offset), shot_damage, shot_speed_scale, get_multishot_spawn_offset(direction, angle_offset))
	if mirror_sigil_owned and mirror_burst_remaining > 0:
		release_mirror_burst(direction)
		mirror_burst_remaining -= 1
	if rift_heart_owned:
		rift_heart_charge += 1
		if rift_heart_charge >= get_rift_heart_threshold():
			rift_heart_charge = 0
			release_rift_heart_burst(direction)
	if tempest_conductor_level > 0:
		tempest_conductor_charge += 1
		var conductor_threshold := get_tempest_conductor_threshold()
		if tempest_conductor_charge >= conductor_threshold:
			tempest_conductor_charge = 0
			release_tempest_conductor(direction)
	if ranger_momentum_level > 0:
		ranger_momentum_charge += 1
		var momentum_threshold := get_ranger_momentum_threshold()
		if ranger_momentum_charge >= momentum_threshold:
			ranger_momentum_charge = 0
			release_ranger_momentum(direction, shot_damage)
	shoot_timer.start()

func take_damage(amount: int, source_tag: String = "", source_detail: String = "") -> void:
	if is_dead or damage_guard_remaining > 0.0:
		return

	current_health = max(current_health - amount, 0)
	if not source_tag.is_empty() and get_tree().current_scene != null and get_tree().current_scene.has_method("register_player_damage_event"):
		get_tree().current_scene.register_player_damage_event(amount, source_tag, source_detail)
	show_damage_text(amount)
	if current_archetype_id == "warden" and warden_retaliation_level > 0:
		trigger_warden_retaliation()
	health_changed.emit(current_health, max_health)
	if current_health <= 0:
		die()

func heal(amount: int) -> void:
	if is_dead or amount <= 0:
		return
	var previous_health := current_health
	current_health = min(current_health + amount, max_health)
	if current_health == previous_health:
		return
	health_changed.emit(current_health, max_health)
	show_status_text("+%d" % (current_health - previous_health), Color(0.447059, 0.92549, 0.584314, 1))

func die() -> void:
	if revive_charges > 0:
		revive_charges -= 1
		current_health = max(int(ceil(float(max_health) * 0.45)), 1)
		damage_guard_remaining = 1.25
		health_changed.emit(current_health, max_health)
		spawn_relic_burst(Color(1.0, 0.768627, 0.47451, 0.95), 1.35, 3.0)
		show_status_text("遗物复苏", Color(1.0, 0.792157, 0.470588, 1.0))
		return
	is_dead = true
	$CollisionShape2D.set_deferred("disabled", true)
	modulate = Color(0.55, 0.55, 0.55, 1.0)
	died.emit()

func upgrade_max_health() -> void:
	max_health += 1
	current_health = min(current_health + 1, max_health)
	health_changed.emit(current_health, max_health)

func upgrade_speed() -> void:
	speed += 30.0

func upgrade_fire_rate() -> void:
	if shoot_timer != null:
		shoot_timer.wait_time = max(shoot_timer.wait_time - 0.03, 0.08)

func show_damage_text(amount: int) -> void:
	var damage_text = DAMAGE_TEXT_SCENE.instantiate()
	damage_text.global_position = global_position + Vector2(0, -28)
	get_tree().current_scene.add_child(damage_text)
	if damage_text.has_method("setup_style"):
		damage_text.setup_style(amount, Color(1, 0.364706, 0.364706, 1))

func apply_archetype(archetype_id: String) -> void:
	current_archetype_id = archetype_id
	archetype_data = RunState.get_archetype_data(archetype_id)
	speed = float(archetype_data.get("speed", speed))
	max_health = int(archetype_data.get("max_health", max_health))
	bullet_damage = int(archetype_data.get("bullet_damage", bullet_damage))
	if shoot_timer != null:
		shoot_timer.wait_time = float(archetype_data.get("fire_rate", shoot_timer.wait_time))
	skill_cooldown_duration = float(archetype_data.get("skill_cooldown", skill_cooldown_duration))
	body.color = archetype_data.get("body_color", body.color)
	facing.color = archetype_data.get("facing_color", facing.color)

func spawn_bullet(target_direction: Vector2, initial_damage: int, speed_scale: float = 1.0, spawn_offset: Vector2 = Vector2.ZERO) -> void:
	if bullet_scene == null:
		return
	var bullet = bullet_scene.instantiate()
	bullet.global_position = muzzle.global_position + spawn_offset
	get_tree().current_scene.add_child(bullet)
	if bullet.has_method("setup"):
		bullet.setup(target_direction, initial_damage, speed_scale)

func use_active_skill() -> void:
	if skill_cooldown_remaining > 0.0:
		return

	match current_archetype_id:
		"warden":
			use_warden_skill()
		"ranger":
			use_ranger_skill()
		"arcanist":
			use_arcanist_skill()
		"tempest":
			use_tempest_skill()
		_:
			use_ranger_skill()

	if echo_prism_level > 0:
		release_echo_prism()
	if mirror_sigil_owned:
		trigger_mirror_sigil()
	if current_archetype_id == "arcanist" and arcanist_spellweave_level > 0:
		spellweave_shots_remaining = max(spellweave_shots_remaining, get_spellweave_shot_budget())
		show_status_text("秘纹灌注", Color(0.87451, 0.690196, 1.0, 1.0))

	skill_cooldown_remaining = skill_cooldown_duration

func use_warden_skill() -> void:
	var hit_count := 0
	var skill_damage := 2 + skill_power_bonus + active_skill_evolution_level
	var skill_radius := 140.0 + float(active_skill_evolution_level) * 32.0
	var heal_amount := 1 if active_skill_evolution_level < 2 else 2
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy == null or not is_instance_valid(enemy):
			continue
		if global_position.distance_to(enemy.global_position) <= skill_radius and enemy.has_method("take_damage"):
			enemy.take_damage(skill_damage)
			hit_count += 1
	if hit_count > 0:
		current_health = min(current_health + heal_amount, max_health)
		health_changed.emit(current_health, max_health)
		show_skill_result_text("震击命中 %d" % hit_count, Color(1.0, 0.819608, 0.509804, 1.0))
	else:
		show_skill_result_text("震击落空", Color(0.741176, 0.909804, 1.0, 1.0))

func use_ranger_skill() -> void:
	var base_direction := get_effective_aim_direction(muzzle.global_position)
	if base_direction == Vector2.ZERO:
		base_direction = Vector2.UP
	var volley_angles: Array[float] = [-0.28, -0.14, 0.0, 0.14, 0.28]
	if active_skill_evolution_level >= 1:
		volley_angles = [-0.36, -0.22, -0.1, 0.0, 0.1, 0.22, 0.36]
	if active_skill_evolution_level >= 2:
		volley_angles = [-0.42, -0.3, -0.18, -0.08, 0.0, 0.08, 0.18, 0.3, 0.42]
	var damage_bonus := 0 if active_skill_evolution_level < 2 else 1
	var speed_scale := 1.1 + float(active_skill_evolution_level) * 0.08
	for angle_offset in volley_angles:
		spawn_bullet(base_direction.rotated(angle_offset), bullet_damage + damage_bonus, speed_scale)
	show_skill_result_text("齐射 %d 发" % volley_angles.size(), Color(0.560784, 0.960784, 0.729412, 1.0))

func use_arcanist_skill() -> void:
	var projectile_count := 8 + active_skill_evolution_level * 2
	var projectile_damage := bullet_damage + skill_power_bonus + maxi(active_skill_evolution_level - 1, 0)
	var speed_scale := 0.82 + float(active_skill_evolution_level) * 0.08
	for index in range(projectile_count):
		var direction := Vector2.RIGHT.rotated((TAU / float(projectile_count)) * float(index))
		spawn_bullet(direction, projectile_damage, speed_scale)
	show_skill_result_text("星环 %d 枚" % projectile_count, Color(0.87451, 0.690196, 1.0, 1.0))

func use_tempest_skill() -> void:
	var source_point := get_effective_aim_point()
	var chain_hits := 3 + active_skill_evolution_level
	var strike_radius := 150.0 + float(active_skill_evolution_level) * 36.0
	var strike_damage := 2 + skill_power_bonus + active_skill_evolution_level
	var already_hit: Array[Node] = []
	var current_target := find_tempest_target(source_point, already_hit, strike_radius)
	var hit_count := 0
	while current_target != null and hit_count < chain_hits:
		if current_target.has_method("take_damage"):
			current_target.take_damage(strike_damage)
			show_tempest_arc(current_target.global_position, hit_count)
			already_hit.append(current_target)
			source_point = current_target.global_position
			hit_count += 1
			current_target = find_tempest_target(source_point, already_hit, strike_radius)
		else:
			break
	if hit_count <= 0:
		show_skill_result_text("雷印落空", Color(0.741176, 0.909804, 1.0, 1.0))
	else:
		show_skill_result_text("雷链命中 %d" % hit_count, Color(0.52549, 0.905882, 1.0, 1.0))

func show_skill_result_text(text: String, color: Color) -> void:
	show_status_text(text, color)

func find_tempest_target(origin: Vector2, excluded_targets: Array[Node], radius: float) -> Node:
	var nearest_target: Node = null
	var nearest_distance := radius
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy == null or not is_instance_valid(enemy):
			continue
		if excluded_targets.has(enemy):
			continue
		var distance_to_origin := origin.distance_to(enemy.global_position)
		if distance_to_origin <= nearest_distance:
			nearest_distance = distance_to_origin
			nearest_target = enemy
	return nearest_target

func get_effective_aim_direction(origin: Vector2 = global_position) -> Vector2:
	var aim_point := get_effective_aim_point()
	var aim_direction := aim_point - origin
	if aim_direction != Vector2.ZERO:
		return aim_direction
	if facing != null and is_instance_valid(facing):
		return Vector2.UP.rotated(facing.rotation - PI / 2.0)
	if virtual_move_vector.length() > 0.001:
		return virtual_move_vector
	if velocity.length() > 0.001:
		return velocity
	return Vector2.UP

func get_effective_aim_point() -> Vector2:
	var touch_target := get_touch_target_position()
	if touch_target != Vector2.ZERO:
		return touch_target
	return get_global_mouse_position()

func get_touch_target_position() -> Vector2:
	var nearest_enemy := get_nearest_enemy()
	if nearest_enemy != null and is_instance_valid(nearest_enemy):
		return nearest_enemy.global_position
	if virtual_move_vector.length() > 0.001:
		return global_position + virtual_move_vector.normalized() * 160.0
	if velocity.length() > 0.001:
		return global_position + velocity.normalized() * 160.0
	return Vector2.ZERO

func get_nearest_enemy() -> Node:
	var nearest_enemy: Node = null
	var nearest_distance := INF
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy == null or not is_instance_valid(enemy):
			continue
		var distance_to_enemy := global_position.distance_squared_to(enemy.global_position)
		if distance_to_enemy < nearest_distance:
			nearest_distance = distance_to_enemy
			nearest_enemy = enemy
	return nearest_enemy

func show_tempest_arc(target_position: Vector2, chain_index: int) -> void:
	var offset := Vector2(randf_range(-12.0, 12.0), -20.0 - float(chain_index) * 6.0)
	var damage_text = DAMAGE_TEXT_SCENE.instantiate()
	damage_text.global_position = target_position + offset
	get_tree().current_scene.add_child(damage_text)
	if damage_text.has_method("setup_text"):
		damage_text.setup_text("雷击", Color(0.52549, 0.905882, 1.0, 1.0))

func get_archetype_name() -> String:
	return str(archetype_data.get("display_name", "未命名职业"))

func get_archetype_id() -> String:
	return current_archetype_id

func get_current_health_value() -> int:
	return current_health

func get_max_health_value() -> int:
	return max_health

func can_take_risk_contract() -> bool:
	return current_health >= 4

func apply_risk_contract(contract_name: String = "高压契约", contract_color: Color = Color(1.0, 0.756863, 0.478431, 1.0)) -> void:
	if not can_take_risk_contract():
		return
	current_health = max(current_health - 2, 1)
	health_changed.emit(current_health, max_health)
	show_status_text("契约代价 -2", Color(1.0, 0.552941, 0.552941, 1.0))
	upgrade_bullet_damage()
	upgrade_fire_rate()
	upgrade_skill_power()
	show_status_text(contract_name, contract_color)

func get_upgrade_recommendation(upgrade_id: String) -> Dictionary:
	var score := 0
	var reasons: Array[String] = []
	match upgrade_id:
		"health":
			if current_health < max_health:
				score += 3
				append_recommendation_reason(reasons, "能顺带回补生命，稳住下一波容错")
			if current_archetype_id == "warden":
				score += 2
				append_recommendation_reason(reasons, "继续放大前排承伤优势")
			elif current_archetype_id == "ranger" or current_archetype_id == "tempest":
				score += 1
				append_recommendation_reason(reasons, "能补足脆皮职业的失误空间")
		"speed":
			if current_archetype_id == "ranger" or current_archetype_id == "tempest":
				score += 3
				append_recommendation_reason(reasons, "更容易维持游走、拉扯和转火节奏")
			if mirror_sigil_owned:
				score += 1
				append_recommendation_reason(reasons, "能放大镜步后的位移窗口")
		"fire_rate":
			if current_archetype_id == "ranger":
				score += 2
				append_recommendation_reason(reasons, "更快叠满追猎，持续火力更顺")
			if ranger_momentum_level > 0:
				score += 2
				append_recommendation_reason(reasons, "能更频繁触发追猎齐射")
			if tempest_conductor_level > 0:
				score += 2
				append_recommendation_reason(reasons, "能更快蓄满导流雷击")
			if rift_heart_owned:
				score += 1
				append_recommendation_reason(reasons, "能更稳定推进裂隙散射循环")
		"bullet_damage":
			if current_archetype_id == "arcanist":
				score += 3
				append_recommendation_reason(reasons, "奥术师对单发质量的收益最高")
			if rift_heart_owned:
				score += 2
				append_recommendation_reason(reasons, "会同步抬高裂隙散射的每发伤害")
			if multishot_level > 0:
				score += 1
				append_recommendation_reason(reasons, "多弹道构筑会放大每点伤害价值")
		"skill_haste":
			if current_archetype_id == "arcanist" or current_archetype_id == "tempest":
				score += 3
				append_recommendation_reason(reasons, "能更快回到职业技能爆发窗口")
			if echo_prism_level > 0:
				score += 2
				append_recommendation_reason(reasons, "会更频繁触发棱镜回响")
			if mirror_sigil_owned:
				score += 1
				append_recommendation_reason(reasons, "能更快刷新镜纹护佑与镜袭")
		"multishot":
			if current_archetype_id == "ranger":
				score += 3
				append_recommendation_reason(reasons, "最适合游侠扩散正面火力覆盖")
			elif current_archetype_id == "warden":
				score += 1
				append_recommendation_reason(reasons, "能补前排职业的远程清怪效率")
		"hunter_instinct":
			if current_archetype_id == "warden":
				score += 3
				append_recommendation_reason(reasons, "更适合长时间站场换血")
			if current_health < max_health:
				score += 1
				append_recommendation_reason(reasons, "当前就能缓解血线压力")
		"combat_frenzy":
			if current_archetype_id == "ranger" or current_archetype_id == "tempest":
				score += 3
				append_recommendation_reason(reasons, "能直接提速高机动职业的整套循环")
			elif current_archetype_id == "arcanist":
				score += 1
				append_recommendation_reason(reasons, "也能补奥术师的机动短板")
		"phoenix_feather":
			if current_archetype_id == "ranger" or current_archetype_id == "tempest" or max_health <= 5:
				score += 3
				append_recommendation_reason(reasons, "先补一层复活保险，后期容错更高")
		"titan_core":
			if current_archetype_id == "warden" or current_archetype_id == "arcanist":
				score += 3
				append_recommendation_reason(reasons, "最直接放大厚度与单发质量")
		"tempo_reactor":
			if current_archetype_id == "ranger" or current_archetype_id == "tempest":
				score += 3
				append_recommendation_reason(reasons, "能把高机动职业的节奏继续拉满")
			if echo_prism_level > 0 or mirror_sigil_owned:
				score += 1
				append_recommendation_reason(reasons, "会加快现有遗物循环的刷新频率")
		"echo_prism":
			if current_archetype_id == "arcanist" or current_archetype_id == "tempest":
				score += 3
				append_recommendation_reason(reasons, "更契合法系技能频发的清场节奏")
			if skill_cooldown_duration <= 8.0:
				score += 1
				append_recommendation_reason(reasons, "当前冷却已经够快，回响价值更稳定")
		"mirror_sigil":
			if current_archetype_id == "ranger" or current_archetype_id == "tempest":
				score += 3
				append_recommendation_reason(reasons, "游走职业更容易把无伤窗口换成输出")
		"rift_heart":
			if current_archetype_id == "warden" or current_archetype_id == "ranger":
				score += 3
				append_recommendation_reason(reasons, "更适合靠普攻节奏持续滚雪球")
			elif current_archetype_id == "arcanist":
				score += 1
				append_recommendation_reason(reasons, "能补技能真空期的普攻输出")
		"warden_skill_evolution":
			score += 4
			append_recommendation_reason(reasons, "这是守望者最强的核心技能跃迁点")
		"warden_guard":
			score += 3
			append_recommendation_reason(reasons, "同时补厚度与技能循环，前排收益稳定")
		"warden_retaliation":
			score += 3
			append_recommendation_reason(reasons, "贴身换血越多，反震收益越高")
		"ranger_skill_evolution":
			score += 4
			append_recommendation_reason(reasons, "直接决定游侠齐射的质变上限")
		"ranger_stride":
			score += 3
			append_recommendation_reason(reasons, "能同步补机动与子弹质量")
		"ranger_momentum":
			score += 3
			append_recommendation_reason(reasons, "适合走持续普攻压制的游侠流派")
		"arcanist_skill_evolution":
			score += 4
			append_recommendation_reason(reasons, "这是奥术师最关键的爆发跃迁节点")
		"arcanist_surge":
			score += 3
			append_recommendation_reason(reasons, "能同时抬高技能伤害与补射节奏")
		"arcanist_spellweave":
			score += 3
			append_recommendation_reason(reasons, "适合把技能后摇转成高质量普攻窗口")
		"tempest_skill_evolution":
			score += 4
			append_recommendation_reason(reasons, "直接扩张风暴使的清场与锁定范围")
		"tempest_flux":
			score += 3
			append_recommendation_reason(reasons, "同时补技能威力、走位和循环节奏")
		"tempest_conductor":
			score += 3
			append_recommendation_reason(reasons, "适合把普攻频率转成额外雷击收益")
	if reasons.is_empty():
		append_recommendation_reason(reasons, "适合稳定补强当前构筑")
	return {
		"score": score,
		"reason": combine_recommendation_reasons(reasons)
	}

func append_recommendation_reason(reasons: Array[String], reason: String) -> void:
	if reason.is_empty() or reasons.has(reason):
		return
	reasons.append(reason)

func combine_recommendation_reasons(reasons: Array[String]) -> String:
	if reasons.is_empty():
		return "适合稳定补强当前构筑"
	if reasons.size() == 1:
		return reasons[0]
	return "%s，%s" % [reasons[0], reasons[1]]

func get_skill_status_text() -> String:
	var skill_name := get_active_skill_name()
	if skill_cooldown_remaining <= 0.0:
		return "技能[空格/技能键]：%s 已就绪" % skill_name
	return "技能[空格/技能键]：%s %.1f 秒" % [skill_name, skill_cooldown_remaining]

func should_auto_collect_pickup(pickup_type: String) -> bool:
	match pickup_type:
		"healing":
			return current_health < max_health
		"skill":
			return skill_cooldown_remaining > 1.0
		"ward":
			return damage_guard_remaining <= 0.4
		"frenzy":
			return frenzy_pickup_remaining <= 1.0
		_:
			return true

func get_nearby_pickup_counts(radius: float = PICKUP_OPPORTUNITY_RADIUS) -> Dictionary:
	var counts := {
		"healing": 0,
		"skill": 0,
		"ward": 0,
		"frenzy": 0
	}
	var radius_squared := radius * radius
	for candidate in get_tree().get_nodes_in_group("pickups"):
		if candidate == null or not is_instance_valid(candidate):
			continue
		if not (candidate is Node2D):
			continue
		var pickup_type := str(candidate.get("pickup_type"))
		if not counts.has(pickup_type):
			continue
		if global_position.distance_squared_to((candidate as Node2D).global_position) > radius_squared:
			continue
		counts[pickup_type] = int(counts.get(pickup_type, 0)) + 1
	return counts

func get_pickup_opportunity_prompt() -> String:
	var nearby_counts := get_nearby_pickup_counts()
	if int(nearby_counts.get("healing", 0)) > 0 and current_health >= max_health:
		return "附近留有治疗球，可留到换血后再回收"
	if int(nearby_counts.get("ward", 0)) > 0 and damage_guard_remaining > 0.4:
		return "附近留有护盾球，可留给下一次穿压制区"
	if int(nearby_counts.get("frenzy", 0)) > 0 and frenzy_pickup_remaining > 1.0:
		return "附近留有狂热球，可留到下一轮压场再吃"
	if int(nearby_counts.get("skill", 0)) > 0 and skill_cooldown_remaining <= 1.0:
		return "附近留有充能球，先交技能再回收更赚"
	return ""

func get_resource_timing_color(pickup_type: String) -> Color:
	match pickup_type:
		"healing":
			return Color(0.447059, 0.92549, 0.584314, 1.0)
		"skill":
			return Color(1.0, 0.788235, 0.392157, 1.0)
		"ward":
			return Color(0.584314, 0.901961, 1.0, 1.0)
		"frenzy":
			return Color(1.0, 0.611765, 0.333333, 1.0)
		_:
			return Color.WHITE

func is_ranger_momentum_window_ready() -> bool:
	return ranger_momentum_level > 0 and ranger_momentum_charge >= get_ranger_momentum_threshold() - 1

func is_tempest_conductor_window_ready() -> bool:
	return tempest_conductor_level > 0 and tempest_conductor_charge >= get_tempest_conductor_threshold() - 1

func is_arcanist_spellweave_window_ready() -> bool:
	return spellweave_shots_remaining > 0 or (mirror_sigil_owned and mirror_burst_remaining > 0)

func is_mirror_burst_window_ready() -> bool:
	return mirror_sigil_owned and mirror_burst_remaining > 0

func is_rift_heart_window_ready() -> bool:
	return rift_heart_owned and rift_heart_charge >= get_rift_heart_threshold() - 1

func get_resource_timing_pickup_order(context_id: String = "") -> Array[String]:
	if is_mirror_burst_window_ready():
		return build_string_array(["frenzy", "skill", "ward", "healing"])
	if is_rift_heart_window_ready():
		return build_string_array(["skill", "ward", "frenzy", "healing"])
	match current_archetype_id:
		"warden":
			if context_id == "boss_support" or context_id == "boss_phase":
				return build_string_array(["ward", "healing", "frenzy", "skill"])
			return build_string_array(["ward", "healing", "skill", "frenzy"])
		"ranger":
			if is_ranger_momentum_window_ready():
				return build_string_array(["frenzy", "skill", "ward", "healing"])
			if ranger_momentum_level > 0 and ranger_momentum_charge > 0:
				return build_string_array(["skill", "frenzy", "ward", "healing"])
			return build_string_array(["ward", "frenzy", "skill", "healing"])
		"arcanist":
			if is_arcanist_spellweave_window_ready():
				return build_string_array(["skill", "frenzy", "ward", "healing"])
			if rift_heart_owned and rift_heart_charge >= get_rift_heart_threshold() - 1:
				return build_string_array(["skill", "ward", "frenzy", "healing"])
			return build_string_array(["ward", "skill", "frenzy", "healing"])
		"tempest":
			if is_tempest_conductor_window_ready():
				return build_string_array(["skill", "frenzy", "ward", "healing"])
			if tempest_conductor_level > 0 and tempest_conductor_charge > 0:
				return build_string_array(["skill", "ward", "frenzy", "healing"])
			return build_string_array(["ward", "frenzy", "skill", "healing"])
		_:
			return build_string_array(["ward", "frenzy", "skill", "healing"])

func can_offer_resource_timing_pickup(pickup_type: String, nearby_counts: Dictionary, context_id: String = "") -> bool:
	if int(nearby_counts.get(pickup_type, 0)) <= 0:
		return false
	match pickup_type:
		"healing":
			if context_id == "":
				return current_health >= max_health
			return current_health >= int(ceil(float(max_health) * 0.7))
		"skill":
			return skill_cooldown_remaining <= 1.0
		"ward":
			return damage_guard_remaining > 0.4
		"frenzy":
			return frenzy_pickup_remaining > 1.0
		_:
			return false

func get_archetype_resource_timing_text(pickup_type: String, context_id: String = "", short_form: bool = false) -> String:
	if is_mirror_burst_window_ready():
		match pickup_type:
			"ward":
				return "护盾镜袭已备" if short_form else "护盾球已留场，镜袭起手时补护盾，更适合贴脸追压后安全撤出。"
			"frenzy":
				return "狂热镜袭已备" if short_form else "狂热球已留场，等镜袭装填在手时再开，最适合把这轮爆发追击打满。"
			"skill":
				return "充能镜袭已备" if short_form else "充能球已留场，先交技能再接镜袭追压，能把这轮构筑爆发串起来。"
			"healing":
				return "治疗镜步已备" if short_form else "治疗球已留场，等镜袭换血后再补，更容易稳住这轮贴脸窗口。"
	if is_rift_heart_window_ready():
		match pickup_type:
			"ward":
				return "护盾裂隙已备" if short_form else "护盾球已留场，裂隙散射起手前补护盾，更适合穿火力线抢爆发。"
			"frenzy":
				return "狂热裂隙已备" if short_form else "狂热球已留场，等裂隙散射触发前再开，最适合把这轮清场拉满。"
			"skill":
				return "充能裂隙已备" if short_form else "充能球已留场，先交技能再接裂隙散射，能把这轮次级爆发连成整拍。"
			"healing":
				return "治疗裂隙已备" if short_form else "治疗球已留场，等裂隙换血后再补，更容易继续压下一拍。"
	match current_archetype_id:
		"warden":
			match pickup_type:
				"ward":
					return "护盾顶拍已备" if short_form else "护盾球已留场，留给%s顶拍更稳。" % ["二阶段贴脸" if context_id == "boss_phase" else "补援压脸" if context_id == "boss_support" else "高压换血"]
				"frenzy":
					return "狂热反推已备" if short_form else "狂热球已留场，等%s再开更适合守望者反推。" % ["二阶段反压" if context_id == "boss_phase" else "补援进场" if context_id == "boss_support" else "高压拍点"]
				"skill":
					return "充能护场已备" if short_form else "充能球已留场，先交技能再续一轮反震与护场更赚。"
				"healing":
					return "治疗回顶已备" if short_form else "治疗球已留场，等正面换血后再补更值。"
		"ranger":
			match pickup_type:
				"ward":
					return "护盾拉枪已备" if short_form else "护盾球已留场，留给%s横移穿线时再吃更稳。" % ["二阶段追击" if context_id == "boss_phase" else "补援包夹" if context_id == "boss_support" else "高压火力线"]
				"frenzy":
					if is_ranger_momentum_window_ready():
						return "狂热齐射已备" if short_form else "狂热球已留场，等追猎齐射起手时再开，能把这轮追击彻底打满。"
					return "狂热追猎已备" if short_form else "狂热球已留场，等追猎齐射或%s追击窗口再开更赚。" % ["二阶段" if context_id == "boss_phase" else "补援第二拍" if context_id == "boss_support" else "高压精英"]
				"skill":
					if is_ranger_momentum_window_ready():
						return "充能齐射已备" if short_form else "充能球已留场，先交技能再接追猎齐射，最适合连续追击。"
					return "充能追击已备" if short_form else "充能球已留场，先交技能再续下一轮追击更顺。"
				"healing":
					return "治疗拉扯已备" if short_form else "治疗球已留场，等拉扯换血后再补更稳。"
		"arcanist":
			match pickup_type:
				"ward":
					if is_arcanist_spellweave_window_ready():
						return "护盾续法已备" if short_form else "护盾球已留场，给秘纹续法和镜袭追压补一层保险更稳。"
					return "护盾织法已备" if short_form else "护盾球已留场，给%s铺秘纹时补一层保险更稳。" % ["二阶段" if context_id == "boss_phase" else "补援清场" if context_id == "boss_support" else "高压拍点"]
				"frenzy":
					if is_arcanist_spellweave_window_ready():
						return "狂热续法已备" if short_form else "狂热球已留场，等秘纹在手时开掉，能把这轮续法伤害放大。"
					return "狂热秘纹已备" if short_form else "狂热球已留场，等秘纹齐备或%s爆发再开更赚。" % ["二阶段" if context_id == "boss_phase" else "补援补满" if context_id == "boss_support" else "高压入场"]
				"skill":
					if is_arcanist_spellweave_window_ready():
						return "充能续法已备" if short_form else "充能球已留场，先交技能再续秘纹爆发，最适合把这轮织法打满。"
					if is_rift_heart_window_ready():
						return "充能裂法已备" if short_form else "充能球已留场，先交技能再接裂隙散射，会比直接回收更适合术士的连段。"
					return "充能织法已备" if short_form else "充能球已留场，先交技能再续下一轮秘纹爆发更顺。"
				"healing":
					return "治疗续法已备" if short_form else "治疗球已留场，等换血后继续铺秘纹更稳。"
		"tempest":
			match pickup_type:
				"ward":
					if is_tempest_conductor_window_ready():
						return "护盾雷穿已备" if short_form else "护盾球已留场，等导流就绪后穿场时再吃，更容易把雷链打出来。"
					if is_rift_heart_window_ready():
						return "护盾裂雷已备" if short_form else "护盾球已留场，裂隙散射接导流时再补护盾，更适合横切火力线。"
					return "护盾导流已备" if short_form else "护盾球已留场，留给%s导流穿场时再吃更稳。" % ["二阶段" if context_id == "boss_phase" else "补援压场" if context_id == "boss_support" else "高压火力线"]
				"frenzy":
					if is_tempest_conductor_window_ready():
						return "狂热雷链已备" if short_form else "狂热球已留场，等导流雷击起手时再开，最适合把雷链压场拉满。"
					return "狂热雷场已备" if short_form else "狂热球已留场，等雷场或%s压场时再开更赚。" % ["二阶段" if context_id == "boss_phase" else "补援第二拍" if context_id == "boss_support" else "高压精英"]
				"skill":
					if is_tempest_conductor_window_ready():
						return "充能雷链已备" if short_form else "充能球已留场，先交技能再续导流雷链，最适合接这轮导流爆发。"
					if is_rift_heart_window_ready():
						return "充能裂雷已备" if short_form else "充能球已留场，先交技能再接裂隙散射和雷链，会比立刻回收更适合风暴构筑。"
					return "充能导流已备" if short_form else "充能球已留场，先交技能再续导流链会更顺。"
				"healing":
					return "治疗稳雷已备" if short_form else "治疗球已留场，等高压换血后再稳住雷场。"
	match pickup_type:
		"ward":
			return "护盾球已备" if short_form else "护盾球已留场，可留给下一次危险穿场。"
		"frenzy":
			return "狂热窗口已备" if short_form else "狂热球已留场，等高威胁入场再开更赚。"
		"skill":
			return "充能接续已备" if short_form else "充能球已留场，先交技能再续一轮输出。"
		"healing":
			return "治疗回稳已备" if short_form else "治疗球已留场，等换血后再回收更稳。"
		_:
			return ""

func get_resource_timing_entry(context_id: String = "", short_form: bool = false) -> Dictionary:
	var nearby_counts := get_nearby_pickup_counts()
	for pickup_type in get_resource_timing_pickup_order(context_id):
		if not can_offer_resource_timing_pickup(pickup_type, nearby_counts, context_id):
			continue
		var text := get_archetype_resource_timing_text(pickup_type, context_id, short_form)
		if text.is_empty():
			continue
		return {
			"pickup_type": pickup_type,
			"text": text,
			"color": get_resource_timing_color(pickup_type)
		}
	return {}

func get_threat_resource_timing_prompt(context_id: String = "") -> String:
	var entry := get_resource_timing_entry(context_id, false)
	return str(entry.get("text", ""))

func get_threat_resource_timing_cue(context_id: String = "") -> Dictionary:
	var entry := get_resource_timing_entry(context_id, true)
	if entry.is_empty():
		return {}
	return {
		"text": str(entry.get("text", "")),
		"color": entry.get("color", Color.WHITE)
	}

func get_combat_resource_context_label(context_id: String) -> String:
	match context_id:
		"boss_phase":
			return "二阶段"
		"boss_support":
			return "补援拍点"
		"pact_wave":
			return "高压拍点"
		_:
			return ""

func get_combat_resource_execution_prompt() -> String:
	var context_id := get_current_combat_cue_context_id()
	var entry := get_resource_timing_entry(context_id, true)
	if entry.is_empty():
		return ""
	var pickup_type := str(entry.get("pickup_type", ""))
	var context_label := get_combat_resource_context_label(context_id)
	match current_archetype_id:
		"ranger":
			if is_ranger_momentum_window_ready():
				match pickup_type:
					"frenzy":
						if not context_label.is_empty():
							return "追猎齐射已就绪，狂热可留到%s一起开" % context_label
						return "追猎齐射已就绪，狂热可留到这一拍一起开"
					"skill":
						if context_id == "boss_support":
							return "追猎齐射已就绪，先交技能再接补援追击更赚"
						return "追猎齐射已就绪，先交技能再收充能更赚"
					"ward":
						if context_id == "boss_phase":
							return "追猎齐射已就绪，护盾可留给二阶段贴脸追击时补"
						return "追猎齐射已就绪，护盾可留给贴脸追击时补"
					"healing":
						if not context_label.is_empty():
							return "追猎齐射在手，治疗可留到%s换血后再补" % context_label
						return "追猎齐射在手，治疗可留到换血追击后再补"
		"arcanist":
			if is_mirror_burst_window_ready():
				match pickup_type:
					"frenzy":
						if not context_label.is_empty():
							return "镜袭已装填，狂热可留到%s起手" % context_label
						return "镜袭已装填，狂热可留到镜袭起手这一拍"
					"skill":
						if context_id == "boss_phase":
							return "镜袭已装填，先交技能再接二阶段追压更赚"
						return "镜袭已装填，先交技能再收充能能把追压串满"
					"ward":
						if context_id == "boss_support":
							return "镜袭已装填，护盾可留给补援清场追压时补"
						return "镜袭已装填，护盾可留给贴脸追压时补"
					"healing":
						if not context_label.is_empty():
							return "镜袭窗口在手，治疗可留到%s换血后再补" % context_label
						return "镜袭窗口在手，治疗可留到换血追压后再补"
			if is_rift_heart_window_ready():
				match pickup_type:
					"skill":
						if context_id == "pact_wave":
							return "裂隙散射已就绪，先交技能再接高压清场更顺"
						return "裂隙散射已就绪，先交技能再收充能更顺"
					"frenzy":
						if not context_label.is_empty():
							return "裂隙散射已就绪，狂热可留到%s一起开" % context_label
						return "裂隙散射已就绪，狂热可留到清场这一拍一起开"
					"ward":
						if context_id == "boss_phase":
							return "裂隙散射已就绪，护盾可留给二阶段穿火力线时补"
						return "裂隙散射已就绪，护盾可留给穿火力线时补"
					"healing":
						if not context_label.is_empty():
							return "裂隙窗口在手，治疗可留到%s换血压场后再补" % context_label
						return "裂隙窗口在手，治疗可留到换血压场后再补"
			if spellweave_shots_remaining > 0:
				match pickup_type:
					"skill":
						if context_id == "boss_support":
							return "秘纹仍在续法，先交技能再接补援清场最顺"
						return "秘纹仍在续法，先交技能再收充能最顺"
					"frenzy":
						if not context_label.is_empty():
							return "秘纹仍在续法，狂热可留到%s续法一起开" % context_label
						return "秘纹仍在续法，狂热可留到这轮续法一起开"
		"tempest":
			if is_tempest_conductor_window_ready():
				match pickup_type:
					"skill":
						if context_id == "pact_wave":
							return "导流就绪，充能可留给高压穿场接续"
						return "导流就绪，充能接续已备"
					"frenzy":
						if not context_label.is_empty():
							return "导流就绪，狂热可留到%s雷链起手" % context_label
						return "导流就绪，狂热可留到雷链起手这一拍"
					"ward":
						if context_id == "boss_support":
							return "导流就绪，护盾可留给补援压场穿线时补"
						return "导流就绪，护盾可留给穿场引雷时补"
					"healing":
						if not context_label.is_empty():
							return "导流窗口在手，治疗可留到%s换血后再补" % context_label
						return "导流窗口在手，治疗可留到换血穿场后再补"
			if is_rift_heart_window_ready():
				match pickup_type:
					"skill":
						if context_id == "pact_wave":
							return "裂隙导流已备，先交技能再接高压连段更赚"
						return "裂隙导流已备，先交技能再收充能能把连段串满"
					"ward":
						if context_id == "boss_phase":
							return "裂隙导流已备，护盾可留给二阶段横切火力线时补"
						return "裂隙导流已备，护盾可留给横切火力线时补"
		"warden":
			match pickup_type:
				"ward":
					if not context_label.is_empty():
						return "护盾球可留给%s顶拍换血时补" % context_label
					return "护盾球可留给下一次顶拍换血时补"
				"healing":
					if not context_label.is_empty():
						return "治疗球可留到%s正面换血后再回稳" % context_label
					return "治疗球可留到正面换血后再回稳"
	var short_text := str(entry.get("text", "")).strip_edges()
	if short_text.is_empty():
		return ""
	match pickup_type:
		"skill":
			if not context_label.is_empty():
				return "%s，先交技能再回收更适合%s" % [short_text, context_label]
			return "%s，先交技能再回收" % short_text
		"frenzy":
			if not context_label.is_empty():
				return "%s，留到%s再开" % [short_text, context_label]
			return "%s，留到高压拍点再开" % short_text
		"ward":
			if not context_label.is_empty():
				return "%s，留给%s危险穿场" % [short_text, context_label]
			return "%s，留给下一次危险穿场" % short_text
		"healing":
			if not context_label.is_empty():
				return "%s，留到%s换血后再补" % [short_text, context_label]
			return "%s，留到换血后再补" % short_text
		_:
			return short_text

func get_combat_state_priority() -> String:
	var health_ratio: float = float(current_health) / float(maxi(max_health, 1))
	if health_ratio <= 0.35:
		return "survival_critical"
	if (damage_guard_remaining > 0.0 and damage_guard_remaining <= 0.7) or health_ratio <= 0.55:
		return "survival_warning"
	if not get_combat_resource_execution_prompt().is_empty():
		if is_mirror_burst_window_ready() or is_rift_heart_window_ready() or is_ranger_momentum_window_ready() or is_tempest_conductor_window_ready() or spellweave_shots_remaining > 0:
			return "resource_combo"
		return "resource_hold"
	if is_mirror_burst_window_ready() or is_rift_heart_window_ready() or is_ranger_momentum_window_ready() or is_tempest_conductor_window_ready():
		return "burst_window"
	if frenzy_pickup_remaining > 0.0 or spellweave_shots_remaining > 0 or damage_guard_remaining > 0.0 or (skill_cooldown_remaining > 0.0 and skill_cooldown_remaining <= 1.2):
		return "tempo_window"
	if not get_pickup_opportunity_prompt().is_empty():
		return "resource_hold"
	return "stable"

func get_combat_state_prompt_tag() -> String:
	match get_combat_state_priority():
		"survival_critical", "survival_warning":
			return "保命"
		"resource_combo":
			return "兑现"
		"resource_hold":
			return "留球"
		"burst_window":
			return "爆发"
		"tempo_window":
			return "抢拍"
		_:
			return "节奏"

func format_combat_state_output(summary: String, prompt_text: String) -> String:
	if prompt_text.is_empty():
		return summary
	return "%s\n提示[%s]：%s" % [summary, get_combat_state_prompt_tag(), prompt_text]

func get_combat_resource_cue_text(pickup_type: String) -> String:
	match current_archetype_id:
		"ranger":
			if is_ranger_momentum_window_ready():
				match pickup_type:
					"frenzy":
						return "狂热齐射起手"
					"skill":
						return "充能齐射起手"
					"ward":
						return "护盾齐射压脸"
					"healing":
						return "治疗齐射续追"
		"arcanist":
			if is_mirror_burst_window_ready():
				match pickup_type:
					"frenzy":
						return "狂热镜袭起手"
					"skill":
						return "充能镜袭起手"
					"ward":
						return "护盾镜袭追压"
					"healing":
						return "治疗镜袭续压"
			if is_rift_heart_window_ready():
				match pickup_type:
					"skill":
						return "充能裂隙起手"
					"frenzy":
						return "狂热裂隙清场"
					"ward":
						return "护盾裂隙穿场"
					"healing":
						return "治疗裂隙续压"
			if spellweave_shots_remaining > 0:
				match pickup_type:
					"skill":
						return "充能秘纹续法"
					"frenzy":
						return "狂热秘纹续法"
		"tempest":
			if is_tempest_conductor_window_ready():
				match pickup_type:
					"skill":
						return "充能导流起手"
					"frenzy":
						return "狂热导流起手"
					"ward":
						return "护盾导流穿场"
					"healing":
						return "治疗导流续场"
			if is_rift_heart_window_ready():
				match pickup_type:
					"skill":
						return "充能裂雷起手"
					"ward":
						return "护盾裂雷横切"
		"warden":
			match pickup_type:
				"ward":
					return "护盾顶拍已留"
				"healing":
					return "治疗回顶已留"
	return ""

func get_current_combat_cue_context_id() -> String:
	if get_tree().current_scene != null and get_tree().current_scene.has_method("get_player_combat_cue_context_id"):
		return str(get_tree().current_scene.call("get_player_combat_cue_context_id")).strip_edges()
	return ""

func get_combat_resource_cue() -> Dictionary:
	if get_combat_state_priority() != "resource_combo":
		return {}
	var context_id := get_current_combat_cue_context_id()
	var entry := get_resource_timing_entry(context_id, true)
	if entry.is_empty():
		return {}
	var pickup_type := str(entry.get("pickup_type", ""))
	var signature_parts: Array[String] = []
	signature_parts.append(current_archetype_id)
	signature_parts.append(pickup_type)
	signature_parts.append(context_id if not context_id.is_empty() else "free")
	if is_mirror_burst_window_ready():
		signature_parts.append("mirror")
	if is_rift_heart_window_ready():
		signature_parts.append("rift")
	if is_ranger_momentum_window_ready():
		signature_parts.append("momentum")
	if is_tempest_conductor_window_ready():
		signature_parts.append("conductor")
	if spellweave_shots_remaining > 0:
		signature_parts.append("spellweave")
	var cue_text := get_combat_resource_cue_text(pickup_type)
	if cue_text.is_empty():
		cue_text = str(entry.get("text", "")).strip_edges()
	elif not context_id.is_empty():
		cue_text = str(get_archetype_resource_timing_text(pickup_type, context_id, true)).strip_edges()
	if cue_text.is_empty():
		return {}
	return {
		"pickup_type": pickup_type,
		"context_id": context_id,
		"text": cue_text,
		"color": entry.get("color", Color.WHITE),
		"signature": "|".join(signature_parts)
	}

func collect_pickup(pickup_type: String, amount: int) -> void:
	var was_deferred := false
	if pickup_type != "essence":
		was_deferred = not should_auto_collect_pickup(pickup_type)
	match pickup_type:
		"essence":
			show_status_text("+%d 精华" % amount, Color(0.454902, 0.909804, 0.964706, 1.0))
		"healing":
			heal(amount)
		"skill":
			reduce_skill_cooldown(float(amount) * 2.0)
			show_status_text("技能充能", Color(1.0, 0.788235, 0.392157, 1.0))
		"ward":
			apply_guard_pickup(1.6 + float(amount - 1) * 0.35)
			show_status_text("护盾护佑", Color(0.584314, 0.901961, 1.0, 1.0))
		"frenzy":
			apply_frenzy_pickup(6.0 + float(amount - 1) * 1.2)
			show_status_text("狂热超载", Color(1.0, 0.611765, 0.333333, 1.0))
		_:
			show_status_text("拾取", Color.WHITE)

	if get_tree().current_scene != null and get_tree().current_scene.has_method("register_pickup"):
		get_tree().current_scene.register_pickup(pickup_type, amount, was_deferred)

func reduce_skill_cooldown(seconds: float) -> void:
	skill_cooldown_remaining = max(skill_cooldown_remaining - seconds, 0.0)

func show_status_text(text: String, color: Color) -> void:
	var damage_text = DAMAGE_TEXT_SCENE.instantiate()
	damage_text.global_position = global_position + Vector2(0, -40)
	get_tree().current_scene.add_child(damage_text)
	if damage_text.has_method("setup_text"):
		damage_text.setup_text(text, color)

func show_relic_followup_feedback() -> void:
	spawn_relic_burst(Color(1.0, 0.847059, 0.505882, 0.78), 0.95, 2.25)
	show_status_text("遗物协同", Color(1.0, 0.847059, 0.505882, 1.0))

func suppress_priority_resource_cues(duration: float = 1.35) -> void:
	priority_resource_cue_suppression_remaining = max(priority_resource_cue_suppression_remaining, duration)

func show_priority_resource_timing_cue(text: String, color: Color, _context_id: String = "") -> void:
	var resolved_text := text.strip_edges()
	if resolved_text.is_empty():
		return
	suppress_priority_resource_cues()
	combat_resource_cue_signature = "priority:" + resolved_text
	show_status_text(resolved_text, color)

func get_combat_cue_priority(cue_id: String, pickup_type: String = "") -> int:
	var priority := int(COMBAT_CUE_PRIORITIES.get(cue_id, 0))
	var archetype_bonus = COMBAT_CUE_ARCHETYPE_PRIORITY_BONUS.get(current_archetype_id, {})
	var context_id := get_current_combat_cue_context_id()
	if typeof(archetype_bonus) == TYPE_DICTIONARY:
		priority += int(archetype_bonus.get(cue_id, 0))
	if cue_id == "resource_combo":
		match context_id:
			"boss_phase":
				priority += 12
			"boss_support":
				priority += 8
			"pact_wave":
				priority += 6
	if cue_id == "ready_window":
		match context_id:
			"boss_phase":
				priority += 6
			"boss_support":
				priority += 4
			"pact_wave":
				priority += 3
	if cue_id == "guard_fade" and (context_id == "boss_phase" or context_id == "pact_wave"):
		priority += 3
	if cue_id == "low_health_warning" and (context_id == "boss_phase" or context_id == "pact_wave"):
		priority += 4
	match current_archetype_id:
		"warden":
			if cue_id == "resource_combo":
				if pickup_type == "ward":
					priority += 5
				elif pickup_type == "healing":
					priority += 3
				if context_id == "boss_phase":
					priority += 3
		"ranger":
			if cue_id == "resource_combo":
				if pickup_type == "frenzy":
					priority += 4
				elif pickup_type == "skill":
					priority += 2
				if context_id == "boss_support":
					priority += 3
		"arcanist":
			if cue_id == "resource_combo":
				if pickup_type == "skill":
					priority += 4
				elif pickup_type == "frenzy":
					priority += 2
				if context_id == "boss_phase":
					priority += 2
		"tempest":
			if cue_id == "resource_combo":
				if pickup_type == "skill":
					priority += 4
				elif pickup_type == "ward":
					priority += 2
				if context_id == "pact_wave":
					priority += 2
	return priority

func build_combat_cue_candidate(cue_id: String, text: String, color: Color, signature: String = "", pickup_type: String = "") -> Dictionary:
	return {
		"priority": get_combat_cue_priority(cue_id, pickup_type),
		"text": text,
		"color": color,
		"signature": signature
	}

func process_combat_state_cues() -> void:
	var health_ratio: float = float(current_health) / float(maxi(max_health, 1))
	var combat_resource_cue = get_combat_resource_cue()
	var cue_candidates: Array[Dictionary] = []
	var resource_cue_available := typeof(combat_resource_cue) == TYPE_DICTIONARY and not combat_resource_cue.is_empty()
	var next_low_health_level := 0
	if health_ratio <= 0.35:
		next_low_health_level = 2
	elif health_ratio <= 0.55:
		next_low_health_level = 1
	if next_low_health_level > low_health_cue_level:
		if next_low_health_level >= 2:
			cue_candidates.append(build_combat_cue_candidate(
				"low_health_critical",
				"血线告急",
				Color(1.0, 0.470588, 0.470588, 1.0)
			))
		else:
			cue_candidates.append(build_combat_cue_candidate(
				"low_health_warning",
				"注意血线",
				Color(1.0, 0.756863, 0.478431, 1.0)
			))
	low_health_cue_level = next_low_health_level

	if skill_cooldown_remaining > 0.0 and skill_cooldown_remaining <= 1.2:
		if not skill_ready_window_announced:
			cue_candidates.append(build_combat_cue_candidate(
				"skill_ready",
				"技能将绪",
				Color(1.0, 0.788235, 0.392157, 1.0)
			))
			skill_ready_window_announced = true
	else:
		skill_ready_window_announced = false

	if damage_guard_remaining > 0.0 and damage_guard_remaining <= 0.7:
		if not guard_fade_announced:
			cue_candidates.append(build_combat_cue_candidate(
				"guard_fade",
				"护佑将尽",
				Color(0.992157, 0.780392, 0.52549, 1.0)
			))
			guard_fade_announced = true
	else:
		guard_fade_announced = false

	if frenzy_pickup_remaining > 0.0 and frenzy_pickup_remaining <= 1.4:
		if not frenzy_fade_announced:
			cue_candidates.append(build_combat_cue_candidate(
				"frenzy_fade",
				"狂热将尽",
				Color(1.0, 0.756863, 0.478431, 1.0)
			))
			frenzy_fade_announced = true
	else:
		frenzy_fade_announced = false

	var rift_threshold := get_rift_heart_threshold()
	if rift_heart_owned and rift_heart_charge == rift_threshold - 1:
		if not resource_cue_available and not rift_ready_announced:
			cue_candidates.append(build_combat_cue_candidate(
				"ready_window",
				"裂隙待发",
				Color(0.788235, 0.568627, 1.0, 1.0)
			))
		rift_ready_announced = true
	else:
		rift_ready_announced = false

	var conductor_threshold := get_tempest_conductor_threshold()
	if tempest_conductor_level > 0 and tempest_conductor_charge == conductor_threshold - 1:
		if not resource_cue_available and not conductor_ready_announced:
			cue_candidates.append(build_combat_cue_candidate(
				"ready_window",
				"导流待发",
				Color(0.52549, 0.905882, 1.0, 1.0)
			))
		conductor_ready_announced = true
	else:
		conductor_ready_announced = false

	var momentum_threshold := get_ranger_momentum_threshold()
	if ranger_momentum_level > 0 and ranger_momentum_charge == momentum_threshold - 1:
		if not resource_cue_available and not momentum_ready_announced:
			cue_candidates.append(build_combat_cue_candidate(
				"ready_window",
				"追猎待发",
				Color(0.560784, 0.960784, 0.729412, 1.0)
			))
		momentum_ready_announced = true
	else:
		momentum_ready_announced = false

	if priority_resource_cue_suppression_remaining > 0.0:
		return
	if resource_cue_available:
		var cue_signature := str(combat_resource_cue.get("signature", "")).strip_edges()
		if not cue_signature.is_empty() and cue_signature != combat_resource_cue_signature:
			cue_candidates.append(build_combat_cue_candidate(
				"resource_combo",
				str(combat_resource_cue.get("text", "")),
				combat_resource_cue.get("color", Color.WHITE),
				cue_signature,
				str(combat_resource_cue.get("pickup_type", ""))
			))
	else:
		combat_resource_cue_signature = ""
	if cue_candidates.is_empty():
		return
	var best_candidate: Dictionary = cue_candidates[0]
	for candidate in cue_candidates:
		if int(candidate.get("priority", 0)) > int(best_candidate.get("priority", 0)):
			best_candidate = candidate
	show_status_text(str(best_candidate.get("text", "")), best_candidate.get("color", Color.WHITE))
	var best_signature := str(best_candidate.get("signature", "")).strip_edges()
	if not best_signature.is_empty():
		combat_resource_cue_signature = best_signature

func upgrade_bullet_damage(amount: int = 1) -> void:
	bullet_damage += amount
	show_status_text("伤害 +%d" % amount, Color(1.0, 0.835294, 0.411765, 1.0))

func upgrade_skill_haste(amount: float = 1.0) -> void:
	skill_cooldown_duration = max(skill_cooldown_duration - amount, 3.0)
	reduce_skill_cooldown(amount)
	show_status_text("冷却加速", Color(0.584314, 0.839216, 1.0, 1.0))

func upgrade_skill_power(amount: int = 1) -> void:
	skill_power_bonus += amount
	show_status_text("技能威力 +%d" % amount, Color(0.854902, 0.631373, 1.0, 1.0))

func evolve_active_skill() -> void:
	active_skill_evolution_level = min(active_skill_evolution_level + 1, 2)
	show_status_text("技能进化", Color(0.980392, 0.733333, 0.478431, 1.0))

func upgrade_multishot(amount: int = 1) -> void:
	multishot_level += amount
	show_status_text("多重射击", Color(0.984314, 0.772549, 0.407843, 1.0))

func upgrade_hunter_instinct() -> void:
	if kill_heal_interval <= 0:
		kill_heal_interval = 8
	else:
		kill_heal_interval = max(kill_heal_interval - 1, 4)
	show_status_text("连杀回复", Color(0.541176, 0.937255, 0.682353, 1.0))

func upgrade_warden_retaliation() -> void:
	warden_retaliation_level = min(warden_retaliation_level + 1, 2)
	show_status_text("坚壁反震 Lv.%d" % warden_retaliation_level, Color(1.0, 0.819608, 0.509804, 1.0))

func upgrade_ranger_momentum() -> void:
	ranger_momentum_level = min(ranger_momentum_level + 1, 2)
	show_status_text("追猎连射 Lv.%d" % ranger_momentum_level, Color(0.560784, 0.960784, 0.729412, 1.0))

func upgrade_arcanist_spellweave() -> void:
	arcanist_spellweave_level = min(arcanist_spellweave_level + 1, 2)
	show_status_text("法术编织 Lv.%d" % arcanist_spellweave_level, Color(0.87451, 0.690196, 1.0, 1.0))

func upgrade_tempest_conductor() -> void:
	tempest_conductor_level = min(tempest_conductor_level + 1, 2)
	show_status_text("雷鸣导流 Lv.%d" % tempest_conductor_level, Color(0.52549, 0.905882, 1.0, 1.0))

func grant_phoenix_relic() -> void:
	phoenix_relic_owned = true
	revive_charges = 1
	spawn_relic_burst(Color(1.0, 0.737255, 0.458824, 0.92), 1.05, 2.6)
	show_status_text("不死鸟遗物", Color(1.0, 0.756863, 0.478431, 1.0))

func grant_titan_relic() -> void:
	titan_relic_level += 1
	max_health += 3
	current_health = min(current_health + 3, max_health)
	bullet_damage += 1
	health_changed.emit(current_health, max_health)
	spawn_relic_burst(Color(0.988235, 0.819608, 0.509804, 0.92), 1.1, 2.4)
	show_status_text("巨像遗物", Color(0.988235, 0.819608, 0.509804, 1.0))

func grant_tempo_relic() -> void:
	tempo_relic_level += 1
	speed += 16.0
	upgrade_fire_rate()
	upgrade_skill_haste(1.0)
	spawn_relic_burst(Color(0.847059, 0.760784, 1.0, 0.92), 1.08, 2.7)
	show_status_text("时律遗物", Color(0.847059, 0.760784, 1.0, 1.0))

func grant_echo_prism() -> void:
	echo_prism_level += 1
	spawn_relic_burst(Color(0.603922, 0.94902, 1.0, 0.95), 1.14, 2.8)
	show_status_text("回响棱镜", Color(0.603922, 0.94902, 1.0, 1.0))

func grant_mirror_sigil() -> void:
	mirror_sigil_owned = true
	mirror_burst_remaining = max(mirror_burst_remaining, 3)
	spawn_relic_burst(Color(0.878431, 0.901961, 1.0, 0.95), 1.18, 2.95)
	show_status_text("镜纹印记", Color(0.878431, 0.901961, 1.0, 1.0))

func grant_rift_heart() -> void:
	rift_heart_owned = true
	rift_heart_charge = 0
	spawn_relic_burst(Color(0.788235, 0.568627, 1.0, 0.95), 1.2, 3.05)
	show_status_text("裂隙之心", Color(0.788235, 0.568627, 1.0, 1.0))

func apply_guard_pickup(duration: float) -> void:
	damage_guard_remaining = max(damage_guard_remaining, duration)
	spawn_relic_burst(Color(0.588235, 0.905882, 1.0, 0.6), 0.84, 1.9)

func apply_frenzy_pickup(duration: float) -> void:
	if frenzy_speed_bonus <= 0.0:
		frenzy_speed_bonus = 34.0
		speed += frenzy_speed_bonus
	if frenzy_fire_rate_bonus <= 0.0:
		frenzy_fire_rate_bonus = 0.045
		if shoot_timer != null:
			shoot_timer.wait_time = max(shoot_timer.wait_time - frenzy_fire_rate_bonus, 0.08)
	frenzy_pickup_remaining = max(frenzy_pickup_remaining, duration)
	spawn_relic_burst(Color(1.0, 0.611765, 0.333333, 0.58), 0.88, 2.0)

func expire_frenzy_pickup() -> void:
	if frenzy_speed_bonus > 0.0:
		speed = max(speed - frenzy_speed_bonus, 120.0)
		frenzy_speed_bonus = 0.0
	if frenzy_fire_rate_bonus > 0.0:
		if shoot_timer != null:
			shoot_timer.wait_time += frenzy_fire_rate_bonus
		frenzy_fire_rate_bonus = 0.0
	show_status_text("狂热结束", Color(0.968627, 0.694118, 0.482353, 1.0))

func apply_meta_blessings() -> void:
	var health_level := RunState.get_blessing_level("health")
	if health_level > 0:
		max_health += health_level
		current_health = max_health
	var speed_level := RunState.get_blessing_level("speed")
	if speed_level > 0:
		speed += float(speed_level) * 12.0
	var focus_level := RunState.get_blessing_level("focus")
	if focus_level > 0:
		skill_cooldown_duration = max(skill_cooldown_duration - float(focus_level) * 0.6, 3.0)
	var supply_level := RunState.get_blessing_level("supply")
	if supply_level > 0 and get_tree().current_scene != null and get_tree().current_scene.has_method("grant_starting_essence"):
		get_tree().current_scene.grant_starting_essence(supply_level * 2)

func get_multishot_angles() -> Array[float]:
	var angles: Array[float] = []
	match multishot_level:
		1:
			angles = [-0.12, 0.12]
		2:
			angles = [-0.22, -0.08, 0.08, 0.22]
		_:
			if multishot_level >= 3:
				angles = [-0.3, -0.16, -0.06, 0.06, 0.16, 0.3]
	return angles

func get_multishot_spawn_offset(base_direction: Vector2, angle_offset: float) -> Vector2:
	if base_direction == Vector2.ZERO or is_zero_approx(angle_offset):
		return Vector2.ZERO
	var side_sign := -1.0 if angle_offset < 0.0 else 1.0
	var side_distance := clampf(absf(angle_offset) * 70.0, 8.0, 20.0)
	return base_direction.normalized().orthogonal() * side_sign * side_distance

func register_enemy_kill() -> void:
	update_projectile_build_kill_feedback()
	if kill_heal_interval <= 0:
		return
	kill_heal_progress += 1
	if kill_heal_progress >= kill_heal_interval:
		kill_heal_progress = 0
		heal(1)

func update_projectile_build_kill_feedback() -> void:
	if multishot_level <= 0 and echo_prism_level <= 0 and not mirror_sigil_owned:
		projectile_build_kill_feedback_count = 0
		return
	projectile_build_kill_feedback_count += 1
	if projectile_build_kill_feedback_count < 6:
		return
	projectile_build_kill_feedback_count = 0
	show_status_text("弹幕清场 x6", Color(1.0, 0.886275, 0.552941, 1.0))
	if get_tree().current_scene != null and get_tree().current_scene.has_method("register_projectile_clear_feedback"):
		get_tree().current_scene.register_projectile_clear_feedback(get_projectile_build_feedback_label())

func get_projectile_build_feedback_label() -> String:
	if echo_prism_level > 0:
		return "回响棱镜"
	if mirror_sigil_owned:
		return "镜纹印记"
	if multishot_level > 0:
		return "多重射击"
	return "高弹道构筑"

func get_passive_summary_text() -> String:
	var passives: Array[String] = []
	if active_skill_evolution_level > 0:
		passives.append("技能进化 Lv.%d" % active_skill_evolution_level)
	if warden_retaliation_level > 0:
		passives.append("坚壁反震 Lv.%d" % warden_retaliation_level)
	if ranger_momentum_level > 0:
		passives.append("追猎连射 Lv.%d" % ranger_momentum_level)
	if arcanist_spellweave_level > 0:
		passives.append("法术编织 Lv.%d" % arcanist_spellweave_level)
	if tempest_conductor_level > 0:
		passives.append("雷鸣导流 Lv.%d" % tempest_conductor_level)
	if phoenix_relic_owned:
		passives.append("不死鸟复苏")
	if titan_relic_level > 0:
		passives.append("巨像遗物")
	if tempo_relic_level > 0:
		passives.append("时律遗物")
	if echo_prism_level > 0:
		passives.append("回响棱镜")
	if mirror_sigil_owned:
		passives.append("镜纹印记")
	if rift_heart_owned:
		passives.append("裂隙之心")
	if multishot_level > 0:
		passives.append("多重射击 Lv.%d" % multishot_level)
	if kill_heal_interval > 0:
		passives.append("连杀回复 %d" % kill_heal_interval)
	if skill_power_bonus > 0:
		passives.append("技能威力 +%d" % skill_power_bonus)
	if bullet_damage > int(archetype_data.get("bullet_damage", bullet_damage)):
		passives.append("子弹伤害 +%d" % [bullet_damage - int(archetype_data.get("bullet_damage", bullet_damage))])
	if passives.is_empty():
		return "构筑：暂无被动词条"
	return "构筑：" + " / ".join(passives)

func get_combat_state_text() -> String:
	var states: Array[String] = []
	var prompt := ""
	var pickup_prompt := get_pickup_opportunity_prompt()
	var combat_resource_prompt := get_combat_resource_execution_prompt()
	var health_ratio: float = float(current_health) / float(maxi(max_health, 1))
	var is_survival_critical := false
	if health_ratio <= 0.35:
		states.append("血线告急")
		prompt = "先拉开距离保命，等回复或护佑窗口"
		is_survival_critical = true
	elif health_ratio <= 0.55:
		states.append("血线偏低")
	if damage_guard_remaining > 0.0:
		states.append("护佑 %.1fs" % damage_guard_remaining)
		if damage_guard_remaining <= 0.7:
			prompt = "护佑将尽，准备后撤" if health_ratio > 0.35 else "护佑快结束了，优先撤出危险区"
			is_survival_critical = true
		elif prompt.is_empty():
			prompt = "可顶一次危险区抢节奏"
	if frenzy_pickup_remaining > 0.0:
		states.append("狂热 %.1fs" % frenzy_pickup_remaining)
		if prompt.is_empty():
			prompt = "狂热将尽，优先收高威胁" if frenzy_pickup_remaining <= 1.4 else "趁狂热窗口主动压场"
	if skill_cooldown_remaining > 0.0 and skill_cooldown_remaining <= 1.2:
		states.append("技能 %.1fs" % skill_cooldown_remaining)
		if prompt.is_empty():
			prompt = "技能快转好，准备找先手开窗"
	if spellweave_shots_remaining > 0:
		states.append("秘纹 %d" % spellweave_shots_remaining)
		if prompt.is_empty():
			prompt = "接普攻把秘纹伤害打满"
	if mirror_sigil_owned and mirror_burst_remaining > 0:
		states.append("镜袭 %d" % mirror_burst_remaining)
		if prompt.is_empty():
			prompt = "接下来 %d 次普攻追加镜像弹，适合追击残血或打 Boss" % mirror_burst_remaining
	if rift_heart_owned:
		var rift_threshold := get_rift_heart_threshold()
		var rift_remaining: int = maxi(rift_threshold - rift_heart_charge, 0)
		if rift_heart_charge > 0:
			if rift_remaining <= 1:
				states.append("裂隙就绪")
				if prompt.is_empty():
					prompt = "下一发会触发裂隙散射"
			else:
				states.append("裂隙 %d/%d" % [rift_heart_charge, rift_threshold])
	if tempest_conductor_level > 0:
		var conductor_threshold := get_tempest_conductor_threshold()
		var conductor_remaining: int = maxi(conductor_threshold - tempest_conductor_charge, 0)
		if tempest_conductor_charge > 0:
			if conductor_remaining <= 1:
				states.append("导流就绪")
				if prompt.is_empty():
					prompt = "下一发会引出导流雷击"
			else:
				states.append("导流 %d/%d" % [tempest_conductor_charge, conductor_threshold])
	if ranger_momentum_level > 0:
		var momentum_threshold := get_ranger_momentum_threshold()
		var momentum_remaining: int = maxi(momentum_threshold - ranger_momentum_charge, 0)
		if ranger_momentum_charge > 0:
			if momentum_remaining <= 1:
				states.append("追猎就绪")
				if prompt.is_empty():
					prompt = "下一发会触发追猎齐射"
			else:
				states.append("追猎 %d/%d" % [ranger_momentum_charge, momentum_threshold])
	if not combat_resource_prompt.is_empty():
		var should_override_prompt := prompt.is_empty()
		if not is_survival_critical:
			should_override_prompt = should_override_prompt or is_mirror_burst_window_ready()
			should_override_prompt = should_override_prompt or is_rift_heart_window_ready()
			should_override_prompt = should_override_prompt or is_ranger_momentum_window_ready()
			should_override_prompt = should_override_prompt or is_tempest_conductor_window_ready()
			should_override_prompt = should_override_prompt or spellweave_shots_remaining > 0
		if should_override_prompt:
			prompt = combat_resource_prompt
	if states.is_empty():
		if skill_cooldown_remaining <= 0.0:
			var ready_prompt := "可找窗口先手开技能"
			if not combat_resource_prompt.is_empty():
				ready_prompt = combat_resource_prompt
			elif not pickup_prompt.is_empty():
				ready_prompt = pickup_prompt
			return format_combat_state_output("战斗态：技能已就绪", ready_prompt)
		if not combat_resource_prompt.is_empty():
			return format_combat_state_output("战斗态：窗口平稳", combat_resource_prompt)
		if not pickup_prompt.is_empty():
			return format_combat_state_output("战斗态：窗口平稳", pickup_prompt)
		return format_combat_state_output("战斗态：窗口平稳", "优先稳走位，等下个强势点")
	var visible_states: Array[String] = []
	for state in states:
		if visible_states.size() >= 3:
			break
		visible_states.append(state)
	if states.size() > visible_states.size():
		visible_states.append("…")
	var summary := "战斗态：" + " / ".join(visible_states)
	if prompt.is_empty():
		if not combat_resource_prompt.is_empty():
			return format_combat_state_output(summary, combat_resource_prompt)
		if not pickup_prompt.is_empty():
			return format_combat_state_output(summary, pickup_prompt)
		return summary
	return format_combat_state_output(summary, prompt)

func get_combat_state_color() -> Color:
	var priority := get_combat_state_priority()
	var health_ratio: float = float(current_health) / float(maxi(max_health, 1))
	if health_ratio <= 0.35:
		return Color(1.0, 0.470588, 0.470588, 1.0)
	if health_ratio <= 0.55:
		return Color(1.0, 0.756863, 0.478431, 1.0)
	if priority == "resource_combo" or priority == "resource_hold":
		var resource_entry := get_resource_timing_entry("", true)
		if not resource_entry.is_empty():
			return resource_entry.get("color", Color(0.827451, 0.858824, 0.905882, 1.0))
	if damage_guard_remaining > 0.0:
		if damage_guard_remaining <= 0.7:
			return Color(0.992157, 0.780392, 0.52549, 1.0)
		return Color(0.588235, 0.905882, 1.0, 1.0)
	if frenzy_pickup_remaining > 0.0:
		if frenzy_pickup_remaining <= 1.4:
			return Color(1.0, 0.756863, 0.478431, 1.0)
		return Color(1.0, 0.611765, 0.333333, 1.0)
	if spellweave_shots_remaining > 0:
		return Color(0.87451, 0.690196, 1.0, 1.0)
	if mirror_sigil_owned and mirror_burst_remaining > 0:
		return Color(0.878431, 0.901961, 1.0, 1.0)
	if skill_cooldown_remaining > 0.0 and skill_cooldown_remaining <= 1.2:
		return Color(1.0, 0.788235, 0.392157, 1.0)
	if tempest_conductor_level > 0 and tempest_conductor_charge >= get_tempest_conductor_threshold() - 1:
		return Color(0.52549, 0.905882, 1.0, 1.0)
	if ranger_momentum_level > 0 and ranger_momentum_charge >= get_ranger_momentum_threshold() - 1:
		return Color(0.560784, 0.960784, 0.729412, 1.0)
	if rift_heart_owned and rift_heart_charge >= get_rift_heart_threshold() - 1:
		return Color(0.788235, 0.568627, 1.0, 1.0)
	if tempest_conductor_level > 0 and tempest_conductor_charge > 0:
		return Color(0.52549, 0.905882, 1.0, 1.0)
	if ranger_momentum_level > 0 and ranger_momentum_charge > 0:
		return Color(0.560784, 0.960784, 0.729412, 1.0)
	if rift_heart_owned and rift_heart_charge > 0:
		return Color(0.788235, 0.568627, 1.0, 1.0)
	return Color(0.827451, 0.858824, 0.905882, 1.0)

func get_combat_state_style() -> Dictionary:
	var outline_color := Color(0.07451, 0.090196, 0.133333, 0.95)
	var outline_size := 0
	match get_combat_state_priority():
		"survival_critical":
			outline_color = Color(0.278431, 0.054902, 0.054902, 1.0)
			outline_size = 3
		"survival_warning":
			outline_color = Color(0.298039, 0.14902, 0.05098, 1.0)
			outline_size = 2
		"resource_combo":
			outline_color = Color(0.12549, 0.101961, 0.180392, 1.0)
			outline_size = 2
		"resource_hold":
			outline_color = Color(0.090196, 0.141176, 0.137255, 1.0)
			outline_size = 1
		"burst_window":
			outline_color = Color(0.082353, 0.117647, 0.172549, 1.0)
			outline_size = 2
		"tempo_window":
			outline_color = Color(0.109804, 0.109804, 0.109804, 1.0)
			outline_size = 1
	return {
		"font_color": get_combat_state_color(),
		"outline_color": outline_color,
		"outline_size": outline_size
	}

func get_relic_summary_text() -> String:
	var relics: Array[String] = []
	if phoenix_relic_owned:
		relics.append("不死鸟羽")
	if titan_relic_level > 0:
		relics.append("巨像核心")
	if tempo_relic_level > 0:
		relics.append("时律反应堆")
	if echo_prism_level > 0:
		relics.append("回响棱镜")
	if mirror_sigil_owned:
		relics.append("镜纹印记")
	if rift_heart_owned:
		relics.append("裂隙之心")
	if relics.is_empty():
		return "遗物：暂无 Boss 遗物"
	return "遗物：" + " / ".join(relics)

func get_relic_status_text() -> String:
	var statuses: Array[String] = []
	if revive_charges > 0:
		statuses.append("复苏可用")
	elif phoenix_relic_owned:
		statuses.append("不死鸟已触发")
	if echo_prism_level > 0:
		statuses.append("棱镜回响")
	if mirror_sigil_owned and mirror_burst_remaining > 0:
		statuses.append("镜袭 %d" % mirror_burst_remaining)
	elif mirror_sigil_owned:
		statuses.append("镜袭待触发")
	if rift_heart_owned:
		statuses.append("裂隙蓄能 %d/%d" % [rift_heart_charge, get_rift_heart_threshold()])
	if tempo_relic_level > 0:
		statuses.append("时律强化")
	if titan_relic_level > 0:
		statuses.append("巨像增幅")
	if statuses.is_empty():
		return "遗物状态：稳定"
	return "遗物状态：" + " / ".join(statuses)

func get_active_skill_name() -> String:
	match current_archetype_id:
		"warden":
			if active_skill_evolution_level >= 2:
				return "壁垒震域"
			if active_skill_evolution_level >= 1:
				return "震地猛袭"
		"ranger":
			if active_skill_evolution_level >= 2:
				return "风暴连弦"
			if active_skill_evolution_level >= 1:
				return "猎手暴雨"
		"arcanist":
			if active_skill_evolution_level >= 2:
				return "超新星轮"
			if active_skill_evolution_level >= 1:
				return "奥术星爆"
		"tempest":
			if active_skill_evolution_level >= 2:
				return "天穹审判"
			if active_skill_evolution_level >= 1:
				return "风暴链域"
	return str(archetype_data.get("skill_name", "主动技能"))

func can_receive_upgrade(upgrade_id: String) -> bool:
	match upgrade_id:
		"warden_skill_evolution", "ranger_skill_evolution", "arcanist_skill_evolution", "tempest_skill_evolution":
			return active_skill_evolution_level < 2
		"phoenix_feather":
			return not phoenix_relic_owned
		"titan_core":
			return titan_relic_level <= 0
		"tempo_reactor":
			return tempo_relic_level <= 0
		"echo_prism":
			return echo_prism_level <= 0
		"mirror_sigil":
			return not mirror_sigil_owned
		"rift_heart":
			return not rift_heart_owned
		"warden_retaliation":
			return warden_retaliation_level < 2
		"ranger_momentum":
			return ranger_momentum_level < 2
		"arcanist_spellweave":
			return arcanist_spellweave_level < 2
		"tempest_conductor":
			return tempest_conductor_level < 2
		_:
			return true

func has_relic(relic_id: String) -> bool:
	match relic_id:
		"phoenix":
			return phoenix_relic_owned
		"titan":
			return titan_relic_level > 0
		"tempo":
			return tempo_relic_level > 0
		"echo":
			return echo_prism_level > 0
		"mirror":
			return mirror_sigil_owned
		"rift":
			return rift_heart_owned
		_:
			return false

func get_relic_slot_text(relic_id: String) -> String:
	match relic_id:
		"phoenix":
			if damage_guard_remaining > 0.0:
				return "不死鸟羽\n护佑中"
			if revive_charges > 0:
				return "不死鸟羽\n复苏可用"
			if phoenix_relic_owned:
				return "不死鸟羽\n已触发"
			return "不死鸟羽\n未获得"
		"titan":
			if titan_relic_level > 0:
				return "巨像核心\n生命+伤害"
			return "巨像核心\n未获得"
		"tempo":
			if tempo_relic_level > 0:
				return "时律反应堆\n节奏强化"
			return "时律反应堆\n未获得"
		"echo":
			if echo_prism_level > 0:
				return "回响棱镜\n技能回响"
			return "回响棱镜\n未获得"
		"mirror":
			if mirror_sigil_owned and mirror_burst_remaining > 0:
				return "镜纹印记\n镜袭 %d" % mirror_burst_remaining
			if mirror_sigil_owned:
				return "镜纹印记\n待触发"
			return "镜纹印记\n未获得"
		"rift":
			if rift_heart_owned:
				return "裂隙之心\n蓄能 %d/%d" % [rift_heart_charge, get_rift_heart_threshold()]
			return "裂隙之心\n未获得"
		_:
			return "未知遗物"

func release_echo_prism() -> void:
	var projectile_count := 6 + echo_prism_level * 2
	var projectile_damage: int = maxi(1, bullet_damage - 1) + skill_power_bonus
	var speed_scale := 0.88 + float(echo_prism_level) * 0.06
	spawn_relic_burst(Color(0.603922, 0.94902, 1.0, 0.65), 0.85, 2.1)
	for index in range(projectile_count):
		var direction := Vector2.RIGHT.rotated((TAU / float(projectile_count)) * float(index))
		spawn_bullet(direction, projectile_damage, speed_scale)
	show_status_text("棱镜回响", Color(0.603922, 0.94902, 1.0, 1.0))

func trigger_mirror_sigil() -> void:
	mirror_burst_remaining = 3
	damage_guard_remaining = max(damage_guard_remaining, 0.7)
	apply_mirror_stride(65.0, 0.7)
	spawn_relic_burst(Color(0.878431, 0.921569, 1.0, 0.62), 0.92, 2.15)
	show_status_text("镜步展开", Color(0.878431, 0.921569, 1.0, 1.0))

func release_mirror_burst(base_direction: Vector2) -> void:
	var mirrored_damage: int = maxi(1, bullet_damage) + int(ceil(float(skill_power_bonus) * 0.5))
	for angle_offset in [-0.24, 0.24]:
		spawn_bullet(base_direction.rotated(angle_offset), mirrored_damage, 1.12)

func release_rift_heart_burst(base_direction: Vector2) -> void:
	var burst_damage: int = maxi(1, bullet_damage)
	spawn_relic_burst(Color(0.788235, 0.568627, 1.0, 0.52), 0.82, 1.9)
	for angle_offset in [-0.42, -0.18, 0.18, 0.42]:
		spawn_bullet(base_direction.rotated(angle_offset), burst_damage, 1.08)
	show_status_text("裂隙散射", Color(0.788235, 0.568627, 1.0, 1.0))

func trigger_warden_retaliation() -> void:
	var retaliation_damage := 1 + maxi(warden_retaliation_level - 1, 0)
	var retaliation_radius := 128.0 + float(warden_retaliation_level - 1) * 28.0
	var hit_count := 0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy == null or not is_instance_valid(enemy):
			continue
		if global_position.distance_to(enemy.global_position) <= retaliation_radius and enemy.has_method("take_damage"):
			enemy.take_damage(retaliation_damage)
			hit_count += 1
	if hit_count > 0:
		if warden_retaliation_level >= 2:
			damage_guard_remaining = max(damage_guard_remaining, 0.25)
		spawn_relic_burst(Color(1.0, 0.74902, 0.427451, 0.48), 0.88, 2.0)
		show_status_text("反震 %d" % hit_count, Color(1.0, 0.819608, 0.509804, 1.0))

func release_ranger_momentum(base_direction: Vector2, shot_damage: int) -> void:
	var bonus_angles: Array[float] = [-0.14, 0.14]
	if ranger_momentum_level >= 2:
		bonus_angles = [-0.2, 0.0, 0.2]
	for angle_offset in bonus_angles:
		spawn_bullet(base_direction.rotated(angle_offset), shot_damage, 1.08)
	show_status_text("追猎齐射", Color(0.560784, 0.960784, 0.729412, 1.0))

func release_tempest_conductor(base_direction: Vector2) -> void:
	var source_point := global_position + base_direction.normalized() * 24.0
	var chain_hits := 1 + tempest_conductor_level
	var strike_radius := 128.0 + float(tempest_conductor_level) * 22.0
	var strike_damage: int = maxi(1, bullet_damage + int(ceil(float(skill_power_bonus) * 0.5)))
	var already_hit: Array[Node] = []
	var current_target := find_tempest_target(source_point, already_hit, strike_radius)
	var hit_count := 0
	while current_target != null and hit_count < chain_hits:
		if current_target.has_method("take_damage"):
			current_target.take_damage(strike_damage)
			show_tempest_arc(current_target.global_position, hit_count)
			already_hit.append(current_target)
			source_point = current_target.global_position
			hit_count += 1
			current_target = find_tempest_target(source_point, already_hit, strike_radius)
		else:
			break
	if hit_count > 0:
		show_status_text("导流雷击", Color(0.52549, 0.905882, 1.0, 1.0))

func get_rift_heart_threshold() -> int:
	return 5

func get_tempest_conductor_threshold() -> int:
	return max(6 - tempest_conductor_level, 4)

func get_ranger_momentum_threshold() -> int:
	return max(7 - ranger_momentum_level, 5)

func get_spellweave_shot_budget() -> int:
	return 3 + arcanist_spellweave_level

func apply_mirror_stride(boost_amount: float, duration: float) -> void:
	if mirror_stride_bonus > 0.0:
		speed = max(speed - mirror_stride_bonus, 120.0)
	speed += boost_amount
	mirror_stride_bonus = boost_amount
	mirror_stride_remaining = duration

func spawn_relic_burst(color: Color, initial_scale: float = 1.0, growth: float = 1.8) -> void:
	var burst = DEATH_BURST_SCENE.instantiate()
	burst.global_position = global_position
	get_tree().current_scene.add_child(burst)
	if burst.has_method("setup_style"):
		burst.setup_style(color, initial_scale, growth)
