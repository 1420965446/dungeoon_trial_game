extends SceneTree

const MainScene := preload("res://scenes/main/Main.tscn")

var failures: Array[String] = []

func _init() -> void:
	call_deferred("run_verification")

func run_verification() -> void:
	configure_run_state()

	var upgrade_main := await make_main_scene()
	verify_normal_upgrade_panel(upgrade_main)
	upgrade_main.queue_free()
	paused = false
	await process_frame

	var boss_main := await make_main_scene()
	verify_boss_reward_panel(boss_main)
	boss_main.queue_free()
	paused = false
	await process_frame

	if failures.is_empty():
		print("Upgrade and boss reward panel verification passed.")
		quit(0)
		return
	for failure in failures:
		push_error(failure)
	quit(1)

func configure_run_state() -> void:
	RunState.is_loaded = true
	RunState.selected_archetype_id = "warden"
	RunState.total_runs = 0
	RunState.recent_run_summary = {}
	RunState.defeated_bosses.clear()
	RunState.discovered_relics.clear()
	RunState.storm_mastery_unlocked = false
	RunState.rift_attunement_unlocked = false

func make_main_scene() -> Node:
	paused = false
	var main := MainScene.instantiate()
	root.add_child(main)
	current_scene = main
	await process_frame
	await process_frame
	main.wave_timer.stop()
	main.clear_pending_wave_spawns()
	main.clear_existing_enemies()
	main.is_game_over = false
	main.is_waiting_for_next_wave = false
	main.is_choosing_upgrade = false
	main.is_choosing_event = false
	main.pending_boss_reward = false
	main.pending_boss_reward_role = ""
	main.upgrade_panel.visible = false
	main.event_panel.visible = false
	return main

func verify_normal_upgrade_panel(main: Node) -> void:
	main.current_wave = 2
	main.essence_count = 6
	main.pending_boss_reward = false
	main.pending_boss_reward_role = ""
	main.show_upgrade_panel()

	assert_true(paused, "普通升级面板打开时应暂停战斗")
	assert_true(main.upgrade_panel.visible, "普通升级面板应可见")
	assert_true(main.is_choosing_upgrade, "普通升级面板应进入升级选择状态")
	assert_contains(main.upgrade_title_label.text, "强化", "普通升级标题应明确提示这是强化选择")
	assert_equal(main.current_upgrade_choices.size(), 3, "普通升级应提供 3 个选择")
	assert_upgrade_buttons_populated(main, false)

	var selected_upgrade: String = main.current_upgrade_choices[0]
	main.apply_upgrade(selected_upgrade)
	assert_true(not main.upgrade_panel.visible, "选择普通升级后面板应关闭")
	assert_true(not main.pending_boss_reward, "选择普通升级后不应留下 Boss 奖励状态")
	assert_true(not paused, "选择普通升级后战斗应恢复")

func verify_boss_reward_panel(main: Node) -> void:
	main.current_wave = 5
	main.essence_count = 8
	main.pending_boss_reward = true
	main.pending_boss_reward_role = "juggernaut"
	main.show_upgrade_panel()

	var boss_name := RunState.get_boss_display_name("juggernaut")
	assert_true(paused, "Boss 奖励面板打开时应暂停战斗")
	assert_true(main.upgrade_panel.visible, "Boss 奖励面板应可见")
	assert_contains(main.upgrade_title_label.text, boss_name, "Boss 奖励标题应包含当前 Boss 名称")
	assert_contains(main.upgrade_title_label.text, "遗物", "Boss 奖励标题应明确提示选择遗物")
	assert_true(not main.upgrade_highlight_label.text.strip_edges().is_empty(), "Boss 奖励应显示路线/构筑提示")
	assert_equal(main.current_upgrade_choices.size(), 3, "Boss 奖励应提供 3 个遗物选择")
	assert_upgrade_buttons_populated(main, true)
	for upgrade_id in main.current_upgrade_choices:
		var data: Dictionary = main.UPGRADE_POOL[upgrade_id]
		assert_true(bool(data.get("boss_reward", false)), "Boss 奖励候选必须全部来自 Boss 遗物池：%s" % upgrade_id)
		assert_equal(str(data.get("rarity", "")), "boss", "Boss 奖励候选稀有度应为 boss：%s" % upgrade_id)

	var selected_reward: String = main.current_upgrade_choices[0]
	main.apply_upgrade(selected_reward)
	assert_true(not main.upgrade_panel.visible, "选择 Boss 奖励后面板应关闭")
	assert_true(not main.pending_boss_reward, "选择 Boss 奖励后应清除待领奖状态")
	assert_true(not paused, "选择 Boss 奖励后战斗应恢复")
	assert_true(main.run_selected_relics.has(selected_reward), "选择 Boss 奖励后应记录本局遗物")

func assert_upgrade_buttons_populated(main: Node, expect_boss_badges: bool) -> void:
	var buttons: Array[Button] = [
		main.upgrade_health_button,
		main.upgrade_speed_button,
		main.upgrade_fire_rate_button
	]
	for index in range(buttons.size()):
		var button := buttons[index]
		assert_true(not button.disabled, "升级卡 %d 应可点击" % [index + 1])
		assert_true(not get_card_title(button).is_empty(), "升级卡 %d 应有标题" % [index + 1])
		assert_true(not get_card_description(button).is_empty(), "升级卡 %d 应有说明文本" % [index + 1])
		if expect_boss_badges:
			assert_contains(get_card_badge(button), "遗物", "Boss 奖励卡 %d 应带遗物稀有度标识" % [index + 1])

func get_card_badge(button: Button) -> String:
	var badge_label := button.get_node_or_null("CardMargin/CardContent/Badge") as Label
	return badge_label.text if badge_label != null else ""

func get_card_title(button: Button) -> String:
	var title_label := button.get_node_or_null("CardMargin/CardContent/Title") as Label
	return title_label.text if title_label != null else ""

func get_card_description(button: Button) -> String:
	var description_label := button.get_node_or_null("CardMargin/CardContent/DescriptionPanel/Description") as Label
	return description_label.text if description_label != null else ""

func assert_true(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func assert_equal(actual, expected, message: String) -> void:
	if actual != expected:
		failures.append("%s expected=%s actual=%s" % [message, str(expected), str(actual)])

func assert_contains(actual: String, expected_part: String, message: String) -> void:
	if not actual.contains(expected_part):
		failures.append("%s expected to contain=%s actual=%s" % [message, expected_part, actual])
