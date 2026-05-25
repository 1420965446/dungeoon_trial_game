extends SceneTree

const PlayerScene := preload("res://scenes/player/Player.tscn")
const EnemyProjectileScene := preload("res://scenes/enemy/EnemyProjectile.tscn")

var failures: Array[String] = []
var combat_scene: Node2D

func _init() -> void:
	call_deferred("run_verification")

func run_verification() -> void:
	RunState.is_loaded = true
	combat_scene = Node2D.new()
	combat_scene.name = "MultishotVerificationScene"
	root.add_child(combat_scene)
	current_scene = combat_scene

	var player := PlayerScene.instantiate()
	player.global_position = Vector2(320, 240)
	combat_scene.add_child(player)
	await process_frame

	player.set_virtual_move_vector(Vector2.RIGHT)
	player.multishot_level = 1
	player.shoot()
	await process_frame

	var projectiles := get_player_projectiles()
	assert_equal(projectiles.size(), 3, "多重射击 Lv.1 应生成 1 枚主弹和 2 枚侧翼弹")
	verify_projectile_spacing(projectiles)
	verify_player_projectiles_ignore_each_other(projectiles)
	verify_enemy_projectile_does_not_consume_player_bullet(projectiles)

	if failures.is_empty():
		print("Multishot projectile verification passed.")
		quit(0)
		return
	for failure in failures:
		push_error(failure)
	quit(1)

func get_player_projectiles() -> Array[Area2D]:
	var projectiles: Array[Area2D] = []
	for candidate in get_nodes_in_group("player_projectiles"):
		if candidate is Area2D and is_instance_valid(candidate):
			projectiles.append(candidate)
	return projectiles

func verify_projectile_spacing(projectiles: Array[Area2D]) -> void:
	if projectiles.size() < 3:
		return
	var unique_positions: Array[Vector2] = []
	for projectile in projectiles:
		var overlaps_existing := false
		for existing_position in unique_positions:
			if existing_position.distance_to(projectile.global_position) < 1.0:
				overlaps_existing = true
				break
		if not overlaps_existing:
			unique_positions.append(projectile.global_position)
	assert_equal(unique_positions.size(), projectiles.size(), "多重射击侧翼弹生成点不能重叠，否则容易互相碰撞吞弹")

func verify_player_projectiles_ignore_each_other(projectiles: Array[Area2D]) -> void:
	if projectiles.size() < 2:
		return
	projectiles[0]._on_area_entered(projectiles[1])
	assert_true(not projectiles[0].is_queued_for_deletion(), "玩家子弹遇到玩家子弹时不应销毁自己")
	assert_true(not projectiles[1].is_queued_for_deletion(), "玩家子弹遇到玩家子弹时不应销毁对方")

func verify_enemy_projectile_does_not_consume_player_bullet(projectiles: Array[Area2D]) -> void:
	if projectiles.is_empty():
		return
	var enemy_projectile := EnemyProjectileScene.instantiate()
	enemy_projectile.global_position = projectiles[0].global_position
	combat_scene.add_child(enemy_projectile)
	await process_frame
	enemy_projectile._on_area_entered(projectiles[0])
	assert_true(not enemy_projectile.is_queued_for_deletion(), "敌方子弹遇到玩家子弹时应让玩家子弹处理抵消，不应单向吞掉玩家子弹")
	assert_true(not projectiles[0].is_queued_for_deletion(), "敌方子弹的 area 回调不应直接销毁玩家子弹")
	enemy_projectile.queue_free()

func assert_true(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func assert_equal(actual, expected, message: String) -> void:
	if actual != expected:
		failures.append("%s expected=%s actual=%s" % [message, str(expected), str(actual)])
