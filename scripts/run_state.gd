extends RefCounted
class_name RunState

const SAVE_PATH := "user://meta_progression.save"
const SAVE_BACKUP_PATH := "user://meta_progression.backup.save"
const SAVE_VERSION := 2
const DEFAULT_UNLOCKED_ARCHETYPES := ["warden", "ranger", "arcanist"]
const ARCHETYPE_UNLOCK_HINTS := {
	"tempest": "击败第 10 波 Boss“风暴先知”后永久解锁"
}
const BOSS_DISPLAY_NAMES := {
	"juggernaut": "深渊看守者",
	"storm_oracle": "风暴先知",
	"rift_tyrant": "裂隙君王"
}
const RELIC_DISPLAY_NAMES := {
	"phoenix_feather": "不死鸟羽",
	"titan_core": "巨像核心",
	"tempo_reactor": "时律反应堆",
	"echo_prism": "回响棱镜",
	"mirror_sigil": "镜纹印记",
	"rift_heart": "裂隙之心"
}
const CONTRACT_DISPLAY_NAMES := {
	"blood_pact": "血誓契约",
	"storm_pact": "风暴契约",
	"rift_pact": "裂隙契约"
}
const CONTRACT_ROUTE_DATA := {
	"blood_pact": {
		"summary": "以生命换高压收益，逼近前线换来更厚的敌群回报。",
		"fit": "守望者、近距离压制、需要前排容错的构筑。",
		"risk": "扣除当前生命，并在下一波追加更多近战与精英目标。",
		"reward": "更高精华收益，并更容易牵引巨像系 Boss 遗物。"
	},
	"storm_pact": {
		"summary": "把战场推向远程压制，适合风筝与高速拉扯路线。",
		"fit": "游侠、风暴使、依赖机动和持续输出的构筑。",
		"risk": "扣除当前生命，下一波会混入更多远程与爆破威胁。",
		"reward": "提高精华收益，并更容易牵引风暴系 Boss 遗物。"
	},
	"rift_pact": {
		"summary": "把战斗导向高机动裂隙群，适合法术爆发与位移周旋。",
		"fit": "奥术师、风暴使、需要节奏切入切出的构筑。",
		"risk": "扣除当前生命，下一波会出现更灵活的裂隙突袭单位。",
		"reward": "提高精华收益，并更容易牵引裂隙系 Boss 遗物。"
	}
}
const CONTRACT_ARCHETYPE_FIT_SCORES := {
	"warden": {
		"blood_pact": 3,
		"storm_pact": 1,
		"rift_pact": 2
	},
	"ranger": {
		"blood_pact": 1,
		"storm_pact": 3,
		"rift_pact": 2
	},
	"arcanist": {
		"blood_pact": 1,
		"storm_pact": 2,
		"rift_pact": 3
	},
	"tempest": {
		"blood_pact": 1,
		"storm_pact": 3,
		"rift_pact": 2
	}
}
const MILESTONE_DISPLAY_NAMES := {
	"storm_mastery": "风暴预案",
	"rift_attunement": "裂隙观测"
}

const ARCHETYPES := {
	"warden": {
		"display_name": "守望者",
		"summary": "高生存前排，擅长贴身震荡清怪。",
		"role_text": "前排生存 / 震荡反击",
		"skill_name": "震地冲击",
		"skill_description": "对周围敌人造成 2 点伤害，命中后回复 1 点生命。",
		"body_color": Color(0.898039, 0.65098, 0.290196, 1.0),
		"facing_color": Color(1.0, 0.929412, 0.756863, 1.0),
		"max_health": 8,
		"speed": 205.0,
		"fire_rate": 0.24,
		"bullet_damage": 1,
		"skill_cooldown": 12.0
	},
	"ranger": {
		"display_name": "游侠",
		"summary": "机动与射速更高，技能可打出扇形齐射。",
		"role_text": "机动速射 / 持续压制",
		"skill_name": "猎手齐射",
		"skill_description": "朝瞄准方向射出 5 发散射箭矢。",
		"body_color": Color(0.32549, 0.760784, 0.572549, 1.0),
		"facing_color": Color(0.905882, 1.0, 0.933333, 1.0),
		"max_health": 5,
		"speed": 255.0,
		"fire_rate": 0.16,
		"bullet_damage": 1,
		"skill_cooldown": 7.0
	},
	"arcanist": {
		"display_name": "奥术师",
		"summary": "基础子弹更痛，技能会释放一圈高伤奥术飞弹。",
		"role_text": "法术爆发 / 中距清场",
		"skill_name": "奥术星环",
		"skill_description": "向周围发射 8 枚奥术飞弹，每枚造成 2 点伤害。",
		"body_color": Color(0.54902, 0.501961, 0.898039, 1.0),
		"facing_color": Color(0.941176, 0.917647, 1.0, 1.0),
		"max_health": 6,
		"speed": 225.0,
		"fire_rate": 0.21,
		"bullet_damage": 2,
		"skill_cooldown": 10.0
	},
	"tempest": {
		"display_name": "风暴使",
		"summary": "高速游走法系，擅长用连锁雷击精准清理高威胁目标。",
		"role_text": "高速游走 / 连锁法系",
		"skill_name": "连锁雷印",
		"skill_description": "在瞄准区域降下雷击，优先电击附近多名敌人。",
		"body_color": Color(0.356863, 0.768627, 0.960784, 1.0),
		"facing_color": Color(0.905882, 0.980392, 1.0, 1.0),
		"max_health": 5,
		"speed": 242.0,
		"fire_rate": 0.19,
		"bullet_damage": 1,
		"skill_cooldown": 8.5
	}
}

static var selected_archetype_id: String = "warden"
static var meta_essence: int = 0
static var blessing_health_level: int = 0
static var blessing_speed_level: int = 0
static var blessing_focus_level: int = 0
static var blessing_supply_level: int = 0
static var unlocked_archetypes: Array[String] = build_default_unlocked_archetypes()
static var total_runs: int = 0
static var total_kills: int = 0
static var best_wave: int = 1
static var best_time_seconds: int = 0
static var archetype_records: Dictionary = {}
static var contract_records: Dictionary = {}
static var defeated_bosses: Array[String] = []
static var discovered_relics: Array[String] = []
static var recent_run_summary: Dictionary = {}
static var settings: Dictionary = {
	"detailed_control_hints_enabled": true,
	"large_touch_controls_enabled": false,
	"touch_controls_visible_enabled": true,
	"touch_controls_mode": "auto",
	"master_volume_percent": 100
}
static var pending_menu_focus: String = ""

static func build_default_unlocked_archetypes() -> Array[String]:
	var defaults: Array[String] = []
	for archetype_id in DEFAULT_UNLOCKED_ARCHETYPES:
		defaults.append(str(archetype_id))
	return defaults

static func request_menu_focus(focus_id: String) -> void:
	pending_menu_focus = focus_id.strip_edges()

static func consume_menu_focus() -> String:
	var focus_id := pending_menu_focus
	pending_menu_focus = ""
	return focus_id
static var storm_mastery_unlocked: bool = false
static var rift_attunement_unlocked: bool = false
static var is_loaded: bool = false
static var loaded_save_version: int = 0
static var save_recovered_from_backup: bool = false

const BLESSING_MAX_LEVEL := 3
const BLESSING_COSTS := {
	"health": [3, 5, 8],
	"speed": [3, 5, 8],
	"focus": [4, 6, 9],
	"supply": [4, 6, 9]
}

static func set_selected_archetype(archetype_id: String) -> void:
	ensure_loaded()
	if ARCHETYPES.has(archetype_id) and is_archetype_unlocked(archetype_id):
		selected_archetype_id = archetype_id
		save_state()

static func is_detailed_control_hints_enabled() -> bool:
	ensure_loaded()
	return bool(settings.get("detailed_control_hints_enabled", true))

static func set_detailed_control_hints_enabled(enabled: bool) -> void:
	ensure_loaded()
	settings["detailed_control_hints_enabled"] = enabled
	save_state()

static func is_large_touch_controls_enabled() -> bool:
	ensure_loaded()
	return bool(settings.get("large_touch_controls_enabled", false))

static func set_large_touch_controls_enabled(enabled: bool) -> void:
	ensure_loaded()
	settings["large_touch_controls_enabled"] = enabled
	save_state()

static func is_touch_controls_visible_enabled() -> bool:
	ensure_loaded()
	return bool(settings.get("touch_controls_visible_enabled", true))

static func set_touch_controls_visible_enabled(enabled: bool) -> void:
	ensure_loaded()
	settings["touch_controls_visible_enabled"] = enabled
	save_state()

static func get_touch_controls_mode() -> String:
	ensure_loaded()
	var mode := str(settings.get("touch_controls_mode", "auto"))
	if not ["auto", "show", "hide"].has(mode):
		mode = "auto"
	return mode

static func set_touch_controls_mode(mode: String) -> void:
	ensure_loaded()
	var resolved_mode := mode
	if not ["auto", "show", "hide"].has(resolved_mode):
		resolved_mode = "auto"
	settings["touch_controls_mode"] = resolved_mode
	settings["touch_controls_visible_enabled"] = resolved_mode != "hide"
	save_state()

static func get_master_volume_percent() -> int:
	ensure_loaded()
	return clamp(int(settings.get("master_volume_percent", 100)), 0, 100)

static func set_master_volume_percent(percent: int) -> void:
	ensure_loaded()
	settings["master_volume_percent"] = clamp(percent, 0, 100)
	save_state()

static func get_selected_archetype() -> Dictionary:
	ensure_loaded()
	return get_archetype_data(selected_archetype_id)

static func get_archetype_data(archetype_id: String) -> Dictionary:
	ensure_loaded()
	var resolved_id := archetype_id
	if not ARCHETYPES.has(resolved_id):
		resolved_id = selected_archetype_id
	if not ARCHETYPES.has(resolved_id):
		resolved_id = "warden"
	return (ARCHETYPES[resolved_id] as Dictionary).duplicate(true)

static func is_archetype_unlocked(archetype_id: String) -> bool:
	ensure_loaded()
	return unlocked_archetypes.has(archetype_id)

static func unlock_archetype(archetype_id: String) -> bool:
	ensure_loaded()
	if not ARCHETYPES.has(archetype_id) or unlocked_archetypes.has(archetype_id):
		return false
	unlocked_archetypes.append(archetype_id)
	save_state()
	return true

static func get_archetype_unlock_hint(archetype_id: String) -> String:
	ensure_loaded()
	if is_archetype_unlocked(archetype_id):
		return "该职业已永久解锁"
	return str(ARCHETYPE_UNLOCK_HINTS.get(archetype_id, "该职业尚未解锁"))

static func get_default_archetype_id() -> String:
	ensure_loaded()
	for archetype_id in DEFAULT_UNLOCKED_ARCHETYPES:
		if unlocked_archetypes.has(archetype_id):
			return archetype_id
	for archetype_id in ARCHETYPES.keys():
		if unlocked_archetypes.has(archetype_id):
			return archetype_id
	return "warden"

static func register_run_end(
	reached_wave: int,
	kills: int,
	survived_seconds: float,
	archetype_id: String = "",
	run_contract_choice_waves: Dictionary = {},
	defeated_boss_waves: Array[int] = []
) -> void:
	ensure_loaded()
	total_runs += 1
	total_kills += max(kills, 0)
	best_wave = max(best_wave, reached_wave)
	best_time_seconds = max(best_time_seconds, int(round(survived_seconds)))
	register_archetype_run(archetype_id, reached_wave, kills)
	register_contract_run(run_contract_choice_waves, reached_wave, defeated_boss_waves)
	save_state()

static func register_recent_run_summary(summary: Dictionary) -> void:
	ensure_loaded()
	if typeof(summary) != TYPE_DICTIONARY:
		return
	recent_run_summary = {
		"archetype_id": str(summary.get("archetype_id", "")),
		"archetype_name": str(summary.get("archetype_name", "")),
		"build_name": str(summary.get("build_name", "")),
		"primary_contract_id": str(summary.get("primary_contract_id", "")),
		"wave": max(int(summary.get("wave", 0)), 0),
		"kills": max(int(summary.get("kills", 0)), 0),
		"duration_seconds": max(int(summary.get("duration_seconds", 0)), 0),
		"essence_gained": max(int(summary.get("essence_gained", 0)), 0),
		"contract_timeline": str(summary.get("contract_timeline", "")),
		"boss_summary": str(summary.get("boss_summary", "")),
		"route_summary": str(summary.get("route_summary", "")),
		"core_relics": str(summary.get("core_relics", "")),
		"key_upgrades": str(summary.get("key_upgrades", "")),
		"relic_synergy_summary": str(summary.get("relic_synergy_summary", "")),
		"relic_validation_summary": str(summary.get("relic_validation_summary", "")),
		"decision_chain_summary": str(summary.get("decision_chain_summary", "")),
		"diagnosis_tags": str(summary.get("diagnosis_tags", "")),
		"pickup_diagnosis_tags": str(summary.get("pickup_diagnosis_tags", "")),
		"run_diagnosis": str(summary.get("run_diagnosis", "")),
		"threat_summary": str(summary.get("threat_summary", "")),
		"encounter_director_summary": str(summary.get("encounter_director_summary", "")),
		"encounter_director_focus_id": str(summary.get("encounter_director_focus_id", "")),
		"pressure_role": str(summary.get("pressure_role", "")),
		"pressure_boss_id": str(summary.get("pressure_boss_id", "")),
		"pressure_boss_phase": str(summary.get("pressure_boss_phase", "")),
		"pressure_wave_type": str(summary.get("pressure_wave_type", "")),
		"damage_chain_summary": str(summary.get("damage_chain_summary", "")),
		"last_damage_source_tag": str(summary.get("last_damage_source_tag", "")),
		"last_damage_source_text": str(summary.get("last_damage_source_text", "")),
		"danger_window_summary": str(summary.get("danger_window_summary", "")),
		"danger_window_seconds": float(summary.get("danger_window_seconds", 0.0)),
		"boss_warning_text": str(summary.get("boss_warning_text", "")),
		"pickup_summary": str(summary.get("pickup_summary", "")),
		"pickup_diagnosis": str(summary.get("pickup_diagnosis", "")),
		"pickup_deferred_summary": str(summary.get("pickup_deferred_summary", "")),
		"pickup_deferred_context_summary": str(summary.get("pickup_deferred_context_summary", "")),
		"pickup_deferred_context_focus_id": str(summary.get("pickup_deferred_context_focus_id", "")),
		"record_summary": str(summary.get("record_summary", "")),
		"next_goal": str(summary.get("next_goal", ""))
	}
	save_state()

static func register_boss_defeat(boss_id: String) -> bool:
	ensure_loaded()
	if boss_id.is_empty():
		return false
	if defeated_bosses.has(boss_id):
		return false
	defeated_bosses.append(boss_id)
	save_state()
	return true

static func discover_relic(relic_id: String) -> bool:
	ensure_loaded()
	if relic_id.is_empty() or discovered_relics.has(relic_id):
		return false
	discovered_relics.append(relic_id)
	save_state()
	return true

static func unlock_storm_mastery() -> bool:
	ensure_loaded()
	if storm_mastery_unlocked:
		return false
	storm_mastery_unlocked = true
	save_state()
	return true

static func has_storm_mastery() -> bool:
	ensure_loaded()
	return storm_mastery_unlocked

static func unlock_rift_attunement() -> bool:
	ensure_loaded()
	if rift_attunement_unlocked:
		return false
	rift_attunement_unlocked = true
	save_state()
	return true

static func has_rift_attunement() -> bool:
	ensure_loaded()
	return rift_attunement_unlocked

static func get_boss_display_name(boss_id: String) -> String:
	ensure_loaded()
	return str(BOSS_DISPLAY_NAMES.get(boss_id, boss_id))

static func get_relic_display_name(relic_id: String) -> String:
	ensure_loaded()
	return str(RELIC_DISPLAY_NAMES.get(relic_id, relic_id))

static func get_contract_display_name(contract_id: String) -> String:
	ensure_loaded()
	return str(CONTRACT_DISPLAY_NAMES.get(contract_id, contract_id))

static func get_contract_fit_score(contract_id: String, archetype_id: String) -> int:
	ensure_loaded()
	if not CONTRACT_DISPLAY_NAMES.has(contract_id):
		return 0
	var fit_scores: Dictionary = CONTRACT_ARCHETYPE_FIT_SCORES.get(archetype_id, {})
	var score := int(fit_scores.get(contract_id, 1))
	var recent_damage_source_tag := get_recent_run_last_damage_source_tag()
	var danger_window_summary := str(recent_run_summary.get("danger_window_summary", ""))
	var encounter_contract_bias_id := get_recent_run_encounter_contract_bias_id()
	if recent_damage_source_tag == "ranged_projectile" or recent_damage_source_tag == "boss_projectile" or recent_damage_source_tag == "bomber_blast" or recent_damage_source_tag == "bomber_shrapnel" or recent_damage_source_tag == "skirmisher_contact":
		if contract_id == "storm_pact":
			score += 2
		elif contract_id == "blood_pact":
			score -= 1
	if recent_damage_source_tag == "melee_contact" or recent_damage_source_tag == "boss_contact":
		if contract_id == "blood_pact":
			score += 2
	if not danger_window_summary.is_empty():
		if contract_id == "blood_pact" or contract_id == "storm_pact":
			score += 1
		if contract_id == "rift_pact":
			score -= 1
	if get_recent_run_diagnosis_tags().has("damage_curve") and contract_id == "rift_pact":
		score += 2
	if not encounter_contract_bias_id.is_empty():
		if contract_id == encounter_contract_bias_id:
			score += 3
		elif encounter_contract_bias_id == "storm_pact" and contract_id == "blood_pact":
			score -= 1
		elif encounter_contract_bias_id == "blood_pact" and contract_id == "storm_pact":
			score -= 1
	return score

static func get_recommended_contract_id_for_archetype(archetype_id: String) -> String:
	ensure_loaded()
	var resolved_archetype_id := archetype_id
	if not ARCHETYPES.has(resolved_archetype_id):
		resolved_archetype_id = selected_archetype_id
	var best_contract_id := "blood_pact"
	var best_score := -1
	for contract_id in ["blood_pact", "storm_pact", "rift_pact"]:
		var score := get_contract_fit_score(contract_id, resolved_archetype_id)
		if score > best_score:
			best_contract_id = contract_id
			best_score = score
	return best_contract_id

static func get_ranked_contract_ids_for_archetype(archetype_id: String) -> Array[String]:
	ensure_loaded()
	var resolved_archetype_id := archetype_id
	if not ARCHETYPES.has(resolved_archetype_id):
		resolved_archetype_id = selected_archetype_id
	var ranked_contract_ids: Array[String] = []
	for contract_id in ["blood_pact", "storm_pact", "rift_pact"]:
		var inserted := false
		var score := get_contract_fit_score(contract_id, resolved_archetype_id)
		for index in range(ranked_contract_ids.size()):
			var other_contract_id := ranked_contract_ids[index]
			if score > get_contract_fit_score(other_contract_id, resolved_archetype_id):
				ranked_contract_ids.insert(index, contract_id)
				inserted = true
				break
		if not inserted:
			ranked_contract_ids.append(contract_id)
	return ranked_contract_ids

static func get_contract_fit_label(contract_id: String, archetype_id: String) -> String:
	ensure_loaded()
	var score := get_contract_fit_score(contract_id, archetype_id)
	if score >= 3:
		return "强适配"
	if score == 2:
		return "可转型"
	return "实验向"

static func get_contract_alignment_text(contract_id: String, archetype_id: String) -> String:
	ensure_loaded()
	var resolved_archetype_id := archetype_id
	if not ARCHETYPES.has(resolved_archetype_id):
		resolved_archetype_id = selected_archetype_id
	var archetype_name := str(get_archetype_data(resolved_archetype_id).get("display_name", resolved_archetype_id))
	match get_contract_fit_label(contract_id, resolved_archetype_id):
		"强适配":
			return "与%s高度适配，适合顺着当前职业的核心节奏直接成型。" % archetype_name
		"可转型":
			return "与%s具备转型空间，适合作为中期转向或高压变体。" % archetype_name
		_:
			return "对%s属于实验路线，更依赖操作与后续补强来兜住代价。" % archetype_name

static func get_contract_menu_detail_text(contract_id: String, archetype_id: String = "") -> String:
	ensure_loaded()
	var route_data: Dictionary = CONTRACT_ROUTE_DATA.get(contract_id, {})
	var record := get_contract_record(contract_id)
	var resolved_archetype_id := archetype_id
	if not ARCHETYPES.has(resolved_archetype_id):
		resolved_archetype_id = selected_archetype_id
	var lines: Array[String] = []
	lines.append(str(route_data.get("summary", "高风险路线，会改变下一波压力与后续奖励倾向。")))
	lines.append("协同：%s" % get_contract_alignment_text(contract_id, resolved_archetype_id))
	lines.append("适配：%s" % str(route_data.get("fit", "全职业都可尝试，但更适合有明确节奏的构筑。")))
	lines.append("代价：%s" % str(route_data.get("risk", "签约后会立刻承受战场代价。")))
	lines.append("回报：%s" % str(route_data.get("reward", "会影响后续掉落与奖励倾向。")))
	lines.append("档案：签订 %d 次 | 最高第 %d 波 | 契约后 Boss %d" % [
		int(record.get("uses", 0)),
		int(record.get("best_wave", 0)),
		int(record.get("boss_clears", 0))
	])
	lines.append("目标：%s" % get_contract_next_goal_text(contract_id))
	return "\n".join(lines)

static func get_contract_next_goal_text(contract_id: String) -> String:
	ensure_loaded()
	var record := get_contract_record(contract_id)
	var uses := int(record.get("uses", 0))
	var record_wave := int(record.get("best_wave", 0))
	var boss_clears := int(record.get("boss_clears", 0))
	if uses <= 0:
		return "先签下一次这条契约，建立首份路线档案"
	if boss_clears <= 0:
		return "带着这条契约撑过一次 Boss 波，验证它的中期收益"
	if record_wave < 10:
		return "把这条契约推进到第 10 波以上，观察成长是否成型"
	if record_wave < 15:
		return "冲击第 15 波，确认这条契约能否支撑后期毕业构筑"
	return "继续刷新更高波次，把这条契约打磨成稳定毕业路线"

static func get_progress_summary_text() -> String:
	ensure_loaded()
	var lines: Array[String] = []
	lines.append("战绩：出击 %d 次  |  击杀 %d" % [total_runs, total_kills])
	lines.append("纪录：最高第 %d 波  |  最长 %s" % [best_wave, format_seconds(best_time_seconds)])
	lines.append("收集：职业 %d/%d  |  Boss %d/%d  |  遗物 %d/%d" % [
		unlocked_archetypes.size(),
		ARCHETYPES.size(),
		defeated_bosses.size(),
		BOSS_DISPLAY_NAMES.size(),
		discovered_relics.size(),
		RELIC_DISPLAY_NAMES.size()
	])
	lines.append("职业档案：" + get_archetype_roster_text())
	lines.append("主修职业：" + get_primary_archetype_text())
	lines.append("契约档案：" + get_contract_summary_text())
	lines.append("常用契约：" + get_primary_contract_text())
	lines.append("Boss 档案：" + get_boss_roster_text())
	lines.append("里程碑：" + get_milestone_summary_text())
	lines.append("营地特权：" + get_meta_bonus_text())
	lines.append("最近战报：" + get_recent_run_summary_text())
	lines.append("下局准备：" + get_preparation_summary_brief_text())
	lines.append("下个目标：" + get_next_goal_text())
	return "\n".join(lines)

static func get_recent_run_summary_text() -> String:
	ensure_loaded()
	if recent_run_summary.is_empty():
		return "尚无最近一局记录"
	var suffix_parts := get_recent_run_summary_badge_parts()
	var suffix := ""
	if not suffix_parts.is_empty():
		suffix = " | %s" % " | ".join(suffix_parts)
	return "%s%s" % [get_recent_run_result_summary_text(), suffix]

static func get_recent_run_result_summary_text() -> String:
	ensure_loaded()
	if recent_run_summary.is_empty():
		return "尚无最近一局记录"
	var build_name := str(recent_run_summary.get("build_name", "未记录构筑"))
	var wave := int(recent_run_summary.get("wave", 0))
	var essence_gained := int(recent_run_summary.get("essence_gained", 0))
	return "%s · W%d · 带回 %d 精华" % [build_name, wave, essence_gained]

static func get_recent_run_summary_badge_text() -> String:
	ensure_loaded()
	var suffix_parts := get_recent_run_summary_badge_parts()
	if suffix_parts.is_empty():
		return ""
	return " | ".join(suffix_parts)

static func get_recent_run_summary_badge_parts() -> Array[String]:
	ensure_loaded()
	var suffix_parts: Array[String] = []
	var boss_badge := get_recent_run_boss_badge_text()
	if not boss_badge.is_empty():
		suffix_parts.append(boss_badge)
	var route_badge := get_recent_run_route_badge_text()
	if not route_badge.is_empty():
		suffix_parts.append(route_badge)
	var pickup_focus_badge := get_recent_run_pickup_focus_summary_badge_text()
	if not pickup_focus_badge.is_empty():
		suffix_parts.append(pickup_focus_badge)
	var projectile_clear_badge := get_recent_run_projectile_clear_badge_text()
	if not projectile_clear_badge.is_empty():
		suffix_parts.append(projectile_clear_badge)
	return suffix_parts

static func get_recent_run_projectile_clear_badge_text() -> String:
	ensure_loaded()
	var record_summary := str(recent_run_summary.get("record_summary", ""))
	if record_summary.contains("弹幕清场"):
		return "弹幕主轴"
	return ""

static func get_recent_run_detail_text() -> String:
	ensure_loaded()
	if recent_run_summary.is_empty():
		return "最近一局：尚未建立战报，先完成一次出击。"
	var lines: Array[String] = []
	lines.append("最近一局：%s" % str(recent_run_summary.get("build_name", "未记录构筑")))
	lines.append("职业：%s | 波次：W%d | 击杀：%d | 生存：%s" % [
		str(recent_run_summary.get("archetype_name", "未记录职业")),
		int(recent_run_summary.get("wave", 0)),
		int(recent_run_summary.get("kills", 0)),
		format_seconds(int(recent_run_summary.get("duration_seconds", 0)))
	])
	lines.append("营地回流：带回 %d 永久精华" % int(recent_run_summary.get("essence_gained", 0)))
	var contract_timeline := str(recent_run_summary.get("contract_timeline", ""))
	if not contract_timeline.is_empty():
		lines.append("契约路线：%s" % contract_timeline)
	var route_summary := str(recent_run_summary.get("route_summary", ""))
	if not route_summary.is_empty():
		lines.append(route_summary)
	var core_relics := str(recent_run_summary.get("core_relics", ""))
	if not core_relics.is_empty():
		lines.append(core_relics)
	var key_upgrades := str(recent_run_summary.get("key_upgrades", ""))
	if not key_upgrades.is_empty():
		lines.append(key_upgrades)
	var relic_synergy_summary := str(recent_run_summary.get("relic_synergy_summary", ""))
	if not relic_synergy_summary.is_empty():
		lines.append("遗物协同：" + relic_synergy_summary)
	var relic_validation_summary := str(recent_run_summary.get("relic_validation_summary", ""))
	if not relic_validation_summary.is_empty():
		lines.append(relic_validation_summary)
	var decision_chain_summary := str(recent_run_summary.get("decision_chain_summary", ""))
	if not decision_chain_summary.is_empty():
		lines.append(decision_chain_summary)
	var run_diagnosis := str(recent_run_summary.get("run_diagnosis", ""))
	if not run_diagnosis.is_empty():
		lines.append(run_diagnosis)
	var threat_summary := str(recent_run_summary.get("threat_summary", ""))
	if not threat_summary.is_empty():
		lines.append(threat_summary)
	var encounter_director_summary := str(recent_run_summary.get("encounter_director_summary", ""))
	if not encounter_director_summary.is_empty():
		lines.append(encounter_director_summary)
	var damage_chain_summary := str(recent_run_summary.get("damage_chain_summary", ""))
	if not damage_chain_summary.is_empty():
		lines.append(damage_chain_summary)
	var danger_window_summary := str(recent_run_summary.get("danger_window_summary", ""))
	if not danger_window_summary.is_empty():
		lines.append(danger_window_summary)
	var pickup_summary := str(recent_run_summary.get("pickup_summary", ""))
	if not pickup_summary.is_empty():
		lines.append(pickup_summary)
	var pickup_diagnosis := str(recent_run_summary.get("pickup_diagnosis", ""))
	if not pickup_diagnosis.is_empty():
		lines.append(pickup_diagnosis)
	var pickup_deferred_summary := str(recent_run_summary.get("pickup_deferred_summary", ""))
	if not pickup_deferred_summary.is_empty():
		lines.append("留球兑现：%s" % pickup_deferred_summary)
	var pickup_context_mastery := get_recent_run_pickup_context_mastery_text()
	if not pickup_context_mastery.is_empty():
		lines.append(pickup_context_mastery)
	var pickup_deferred_context_summary := str(recent_run_summary.get("pickup_deferred_context_summary", ""))
	if not pickup_deferred_context_summary.is_empty():
		lines.append(pickup_deferred_context_summary)
	var record_summary := str(recent_run_summary.get("record_summary", ""))
	if not record_summary.is_empty():
		lines.append("额外收获：%s" % record_summary)
	var next_goal := get_recent_run_followup_goal_text()
	if not next_goal.is_empty():
		lines.append("营地建议：%s" % next_goal)
	return "\n".join(lines)

static func get_recent_run_diagnosis_tags() -> Array[String]:
	ensure_loaded()
	var tags: Array[String] = []
	var raw_tags := str(recent_run_summary.get("diagnosis_tags", ""))
	if not raw_tags.is_empty():
		for tag in raw_tags.split(",", false):
			var resolved_tag := str(tag).strip_edges()
			if resolved_tag.is_empty() or tags.has(resolved_tag):
				continue
			tags.append(resolved_tag)
	if not tags.is_empty():
		return tags
	var run_diagnosis := str(recent_run_summary.get("run_diagnosis", ""))
	if run_diagnosis.contains("血线压力偏高"):
		tags.append("survivability")
	if run_diagnosis.contains("前期成长偏慢"):
		tags.append("economy")
	if run_diagnosis.contains("路线牵引未命中"):
		tags.append("route_miss")
	if run_diagnosis.contains("过度依赖重抽"):
		tags.append("reroll_dependence")
	if run_diagnosis.contains("中后期输出曲线偏弱"):
		tags.append("damage_curve")
	return tags

static func has_recent_run_diagnosis_tag(tag: String) -> bool:
	if tag.is_empty():
		return false
	return get_recent_run_diagnosis_tags().has(tag)

static func has_recent_run_survivability_diagnosis() -> bool:
	return has_recent_run_diagnosis_tag("survivability")

static func has_recent_run_economy_diagnosis() -> bool:
	return has_recent_run_diagnosis_tag("economy")

static func has_recent_run_route_miss_diagnosis() -> bool:
	return has_recent_run_diagnosis_tag("route_miss")

static func has_recent_run_reroll_dependence_diagnosis() -> bool:
	return has_recent_run_diagnosis_tag("reroll_dependence")

static func has_recent_run_damage_curve_diagnosis() -> bool:
	return has_recent_run_diagnosis_tag("damage_curve")

static func get_recent_run_pickup_diagnosis_tags() -> Array[String]:
	ensure_loaded()
	var tags: Array[String] = []
	var raw_tags := str(recent_run_summary.get("pickup_diagnosis_tags", ""))
	if not raw_tags.is_empty():
		for tag in raw_tags.split(",", false):
			var resolved_tag := str(tag).strip_edges()
			if resolved_tag.is_empty() or tags.has(resolved_tag):
				continue
			tags.append(resolved_tag)
	if not tags.is_empty():
		return tags
	var pickup_diagnosis := str(recent_run_summary.get("pickup_diagnosis", ""))
	if pickup_diagnosis.contains("留球转成后手收益") or pickup_diagnosis.contains("留球窗口转成了后手收益"):
		tags.append("deferred_resource_window")
	if pickup_diagnosis.contains("治疗和护佑明显不足") or pickup_diagnosis.contains("没吃到治疗或护佑"):
		tags.append("survivability_pickup_gap")
	elif pickup_diagnosis.contains("回稳资源留到危险时点"):
		tags.append("survivability_deferred_window")
	elif pickup_diagnosis.contains("血线有接住"):
		tags.append("survivability_stabilized")
	if pickup_diagnosis.contains("充能和狂热不足") or pickup_diagnosis.contains("技能充能和狂热偏少"):
		tags.append("damage_pickup_gap")
	elif pickup_diagnosis.contains("充能和狂热留给强势窗口"):
		tags.append("damage_deferred_window")
	elif pickup_diagnosis.contains("节奏补给有接住"):
		tags.append("damage_window_online")
	if pickup_diagnosis.contains("精华利用偏少") or pickup_diagnosis.contains("精华掉落利用偏少"):
		tags.append("economy_pickup_gap")
	elif pickup_diagnosis.contains("资源够用"):
		tags.append("economy_ready")
	if pickup_diagnosis.contains("节奏型掉落有接住"):
		tags.append("tempo_pickup_online")
	return tags

static func has_recent_run_pickup_diagnosis_tag(tag: String) -> bool:
	if tag.is_empty():
		return false
	return get_recent_run_pickup_diagnosis_tags().has(tag)

static func has_recent_run_pickup_survivability_gap() -> bool:
	return has_recent_run_pickup_diagnosis_tag("survivability_pickup_gap")

static func has_recent_run_pickup_damage_gap() -> bool:
	return has_recent_run_pickup_diagnosis_tag("damage_pickup_gap")

static func has_recent_run_pickup_economy_gap() -> bool:
	return has_recent_run_pickup_diagnosis_tag("economy_pickup_gap")

static func has_recent_run_pickup_deferred_window() -> bool:
	return has_recent_run_pickup_diagnosis_tag("deferred_resource_window")

static func get_recent_run_pressure_role() -> String:
	ensure_loaded()
	return str(recent_run_summary.get("pressure_role", ""))

static func get_recent_run_encounter_director_summary_text() -> String:
	ensure_loaded()
	return str(recent_run_summary.get("encounter_director_summary", ""))

static func get_recent_run_encounter_director_focus_id() -> String:
	ensure_loaded()
	return str(recent_run_summary.get("encounter_director_focus_id", ""))

static func get_recent_run_encounter_contract_bias_id() -> String:
	ensure_loaded()
	var focus_id := get_recent_run_encounter_director_focus_id()
	var pressure_boss_id := get_recent_run_pressure_boss_id()
	match focus_id:
		"ranged", "bomber", "pact_storm":
			return "storm_pact"
		"skirmisher", "pact_rift":
			return "rift_pact"
		"melee", "pact_melee":
			return "blood_pact"
		"boss_support":
			return "rift_pact" if pressure_boss_id == "rift_tyrant" else "storm_pact"
		_:
			return ""

static func get_recent_run_encounter_blessing_bias_id() -> String:
	ensure_loaded()
	var focus_id := get_recent_run_encounter_director_focus_id()
	var pressure_boss_id := get_recent_run_pressure_boss_id()
	match focus_id:
		"ranged", "bomber", "skirmisher", "pact_storm":
			return "speed"
		"melee", "pact_melee":
			return "health"
		"pact_rift":
			return "focus"
		"boss_support":
			return "focus" if pressure_boss_id == "rift_tyrant" else "speed"
		_:
			return ""

static func get_recent_run_pressure_boss_id() -> String:
	ensure_loaded()
	return str(recent_run_summary.get("pressure_boss_id", ""))

static func get_recent_run_pressure_boss_phase() -> String:
	ensure_loaded()
	return str(recent_run_summary.get("pressure_boss_phase", ""))

static func get_recent_run_pressure_wave_type() -> String:
	ensure_loaded()
	return str(recent_run_summary.get("pressure_wave_type", ""))

static func get_enemy_role_label(role: String) -> String:
	match role:
		"ranged":
			return "远程"
		"skirmisher":
			return "突进"
		"bomber":
			return "爆裂"
		_:
			return "近战"

static func get_recent_run_last_damage_source_tag() -> String:
	ensure_loaded()
	return str(recent_run_summary.get("last_damage_source_tag", ""))

static func get_recent_run_last_damage_source_text() -> String:
	ensure_loaded()
	return str(recent_run_summary.get("last_damage_source_text", ""))

static func get_recent_run_contract_id() -> String:
	ensure_loaded()
	var contract_id := str(recent_run_summary.get("primary_contract_id", ""))
	return contract_id if CONTRACT_DISPLAY_NAMES.has(contract_id) else ""

static func get_recent_run_pickup_summary_text() -> String:
	ensure_loaded()
	return str(recent_run_summary.get("pickup_summary", ""))

static func get_recent_run_pickup_diagnosis_text() -> String:
	ensure_loaded()
	return str(recent_run_summary.get("pickup_diagnosis", ""))

static func get_recent_run_pickup_deferred_summary_text() -> String:
	ensure_loaded()
	return str(recent_run_summary.get("pickup_deferred_summary", ""))

static func get_recent_run_pickup_deferred_context_summary_text() -> String:
	ensure_loaded()
	return str(recent_run_summary.get("pickup_deferred_context_summary", ""))

static func get_recent_run_pickup_deferred_context_focus_id() -> String:
	ensure_loaded()
	return str(recent_run_summary.get("pickup_deferred_context_focus_id", ""))

static func get_recent_run_relic_synergy_summary_text() -> String:
	ensure_loaded()
	return str(recent_run_summary.get("relic_synergy_summary", ""))

static func get_recent_run_relic_validation_summary_text() -> String:
	ensure_loaded()
	return str(recent_run_summary.get("relic_validation_summary", ""))

static func did_recent_run_miss_relic_synergy() -> bool:
	return get_recent_run_relic_synergy_summary_text().contains("错过协同")

static func did_recent_run_hit_relic_synergy() -> bool:
	var summary := get_recent_run_relic_synergy_summary_text()
	return summary.contains("后续成长命中") or summary.contains("保底接上")

static func get_recent_run_pickup_focus_label_text() -> String:
	ensure_loaded()
	match get_recent_run_pickup_deferred_context_focus_id():
		"boss_phase":
			return "Boss 二阶段"
		"boss_support":
			return "补援拍点"
		"pact_wave":
			return "契约高压波"
		"free":
			return "后手留球"
		_:
			return ""

static func get_recent_run_pickup_focus_badge_text() -> String:
	ensure_loaded()
	var label := get_recent_run_pickup_focus_label_text()
	if label.is_empty():
		return ""
	return "资源预案·%s" % label

static func get_recent_run_pickup_focus_summary_badge_text() -> String:
	ensure_loaded()
	match get_recent_run_pickup_deferred_context_focus_id():
		"boss_phase":
			return "资源·Boss"
		"boss_support":
			return "资源·补援"
		"pact_wave":
			return "资源·契约"
		"free":
			return "资源·后手"
		_:
			return ""

static func get_recent_run_boss_badge_text() -> String:
	ensure_loaded()
	var boss_summary := str(recent_run_summary.get("boss_summary", ""))
	if boss_summary.is_empty() or boss_summary == "未击败 Boss":
		return ""
	var boss_count := boss_summary.split("/", false).size()
	return "Boss×%d" % max(boss_count, 1)

static func get_recent_run_route_badge_text() -> String:
	ensure_loaded()
	var contract_id := get_recent_run_contract_id()
	if contract_id.is_empty():
		return ""
	var route_summary := str(recent_run_summary.get("route_summary", ""))
	if route_summary.is_empty() or route_summary.contains("未锁定高压契约"):
		return ""
	var contract_name := str(CONTRACT_DISPLAY_NAMES.get(contract_id, "契约"))
	var contract_badge := contract_name.replace("契约", "")
	var route_state := "牵引"
	if route_summary.contains("未命中") or route_summary.contains("未兑现") or route_summary.contains("没有命中"):
		route_state = "未命中"
	elif route_summary.contains("并命中") or route_summary.contains("已命中") or route_summary.contains("命中"):
		route_state = "命中"
	return "%s·%s" % [contract_badge, route_state]

static func get_recent_run_pickup_focus_brief_text() -> String:
	ensure_loaded()
	match get_recent_run_pickup_deferred_context_focus_id():
		"boss_phase":
			return "围绕 Boss 转阶段留资源"
		"boss_support":
			return "围绕第二拍援军留资源"
		"pact_wave":
			return "围绕契约高压波留资源"
		"free":
			return "开始主动做后手留球"
		_:
			return ""

static func get_recent_run_pickup_focus_action_text() -> String:
	ensure_loaded()
	match get_recent_run_pickup_deferred_context_focus_id():
		"boss_phase":
			return "行动：转阶段前保留治疗、位移或爆发"
		"boss_support":
			return "行动：先拆首批援军，再接第二拍资源"
		"pact_wave":
			return "行动：高压波前保留位移和爆发"
		"free":
			return "行动：别见球就吃，留给后手窗口"
		_:
			return ""

static func get_recent_run_pickup_context_mastery_text() -> String:
	ensure_loaded()
	var archetype_id := str(recent_run_summary.get("archetype_id", ""))
	var focus_id := get_recent_run_pickup_deferred_context_focus_id()
	if focus_id.is_empty():
		return ""
	match archetype_id:
		"warden":
			match focus_id:
				"boss_phase":
					return "资源预案：守望者已经开始把护佑和治疗拖进 Boss 二阶段再兑现。"
				"boss_support":
					return "资源预案：守望者已经开始把护佑和治疗拖到补援拍点，再稳住第二拍援军前线。"
				"pact_wave":
					return "资源预案：守望者已经开始把治疗和护佑拖到契约高压拍点，再顶住那一拍正面换血。"
		"ranger":
			match focus_id:
				"boss_support":
					return "资源预案：游侠已经开始把狂热和充能拖到补援拍点，再清第二拍援军。"
				"boss_phase":
					return "资源预案：游侠已经开始把狂热和充能拖进 Boss 二阶段，再接转阶段追击。"
				"pact_wave":
					return "资源预案：游侠已经开始把狂热拖到契约高压拍点，再把机动拉扯转成收割窗口。"
		"arcanist":
			match focus_id:
				"boss_phase":
					return "资源预案：奥术师已经开始把镜袭或裂隙资源拖进 Boss 二阶段再兑现。"
				"boss_support":
					return "资源预案：奥术师已经开始把充能和秘纹资源拖到补援拍点，再清第二拍援军。"
				"pact_wave":
					return "资源预案：奥术师已经开始把充能资源拖到契约高压拍点，再把敌群转成续法窗口。"
		"tempest":
			match focus_id:
				"pact_wave":
					return "资源预案：风暴使已经开始把导流资源拖到契约高压拍点再拉连段。"
				"boss_phase":
					return "资源预案：风暴使已经开始把导流和充能拖进 Boss 二阶段，再接转阶段横切。"
				"boss_support":
					return "资源预案：风暴使已经开始把资源拖到补援拍点，再用雷链清第二拍援军。"
	match focus_id:
		"boss_phase":
			return "资源预案：已经开始把关键留球拖进 Boss 二阶段再兑现。"
		"boss_support":
			return "资源预案：已经开始把关键留球拖到补援拍点，再接第二拍清场。"
		"pact_wave":
			return "资源预案：已经开始把关键留球拖到契约高压拍点再兑现。"
		"free":
			return "资源预案：已经开始主动把留球拖成后手收益，不再见球就吃。"
		_:
			return ""

static func get_recent_run_pickup_context_mastery_goal_text() -> String:
	ensure_loaded()
	var archetype_id := str(recent_run_summary.get("archetype_id", ""))
	var focus_id := get_recent_run_pickup_deferred_context_focus_id()
	if focus_id.is_empty():
		return ""
	match archetype_id:
		"warden":
			match focus_id:
				"boss_phase":
					return "下一把继续让守望者把护佑和治疗拖进 Boss 二阶段，再用顶拍换血接住转阶段。"
				"boss_support":
					return "下一把继续让守望者把护佑拖到补援拍点，再稳住首批援军后的正面换血。"
				"pact_wave":
					return "下一把继续让守望者把治疗和护佑拖到高压拍点，再用站场把那一拍敌群顶住。"
		"ranger":
			match focus_id:
				"boss_support":
					return "下一把继续让游侠把狂热和充能拖到补援第二拍，再用追猎齐射清掉援军。"
				"boss_phase":
					return "下一把继续让游侠把资源拖进 Boss 二阶段，再用追猎齐射接转阶段追击。"
				"pact_wave":
					return "下一把继续让游侠把狂热拖到高压拍点，再用机动拉扯把那一拍滚成收割窗口。"
		"arcanist":
			match focus_id:
				"boss_phase":
					return "下一把继续让奥术师把充能和狂热拖进 Boss 二阶段，再用镜袭或裂隙接转阶段爆发。"
				"boss_support":
					return "下一把继续让奥术师把资源拖到补援拍点，再用秘纹和技能清掉第二拍援军。"
				"pact_wave":
					return "下一把继续让奥术师把资源拖到高压拍点，再把那一拍敌群转成整段续法窗口。"
		"tempest":
			match focus_id:
				"pact_wave":
					return "下一把继续让风暴使把充能和护盾拖到高压拍点，再用导流穿场把那一拍拉成连段。"
				"boss_phase":
					return "下一把继续让风暴使把资源拖进 Boss 二阶段，再用导流或裂雷接转阶段横切。"
				"boss_support":
					return "下一把继续让风暴使把资源拖到补援拍点，再用雷链处理第二拍援军。"
	match focus_id:
		"boss_phase":
			return "下一把继续把资源拖进 Boss 二阶段再兑现，提前为转阶段预留容错与爆发。"
		"boss_support":
			return "下一把继续把资源拖到补援拍点再接，先拆首批援军，再把留球兑现给第二拍清场。"
		"pact_wave":
			return "下一把继续把资源拖到契约高压波再兑现，提前为那一拍敌群预留血线、位移和爆发。"
		"free":
			return "下一把继续把治疗、护佑或狂热留给真正的后手窗口，不要过早吃掉留球。"
		_:
			return ""

static func has_recent_run_pickup_deferred_mastery() -> bool:
	return not get_recent_run_pickup_deferred_summary_text().is_empty()

static func get_recent_run_followup_goal_text() -> String:
	ensure_loaded()
	if recent_run_summary.is_empty():
		return get_next_goal_text()
	var pickup_context_mastery_goal := get_recent_run_pickup_context_mastery_goal_text()
	if not pickup_context_mastery_goal.is_empty():
		return pickup_context_mastery_goal
	var stored_goal := str(recent_run_summary.get("next_goal", ""))
	if not stored_goal.is_empty():
		return stored_goal
	var pressure_wave_type := get_recent_run_pressure_wave_type()
	var pressure_role := get_recent_run_pressure_role()
	var pressure_boss_id := get_recent_run_pressure_boss_id()
	var pressure_boss_phase := get_recent_run_pressure_boss_phase()
	var encounter_director_focus_id := get_recent_run_encounter_director_focus_id()
	var last_damage_source_tag := get_recent_run_last_damage_source_tag()
	var last_damage_source_text := get_recent_run_last_damage_source_text()
	var danger_window_summary := str(recent_run_summary.get("danger_window_summary", ""))
	var boss_warning_text := str(recent_run_summary.get("boss_warning_text", ""))
	var pickup_deferred_summary := get_recent_run_pickup_deferred_summary_text()
	var pickup_deferred_context_focus_id := get_recent_run_pickup_deferred_context_focus_id()
	match last_damage_source_tag:
		"boss_projectile":
			if not boss_warning_text.is_empty():
				return "把最近倒下的%s当成下把检定点，尤其要提前处理“%s”这类 Boss 压制技能。" % [last_damage_source_text, boss_warning_text]
			return "把最近倒下的%s当成下把检定点，Boss 波前优先补移速和位移容错，并保留二阶段保命技能。" % last_damage_source_text
		"boss_contact":
			return "最近主要崩在 Boss 贴身压制，下把优先补生命与爆发，别让 Boss 长时间贴脸追压。"
		"ranged_projectile":
			return "最近主要倒在远程弹幕，下把优先补移速或拆远程手段，先处理火力点。"
		"bomber_blast", "bomber_shrapnel":
			return "最近主要倒在爆裂伤害，下把优先补机动和范围清怪，提前拉开爆点。"
		"skirmisher_contact":
			return "最近主要倒在突进切后排，下把优先补拉扯空间和瞬时爆发，留技能保命。"
	if pressure_wave_type == "boss" and not pressure_boss_id.is_empty():
		return "把最近倒下的 Boss 节点当成下把检定点，Boss 前优先补容错与爆发，并为%s%s预留位移窗口。" % [
			get_boss_display_name(pressure_boss_id),
			"·%s" % pressure_boss_phase if not pressure_boss_phase.is_empty() else ""
		]
	match encounter_director_focus_id:
		"boss_support":
			return "最近 Boss 波已经演变成分段增援检定，下把先拆首批支援，再为后续补援保留位移和清场技能。"
		"ranged":
			return "最近敌群导演在练先远程后包夹，下把先拆火力线，再处理补进前排。"
		"skirmisher":
			return "最近敌群导演在练先前排后突进，下把别太早交位移，留技能反打第二拍切后排。"
		"bomber":
			return "最近敌群导演在练先占场后爆裂压缩走位，下把先拉开首轮怪线，再处理后续爆点。"
		"melee":
			return "最近敌群导演在练厚前排推进，下把先稳正面换血，再争取把资源窗口滚出来。"
		"pact_storm", "pact_rift", "pact_melee":
			return "最近契约高压波已经是固定检定点，下把提前为那一拍敌群留好血线、位移和爆发。"
	if has_recent_run_survivability_diagnosis():
		if not danger_window_summary.is_empty():
			return "最近危险窗口持续过长，下把先补容错与走位空间，别让低血线阶段拖成持续崩盘。"
		if has_recent_run_pickup_survivability_gap():
			return "最近危险窗口里几乎没接到治疗或护佑，下把先稳血线和回稳手段，优先把医站与护佑补给吃满。"
		match pressure_role:
			"ranged":
				return "最近主要倒在远程压制，下把优先补移速或清远程能力，先拆火力点再铺输出。"
			"bomber":
				return "最近主要倒在爆裂逼位，下把优先补机动和范围清怪，别在爆点附近贪站。"
			"skirmisher":
				return "最近主要倒在突进切后排，下把优先补拉扯空间和瞬时爆发，留技能保命。"
			"melee":
				return "最近主要倒在近战换血，下把优先补生命与正面清场，再追求后期毕业。"
		return "先补容错与减压，再追求毕业词条，下一把优先稳住前中期血线。"
	if has_recent_run_economy_diagnosis():
		if has_recent_run_pickup_economy_gap():
			return "最近资源补给利用不足，下把优先接精华掉落，并更早把资源转成第一轮核心强化。"
		return "先补开局资源或成长节奏，下一把尽量更早拿到第一轮核心强化。"
	if has_recent_run_route_miss_diagnosis():
		return "继续沿当前契约推进，但下一把要优先命中路线牵引遗物。"
	if has_recent_run_reroll_dependence_diagnosis():
		return "换更顺手的职业或路线组合，减少靠重抽硬找关键牌的压力。"
	if has_recent_run_damage_curve_diagnosis():
		if has_recent_run_pickup_damage_gap():
			return "最近节奏补给没接起来，下把多争取充能和狂热掉落，把技能窗口转成稳定清场节奏。"
		return "下一把优先补输出曲线，尽快拿到技能进化或关键伤害词条。"
	match pickup_deferred_context_focus_id:
		"boss_phase":
			return "最近已经会把留球拖进 Boss 二阶段再兑现，下把继续提前为转阶段预留治疗、护佑或狂热。"
		"boss_support":
			return "最近已经会把留球拖到补援拍点再接，下把继续先拆首批援军，再把资源留给第二拍清场。"
		"pact_wave":
			return "最近已经会把留球拖到契约高压波再兑现，下把继续提前为那一拍敌群预留血线、位移和爆发。"
	if has_recent_run_pickup_deferred_window() or not pickup_deferred_summary.is_empty():
		return "最近已经开始主动管理留球时机，下一把继续把治疗、护佑和狂热留给 Boss 波或高压拍点再兑现。"
	var wave := int(recent_run_summary.get("wave", 0))
	if wave < 5:
		return "先把最近这套构筑推进到第 5 波，拿到第一轮核心强化。"
	if wave < 10:
		return "延续最近这套构筑冲到第 10 波，确认中期战力是否稳定。"
	if wave < 15:
		return "沿着最近的路线继续补完遗物与技能，冲击第 15 波。"
	return "用这套成熟构筑继续刷新更高波次纪录。"

static func get_preparation_contract_id(archetype_id: String = "") -> String:
	ensure_loaded()
	var resolved_archetype_id := archetype_id
	if not ARCHETYPES.has(resolved_archetype_id):
		resolved_archetype_id = selected_archetype_id
	var encounter_contract_bias_id := get_recent_run_encounter_contract_bias_id()
	if not encounter_contract_bias_id.is_empty():
		return get_recommended_contract_id_for_archetype(resolved_archetype_id)
	var recent_contract_id := get_recent_run_contract_id()
	if not recent_contract_id.is_empty():
		var recent_archetype_id := str(recent_run_summary.get("archetype_id", ""))
		if recent_archetype_id == resolved_archetype_id:
			return recent_contract_id
		if get_contract_fit_score(recent_contract_id, resolved_archetype_id) >= 2:
			return recent_contract_id
	return get_recommended_contract_id_for_archetype(resolved_archetype_id)

static func make_contract_preparation_note_payload(label: String, reason: String, source: String = "") -> Dictionary:
	return {
		"label": label,
		"reason": reason,
		"source": source
	}

static func get_contract_preparation_note_payload(contract_id: String, archetype_id: String = "") -> Dictionary:
	ensure_loaded()
	if not CONTRACT_DISPLAY_NAMES.has(contract_id):
		return {}
	var resolved_archetype_id := archetype_id
	if not ARCHETYPES.has(resolved_archetype_id):
		resolved_archetype_id = selected_archetype_id
	var preparation_contract_id := get_preparation_contract_id(resolved_archetype_id)
	var recent_contract_id := get_recent_run_contract_id()
	var recent_damage_source_tag := get_recent_run_last_damage_source_tag()
	var pickup_deferred_mastery := has_recent_run_pickup_deferred_mastery()
	var pickup_deferred_context_focus_id := get_recent_run_pickup_deferred_context_focus_id()
	var encounter_contract_bias_id := get_recent_run_encounter_contract_bias_id()
	var encounter_director_focus_id := get_recent_run_encounter_director_focus_id()

	if contract_id == preparation_contract_id:
		if not encounter_contract_bias_id.is_empty() and contract_id == encounter_contract_bias_id:
			match encounter_director_focus_id:
				"boss_support":
					return make_contract_preparation_note_payload("营地建议", "上一局 Boss 支援已经变成分段检定，这条路线更适合先补第二拍增援前的走位与清场节奏。", "encounter_boss_support")
				"ranged", "bomber", "pact_storm":
					return make_contract_preparation_note_payload("营地建议", "上一局敌群导演持续把战斗推向远程与爆裂压制，这条路线更适合先补机动和拆火力能力。", "encounter_fireline")
				"skirmisher", "pact_rift":
					return make_contract_preparation_note_payload("营地建议", "上一局敌群导演持续把战斗推向突进切后排，这条路线更适合先补节奏、位移和技能反打。", "encounter_skirmisher")
				"melee", "pact_melee":
					return make_contract_preparation_note_payload("营地建议", "上一局敌群导演持续练前排推进，这条路线更适合先补站场、换血和正面清场。", "encounter_melee")
		if has_recent_run_pickup_survivability_gap():
			return make_contract_preparation_note_payload("营地建议", "上一局补给回稳不足，这条路线更适合先把容错和站场做厚。", "pickup_survivability_gap")
		if has_recent_run_pickup_damage_gap():
			return make_contract_preparation_note_payload("营地建议", "上一局节奏补给没接起来，这条路线更适合把输出窗口滚成持续压制。", "pickup_damage_gap")
		if has_recent_run_pickup_economy_gap():
			return make_contract_preparation_note_payload("营地建议", "上一局资源掉落兑现偏慢，这条路线更适合更早把成长收益转成战力。", "pickup_economy_gap")
		if pickup_deferred_mastery:
			match pickup_deferred_context_focus_id:
				"boss_support":
					return make_contract_preparation_note_payload("营地建议", "上一局已经会把资源留到补援拍点再兑现，这条路线更适合继续放大第二拍清场与走位收益。", "deferred_boss_support")
				"boss_phase":
					return make_contract_preparation_note_payload("营地建议", "上一局已经会把资源留到 Boss 二阶段再兑现，这条路线更适合继续围绕转阶段准备爆发与容错。", "deferred_boss_phase")
				"pact_wave":
					return make_contract_preparation_note_payload("营地建议", "上一局已经会把资源留到高压拍点再兑现，这条路线更适合继续放大契约节点收益。", "deferred_pact_wave")
			return make_contract_preparation_note_payload("营地建议", "上一局已经开始主动留资源窗口，这条路线更适合把治疗、护佑和狂热留给高压拍点再兑现。", "deferred_free")
		if recent_damage_source_tag == "ranged_projectile" or recent_damage_source_tag == "boss_projectile":
			return make_contract_preparation_note_payload("营地建议", "上一局倒在弹幕压制，这条路线更适合先补走位与拉扯空间。", "damage_ranged")
		if recent_damage_source_tag == "bomber_blast" or recent_damage_source_tag == "bomber_shrapnel":
			return make_contract_preparation_note_payload("营地建议", "上一局被爆裂敌群逼崩，这条路线更适合先补机动和脱离爆点能力。", "damage_bomber")
		if recent_damage_source_tag == "skirmisher_contact":
			return make_contract_preparation_note_payload("营地建议", "上一局被突进切后排，这条路线更适合先补节奏与拉扯空间。", "damage_skirmisher")
		if recent_damage_source_tag == "melee_contact" or recent_damage_source_tag == "boss_contact":
			return make_contract_preparation_note_payload("营地建议", "上一局主要崩在正面换血，这条路线更适合先补容错与站场。", "damage_melee")
	if contract_id == preparation_contract_id and contract_id == recent_contract_id:
		return make_contract_preparation_note_payload("营地建议", "延续上一局路线，优先补齐这条契约的毕业遗物。", "repeat_route")
	if contract_id == preparation_contract_id:
		return make_contract_preparation_note_payload("营地建议", "当前职业更适合从这条路线开局，成型更稳定。", "archetype_fit")
	if contract_id == recent_contract_id:
		return make_contract_preparation_note_payload("备选建议", "这条路线和上一局相近，但当前职业不是最优契合。", "recent_route_variant")
	return make_contract_preparation_note_payload("备战方向", "可作为变体路线尝试，但更依赖后续补强。", "variant_route")

static func get_contract_preparation_note_text(contract_id: String, archetype_id: String = "") -> String:
	var payload := get_contract_preparation_note_payload(contract_id, archetype_id)
	var label := str(payload.get("label", ""))
	var reason := str(payload.get("reason", ""))
	if label.is_empty():
		return reason
	if reason.is_empty():
		return label
	return "%s：%s" % [label, reason]

static func get_recommended_blessing_id(archetype_id: String = "", contract_id: String = "") -> String:
	ensure_loaded()
	var resolved_archetype_id := archetype_id
	if not ARCHETYPES.has(resolved_archetype_id):
		resolved_archetype_id = selected_archetype_id
	var resolved_contract_id := contract_id
	if not CONTRACT_DISPLAY_NAMES.has(resolved_contract_id):
		resolved_contract_id = get_preparation_contract_id(resolved_archetype_id)
	var recent_wave := int(recent_run_summary.get("wave", 0))
	var recent_essence := int(recent_run_summary.get("essence_gained", 0))
	var recent_kills := int(recent_run_summary.get("kills", 0))
	var pressure_role := get_recent_run_pressure_role()
	var last_damage_source_tag := get_recent_run_last_damage_source_tag()
	var encounter_blessing_bias_id := get_recent_run_encounter_blessing_bias_id()
	var pickup_deferred_context_focus_id := get_recent_run_pickup_deferred_context_focus_id()
	if (last_damage_source_tag == "boss_projectile" or last_damage_source_tag == "ranged_projectile" or last_damage_source_tag == "bomber_blast" or last_damage_source_tag == "bomber_shrapnel" or last_damage_source_tag == "skirmisher_contact") and get_blessing_level("speed") < BLESSING_MAX_LEVEL:
		return "speed"
	if not encounter_blessing_bias_id.is_empty() and get_blessing_level(encounter_blessing_bias_id) < BLESSING_MAX_LEVEL:
		return encounter_blessing_bias_id
	match pickup_deferred_context_focus_id:
		"boss_support":
			if get_blessing_level("speed") < BLESSING_MAX_LEVEL:
				return "speed"
		"boss_phase", "pact_wave":
			if get_blessing_level("focus") < BLESSING_MAX_LEVEL:
				return "focus"
	if has_recent_run_pickup_damage_gap() and get_blessing_level("focus") < BLESSING_MAX_LEVEL:
		return "focus"
	if has_recent_run_pickup_economy_gap() and get_blessing_level("supply") < BLESSING_MAX_LEVEL:
		return "supply"
	if has_recent_run_pickup_survivability_gap() and get_blessing_level("health") < BLESSING_MAX_LEVEL:
		return "health"
	if has_recent_run_survivability_diagnosis() and get_blessing_level("health") < BLESSING_MAX_LEVEL:
		if (pressure_role == "ranged" or pressure_role == "bomber" or pressure_role == "skirmisher") and get_blessing_level("speed") < BLESSING_MAX_LEVEL:
			return "speed"
		return "health"
	if has_recent_run_economy_diagnosis() and get_blessing_level("supply") < BLESSING_MAX_LEVEL:
		return "supply"
	if has_recent_run_damage_curve_diagnosis() and get_blessing_level("focus") < BLESSING_MAX_LEVEL:
		return "focus"
	if has_recent_run_reroll_dependence_diagnosis() and get_blessing_level("supply") < BLESSING_MAX_LEVEL:
		return "supply"
	if recent_wave > 0 and recent_wave < 5 and get_blessing_level("supply") < BLESSING_MAX_LEVEL:
		return "supply"
	if recent_essence > 0 and recent_essence < 10 and get_blessing_level("supply") < BLESSING_MAX_LEVEL:
		return "supply"
	match resolved_contract_id:
		"blood_pact":
			if get_blessing_level("health") < BLESSING_MAX_LEVEL:
				return "health"
			return "focus"
		"storm_pact":
			if get_blessing_level("speed") < BLESSING_MAX_LEVEL:
				return "speed"
			return "focus"
		"rift_pact":
			if get_blessing_level("focus") < BLESSING_MAX_LEVEL:
				return "focus"
			return "speed"
	if recent_kills > 0 and recent_wave >= 10 and get_blessing_level("focus") < BLESSING_MAX_LEVEL:
		return "focus"
	match resolved_archetype_id:
		"warden":
			return "health"
		"ranger":
			return "speed"
		"arcanist":
			return "focus"
		"tempest":
			return "speed" if get_blessing_level("speed") <= get_blessing_level("focus") else "focus"
		_:
			return "supply"

static func make_blessing_recommendation_payload(reason: String, source: String = "") -> Dictionary:
	return {
		"reason": reason,
		"source": source
	}

static func make_event_bias_payload(reason: String, brief: String, source: String = "") -> Dictionary:
	return {
		"reason": reason,
		"brief": brief,
		"source": source
	}

static func get_blessing_recommendation_payload(blessing_id: String, archetype_id: String = "", contract_id: String = "") -> Dictionary:
	ensure_loaded()
	var resolved_archetype_id := archetype_id
	if not ARCHETYPES.has(resolved_archetype_id):
		resolved_archetype_id = selected_archetype_id
	var resolved_contract_id := contract_id
	if not CONTRACT_DISPLAY_NAMES.has(resolved_contract_id):
		resolved_contract_id = get_preparation_contract_id(resolved_archetype_id)
	var pressure_role := get_recent_run_pressure_role()
	var pressure_boss_id := get_recent_run_pressure_boss_id()
	var last_damage_source_tag := get_recent_run_last_damage_source_tag()
	var last_damage_source_text := get_recent_run_last_damage_source_text()
	var pickup_deferred_mastery := has_recent_run_pickup_deferred_mastery()
	var pickup_deferred_context_focus_id := get_recent_run_pickup_deferred_context_focus_id()
	var encounter_director_focus_id := get_recent_run_encounter_director_focus_id()
	match blessing_id:
		"health":
			if encounter_director_focus_id == "melee" or encounter_director_focus_id == "pact_melee":
				return make_blessing_recommendation_payload("上一局敌群导演持续练厚前排推进，先补生命能更稳地扛住正面换血与前排压力。", "encounter_melee")
			if has_recent_run_pickup_survivability_gap():
				return make_blessing_recommendation_payload("上一局回稳补给太少，先补生命能降低必须依赖治疗球续命的压力。", "pickup_survivability_gap")
			if has_recent_run_survivability_diagnosis():
				if pressure_role == "melee":
					return make_blessing_recommendation_payload("上一局主要被近战换血压垮，先补生命能更稳地顶住正面碰撞。", "diagnosis_survivability_melee")
				return make_blessing_recommendation_payload("上一局血线压力很大，先补生命能更稳地扛过前中期危险波次。", "diagnosis_survivability")
			if resolved_contract_id == "blood_pact":
				return make_blessing_recommendation_payload("上一局若继续走血誓路线，先补生命会更稳，能更从容吃下契约代价。", "contract_blood_pact")
			return make_blessing_recommendation_payload("这次更需要容错，生命祝福能让你更容易熬到核心强化成型。", "generic_survivability")
		"speed":
			if pickup_deferred_context_focus_id == "boss_support":
				return make_blessing_recommendation_payload("上一局已经会把留球拖到补援拍点，先补移速更容易把这些资源稳定带进第二拍援军清场。", "deferred_boss_support")
			if pickup_deferred_mastery and not pressure_boss_id.is_empty():
				return make_blessing_recommendation_payload("上一局已经会把留球窗口拖到关键时点，先补移速更容易把这些资源稳定带进 Boss 波与高压拍点。", "deferred_boss_window")
			if encounter_director_focus_id == "boss_support":
				return make_blessing_recommendation_payload("上一局 Boss 支援会分段补入，先补移速更容易拆掉首批援军并为第二拍补援腾出走位。", "encounter_boss_support")
			if encounter_director_focus_id == "ranged" or encounter_director_focus_id == "bomber" or encounter_director_focus_id == "skirmisher" or encounter_director_focus_id == "pact_storm":
				return make_blessing_recommendation_payload("上一局敌群导演持续把战斗推向远程、爆裂或突进压制，先补移速最容易稳住开场节奏。", "encounter_fireline")
			if last_damage_source_tag == "boss_projectile" or last_damage_source_tag == "ranged_projectile":
				return make_blessing_recommendation_payload("上一局主要倒在%s，先补移速能更稳地穿过弹幕缝隙并拉开火力线。" % last_damage_source_text, "damage_ranged")
			if last_damage_source_tag == "bomber_blast" or last_damage_source_tag == "bomber_shrapnel":
				return make_blessing_recommendation_payload("上一局主要倒在爆裂伤害，先补移速能更快拉出爆点与破片范围。", "damage_bomber")
			if last_damage_source_tag == "skirmisher_contact":
				return make_blessing_recommendation_payload("上一局主要倒在突进贴脸，先补移速能更好地拉开切入距离。", "damage_skirmisher")
			if has_recent_run_survivability_diagnosis() and (pressure_role == "ranged" or pressure_role == "bomber" or pressure_role == "skirmisher"):
				return make_blessing_recommendation_payload("上一局主要倒在%s压力，先补移速能更稳地拉开距离、拆掉高威胁目标。" % get_enemy_role_label(pressure_role), "diagnosis_survivability_fireline")
			if not pressure_boss_id.is_empty():
				return make_blessing_recommendation_payload("上一局崩在%s节点，先补移速能明显提升 Boss 波的走位容错。" % get_boss_display_name(pressure_boss_id), "pressure_boss")
			if resolved_contract_id == "storm_pact":
				return make_blessing_recommendation_payload("风暴路线更依赖走位和拉扯，先补移速能明显降低远程压制风险。", "contract_storm_pact")
			return make_blessing_recommendation_payload("这局更需要机动空间，移速祝福能帮助你更稳地处理弹幕和追击。", "generic_mobility")
		"focus":
			if pickup_deferred_context_focus_id == "boss_phase":
				return make_blessing_recommendation_payload("上一局已经会把留球拖进 Boss 二阶段，先补专注更容易把这类延后回收直接兑现成更大的技能窗口。", "deferred_boss_phase")
			if pickup_deferred_context_focus_id == "pact_wave":
				return make_blessing_recommendation_payload("上一局已经会把留球拖到高压拍点，先补专注更容易把延后回收的充能和狂热滚成整段压场期。", "deferred_pact_wave")
			if pickup_deferred_mastery:
				return make_blessing_recommendation_payload("上一局已经开始主动管理留球时机，先补专注更容易把延后回收的充能与狂热兑现成更大的技能窗口。", "deferred_skill_window")
			if encounter_director_focus_id == "boss_support" and pressure_boss_id == "rift_tyrant":
				return make_blessing_recommendation_payload("上一局裂隙系 Boss 支援会分段补入，先补专注更容易在第二拍援军落地前滚起技能清场。", "encounter_rift_support")
			if encounter_director_focus_id == "pact_rift":
				return make_blessing_recommendation_payload("上一局敌群导演持续练裂隙式切入与节奏反打，先补专注能更快把技能窗口滚成稳定战力。", "encounter_pact_rift")
			if has_recent_run_pickup_damage_gap():
				return make_blessing_recommendation_payload("上一局节奏型补给偏少，先补专注能减少对充能球和狂热球的依赖。", "pickup_damage_gap")
			if has_recent_run_damage_curve_diagnosis():
				return make_blessing_recommendation_payload("上一局中后期火力不够，先补专注能更快进入技能强势期。", "diagnosis_damage_curve")
			if did_recent_run_miss_relic_synergy():
				return make_blessing_recommendation_payload("上一局遗物后续没有接上，先补专注更容易把技能循环类遗物路线重新滚起来。", "relic_synergy_miss")
			if did_recent_run_hit_relic_synergy():
				return make_blessing_recommendation_payload("上一局已经接上遗物后续成长，先补专注能继续放大这条主轴的技能窗口。", "relic_synergy_hit")
			if resolved_contract_id == "rift_pact":
				return make_blessing_recommendation_payload("裂隙路线更依赖技能窗口，先补专注能更快滚起技能循环。", "contract_rift_pact")
			return make_blessing_recommendation_payload("最近构筑更吃技能节奏，专注祝福能更早进入强势输出窗口。", "generic_skill_tempo")
		"supply":
			if has_recent_run_pickup_economy_gap():
				return make_blessing_recommendation_payload("上一局资源掉落兑现偏慢，先补行囊能把每次战场补给更早转成稳定成长。", "pickup_economy_gap")
			if has_recent_run_reroll_dependence_diagnosis():
				return make_blessing_recommendation_payload("上一局太依赖重抽找牌，先补开局资源能减少构筑卡手压力。", "diagnosis_reroll")
			return make_blessing_recommendation_payload("上一局成长节奏偏慢，开局多带精华更容易更早拿到关键强化。", "generic_economy")
		_:
			return make_blessing_recommendation_payload("这项祝福可以作为通用补强。", "generic")

static func get_blessing_recommendation_reason(blessing_id: String, archetype_id: String = "", contract_id: String = "") -> String:
	return str(get_blessing_recommendation_payload(blessing_id, archetype_id, contract_id).get("reason", ""))

static func get_blessing_recommendation_source_id(blessing_id: String, archetype_id: String = "", contract_id: String = "") -> String:
	return str(get_blessing_recommendation_payload(blessing_id, archetype_id, contract_id).get("source", ""))

static func get_blessing_recommendation_source_badge_text(blessing_id: String, archetype_id: String = "", contract_id: String = "") -> String:
	match get_blessing_recommendation_source_id(blessing_id, archetype_id, contract_id):
		"encounter_melee":
			return "来源：正面推进"
		"pickup_survivability_gap":
			return "来源：补给回稳"
		"diagnosis_survivability_melee":
			return "来源：近战换血"
		"diagnosis_survivability":
			return "来源：血线压力"
		"contract_blood_pact":
			return "来源：血誓契合"
		"deferred_boss_support":
			return "来源：补援留球"
		"deferred_boss_window":
			return "来源：Boss 留球"
		"encounter_boss_support":
			return "来源：Boss 补援"
		"encounter_fireline":
			return "来源：火力压制"
		"damage_ranged":
			return "来源：弹幕压制"
		"damage_bomber":
			return "来源：爆裂逼位"
		"damage_skirmisher":
			return "来源：突进压力"
		"diagnosis_survivability_fireline":
			return "来源：走位容错"
		"pressure_boss":
			return "来源：Boss 检定"
		"contract_storm_pact":
			return "来源：风暴契合"
		"generic_mobility":
			return "来源：机动补强"
		"deferred_boss_phase":
			return "来源：转阶段留球"
		"deferred_pact_wave":
			return "来源：高压留球"
		"deferred_skill_window":
			return "来源：后手节奏"
		"encounter_rift_support":
			return "来源：裂隙补援"
		"encounter_pact_rift":
			return "来源：裂隙反打"
		"pickup_damage_gap":
			return "来源：节奏补给"
		"diagnosis_damage_curve":
			return "来源：输出曲线"
		"relic_synergy_miss":
			return "来源：遗物未接上"
		"relic_synergy_hit":
			return "来源：遗物协同"
		"contract_rift_pact":
			return "来源：裂隙契合"
		"generic_skill_tempo":
			return "来源：技能节奏"
		"pickup_economy_gap":
			return "来源：资源兑现"
		"diagnosis_reroll":
			return "来源：重抽依赖"
		"generic_economy":
			return "来源：成长节奏"
		"generic":
			return "来源：通用补强"
		_:
			return ""

static func append_unique_summary_line(lines: Array[String], text: String) -> void:
	var resolved_text := str(text).strip_edges()
	if resolved_text.is_empty() or lines.has(resolved_text):
		return
	lines.append(resolved_text)

static func append_focus_summary_line(lines: Array[String], focus_badge: String, focus_brief: String = "", prefix: String = "资源预案：") -> void:
	if focus_badge.is_empty():
		return
	var focus_line := prefix + focus_badge
	if not focus_brief.is_empty():
		focus_line += " | " + focus_brief
	append_unique_summary_line(lines, focus_line)

static func append_prefixed_summary_line(lines: Array[String], prefix: String, text: String) -> void:
	if text.is_empty():
		return
	append_unique_summary_line(lines, prefix + text)

static func strip_summary_prefix(text: String) -> String:
	var resolved_text := str(text).strip_edges()
	for prefix in ["重点：", "来源：", "资源预案：", "当前状态："]:
		if resolved_text.begins_with(prefix):
			return resolved_text.substr(prefix.length()).strip_edges()
	return resolved_text

static func append_source_and_brief_summary_lines(lines: Array[String], source_badge: String, brief_text: String = "") -> void:
	append_unique_summary_line(lines, source_badge)
	append_unique_summary_line(lines, brief_text)

static func get_blessing_menu_detail_text(blessing_id: String, archetype_id: String = "", contract_id: String = "") -> String:
	ensure_loaded()
	var resolved_archetype_id := archetype_id
	if not ARCHETYPES.has(resolved_archetype_id):
		resolved_archetype_id = selected_archetype_id
	var resolved_contract_id := contract_id
	if not CONTRACT_DISPLAY_NAMES.has(resolved_contract_id):
		resolved_contract_id = get_preparation_contract_id(resolved_archetype_id)
	var lines: Array[String] = []
	var recommended_id := get_recommended_blessing_id(resolved_archetype_id, resolved_contract_id)
	if blessing_id == recommended_id:
		lines.append("营地建议：优先购买")
	else:
		lines.append("营地建议：可作为备选")
	var pickup_focus_badge := get_recent_run_pickup_focus_badge_text()
	var pickup_focus_brief := get_recent_run_pickup_focus_brief_text()
	append_focus_summary_line(lines, pickup_focus_badge, pickup_focus_brief)
	append_source_and_brief_summary_lines(
		lines,
		get_blessing_recommendation_source_badge_text(blessing_id, resolved_archetype_id, resolved_contract_id),
		get_blessing_recommendation_brief_text(blessing_id, resolved_archetype_id, resolved_contract_id)
	)
	if get_blessing_cost(blessing_id) < 0:
		append_prefixed_summary_line(lines, "当前状态：", "已满级")
	elif can_buy_blessing(blessing_id):
		append_prefixed_summary_line(lines, "当前状态：", "永久精华充足，可立即购入")
	else:
		append_prefixed_summary_line(lines, "当前状态：", "永久精华不足，建议先再完成 1 局积累资源")
	return "\n".join(lines)

static func get_recent_run_event_bias_id() -> String:
	ensure_loaded()
	var danger_window_summary := str(recent_run_summary.get("danger_window_summary", ""))
	var last_damage_source_tag := get_recent_run_last_damage_source_tag()
	var pickup_deferred_context_focus_id := get_recent_run_pickup_deferred_context_focus_id()
	if has_recent_run_pickup_survivability_gap():
		return "sanctuary"
	if has_recent_run_pickup_economy_gap():
		return "supply_cache"
	if has_recent_run_pickup_damage_gap():
		return "overclock_forge"
	match pickup_deferred_context_focus_id:
		"boss_phase", "pact_wave":
			return "overclock_forge"
		"boss_support":
			return "sanctuary"
	if has_recent_run_survivability_diagnosis() or not danger_window_summary.is_empty():
		return "sanctuary"
	if has_recent_run_economy_diagnosis() or has_recent_run_reroll_dependence_diagnosis():
		return "supply_cache"
	if has_recent_run_damage_curve_diagnosis():
		return "overclock_forge"
	if last_damage_source_tag == "boss_projectile" or last_damage_source_tag == "ranged_projectile":
		return "sanctuary"
	if last_damage_source_tag == "bomber_blast" or last_damage_source_tag == "bomber_shrapnel" or last_damage_source_tag == "skirmisher_contact":
		return "sanctuary"
	return ""

static func get_recent_run_event_bias_payload(event_id: String = "") -> Dictionary:
	ensure_loaded()
	var resolved_event_id := event_id
	if resolved_event_id.is_empty():
		resolved_event_id = get_recent_run_event_bias_id()
	var pressure_role := get_recent_run_pressure_role()
	var pressure_boss_id := get_recent_run_pressure_boss_id()
	var last_damage_source_tag := get_recent_run_last_damage_source_tag()
	var last_damage_source_text := get_recent_run_last_damage_source_text()
	var encounter_director_focus_id := get_recent_run_encounter_director_focus_id()
	var danger_window_summary := str(recent_run_summary.get("danger_window_summary", ""))
	var boss_warning_text := str(recent_run_summary.get("boss_warning_text", ""))
	var pickup_deferred_mastery := has_recent_run_pickup_deferred_mastery()
	var pickup_deferred_context_focus_id := get_recent_run_pickup_deferred_context_focus_id()
	match resolved_event_id:
		"sanctuary":
			if encounter_director_focus_id == "boss_support":
				return make_event_bias_payload("上一局 Boss 支援已经变成分段检定，先补血线与容错，才能稳住首批援军后的第二拍压力。", "执行：先稳血线，再接第二拍援军", "encounter_boss_support")
			if has_recent_run_pickup_survivability_gap():
				return make_event_bias_payload("上一局危险窗口里几乎没接到治疗或护佑，这次先补血线和护航资源更稳。", "执行：先补容错，稳住血线", "pickup_survivability_gap")
			if last_damage_source_tag == "boss_projectile" and not boss_warning_text.is_empty():
				return make_event_bias_payload("上一局被 Boss 压制技能拖进危险窗口，先补血线与容错，再进下一轮高压波更稳。", "执行：先稳状态，再过高压波", "damage_boss_window")
			if not danger_window_summary.is_empty():
				return make_event_bias_payload("上一局低血线阶段拖得太久，先缩短危险窗口，再去追后续成长收益。", "执行：先稳状态，再过高压波", "danger_window")
			if last_damage_source_tag == "ranged_projectile" or last_damage_source_tag == "bomber_blast" or last_damage_source_tag == "bomber_shrapnel" or last_damage_source_tag == "skirmisher_contact":
				return make_event_bias_payload("上一局主要倒在%s，先稳状态和走位空间，再补成长会更安全。" % last_damage_source_text, "执行：先稳状态，再过高压波", "damage_fireline")
			if has_recent_run_survivability_diagnosis():
				return make_event_bias_payload("上一局整体容错不足，先补回复与护航资源，避免前中期继续被持续压血。", "执行：先补容错，稳住血线", "diagnosis_survivability")
			return make_event_bias_payload("当前更适合先稳血线与容错，把后续事件节点留给更高收益的成长选择。", "执行：先稳状态，再过高压波", "generic_survivability")
		"supply_cache":
			if has_recent_run_pickup_economy_gap():
				return make_event_bias_payload("上一局资源补给兑现偏慢，这次先补精华和重抽弹性，更容易提早成型。", "执行：先补资源和重抽", "pickup_economy_gap")
			if has_recent_run_economy_diagnosis() or has_recent_run_reroll_dependence_diagnosis():
				return make_event_bias_payload("上一局资源和重抽节奏都偏紧，先补资源与免费重抽，避免构筑继续卡手。", "执行：先补资源和重抽", "diagnosis_economy")
			if int(recent_run_summary.get("wave", 0)) > 0 and int(recent_run_summary.get("wave", 0)) < 6:
				return make_event_bias_payload("上一局成型前就掉队，先补开局资源，尽快拿到第一轮核心强化。", "执行：先攒资源，提早成型", "early_falloff")
			return make_event_bias_payload("当前更适合先攒资源与重抽弹性，为后续契约和毕业词条留操作空间。", "执行：先攒资源，提早成型", "generic_economy")
		"overclock_forge":
			if pickup_deferred_context_focus_id == "boss_phase":
				return make_event_bias_payload("上一局已经会把留球拖进 Boss 二阶段，这次先补输出和技能节奏，更容易把转阶段资源直接放大成斩杀窗口。", "执行：先抬火力，准备转阶段爆发", "deferred_boss_phase")
			if pickup_deferred_context_focus_id == "pact_wave":
				return make_event_bias_payload("上一局已经会把留球拖到高压拍点，这次先补输出和技能节奏，更容易把那一拍敌群压成滚雪球起点。", "执行：先抬火力，准备高压波清场", "deferred_pact_wave")
			if pickup_deferred_mastery:
				return make_event_bias_payload("上一局已经会把留球拖到强势窗口，这次先补输出和技能节奏，能把延后回收的狂热与充能放大成更长压场期。", "执行：先抬伤害和技能节奏", "deferred_skill_window")
			if encounter_director_focus_id == "boss_support":
				return make_event_bias_payload("上一局 Boss 支援会分段补入，先补火力和技能节奏，更容易在第二拍援军落地前清掉首批目标。", "执行：先抬伤害和技能节奏", "encounter_boss_support")
			if has_recent_run_pickup_damage_gap():
				return make_event_bias_payload("上一局节奏补给没接起来，这次先直接补输出和技能节奏，减少对场上充能的依赖。", "执行：先抬伤害和技能节奏", "pickup_damage_gap")
			if has_recent_run_damage_curve_diagnosis():
				return make_event_bias_payload("上一局中后期火力曲线偏弱，先抬输出与技能节奏，尽快跨过伤害门槛。", "执行：先抬伤害和技能节奏", "diagnosis_damage_curve")
			if not pressure_boss_id.is_empty():
				return make_event_bias_payload("上一局在%s节点输出不足，先补火力更容易处理下一次检定波。" % get_boss_display_name(pressure_boss_id), "执行：先抬伤害和技能节奏", "pressure_boss")
			if pressure_role == "melee":
				return make_event_bias_payload("上一局近战换血压力偏大，先补清场效率能更快削掉正面敌群。", "执行：先抬伤害和技能节奏", "pressure_melee")
			return make_event_bias_payload("当前更适合先做伤害投资，把接下来的波次尽快滚进强势节奏。", "执行：先抬伤害和技能节奏", "generic_damage")
		_:
			return {}

static func get_recent_run_event_bias_reason_text(event_id: String = "") -> String:
	return str(get_recent_run_event_bias_payload(event_id).get("reason", ""))

static func get_recent_run_event_bias_brief_text(event_id: String = "") -> String:
	return str(get_recent_run_event_bias_payload(event_id).get("brief", ""))

static func get_recent_run_event_bias_source_id(event_id: String = "") -> String:
	return str(get_recent_run_event_bias_payload(event_id).get("source", ""))

static func get_recent_run_event_bias_source_badge_text(event_id: String = "") -> String:
	match get_recent_run_event_bias_source_id(event_id):
		"encounter_boss_support":
			return "来源：Boss 补援"
		"pickup_survivability_gap":
			return "来源：补给回稳"
		"damage_boss_window":
			return "来源：Boss 压制"
		"danger_window":
			return "来源：危险窗口"
		"damage_fireline":
			return "来源：火力压制"
		"diagnosis_survivability":
			return "来源：血线压力"
		"generic_survivability":
			return "来源：通用回稳"
		"pickup_economy_gap":
			return "来源：资源兑现"
		"diagnosis_economy":
			return "来源：重抽依赖"
		"early_falloff":
			return "来源：前期掉队"
		"generic_economy":
			return "来源：成长节奏"
		"deferred_boss_phase":
			return "来源：转阶段留球"
		"deferred_pact_wave":
			return "来源：高压留球"
		"deferred_skill_window":
			return "来源：后手节奏"
		"pickup_damage_gap":
			return "来源：节奏补给"
		"diagnosis_damage_curve":
			return "来源：输出曲线"
		"pressure_boss":
			return "来源：Boss 检定"
		"pressure_melee":
			return "来源：正面推进"
		"generic_damage":
			return "来源：火力投资"
		_:
			return ""

static func get_contract_preparation_reason_text(contract_id: String, archetype_id: String = "") -> String:
	return str(get_contract_preparation_note_payload(contract_id, archetype_id).get("reason", ""))

static func get_contract_preparation_source_id(contract_id: String, archetype_id: String = "") -> String:
	return str(get_contract_preparation_note_payload(contract_id, archetype_id).get("source", ""))

static func get_contract_preparation_source_badge_text(contract_id: String, archetype_id: String = "") -> String:
	match get_contract_preparation_source_id(contract_id, archetype_id):
		"encounter_boss_support":
			return "来源：Boss 补援"
		"encounter_fireline":
			return "来源：火力压制"
		"encounter_skirmisher":
			return "来源：突进切后"
		"encounter_melee":
			return "来源：正面推进"
		"pickup_survivability_gap":
			return "来源：补给回稳"
		"pickup_damage_gap":
			return "来源：节奏补给"
		"pickup_economy_gap":
			return "来源：资源兑现"
		"deferred_boss_support":
			return "来源：补援留球"
		"deferred_boss_phase":
			return "来源：转阶段留球"
		"deferred_pact_wave":
			return "来源：高压留球"
		"deferred_free":
			return "来源：后手留球"
		"damage_ranged":
			return "来源：弹幕压制"
		"damage_bomber":
			return "来源：爆裂逼位"
		"damage_skirmisher":
			return "来源：突进压力"
		"damage_melee":
			return "来源：正面换血"
		"repeat_route":
			return "来源：延续路线"
		"archetype_fit":
			return "来源：职业契合"
		"recent_route_variant":
			return "来源：相近路线"
		"variant_route":
			return "来源：变体路线"
		_:
			return ""

static func get_contract_preparation_brief_text(contract_id: String, archetype_id: String = "") -> String:
	ensure_loaded()
	var resolved_archetype_id := archetype_id
	if not ARCHETYPES.has(resolved_archetype_id):
		resolved_archetype_id = selected_archetype_id
	var preparation_contract_id := get_preparation_contract_id(resolved_archetype_id)
	var recent_contract_id := get_recent_run_contract_id()
	var focus_id := get_recent_run_pickup_deferred_context_focus_id()
	var encounter_focus_id := get_recent_run_encounter_director_focus_id()
	if contract_id == preparation_contract_id:
		match focus_id:
			"boss_phase":
				return "重点：围绕转阶段补容错与爆发"
			"boss_support":
				return "重点：放大第二拍清场与走位收益"
			"pact_wave":
				return "重点：放大契约高压节点收益"
		match encounter_focus_id:
			"ranged", "bomber", "pact_storm":
				return "重点：先补机动与拆火力能力"
			"skirmisher", "pact_rift":
				return "重点：先补节奏、位移和反打"
			"melee", "pact_melee":
				return "重点：先补站场与正面换血"
		return "重点：优先走更稳的成型路线"
	if contract_id == recent_contract_id:
		return "重点：延续上一局成熟路线"
	return "重点：作为变体路线观察"

static func get_blessing_recommendation_brief_text(blessing_id: String, archetype_id: String = "", contract_id: String = "") -> String:
	ensure_loaded()
	var focus_id := get_recent_run_pickup_deferred_context_focus_id()
	var last_damage_source_tag := get_recent_run_last_damage_source_tag()
	match blessing_id:
		"health":
			if focus_id == "boss_support":
				return "重点：先补容错，稳住第二拍援军压力"
			if has_recent_run_pickup_survivability_gap() or has_recent_run_survivability_diagnosis():
				return "重点：先补容错，把血线稳住"
			return "重点：先把站场和正面换血做厚"
		"speed":
			if focus_id == "boss_support":
				return "重点：先补机动，处理第二拍援军"
			if last_damage_source_tag == "ranged_projectile" or last_damage_source_tag == "bomber_blast" or last_damage_source_tag == "bomber_shrapnel" or last_damage_source_tag == "skirmisher_contact":
				return "重点：先补走位，拆火力线"
			return "重点：先补机动，提升走位容错"
		"focus":
			if did_recent_run_miss_relic_synergy():
				return "重点：补技能循环，重新寻找遗物后续"
			if did_recent_run_hit_relic_synergy():
				return "重点：补技能循环，继续放大遗物主轴"
			if focus_id == "boss_phase":
				return "重点：先补专注，放大转阶段爆发"
			if focus_id == "pact_wave":
				return "重点：先补专注，放大高压波技能窗"
			return "重点：先补专注，加快技能循环"
		"supply":
			if has_recent_run_pickup_economy_gap() or has_recent_run_economy_diagnosis() or has_recent_run_reroll_dependence_diagnosis():
				return "重点：先补资源，减少构筑卡手"
			return "重点：先补开局资源，提早成型"
		_:
			return "重点：作为通用补强备用"

static func get_preparation_summary_text(archetype_id: String = "", contract_id: String = "") -> String:
	ensure_loaded()
	var resolved_archetype_id := archetype_id
	if not ARCHETYPES.has(resolved_archetype_id):
		resolved_archetype_id = selected_archetype_id
	var resolved_contract_id := contract_id
	if not CONTRACT_DISPLAY_NAMES.has(resolved_contract_id):
		resolved_contract_id = get_preparation_contract_id(resolved_archetype_id)
	var recommended_blessing_id := get_recommended_blessing_id(resolved_archetype_id, resolved_contract_id)
	var blessing_name := ""
	match recommended_blessing_id:
		"health":
			blessing_name = "坚韧祝福"
		"speed":
			blessing_name = "迅捷祝福"
		"focus":
			blessing_name = "专注祝福"
		"supply":
			blessing_name = "行囊祝福"
		_:
			blessing_name = "当前祝福"
	var lines: Array[String] = []
	lines.append("推荐契约：%s" % get_contract_display_name(resolved_contract_id))
	lines.append("推荐祝福：%s" % blessing_name)
	var pickup_focus_badge := get_recent_run_pickup_focus_badge_text()
	var pickup_focus_brief := get_recent_run_pickup_focus_brief_text()
	append_focus_summary_line(lines, pickup_focus_badge, pickup_focus_brief)
	var pickup_focus_action := get_recent_run_pickup_focus_action_text()
	append_unique_summary_line(lines, pickup_focus_action)
	append_prefixed_summary_line(lines, "遗物复盘：", get_recent_run_relic_preparation_note_text())
	append_prefixed_summary_line(lines, "契约来源：", strip_summary_prefix(get_contract_preparation_source_badge_text(resolved_contract_id, resolved_archetype_id)))
	append_prefixed_summary_line(lines, "契约重点：", strip_summary_prefix(get_contract_preparation_brief_text(resolved_contract_id, resolved_archetype_id)))
	append_prefixed_summary_line(lines, "祝福来源：", strip_summary_prefix(get_blessing_recommendation_source_badge_text(recommended_blessing_id, resolved_archetype_id, resolved_contract_id)))
	append_prefixed_summary_line(lines, "祝福重点：", strip_summary_prefix(get_blessing_recommendation_brief_text(recommended_blessing_id, resolved_archetype_id, resolved_contract_id)))
	return "\n".join(lines)

static func get_preparation_summary_brief_text(archetype_id: String = "", contract_id: String = "") -> String:
	ensure_loaded()
	var resolved_archetype_id := archetype_id
	if not ARCHETYPES.has(resolved_archetype_id):
		resolved_archetype_id = selected_archetype_id
	var resolved_contract_id := contract_id
	if not CONTRACT_DISPLAY_NAMES.has(resolved_contract_id):
		resolved_contract_id = get_preparation_contract_id(resolved_archetype_id)
	var recommended_blessing_id := get_recommended_blessing_id(resolved_archetype_id, resolved_contract_id)
	var blessing_name := ""
	match recommended_blessing_id:
		"health":
			blessing_name = "坚韧祝福"
		"speed":
			blessing_name = "迅捷祝福"
		"focus":
			blessing_name = "专注祝福"
		"supply":
			blessing_name = "行囊祝福"
		_:
			blessing_name = "当前祝福"
	var parts: Array[String] = []
	parts.append("契约：%s" % get_contract_display_name(resolved_contract_id))
	parts.append("祝福：%s" % blessing_name)
	var contract_source := strip_summary_prefix(get_contract_preparation_source_badge_text(resolved_contract_id, resolved_archetype_id))
	if not contract_source.is_empty():
		parts.append("契约来源：%s" % contract_source)
	var blessing_source := strip_summary_prefix(get_blessing_recommendation_source_badge_text(recommended_blessing_id, resolved_archetype_id, resolved_contract_id))
	if not blessing_source.is_empty():
		parts.append("祝福来源：%s" % blessing_source)
	var relic_note := get_recent_run_relic_preparation_note_text()
	if not relic_note.is_empty():
		parts.append("遗物复盘：%s" % relic_note)
	var contract_focus := strip_summary_prefix(get_contract_preparation_brief_text(resolved_contract_id, resolved_archetype_id))
	if not contract_focus.is_empty():
		parts.append("契约重点：%s" % contract_focus)
	var blessing_focus := strip_summary_prefix(get_blessing_recommendation_brief_text(recommended_blessing_id, resolved_archetype_id, resolved_contract_id))
	if not blessing_focus.is_empty():
		parts.append("祝福重点：%s" % blessing_focus)
	return " | ".join(parts)

static func get_recent_run_relic_preparation_note_text() -> String:
	var relic_synergy_summary := get_recent_run_relic_synergy_summary_text()
	if relic_synergy_summary.is_empty():
		return ""
	if did_recent_run_miss_relic_synergy():
		return "%s；下局优先重抽或选祝福来接主轴。" % relic_synergy_summary
	if did_recent_run_hit_relic_synergy():
		return "%s；下局继续围绕这条遗物主轴选强化。" % relic_synergy_summary
	return relic_synergy_summary

static func get_next_goal_text() -> String:
	ensure_loaded()
	if not defeated_bosses.has("storm_oracle"):
		return "击败第 10 波 Boss“风暴先知”，解锁风暴使与风暴预案"
	if not defeated_bosses.has("rift_tyrant"):
		return "击败第 15 波 Boss“裂隙君王”，解锁裂隙观测与高阶遗物图鉴"
	if get_total_contract_uses() <= 0 and best_wave >= 7:
		return "在事件节点签下一次契约，建立你的高风险路线档案"
	if defeated_bosses.size() < BOSS_DISPLAY_NAMES.size():
		return "击败剩余 Boss，补完首领图鉴"
	if discovered_relics.size() < RELIC_DISPLAY_NAMES.size():
		return "继续收集 Boss 遗物，补完遗物图鉴"
	if best_wave < 15:
		return "冲击第 15 波，验证你的完整构筑强度"
	return "尝试突破更高波次，刷新你的试炼纪录"

static func get_archetype_roster_text() -> String:
	ensure_loaded()
	var roster: Array[String] = []
	for archetype_id in ["warden", "ranger", "arcanist", "tempest"]:
		var archetype_data := get_archetype_data(archetype_id)
		var name := str(archetype_data.get("display_name", archetype_id))
		if is_archetype_unlocked(archetype_id):
			roster.append("%s[已解锁]" % name)
		else:
			roster.append("%s[未解锁]" % name)
	return " / ".join(roster)

static func get_archetype_mastery_text() -> String:
	ensure_loaded()
	var summaries: Array[String] = []
	for archetype_id in ["warden", "ranger", "arcanist", "tempest"]:
		var archetype_data := get_archetype_data(archetype_id)
		var display_name := str(archetype_data.get("display_name", archetype_id))
		var short_name: String = display_name.substr(0, mini(display_name.length(), 2))
		var record := get_archetype_record(archetype_id)
		var runs := int(record.get("runs", 0))
		var record_wave := int(record.get("best_wave", 0))
		if runs <= 0:
			summaries.append("%s 未出击" % short_name)
		else:
			summaries.append("%s W%d·%d次" % [short_name, record_wave, runs])
	return " / ".join(summaries)

static func get_primary_archetype_text() -> String:
	ensure_loaded()
	var best_archetype_id := ""
	var best_runs := -1
	var best_wave_record := -1
	for archetype_id in ["warden", "ranger", "arcanist", "tempest"]:
		var record := get_archetype_record(archetype_id)
		var runs := int(record.get("runs", 0))
		var record_wave := int(record.get("best_wave", 0))
		if runs > best_runs or (runs == best_runs and record_wave > best_wave_record):
			best_archetype_id = archetype_id
			best_runs = runs
			best_wave_record = record_wave
	if best_archetype_id.is_empty() or best_runs <= 0:
		return "尚未形成主修职业"
	var archetype_data := get_archetype_data(best_archetype_id)
	return "%s（%d 次 / 最高第 %d 波）" % [
		str(archetype_data.get("display_name", best_archetype_id)),
		best_runs,
		best_wave_record
	]

static func get_archetype_menu_detail_text(archetype_id: String) -> String:
	ensure_loaded()
	var archetype_data := get_archetype_data(archetype_id)
	var lines: Array[String] = []
	lines.append(str(archetype_data.get("summary", "")))
	lines.append("定位：%s" % str(archetype_data.get("role_text", "全能试炼者")))
	lines.append("技能：%s" % str(archetype_data.get("skill_name", "")))
	if is_archetype_unlocked(archetype_id):
		var record := get_archetype_record(archetype_id)
		lines.append("战绩：出击 %d 次 | 最高第 %d 波 | 击杀 %d" % [
			int(record.get("runs", 0)),
			int(record.get("best_wave", 0)),
			int(record.get("kills", 0))
		])
		lines.append("目标：%s" % get_archetype_next_goal_text(archetype_id))
	else:
		lines.append("状态：未解锁")
		lines.append("解锁：%s" % get_archetype_unlock_hint(archetype_id))
	return "\n".join(lines)

static func get_archetype_next_goal_text(archetype_id: String) -> String:
	ensure_loaded()
	if not is_archetype_unlocked(archetype_id):
		return get_archetype_unlock_hint(archetype_id)
	var record := get_archetype_record(archetype_id)
	var runs := int(record.get("runs", 0))
	var record_wave := int(record.get("best_wave", 0))
	if runs <= 0:
		return "完成首次出击，建立这名职业的专属档案"
	if record_wave < 5:
		return "冲过第 5 波，拿到第一轮核心强化"
	if record_wave < 10:
		return "冲击第 10 波 Boss，验证中期构筑强度"
	if record_wave < 15:
		return "冲击第 15 波，完成高压后期验证"
	return "继续刷新更高波次，争取完整毕业构筑"

static func get_archetype_record(archetype_id: String) -> Dictionary:
	ensure_loaded()
	ensure_archetype_records()
	if not archetype_records.has(archetype_id):
		archetype_records[archetype_id] = {
			"runs": 0,
			"kills": 0,
			"best_wave": 0
		}
	return (archetype_records[archetype_id] as Dictionary).duplicate(true)

static func register_archetype_run(archetype_id: String, reached_wave: int, kills: int) -> void:
	ensure_loaded()
	ensure_archetype_records()
	if archetype_id.is_empty() or not ARCHETYPES.has(archetype_id):
		return
	var record := get_archetype_record(archetype_id)
	record["runs"] = int(record.get("runs", 0)) + 1
	record["kills"] = int(record.get("kills", 0)) + max(kills, 0)
	record["best_wave"] = max(int(record.get("best_wave", 0)), reached_wave)
	archetype_records[archetype_id] = record

static func ensure_archetype_records() -> void:
	if typeof(archetype_records) != TYPE_DICTIONARY:
		archetype_records = {}
	for archetype_id in ARCHETYPES.keys():
		if not archetype_records.has(archetype_id):
			archetype_records[archetype_id] = {
				"runs": 0,
				"kills": 0,
				"best_wave": 0
			}

static func get_contract_record(contract_id: String) -> Dictionary:
	ensure_loaded()
	ensure_contract_records()
	if not contract_records.has(contract_id):
		contract_records[contract_id] = {
			"uses": 0,
			"best_wave": 0,
			"boss_clears": 0
		}
	return (contract_records[contract_id] as Dictionary).duplicate(true)

static func register_contract_choice(contract_id: String) -> void:
	ensure_loaded()
	ensure_contract_records()
	if contract_id.is_empty() or not CONTRACT_DISPLAY_NAMES.has(contract_id):
		return
	var record := get_contract_record(contract_id)
	record["uses"] = int(record.get("uses", 0)) + 1
	contract_records[contract_id] = record
	save_state()

static func register_contract_run(run_contract_choice_waves: Dictionary, reached_wave: int, defeated_boss_waves: Array[int]) -> void:
	ensure_loaded()
	ensure_contract_records()
	if typeof(run_contract_choice_waves) != TYPE_DICTIONARY:
		return
	for contract_id in run_contract_choice_waves.keys():
		var resolved_contract_id := str(contract_id)
		if not CONTRACT_DISPLAY_NAMES.has(resolved_contract_id):
			continue
		var record := get_contract_record(resolved_contract_id)
		var choice_wave: int = maxi(int(run_contract_choice_waves[contract_id]), 0)
		record["best_wave"] = max(int(record.get("best_wave", 0)), reached_wave)
		record["boss_clears"] = int(record.get("boss_clears", 0)) + count_contract_boss_clears(choice_wave, reached_wave, defeated_boss_waves)
		contract_records[resolved_contract_id] = record

static func ensure_contract_records() -> void:
	if typeof(contract_records) != TYPE_DICTIONARY:
		contract_records = {}
	for contract_id in CONTRACT_DISPLAY_NAMES.keys():
		if not contract_records.has(contract_id):
			contract_records[contract_id] = {
				"uses": 0,
				"best_wave": 0,
				"boss_clears": 0
			}

static func count_contract_boss_clears(choice_wave: int, reached_wave: int, defeated_boss_waves: Array[int]) -> int:
	var clears := 0
	var seen_waves: Array[int] = []
	for boss_wave in defeated_boss_waves:
		var resolved_wave := int(boss_wave)
		if resolved_wave <= choice_wave or resolved_wave > reached_wave:
			continue
		if seen_waves.has(resolved_wave):
			continue
		seen_waves.append(resolved_wave)
		clears += 1
	return clears

static func get_contract_summary_text() -> String:
	ensure_loaded()
	var summaries: Array[String] = []
	for contract_id in ["blood_pact", "storm_pact", "rift_pact"]:
		var record := get_contract_record(contract_id)
		var short_name := get_contract_display_name(contract_id).replace("契约", "")
		var uses := int(record.get("uses", 0))
		var record_wave := int(record.get("best_wave", 0))
		var boss_clears := int(record.get("boss_clears", 0))
		if uses <= 0:
			summaries.append("%s 未签订" % short_name)
		else:
			summaries.append("%s %d次·W%d·Boss%d" % [short_name, uses, record_wave, boss_clears])
	return " / ".join(summaries)

static func get_primary_contract_text() -> String:
	ensure_loaded()
	var best_contract_id := ""
	var best_uses := -1
	var best_wave_record := -1
	var best_boss_clears := -1
	for contract_id in ["blood_pact", "storm_pact", "rift_pact"]:
		var record := get_contract_record(contract_id)
		var uses := int(record.get("uses", 0))
		var record_wave := int(record.get("best_wave", 0))
		var boss_clears := int(record.get("boss_clears", 0))
		if uses > best_uses:
			best_contract_id = contract_id
			best_uses = uses
			best_wave_record = record_wave
			best_boss_clears = boss_clears
			continue
		if uses == best_uses and record_wave > best_wave_record:
			best_contract_id = contract_id
			best_wave_record = record_wave
			best_boss_clears = boss_clears
			continue
		if uses == best_uses and record_wave == best_wave_record and boss_clears > best_boss_clears:
			best_contract_id = contract_id
			best_boss_clears = boss_clears
	if best_contract_id.is_empty() or best_uses <= 0:
		return "尚未形成稳定契约路线"
	return "%s（%d 次 / 最高第 %d 波 / Boss %d）" % [
		get_contract_display_name(best_contract_id),
		best_uses,
		best_wave_record,
		best_boss_clears
	]

static func get_featured_contract_id() -> String:
	ensure_loaded()
	var best_contract_id := ""
	var best_uses := -1
	var best_wave_record := -1
	var best_boss_clears := -1
	for contract_id in ["blood_pact", "storm_pact", "rift_pact"]:
		var record := get_contract_record(contract_id)
		var uses := int(record.get("uses", 0))
		var record_wave := int(record.get("best_wave", 0))
		var boss_clears := int(record.get("boss_clears", 0))
		if uses > best_uses or (uses == best_uses and record_wave > best_wave_record) or (uses == best_uses and record_wave == best_wave_record and boss_clears > best_boss_clears):
			best_contract_id = contract_id
			best_uses = uses
			best_wave_record = record_wave
			best_boss_clears = boss_clears
	if best_contract_id.is_empty() or best_uses <= 0:
		return get_recommended_contract_id_for_archetype(selected_archetype_id)
	return best_contract_id

static func get_total_contract_uses() -> int:
	ensure_loaded()
	var total_uses := 0
	for contract_id in CONTRACT_DISPLAY_NAMES.keys():
		var record := get_contract_record(contract_id)
		total_uses += int(record.get("uses", 0))
	return total_uses

static func get_boss_roster_text() -> String:
	ensure_loaded()
	var roster: Array[String] = []
	for boss_id in ["juggernaut", "storm_oracle", "rift_tyrant"]:
		var boss_name := get_boss_display_name(boss_id)
		if defeated_bosses.has(boss_id):
			roster.append("%s[已击败]" % boss_name)
		else:
			roster.append("%s[未击败]" % boss_name)
	return " / ".join(roster)

static func get_milestone_summary_text() -> String:
	ensure_loaded()
	var milestones: Array[String] = []
	milestones.append("%s[%s]" % [
		str(MILESTONE_DISPLAY_NAMES["storm_mastery"]),
		"已解锁" if storm_mastery_unlocked else "未解锁"
	])
	milestones.append("%s[%s]" % [
		str(MILESTONE_DISPLAY_NAMES["rift_attunement"]),
		"已解锁" if rift_attunement_unlocked else "未解锁"
	])
	return " / ".join(milestones)

static func get_meta_bonus_text() -> String:
	ensure_loaded()
	var bonuses: Array[String] = []
	if storm_mastery_unlocked:
		bonuses.append("每局首次强化免费重抽 1 次")
	if rift_attunement_unlocked:
		bonuses.append("每次 Boss 奖励额外获得 1 次免费重抽")
	if bonuses.is_empty():
		return "暂无特殊里程碑加成"
	return " / ".join(bonuses)

static func format_seconds(total_seconds: int) -> String:
	var safe_total: int = maxi(total_seconds, 0)
	var minutes: int = safe_total / 60
	var seconds: int = safe_total % 60
	return "%02d:%02d" % [minutes, seconds]

static func bank_essence(amount: int) -> void:
	ensure_loaded()
	if amount <= 0:
		return
	meta_essence += amount
	save_state()

static func get_blessing_level(blessing_id: String) -> int:
	ensure_loaded()
	match blessing_id:
		"health":
			return blessing_health_level
		"speed":
			return blessing_speed_level
		"focus":
			return blessing_focus_level
		"supply":
			return blessing_supply_level
		_:
			return 0

static func get_blessing_cost(blessing_id: String) -> int:
	ensure_loaded()
	var level := get_blessing_level(blessing_id)
	var costs: Array = BLESSING_COSTS.get(blessing_id, [])
	if level < 0 or level >= costs.size():
		return -1
	return int(costs[level])

static func can_buy_blessing(blessing_id: String) -> bool:
	ensure_loaded()
	var cost := get_blessing_cost(blessing_id)
	return cost > 0 and meta_essence >= cost

static func buy_blessing(blessing_id: String) -> bool:
	ensure_loaded()
	var cost := get_blessing_cost(blessing_id)
	if cost <= 0 or meta_essence < cost:
		return false
	meta_essence -= cost
	match blessing_id:
		"health":
			blessing_health_level += 1
		"speed":
			blessing_speed_level += 1
		"focus":
			blessing_focus_level += 1
		"supply":
			blessing_supply_level += 1
		_:
			return false
	save_state()
	return true

static func ensure_loaded() -> void:
	if is_loaded:
		return
	load_state()

static func load_state() -> void:
	is_loaded = true
	var data := read_save_data(SAVE_PATH)
	save_recovered_from_backup = false
	if data.is_empty():
		data = read_save_data(SAVE_BACKUP_PATH)
		save_recovered_from_backup = not data.is_empty()
	if data.is_empty():
		return
	loaded_save_version = max(int(data.get("save_version", 0)), 0)
	selected_archetype_id = str(data.get("selected_archetype_id", selected_archetype_id))
	meta_essence = max(int(data.get("meta_essence", meta_essence)), 0)
	blessing_health_level = clamp(int(data.get("blessing_health_level", blessing_health_level)), 0, BLESSING_MAX_LEVEL)
	blessing_speed_level = clamp(int(data.get("blessing_speed_level", blessing_speed_level)), 0, BLESSING_MAX_LEVEL)
	blessing_focus_level = clamp(int(data.get("blessing_focus_level", blessing_focus_level)), 0, BLESSING_MAX_LEVEL)
	blessing_supply_level = clamp(int(data.get("blessing_supply_level", blessing_supply_level)), 0, BLESSING_MAX_LEVEL)
	total_runs = max(int(data.get("total_runs", total_runs)), 0)
	total_kills = max(int(data.get("total_kills", total_kills)), 0)
	best_wave = max(int(data.get("best_wave", best_wave)), 1)
	best_time_seconds = max(int(data.get("best_time_seconds", best_time_seconds)), 0)
	storm_mastery_unlocked = bool(data.get("storm_mastery_unlocked", storm_mastery_unlocked))
	rift_attunement_unlocked = bool(data.get("rift_attunement_unlocked", rift_attunement_unlocked))
	apply_loaded_settings(data.get("settings", {}), loaded_save_version)
	recent_run_summary.clear()
	archetype_records.clear()
	contract_records.clear()
	var loaded_archetype_records = data.get("archetype_records", {})
	if typeof(loaded_archetype_records) == TYPE_DICTIONARY:
		for archetype_id in loaded_archetype_records.keys():
			var resolved_archetype_id := str(archetype_id)
			if not ARCHETYPES.has(resolved_archetype_id):
				continue
			var raw_record = loaded_archetype_records[archetype_id]
			if typeof(raw_record) != TYPE_DICTIONARY:
				continue
			archetype_records[resolved_archetype_id] = {
				"runs": max(int(raw_record.get("runs", 0)), 0),
				"kills": max(int(raw_record.get("kills", 0)), 0),
				"best_wave": max(int(raw_record.get("best_wave", 0)), 0)
			}
	ensure_archetype_records()
	var loaded_contract_records = data.get("contract_records", {})
	if typeof(loaded_contract_records) == TYPE_DICTIONARY:
		for contract_id in loaded_contract_records.keys():
			var resolved_contract_id := str(contract_id)
			if not CONTRACT_DISPLAY_NAMES.has(resolved_contract_id):
				continue
			var raw_contract_record = loaded_contract_records[contract_id]
			if typeof(raw_contract_record) != TYPE_DICTIONARY:
				continue
			contract_records[resolved_contract_id] = {
				"uses": max(int(raw_contract_record.get("uses", 0)), 0),
				"best_wave": max(int(raw_contract_record.get("best_wave", 0)), 0),
				"boss_clears": max(int(raw_contract_record.get("boss_clears", 0)), 0)
			}
	ensure_contract_records()
	unlocked_archetypes = build_default_unlocked_archetypes()
	var loaded_unlocks = data.get("unlocked_archetypes", [])
	if typeof(loaded_unlocks) == TYPE_ARRAY:
		for archetype_id in loaded_unlocks:
			var resolved_id := str(archetype_id)
			if ARCHETYPES.has(resolved_id) and not unlocked_archetypes.has(resolved_id):
				unlocked_archetypes.append(resolved_id)
	if ARCHETYPES.has(selected_archetype_id) and not unlocked_archetypes.has(selected_archetype_id):
		unlocked_archetypes.append(selected_archetype_id)
	defeated_bosses.clear()
	var loaded_bosses = data.get("defeated_bosses", [])
	if typeof(loaded_bosses) == TYPE_ARRAY:
		for boss_id in loaded_bosses:
			var resolved_boss_id := str(boss_id)
			if not resolved_boss_id.is_empty() and not defeated_bosses.has(resolved_boss_id):
				defeated_bosses.append(resolved_boss_id)
	discovered_relics.clear()
	var loaded_relics = data.get("discovered_relics", [])
	if typeof(loaded_relics) == TYPE_ARRAY:
		for relic_id in loaded_relics:
			var resolved_relic_id := str(relic_id)
			if not resolved_relic_id.is_empty() and not discovered_relics.has(resolved_relic_id):
				discovered_relics.append(resolved_relic_id)
	var loaded_recent_run = data.get("recent_run_summary", {})
	if typeof(loaded_recent_run) == TYPE_DICTIONARY:
		recent_run_summary = {
			"archetype_id": str(loaded_recent_run.get("archetype_id", "")),
			"archetype_name": str(loaded_recent_run.get("archetype_name", "")),
			"build_name": str(loaded_recent_run.get("build_name", "")),
			"primary_contract_id": str(loaded_recent_run.get("primary_contract_id", "")),
			"wave": max(int(loaded_recent_run.get("wave", 0)), 0),
			"kills": max(int(loaded_recent_run.get("kills", 0)), 0),
			"duration_seconds": max(int(loaded_recent_run.get("duration_seconds", 0)), 0),
			"essence_gained": max(int(loaded_recent_run.get("essence_gained", 0)), 0),
			"contract_timeline": str(loaded_recent_run.get("contract_timeline", "")),
			"boss_summary": str(loaded_recent_run.get("boss_summary", "")),
			"route_summary": str(loaded_recent_run.get("route_summary", "")),
			"core_relics": str(loaded_recent_run.get("core_relics", "")),
			"key_upgrades": str(loaded_recent_run.get("key_upgrades", "")),
			"relic_synergy_summary": str(loaded_recent_run.get("relic_synergy_summary", "")),
			"relic_validation_summary": str(loaded_recent_run.get("relic_validation_summary", "")),
			"decision_chain_summary": str(loaded_recent_run.get("decision_chain_summary", "")),
			"diagnosis_tags": str(loaded_recent_run.get("diagnosis_tags", "")),
			"pickup_diagnosis_tags": str(loaded_recent_run.get("pickup_diagnosis_tags", "")),
			"run_diagnosis": str(loaded_recent_run.get("run_diagnosis", "")),
			"threat_summary": str(loaded_recent_run.get("threat_summary", "")),
			"encounter_director_summary": str(loaded_recent_run.get("encounter_director_summary", "")),
			"encounter_director_focus_id": str(loaded_recent_run.get("encounter_director_focus_id", "")),
			"pressure_role": str(loaded_recent_run.get("pressure_role", "")),
			"pressure_boss_id": str(loaded_recent_run.get("pressure_boss_id", "")),
			"pressure_boss_phase": str(loaded_recent_run.get("pressure_boss_phase", "")),
			"pressure_wave_type": str(loaded_recent_run.get("pressure_wave_type", "")),
			"damage_chain_summary": str(loaded_recent_run.get("damage_chain_summary", "")),
			"last_damage_source_tag": str(loaded_recent_run.get("last_damage_source_tag", "")),
			"last_damage_source_text": str(loaded_recent_run.get("last_damage_source_text", "")),
			"danger_window_summary": str(loaded_recent_run.get("danger_window_summary", "")),
			"danger_window_seconds": float(loaded_recent_run.get("danger_window_seconds", 0.0)),
			"boss_warning_text": str(loaded_recent_run.get("boss_warning_text", "")),
			"pickup_summary": str(loaded_recent_run.get("pickup_summary", "")),
			"pickup_diagnosis": str(loaded_recent_run.get("pickup_diagnosis", "")),
			"pickup_deferred_summary": str(loaded_recent_run.get("pickup_deferred_summary", "")),
			"pickup_deferred_context_summary": str(loaded_recent_run.get("pickup_deferred_context_summary", "")),
			"pickup_deferred_context_focus_id": str(loaded_recent_run.get("pickup_deferred_context_focus_id", "")),
			"record_summary": str(loaded_recent_run.get("record_summary", "")),
			"next_goal": str(loaded_recent_run.get("next_goal", ""))
		}
	if defeated_bosses.has("storm_oracle"):
		storm_mastery_unlocked = true
	if defeated_bosses.has("rift_tyrant"):
		rift_attunement_unlocked = true
	if not ARCHETYPES.has(selected_archetype_id) or not unlocked_archetypes.has(selected_archetype_id):
		selected_archetype_id = get_default_archetype_id()

static func apply_loaded_settings(loaded_settings, save_version: int) -> void:
	if typeof(loaded_settings) != TYPE_DICTIONARY:
		return
	settings["detailed_control_hints_enabled"] = bool(loaded_settings.get("detailed_control_hints_enabled", settings.get("detailed_control_hints_enabled", true)))
	settings["large_touch_controls_enabled"] = bool(loaded_settings.get("large_touch_controls_enabled", settings.get("large_touch_controls_enabled", false)))
	settings["touch_controls_visible_enabled"] = bool(loaded_settings.get("touch_controls_visible_enabled", settings.get("touch_controls_visible_enabled", true)))
	var fallback_touch_mode := "show" if bool(settings.get("touch_controls_visible_enabled", true)) else "hide"
	if save_version >= 2:
		fallback_touch_mode = "auto"
	var touch_mode := str(loaded_settings.get("touch_controls_mode", fallback_touch_mode))
	if not ["auto", "show", "hide"].has(touch_mode):
		touch_mode = "auto"
	settings["touch_controls_mode"] = touch_mode
	settings["touch_controls_visible_enabled"] = touch_mode != "hide"
	settings["master_volume_percent"] = clamp(int(loaded_settings.get("master_volume_percent", settings.get("master_volume_percent", 100))), 0, 100)

static func read_save_data(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var raw_text := file.get_as_text()
	if raw_text.is_empty():
		return {}
	var parsed = JSON.parse_string(raw_text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed as Dictionary

static func backup_current_save() -> void:
	var data := read_save_data(SAVE_PATH)
	if data.is_empty():
		return
	var source_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if source_file == null:
		return
	var backup_file := FileAccess.open(SAVE_BACKUP_PATH, FileAccess.WRITE)
	if backup_file == null:
		return
	backup_file.store_string(source_file.get_as_text())

static func get_save_recovery_message() -> String:
	ensure_loaded()
	if save_recovered_from_backup:
		return "存档提示：主存档异常，已从备份恢复。"
	return ""

static func get_save_diagnostics_text() -> String:
	ensure_loaded()
	var source_text := "备份恢复" if save_recovered_from_backup else "主存档"
	var loaded_version_text := "无" if loaded_save_version <= 0 else "v%d" % loaded_save_version
	return "存档：%s  |  读取版本：%s  |  当前版本：v%d" % [source_text, loaded_version_text, SAVE_VERSION]

static func save_state() -> void:
	backup_current_save()
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return
	var payload := {
		"save_version": SAVE_VERSION,
		"selected_archetype_id": selected_archetype_id,
		"meta_essence": meta_essence,
		"blessing_health_level": blessing_health_level,
		"blessing_speed_level": blessing_speed_level,
		"blessing_focus_level": blessing_focus_level,
		"blessing_supply_level": blessing_supply_level,
		"unlocked_archetypes": unlocked_archetypes,
		"total_runs": total_runs,
		"total_kills": total_kills,
		"best_wave": best_wave,
		"best_time_seconds": best_time_seconds,
		"archetype_records": archetype_records,
		"contract_records": contract_records,
		"storm_mastery_unlocked": storm_mastery_unlocked,
		"rift_attunement_unlocked": rift_attunement_unlocked,
		"defeated_bosses": defeated_bosses,
		"discovered_relics": discovered_relics,
		"recent_run_summary": recent_run_summary,
		"settings": settings
	}
	file.store_string(JSON.stringify(payload))

static func reset_progress(save_after_reset: bool = true) -> void:
	selected_archetype_id = "warden"
	meta_essence = 0
	blessing_health_level = 0
	blessing_speed_level = 0
	blessing_focus_level = 0
	blessing_supply_level = 0
	unlocked_archetypes = build_default_unlocked_archetypes()
	total_runs = 0
	total_kills = 0
	best_wave = 1
	best_time_seconds = 0
	archetype_records.clear()
	contract_records.clear()
	ensure_archetype_records()
	ensure_contract_records()
	storm_mastery_unlocked = false
	rift_attunement_unlocked = false
	defeated_bosses.clear()
	discovered_relics.clear()
	recent_run_summary.clear()
	settings = {
		"detailed_control_hints_enabled": true,
		"large_touch_controls_enabled": false,
		"touch_controls_visible_enabled": true,
		"touch_controls_mode": "auto",
		"master_volume_percent": 100
	}
	is_loaded = true
	if save_after_reset:
		save_state()
