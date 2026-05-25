extends SceneTree

const MainScript := preload("res://scripts/main.gd")

var failures: Array[String] = []

func _init() -> void:
	RunState.is_loaded = true
	RunState.total_runs = 1
	RunState.recent_run_summary = {}

	verify_no_recent_projectile_record()
	verify_projectile_followup_source()
	verify_higher_priority_boss_prep_yields_without_miss()
	verify_higher_priority_event_correction_yields_without_miss()
	verify_missing_projectile_candidate_shows_miss()

	if failures.is_empty():
		print("Projectile followup verification passed.")
		quit(0)
		return
	for failure in failures:
		push_error(failure)
	quit(1)

func make_main(choices: Array[String], wave: int = 3) -> Node:
	var main := MainScript.new()
	main.current_wave = wave
	main.pending_boss_reward = false
	main.current_upgrade_choices = choices.duplicate()
	main.current_upgrade_recommendations = main.build_upgrade_recommendations()
	return main

func set_projectile_recent_record(enabled: bool) -> void:
	if enabled:
		RunState.recent_run_summary = {
			"record_summary": "弹幕清场：多重射击 连续清怪 x6"
		}
	else:
		RunState.recent_run_summary = {}

func assert_true(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func assert_equal(actual, expected, message: String) -> void:
	if actual != expected:
		failures.append("%s expected=%s actual=%s" % [message, str(expected), str(actual)])

func verify_no_recent_projectile_record() -> void:
	set_projectile_recent_record(false)
	var main := make_main(["fire_rate", "health", "speed"])
	assert_equal(main.get_upgrade_recommendation_source_label("fire_rate"), "", "无弹幕战报时不应标记弹幕延续")
	assert_equal(main.get_projectile_followup_miss_text(), "", "无弹幕战报时不应提示弹幕未命中")
	main.free()

func verify_projectile_followup_source() -> void:
	set_projectile_recent_record(true)
	var main := make_main(["fire_rate", "health", "speed"])
	assert_equal(main.get_upgrade_recommendation_source_label("fire_rate"), "来源：弹幕主轴", "有弹幕战报时射速应接上弹幕主轴")
	assert_true(main.get_upgrade_recommendation_reason("fire_rate").contains("弹幕延续"), "弹幕延续推荐应带原因")
	assert_equal(main.get_projectile_followup_miss_text(), "", "已有弹幕候选时不应提示未命中")
	main.free()

func verify_higher_priority_boss_prep_yields_without_miss() -> void:
	set_projectile_recent_record(true)
	var main := make_main(["fire_rate", "health", "speed"], 4)
	assert_equal(main.get_upgrade_recommendation_source_label("fire_rate"), "来源：Boss 前准备", "Boss 前准备应优先于同分弹幕延续")
	assert_equal(main.get_projectile_followup_miss_text(), "", "Boss 准备占用弹幕候选时不应提示弹幕未命中")
	main.free()

func verify_higher_priority_event_correction_yields_without_miss() -> void:
	set_projectile_recent_record(true)
	var main := make_main(["fire_rate", "health", "speed"])
	main.recent_event_check_correction_id = "clear_speed"
	main.current_upgrade_recommendations = main.build_upgrade_recommendations()
	assert_equal(main.get_upgrade_recommendation_source_label("fire_rate"), "来源：事件检定纠偏", "事件纠偏应优先于弹幕延续")
	assert_equal(main.get_projectile_followup_miss_text(), "", "事件纠偏占用弹幕候选时不应提示弹幕未命中")
	main.free()

func verify_missing_projectile_candidate_shows_miss() -> void:
	set_projectile_recent_record(true)
	var main := make_main(["health", "skill_haste", "warden_guard"])
	var miss_text: String = main.get_projectile_followup_miss_text()
	assert_true(miss_text.contains("弹幕延续未命中"), "有弹幕战报但无候选时应提示弹幕未命中")
	main.free()
