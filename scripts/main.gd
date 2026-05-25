extends Node2D

const ENEMY_SCENE := preload("res://scenes/enemy/Enemy.tscn")
const MENU_SCENE_PATH := "res://scenes/menu/Menu.tscn"
const PLAYER_AVATAR_TEXTURE := preload("res://assets/art/icon.svg")
const VIRTUAL_JOYSTICK_SCRIPT := preload("res://scripts/virtual_joystick.gd")
const GAME_HINT_TEXT := "WASD 移动，鼠标左键射击，空格/技能键释放技能，Esc 暂停"
const ROUTE_THEME_COLORS := {
	"blood_pact": Color(1.0, 0.564706, 0.458824, 1.0),
	"storm_pact": Color(0.505882, 0.87451, 1.0, 1.0),
	"rift_pact": Color(0.788235, 0.568627, 1.0, 1.0)
}
const ROUTE_THEME_SOFT_COLORS := {
	"blood_pact": Color(1.0, 0.933333, 0.905882, 1.0),
	"storm_pact": Color(0.921569, 0.976471, 1.0, 1.0),
	"rift_pact": Color(0.956863, 0.929412, 1.0, 1.0)
}
const ROUTE_BADGES := {
	"blood_pact": "【血誓】",
	"storm_pact": "【风暴】",
	"rift_pact": "【裂隙】"
}
const BOSS_ROUTE_REWARD_MAP := {
	"juggernaut": ["phoenix_feather", "titan_core"],
	"storm_oracle": ["tempo_reactor", "echo_prism", "mirror_sigil"],
	"rift_tyrant": ["rift_heart", "mirror_sigil", "echo_prism"]
}
const RELIC_FAMILY_LABELS := {
	"phoenix_feather": "复苏",
	"titan_core": "巨像",
	"tempo_reactor": "时律",
	"echo_prism": "回响",
	"mirror_sigil": "镜纹",
	"rift_heart": "裂隙"
}
const WAVE_TIMER_MODE_IDLE := "idle"
const WAVE_TIMER_MODE_WAVE_END := "wave_end"
const WAVE_TIMER_MODE_SPAWN_BATCH := "spawn_batch"
const WAVE_END_DELAY := 1.0
const SPAWN_CONTEXT_WAVE := "wave"
const SPAWN_CONTEXT_BOSS_SUPPORT := "boss_support"

@onready var player: CharacterBody2D = $Player
@onready var spawn_points: Node2D = $SpawnPoints
@onready var wave_timer: Timer = $WaveTimer
@onready var health_label: Label = $UI/HealthLabel
@onready var hint_label: Label = $UI/HintLabel
@onready var threat_panel: Panel = $UI/ThreatPanel
@onready var threat_title_label: Label = $UI/ThreatPanel/ThreatTitle
@onready var threat_label: Label = $UI/ThreatPanel/ThreatLabel
@onready var wave_label: Label = $UI/WaveLabel
@onready var kill_label: Label = $UI/KillLabel
@onready var time_label: Label = $UI/TimeLabel
@onready var essence_label: Label = $UI/EssenceLabel
@onready var class_label: Label = $UI/ClassLabel
@onready var route_label: Label = $UI/RouteLabel
@onready var skill_label: Label = $UI/SkillLabel
@onready var combat_state_label: Label = $UI/CombatStateLabel
@onready var build_label: Label = $UI/BuildLabel
@onready var relic_label: Label = $UI/RelicLabel
@onready var relic_status_label: Label = $UI/RelicStatusLabel
@onready var relic_slot_phoenix: Label = $UI/RelicSlots/PhoenixRelic
@onready var relic_slot_titan: Label = $UI/RelicSlots/TitanRelic
@onready var relic_slot_tempo: Label = $UI/RelicSlots/TempoRelic
@onready var relic_slot_echo: Label = $UI/RelicSlots/EchoRelic
@onready var relic_slot_mirror: Label = $UI/RelicSlots/MirrorRelic
@onready var relic_slot_rift: Label = $UI/RelicSlots/RiftRelic
@onready var boss_panel: Panel = $UI/BossPanel
@onready var boss_name_label: Label = $UI/BossPanel/BossName
@onready var boss_phase_label: Label = $UI/BossPanel/BossPhase
@onready var boss_health_bar: ProgressBar = $UI/BossPanel/BossHealthBar
@onready var game_over_label: Label = $UI/GameOverLabel
@onready var game_over_stats: Label = $UI/GameOverStats
@onready var restart_button: Button = $UI/RestartButton
@onready var menu_button: Button = $UI/MenuButton
@onready var pause_panel = $UI/PausePanel
@onready var pause_title_label: Label = $UI/PausePanel/PauseTitle
@onready var pause_hint_label: Label = $UI/PausePanel/PauseHint
@onready var pause_settings_label: Label = $UI/PausePanel/PauseSettingsLabel
@onready var resume_button: Button = $UI/PausePanel/ResumeButton
@onready var pause_hint_mode_button: Button = $UI/PausePanel/PauseHintModeButton
@onready var pause_touch_size_button: Button = $UI/PausePanel/PauseTouchSizeButton
@onready var pause_touch_visibility_button: Button = $UI/PausePanel/PauseTouchVisibilityButton
@onready var pause_volume_button: Button = $UI/PausePanel/PauseVolumeButton
@onready var pause_danger_label: Label = $UI/PausePanel/PauseDangerLabel
@onready var pause_restart_button: Button = $UI/PausePanel/PauseRestartButton
@onready var pause_menu_button: Button = $UI/PausePanel/PauseMenuButton
@onready var event_panel: Panel = $UI/EventPanel
@onready var event_title_label: Label = $UI/EventPanel/EventTitle
@onready var event_info_label: Label = $UI/EventPanel/EventInfo
@onready var event_highlight_label: Label = $UI/EventPanel/EventHighlight
@onready var event_option_a_button: Button = $UI/EventPanel/EventOptionA
@onready var event_option_b_button: Button = $UI/EventPanel/EventOptionB
@onready var event_option_c_button: Button = $UI/EventPanel/EventOptionC
@onready var upgrade_panel: Panel = $UI/UpgradePanel
@onready var upgrade_title_label: Label = $UI/UpgradePanel/UpgradeTitle
@onready var upgrade_info_label: Label = $UI/UpgradePanel/UpgradeInfo
@onready var upgrade_health_button: Button = $UI/UpgradePanel/UpgradeHealth
@onready var upgrade_speed_button: Button = $UI/UpgradePanel/UpgradeSpeed
@onready var upgrade_fire_rate_button: Button = $UI/UpgradePanel/UpgradeFireRate
@onready var upgrade_highlight_label: Label = $UI/UpgradePanel/UpgradeHighlight
@onready var reroll_button: Button = $UI/UpgradePanel/RerollButton
@onready var reroll_info_label: Label = $UI/UpgradePanel/RerollInfo

var hud_status_title_label: Label
var hud_status_avatar_label: Label
var hud_status_health_bar: ProgressBar
var hud_status_skill_bar: ProgressBar
var is_game_over: bool = false
var is_waiting_for_next_wave: bool = false
var is_choosing_upgrade: bool = false
var is_choosing_event: bool = false
var is_paused_game: bool = false
var current_wave: int = 1
var kill_count: int = 0
var elapsed_time: float = 0.0
var essence_count: int = 0
var reroll_cost: int = 3
var current_upgrade_choices: Array[String] = []
var active_boss: Node = null
var pending_boss_reward: bool = false
var pending_boss_reward_role: String = ""
var pause_menu_exit_confirm_pending: bool = false
var pause_restart_confirm_pending: bool = false
var detailed_control_hints_enabled: bool = true
var large_touch_controls_enabled: bool = false
var touch_controls_visible_enabled: bool = true
var touch_controls_mode: String = "auto"
var master_volume_percent: int = 100
var relic_followup_guarantee_relic_id: String = ""
var latest_unlock_message: String = ""
var run_record_messages: Array[String] = []
var run_selected_upgrades: Array[String] = []
var run_selected_upgrade_counts: Dictionary = {}
var run_selected_relics: Array[String] = []
var run_route_aligned_relics: Array[String] = []
var run_relic_synergy_hit_count: int = 0
var run_relic_synergy_guarantee_count: int = 0
var run_relic_synergy_miss_count: int = 0
var last_relic_synergy_miss_key: String = ""
var run_event_correction_hit_count: int = 0
var run_event_correction_miss_count: int = 0
var last_event_correction_miss_key: String = ""
var run_boss_prep_hit_count: int = 0
var run_boss_prep_miss_count: int = 0
var last_boss_prep_miss_key: String = ""
var run_projectile_followup_hit_count: int = 0
var run_projectile_followup_miss_count: int = 0
var last_projectile_followup_miss_key: String = ""
var run_damage_taken_total: int = 0
var run_healing_received_total: int = 0
var run_critical_health_events: int = 0
var wave_started_at_time: float = 0.0
var wave_started_damage_total: int = 0
var run_pickup_counts := {
	"essence": 0,
	"healing": 0,
	"skill": 0,
	"ward": 0,
	"frenzy": 0
}
var run_pickup_deferred_counts := {
	"healing": 0,
	"skill": 0,
	"ward": 0,
	"frenzy": 0
}
var run_pickup_deferred_context_counts := {
	"boss_phase": 0,
	"boss_support": 0,
	"pact_wave": 0,
	"free": 0
}
var run_paid_rerolls_used: int = 0
var run_free_rerolls_used: int = 0
var run_low_health_time_seconds: float = 0.0
var run_min_health_ratio: float = 1.0
var run_last_health_value: int = -1
var run_last_max_health_value: int = -1
var early_kill_chain_count: int = 0
var early_kill_chain_last_msec: int = 0
var early_kill_chain_last_notice_count: int = 0
var recent_damage_events: Array[Dictionary] = []
var last_damage_source_hint_at: float = -10.0
var last_damage_source_hint_tag: String = ""
var current_danger_window_started_at: float = -1.0
var recent_boss_warning_text: String = ""
var threat_preview_override_text: String = ""
var threat_preview_override_title: String = "战场压力"
var threat_preview_override_started_at: float = -1.0
var threat_preview_override_duration: float = 0.0
var pact_resource_cue_wave: int = -1
var boss_support_resource_cue_wave: int = -1
var first_event_supply_granted: bool = false
var free_rerolls_remaining: int = 0
var starting_essence_from_blessing: int = 0
var starting_meta_blessing_notice_shown: bool = false
var current_upgrade_recommendations: Dictionary = {}
var current_event_choices: Array[String] = []
var triggered_event_waves: Array[int] = []
var run_contract_choice_waves: Dictionary = {}
var recent_event_choice_id: String = ""
var recent_event_choice_wave: int = -1
var recent_event_check_completed_waves: Array[int] = []
var recent_event_check_correction_id: String = ""
var hovered_event_id: String = ""
var hovered_upgrade_id: String = ""
var defeated_boss_waves: Array[int] = []
var last_boss_phase_text: String = ""
var pact_empowered_wave: int = -1
var pact_bonus_elites: int = 0
var pact_bonus_enemies: int = 0
var pact_essence_bonus_percent: float = 0.0
var pact_enemy_focus: String = ""
var pact_reward_bias: String = ""
var pending_wave_spawn_roles: Array[String] = []
var pending_wave_spawn_elites: Array[bool] = []
var pending_wave_spawn_total: int = 0
var pending_wave_spawned_count: int = 0
var wave_timer_mode: String = WAVE_TIMER_MODE_IDLE
var pending_wave_spawn_context: String = ""
var pending_wave_spawn_point_offset: int = 0
var last_elite_spawn_notice_wave: int = -1
var hud_root: Control = null
var hud_left_panel: PanelContainer = null
var hud_right_panel: PanelContainer = null
var hud_bottom_panel: PanelContainer = null
var hud_bottom_margin: MarginContainer = null
var hud_info_toggle_button: Button = null
var hud_detail_summary_label: Label = null
var hud_virtual_joystick: Control = null
var hud_touch_action_host: VBoxContainer = null
var hud_attack_button: Button = null
var hud_skill_button: Button = null
var hud_overlay_layer: Control = null
var pause_backdrop: ColorRect = null
var choice_backdrop: ColorRect = null
var hud_wave_host: Control = null
var hud_boss_host: Control = null
var game_over_backdrop: ColorRect = null
var game_over_panel: PanelContainer = null
var game_over_meta_label: Label = null
var game_over_action_hint_label: Label = null
var hud_info_panel_open: bool = false

const EVENT_POOL := {
	"sanctuary": {
		"title": "战地医站",
		"description": "最大生命 +1，回复 2 点生命，并获得短暂护佑。"
	},
	"supply_cache": {
		"title": "补给黑箱",
		"description": "获得 8 点战场精华，并追加 1 次免费重抽。"
	},
	"overclock_forge": {
		"title": "过载锻台",
		"description": "子弹伤害 +1，技能威力 +1，技能冷却 -0.6 秒。"
	},
	"blood_pact": {
		"title": "血誓契约",
		"description": "高风险契约：失去 2 点当前生命。下一波追加近战敌群与精英，并提高精华收益与巨像系遗物倾向。"
	},
	"storm_pact": {
		"title": "风暴契约",
		"description": "高风险契约：失去 2 点当前生命。下一波更偏向远程压制，并提高精华收益与风暴系遗物倾向。"
	},
	"rift_pact": {
		"title": "裂隙契约",
		"description": "高风险契约：失去 2 点当前生命。下一波转向高机动裂隙敌群，并提高精华收益与裂隙系遗物倾向。"
	}
}

const EVENT_BUTTON_DESCRIPTIONS := {
	"sanctuary": "生命上限+1，回复2，并获得护佑。",
	"supply_cache": "+8 精华，+1 次免费重抽。",
	"overclock_forge": "伤害+1，技能威力+1，冷却-0.6 秒。",
	"blood_pact": "失去 2 点生命；下波近战与精英更多，巨像遗物牵引提升。",
	"storm_pact": "失去 2 点生命；下波远程压制更强，风暴遗物牵引提升。",
	"rift_pact": "失去 2 点生命；下波裂隙敌群更活跃，裂隙遗物牵引提升。"
}

func build_string_array(values: Array) -> Array[String]:
	var result: Array[String] = []
	for value in values:
		result.append(str(value))
	return result

const UPGRADE_POOL := {
	"health": {
		"title": "紧急包扎",
		"description": "最大生命 +1，并回复 1 点生命。",
		"rarity": "common"
	},
	"speed": {
		"title": "轻装上阵",
		"description": "移动速度 +30，走位更从容。",
		"rarity": "common"
	},
	"fire_rate": {
		"title": "快速射击",
		"description": "基础射击间隔缩短。",
		"rarity": "common"
	},
	"bullet_damage": {
		"title": "穿透弹头",
		"description": "子弹伤害 +1。",
		"rarity": "common"
	},
	"skill_haste": {
		"title": "专注呼吸",
		"description": "主动技能冷却 -1 秒。",
		"rarity": "common"
	},
	"multishot": {
		"title": "分裂箭雨",
		"description": "普通攻击额外发射侧翼弹道。",
		"rarity": "rare",
		"min_wave": 2
	},
	"hunter_instinct": {
		"title": "猎杀本能",
		"description": "每累计数次击杀，回复 1 点生命。",
		"rarity": "rare",
		"min_wave": 3
	},
	"combat_frenzy": {
		"title": "战意沸腾",
		"description": "移速 +20，射击间隔缩短，技能冷却 -0.5 秒。",
		"rarity": "epic",
		"min_wave": 4
	},
	"phoenix_feather": {
		"title": "不死鸟羽",
		"description": "Boss 遗物：本局首次致命伤改为遗物复苏。",
		"rarity": "boss",
		"boss_reward": true
	},
	"titan_core": {
		"title": "巨像核心",
		"description": "Boss 遗物：最大生命 +3，子弹伤害 +1。",
		"rarity": "boss",
		"boss_reward": true
	},
	"tempo_reactor": {
		"title": "时律反应堆",
		"description": "Boss 遗物：移速提升，并同步强化射速与技能循环。",
		"rarity": "boss",
		"boss_reward": true
	},
	"echo_prism": {
		"title": "回响棱镜",
		"description": "Boss 遗物：每次释放主动技能，额外触发一圈回响飞弹。",
		"rarity": "boss",
		"boss_reward": true
	},
	"mirror_sigil": {
		"title": "镜纹印记",
		"description": "Boss 遗物：释放主动技能后短暂无伤并强化接下来 3 次普攻。",
		"rarity": "boss",
		"boss_reward": true
	},
	"rift_heart": {
		"title": "裂隙之心",
		"description": "Boss 遗物：每第 5 次普通攻击追加一轮裂隙散射。",
		"rarity": "boss",
		"boss_reward": true
	},
	"warden_skill_evolution": {
		"title": "震域进化",
		"description": "守望者专属：扩大震击范围并强化回复。",
		"rarity": "epic",
		"min_wave": 3,
		"archetypes": ["warden"]
	},
	"warden_guard": {
		"title": "坚壁姿态",
		"description": "守望者专属：最大生命 +2，技能冷却 -1 秒。",
		"rarity": "rare",
		"min_wave": 2,
		"archetypes": ["warden"]
	},
	"warden_retaliation": {
		"title": "坚壁反震",
		"description": "守望者专属：受击时对周围敌人造成反震伤害，高等级会短暂获得护佑。",
		"rarity": "rare",
		"min_wave": 2,
		"archetypes": ["warden"]
	},
	"ranger_skill_evolution": {
		"title": "箭雨进化",
		"description": "游侠专属：齐射箭幕更多、更密、更凶。",
		"rarity": "epic",
		"min_wave": 3,
		"archetypes": ["ranger"]
	},
	"ranger_stride": {
		"title": "疾风步伐",
		"description": "游侠专属：移动速度 +25，子弹伤害 +1。",
		"rarity": "rare",
		"min_wave": 2,
		"archetypes": ["ranger"]
	},
	"ranger_momentum": {
		"title": "追猎连射",
		"description": "游侠专属：连续普攻会积累追猎层数，以较慢节奏触发额外齐射。",
		"rarity": "rare",
		"min_wave": 2,
		"archetypes": ["ranger"]
	},
	"arcanist_skill_evolution": {
		"title": "星环进化",
		"description": "奥术师专属：星环飞弹数量和威力同步跃升。",
		"rarity": "epic",
		"min_wave": 3,
		"archetypes": ["arcanist"]
	},
	"arcanist_surge": {
		"title": "奥术过载",
		"description": "奥术师专属：技能威力 +1，基础射击间隔缩短。",
		"rarity": "rare",
		"min_wave": 2,
		"archetypes": ["arcanist"]
	},
	"arcanist_spellweave": {
		"title": "法术编织",
		"description": "奥术师专属：释放技能后，接下来少量普攻会获得额外伤害与弹速。",
		"rarity": "rare",
		"min_wave": 2,
		"archetypes": ["arcanist"]
	},
	"tempest_skill_evolution": {
		"title": "雷印进化",
		"description": "风暴使专属：连锁雷击会命中更多目标并扩大搜索范围。",
		"rarity": "epic",
		"min_wave": 3,
		"archetypes": ["tempest"]
	},
	"tempest_flux": {
		"title": "风暴通量",
		"description": "风暴使专属：技能威力 +1，移速提升并缩短技能冷却。",
		"rarity": "rare",
		"min_wave": 2,
		"archetypes": ["tempest"]
	},
	"tempest_conductor": {
		"title": "雷鸣导流",
		"description": "风暴使专属：普攻会蓄积导流层数，以中速节奏触发连锁雷击。",
		"rarity": "rare",
		"min_wave": 2,
		"archetypes": ["tempest"]
	}
}

const UPGRADE_BUTTON_DESCRIPTIONS := {
	"health": "生命上限+1，并回复 1 点生命。",
	"speed": "移速+30。",
	"fire_rate": "基础射击更快。",
	"bullet_damage": "子弹伤害+1。",
	"skill_haste": "技能冷却-1 秒。",
	"multishot": "普攻追加侧翼弹道。",
	"hunter_instinct": "连杀可回复生命。",
	"combat_frenzy": "移速、射速、技能循环同步强化。",
	"phoenix_feather": "首次致命伤改为遗物复苏。",
	"titan_core": "生命上限+3，子弹伤害+1。",
	"tempo_reactor": "强化移速、射速与技能循环。",
	"echo_prism": "放技能时追加回响飞弹。",
	"mirror_sigil": "技能后短暂无伤，并强化 3 次普攻。",
	"rift_heart": "每第 5 次普攻追加裂隙散射。",
	"warden_skill_evolution": "震击范围更大，回复更强。",
	"warden_guard": "生命上限+2，技能冷却-1 秒。",
	"warden_retaliation": "受击触发范围反震。",
	"ranger_skill_evolution": "齐射更密、更广、更强。",
	"ranger_stride": "移速+25，子弹伤害+1。",
	"ranger_momentum": "连续普攻会触发额外齐射。",
	"arcanist_skill_evolution": "星环飞弹数量和威力提升。",
	"arcanist_surge": "技能威力+1，普攻更快。",
	"arcanist_spellweave": "技能后少量普攻获得增伤。",
	"tempest_skill_evolution": "雷击命中更多目标，搜索更广。",
	"tempest_flux": "技能威力+1，移速与冷却同步强化。",
	"tempest_conductor": "普攻蓄积导流，触发连锁雷击。"
}

func _ready() -> void:
	get_tree().paused = false
	load_player_settings()
	player.health_changed.connect(_on_player_health_changed)
	player.died.connect(_on_player_died)
	wave_timer.timeout.connect(_on_wave_timer_timeout)
	restart_button.pressed.connect(_on_restart_button_pressed)
	menu_button.pressed.connect(_on_menu_button_pressed)
	resume_button.pressed.connect(_on_resume_button_pressed)
	pause_hint_mode_button.pressed.connect(_on_pause_hint_mode_button_pressed)
	pause_touch_size_button.pressed.connect(_on_pause_touch_size_button_pressed)
	pause_touch_visibility_button.pressed.connect(_on_pause_touch_visibility_button_pressed)
	pause_volume_button.pressed.connect(_on_pause_volume_button_pressed)
	pause_restart_button.pressed.connect(_on_pause_restart_button_pressed)
	pause_menu_button.pressed.connect(_on_pause_menu_button_pressed)
	event_option_a_button.pressed.connect(_on_event_option_pressed.bind(0))
	event_option_b_button.pressed.connect(_on_event_option_pressed.bind(1))
	event_option_c_button.pressed.connect(_on_event_option_pressed.bind(2))
	event_option_a_button.mouse_entered.connect(_on_event_option_hovered.bind(0))
	event_option_b_button.mouse_entered.connect(_on_event_option_hovered.bind(1))
	event_option_c_button.mouse_entered.connect(_on_event_option_hovered.bind(2))
	event_option_a_button.mouse_exited.connect(_on_event_option_unhovered)
	event_option_b_button.mouse_exited.connect(_on_event_option_unhovered)
	event_option_c_button.mouse_exited.connect(_on_event_option_unhovered)
	upgrade_health_button.pressed.connect(_on_upgrade_health_pressed)
	upgrade_speed_button.pressed.connect(_on_upgrade_speed_pressed)
	upgrade_fire_rate_button.pressed.connect(_on_upgrade_fire_rate_pressed)
	upgrade_health_button.mouse_entered.connect(_on_upgrade_option_hovered.bind(0))
	upgrade_speed_button.mouse_entered.connect(_on_upgrade_option_hovered.bind(1))
	upgrade_fire_rate_button.mouse_entered.connect(_on_upgrade_option_hovered.bind(2))
	upgrade_health_button.mouse_exited.connect(_on_upgrade_option_unhovered)
	upgrade_speed_button.mouse_exited.connect(_on_upgrade_option_unhovered)
	upgrade_fire_rate_button.mouse_exited.connect(_on_upgrade_option_unhovered)
	reroll_button.pressed.connect(_on_reroll_button_pressed)
	pause_panel.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	event_panel.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	upgrade_panel.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	pause_panel.resume_requested.connect(_on_resume_button_pressed)
	get_viewport().size_changed.connect(_on_viewport_size_changed)
	setup_game_ui_layout()
	initialize_run()
	call_deferred("activate_mobile_smoke_panel_if_requested")

func get_mobile_smoke_panel_mode() -> String:
	var args := Array(OS.get_cmdline_args())
	args.append_array(Array(OS.get_cmdline_user_args()))
	for arg in args:
		var text := str(arg)
		if text == "--mobile-smoke-upgrade":
			return "upgrade"
		if text == "--mobile-smoke-boss-reward":
			return "boss_reward"
		if text.begins_with("--mobile-smoke-panel="):
			return text.get_slice("=", 1)
	return ""

func activate_mobile_smoke_panel_if_requested() -> void:
	var smoke_mode := get_mobile_smoke_panel_mode()
	if smoke_mode.is_empty():
		return
	wave_timer.stop()
	clear_pending_wave_spawns()
	clear_existing_enemies()
	hide_boss_ui()
	is_game_over = false
	is_waiting_for_next_wave = false
	is_choosing_event = false
	is_choosing_upgrade = false
	set_choice_screen_visible(false)
	event_panel.visible = false
	upgrade_panel.visible = false
	essence_count = 8
	match smoke_mode:
		"upgrade":
			current_wave = 2
			pending_boss_reward = false
			pending_boss_reward_role = ""
			safe_set_text(hint_label, "移动端烟测：升级选择面板")
			show_upgrade_panel()
		"boss_reward":
			current_wave = 5
			pending_boss_reward = true
			pending_boss_reward_role = "juggernaut"
			safe_set_text(hint_label, "移动端烟测：Boss 奖励面板")
			show_upgrade_panel()
		"game_over":
			current_wave = 4
			kill_count = 18
			elapsed_time = 142.0
			essence_count = 9
			run_damage_taken_total = 7
			run_healing_received_total = 2
			run_low_health_time_seconds = 18.0
			run_selected_upgrades = build_string_array(["health", "bullet_damage", "fire_rate", "skill_haste"])
			run_selected_upgrade_counts = {
				"health": 1,
				"bullet_damage": 1,
				"fire_rate": 1,
				"skill_haste": 1
			}
			recent_event_choice_id = "healer"
			recent_event_choice_wave = 3
			safe_set_text(hint_label, "移动端烟测：失败结算面板")
			show_mobile_smoke_game_over_panel()
		"pause":
			current_wave = 3
			kill_count = 7
			elapsed_time = 76.0
			essence_count = 5
			safe_set_text(hint_label, "移动端烟测：暂停菜单")
			pause_game()
		"event":
			current_wave = 7
			kill_count = 16
			elapsed_time = 128.0
			essence_count = 8
			run_damage_taken_total = 4
			recent_event_check_completed_waves.clear()
			triggered_event_waves.clear()
			safe_set_text(hint_label, "移动端烟测：事件抉择面板")
			show_event_panel()
		_:
			return
	update_wave_label()
	update_essence_label()

func show_mobile_smoke_game_over_panel() -> void:
	is_game_over = true
	is_paused_game = false
	is_choosing_upgrade = false
	is_choosing_event = false
	is_waiting_for_next_wave = false
	get_tree().paused = false
	set_combat_hud_visible(false)
	set_pause_screen_visible(false)
	set_choice_screen_visible(false)
	event_panel.visible = false
	upgrade_panel.visible = false
	hide_boss_ui()
	set_game_over_screen_visible(true)
	game_over_label.visible = true
	game_over_stats.visible = true
	restart_button.visible = true
	menu_button.visible = true
	update_game_over_meta_label()
	update_game_over_action_buttons()
	safe_set_text(game_over_stats, build_game_over_summary_text())
	safe_set_text(game_over_action_hint_label, get_game_over_action_hint_text())
	apply_threat_preview("")

func load_player_settings() -> void:
	detailed_control_hints_enabled = RunState.is_detailed_control_hints_enabled()
	large_touch_controls_enabled = RunState.is_large_touch_controls_enabled()
	touch_controls_mode = RunState.get_touch_controls_mode()
	touch_controls_visible_enabled = should_show_touch_controls_for_mode()
	master_volume_percent = RunState.get_master_volume_percent()
	apply_master_volume_setting()

func setup_game_ui_layout() -> void:
	if hud_root != null and is_instance_valid(hud_root):
		return

	hud_root = Control.new()
	hud_root.name = "HUDRoot"
	hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	apply_full_rect_layout(hud_root)
	$UI.add_child(hud_root)

	var safe_area := MarginContainer.new()
	safe_area.name = "SafeArea"
	apply_full_rect_layout(safe_area)
	safe_area.add_theme_constant_override("margin_left", 18)
	safe_area.add_theme_constant_override("margin_top", 18)
	safe_area.add_theme_constant_override("margin_right", 18)
	safe_area.add_theme_constant_override("margin_bottom", 18)
	hud_root.add_child(safe_area)

	var content := VBoxContainer.new()
	content.name = "Content"
	apply_full_rect_layout(content)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_theme_constant_override("separation", 12)
	safe_area.add_child(content)

	var battlefield_space := Control.new()
	battlefield_space.name = "BattlefieldSpace"
	battlefield_space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	battlefield_space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	battlefield_space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(battlefield_space)

	hud_left_panel = PanelContainer.new()
	hud_left_panel.name = "LeftPanel"
	hud_left_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_left_panel.anchor_left = 0.0
	hud_left_panel.anchor_top = 0.0
	hud_left_panel.anchor_right = 0.0
	hud_left_panel.anchor_bottom = 0.0
	hud_left_panel.offset_left = 18.0
	hud_left_panel.offset_top = 62.0
	hud_left_panel.offset_right = 344.0
	hud_left_panel.offset_bottom = 306.0
	hud_left_panel.custom_minimum_size = Vector2(326, 244)
	hud_left_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	hud_root.add_child(hud_left_panel)

	var left_margin := create_margin_container("LeftMargin", hud_left_panel, 0, 0, 0, 0)
	var left_content := VBoxContainer.new()
	left_content.name = "LeftContent"
	left_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_content.add_theme_constant_override("separation", 10)
	left_margin.add_child(left_content)

	setup_top_wave_banner()
	setup_compact_status_card(left_content)

	threat_panel.reparent(left_content, false)
	threat_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	threat_panel.custom_minimum_size = Vector2(0, 118)
	apply_surface_stylebox(threat_panel, Color(0.145098, 0.121569, 0.086275, 0.92), Color(0.701961, 0.529412, 0.290196, 0.95))
	layout_threat_panel()
	apply_combat_hud_responsive_layout()

	hud_info_toggle_button = Button.new()
	hud_info_toggle_button.name = "InfoToggleButton"
	hud_info_toggle_button.mouse_filter = Control.MOUSE_FILTER_STOP
	hud_info_toggle_button.anchor_left = 1.0
	hud_info_toggle_button.anchor_top = 0.0
	hud_info_toggle_button.anchor_right = 1.0
	hud_info_toggle_button.anchor_bottom = 0.0
	hud_info_toggle_button.offset_left = -148.0
	hud_info_toggle_button.offset_top = 78.0
	hud_info_toggle_button.offset_right = -18.0
	hud_info_toggle_button.offset_bottom = 122.0
	hud_info_toggle_button.custom_minimum_size = Vector2(130, 44)
	hud_info_toggle_button.focus_mode = Control.FOCUS_NONE
	apply_action_button_theme(
		hud_info_toggle_button,
		Color(0.094118, 0.133333, 0.215686, 0.95),
		Color(0.380392, 0.560784, 0.87451, 0.96),
		Color(0.941176, 0.972549, 1.0, 1.0)
	)
	hud_info_toggle_button.pressed.connect(_on_hud_info_toggle_pressed)
	hud_root.add_child(hud_info_toggle_button)
	apply_combat_hud_responsive_layout()

	hud_right_panel = PanelContainer.new()
	hud_right_panel.name = "RightPanel"
	hud_right_panel.visible = false
	hud_right_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	hud_right_panel.anchor_left = 1.0
	hud_right_panel.anchor_top = 0.0
	hud_right_panel.anchor_right = 1.0
	hud_right_panel.anchor_bottom = 0.0
	hud_right_panel.offset_left = -382.0
	hud_right_panel.offset_top = 130.0
	hud_right_panel.offset_right = -18.0
	hud_right_panel.offset_bottom = 594.0
	hud_right_panel.custom_minimum_size = Vector2(364, 464)
	apply_surface_panel_style(hud_right_panel, Color(0.086275, 0.121569, 0.188235, 0.94), Color(0.345098, 0.360784, 0.52549, 0.95))
	hud_root.add_child(hud_right_panel)

	var right_margin := create_margin_container("RightMargin", hud_right_panel, 16, 16, 16, 16)
	var right_scroll := ScrollContainer.new()
	right_scroll.name = "RightScroll"
	right_scroll.mouse_filter = Control.MOUSE_FILTER_STOP
	right_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	apply_detail_scrollbar_style(right_scroll, false)
	right_margin.add_child(right_scroll)

	var right_content := VBoxContainer.new()
	right_content.name = "RightContent"
	right_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_content.add_theme_constant_override("separation", 10)
	right_scroll.add_child(right_content)

	var right_title := Label.new()
	right_title.text = "构筑与遗物"
	right_title.add_theme_font_size_override("font_size", 20)
	right_title.add_theme_color_override("font_color", Color(0.984314, 0.933333, 0.8, 1.0))
	right_content.add_child(right_title)

	hud_detail_summary_label = Label.new()
	hud_detail_summary_label.name = "DetailSummary"
	hud_detail_summary_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_detail_summary_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hud_detail_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud_detail_summary_label.add_theme_font_size_override("font_size", 17)
	hud_detail_summary_label.add_theme_color_override("font_color", Color(0.796078, 0.945098, 0.980392, 1.0))
	hud_detail_summary_label.add_theme_color_override("font_outline_color", Color(0.035294, 0.05098, 0.078431, 0.96))
	hud_detail_summary_label.add_theme_constant_override("outline_size", 3)
	right_content.add_child(hud_detail_summary_label)

	for label in [class_label, route_label, essence_label, skill_label, combat_state_label, build_label, relic_label, relic_status_label]:
		label.reparent(right_content, false)
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

	relic_slots_relayout(right_content)
	var right_bottom_spacer := Control.new()
	right_bottom_spacer.name = "RightBottomSpacer"
	right_bottom_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right_bottom_spacer.custom_minimum_size = Vector2(0, 8)
	right_content.add_child(right_bottom_spacer)
	apply_combat_hud_responsive_layout()
	set_hud_info_panel_open(false)

	hud_bottom_panel = PanelContainer.new()
	hud_bottom_panel.name = "BottomPanel"
	hud_bottom_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_bottom_panel.custom_minimum_size = Vector2(0, 58)
	apply_surface_panel_style(hud_bottom_panel, Color(0.054902, 0.07451, 0.117647, 0.9), Color(0.25098, 0.337255, 0.501961, 0.95))
	content.add_child(hud_bottom_panel)

	hud_bottom_margin = create_margin_container("BottomMargin", hud_bottom_panel, 14, 10, 14, 10)
	hint_label.reparent(hud_bottom_margin, false)
	hint_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_label.custom_minimum_size = Vector2(0, 28)

	hud_virtual_joystick = VIRTUAL_JOYSTICK_SCRIPT.new()
	hud_virtual_joystick.name = "VirtualJoystick"
	hud_virtual_joystick.anchor_left = 0.0
	hud_virtual_joystick.anchor_top = 1.0
	hud_virtual_joystick.anchor_right = 0.0
	hud_virtual_joystick.anchor_bottom = 1.0
	hud_virtual_joystick.offset_left = 18.0
	hud_virtual_joystick.offset_top = -238.0
	hud_virtual_joystick.offset_right = 190.0
	hud_virtual_joystick.offset_bottom = -66.0
	hud_virtual_joystick.mouse_filter = Control.MOUSE_FILTER_STOP
	hud_virtual_joystick.connect("vector_changed", _on_virtual_joystick_vector_changed)
	hud_root.add_child(hud_virtual_joystick)

	hud_touch_action_host = VBoxContainer.new()
	hud_touch_action_host.name = "TouchActionHost"
	hud_touch_action_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_touch_action_host.anchor_left = 1.0
	hud_touch_action_host.anchor_top = 1.0
	hud_touch_action_host.anchor_right = 1.0
	hud_touch_action_host.anchor_bottom = 1.0
	hud_touch_action_host.offset_left = -184.0
	hud_touch_action_host.offset_top = -278.0
	hud_touch_action_host.offset_right = -22.0
	hud_touch_action_host.offset_bottom = -72.0
	hud_touch_action_host.add_theme_constant_override("separation", 14)
	hud_root.add_child(hud_touch_action_host)

	hud_skill_button = Button.new()
	hud_skill_button.name = "SkillButton"
	hud_skill_button.mouse_filter = Control.MOUSE_FILTER_STOP
	hud_skill_button.focus_mode = Control.FOCUS_NONE
	hud_skill_button.custom_minimum_size = Vector2(150, 76)
	hud_skill_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hud_skill_button.text = "技能"
	hud_skill_button.pressed.connect(_on_virtual_skill_button_pressed)
	hud_touch_action_host.add_child(hud_skill_button)

	hud_attack_button = Button.new()
	hud_attack_button.name = "AttackButton"
	hud_attack_button.mouse_filter = Control.MOUSE_FILTER_STOP
	hud_attack_button.focus_mode = Control.FOCUS_NONE
	hud_attack_button.custom_minimum_size = Vector2(162, 118)
	hud_attack_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hud_attack_button.text = "攻击"
	hud_attack_button.button_down.connect(_on_virtual_attack_button_down)
	hud_attack_button.button_up.connect(_on_virtual_attack_button_up)
	hud_touch_action_host.add_child(hud_attack_button)

	apply_touch_control_size_setting()
	update_touch_action_buttons()

	hud_boss_host = CenterContainer.new()
	hud_boss_host.name = "BossHost"
	hud_boss_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_boss_host.anchor_left = 0.0
	hud_boss_host.anchor_top = 0.0
	hud_boss_host.anchor_right = 1.0
	hud_boss_host.anchor_bottom = 0.0
	hud_boss_host.offset_left = 96.0
	hud_boss_host.offset_top = 60.0
	hud_boss_host.offset_right = -96.0
	hud_boss_host.offset_bottom = 146.0
	hud_root.add_child(hud_boss_host)
	boss_panel.reparent(hud_boss_host, false)
	boss_panel.custom_minimum_size = Vector2(620, 86)
	apply_surface_stylebox(boss_panel, Color(0.145098, 0.094118, 0.098039, 0.96), Color(0.85098, 0.572549, 0.380392, 0.95))
	layout_boss_panel()

	hud_overlay_layer = Control.new()
	hud_overlay_layer.name = "OverlayLayer"
	hud_overlay_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	apply_full_rect_layout(hud_overlay_layer)
	$UI.add_child(hud_overlay_layer)

	pause_backdrop = ColorRect.new()
	pause_backdrop.name = "PauseBackdrop"
	pause_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	pause_backdrop.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	pause_backdrop.color = Color(0.015686, 0.023529, 0.043137, 0.62)
	apply_full_rect_layout(pause_backdrop)
	pause_backdrop.visible = false
	hud_overlay_layer.add_child(pause_backdrop)

	choice_backdrop = ColorRect.new()
	choice_backdrop.name = "ChoiceBackdrop"
	choice_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	choice_backdrop.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	choice_backdrop.color = Color(0.015686, 0.023529, 0.043137, 0.58)
	apply_full_rect_layout(choice_backdrop)
	choice_backdrop.visible = false
	hud_overlay_layer.add_child(choice_backdrop)

	for modal_panel in [pause_panel, event_panel, upgrade_panel]:
		modal_panel.reparent(hud_overlay_layer, false)
		center_control_in_overlay(modal_panel, Vector2.ZERO)

	set_centered_control_rect(pause_panel, Vector2(460, 640))
	apply_surface_stylebox(pause_panel, Color(0.082353, 0.105882, 0.168627, 0.97), Color(0.419608, 0.517647, 0.690196, 0.95))

	set_centered_control_rect(event_panel, Vector2(1000, 560))
	apply_surface_stylebox(event_panel, Color(0.086275, 0.113725, 0.172549, 0.98), Color(0.588235, 0.462745, 0.270588, 0.95))
	layout_event_panel()

	set_centered_control_rect(upgrade_panel, Vector2(1000, 576))
	apply_surface_stylebox(upgrade_panel, Color(0.086275, 0.113725, 0.172549, 0.98), Color(0.458824, 0.529412, 0.741176, 0.95))
	layout_upgrade_panel()

	for control in [game_over_label, game_over_stats, restart_button, menu_button]:
		control.reparent(hud_overlay_layer, false)

	setup_game_over_screen()

func apply_full_rect_layout(control: Control) -> void:
	control.set_anchors_preset(Control.PRESET_FULL_RECT)
	control.offset_left = 0.0
	control.offset_top = 0.0
	control.offset_right = 0.0
	control.offset_bottom = 0.0

func safe_set_text(target: Object, value: String) -> void:
	if target == null or not is_instance_valid(target):
		return
	target.set("text", value)
	if target == hint_label:
		update_hud_hint_panel_visibility(value)

func update_hud_hint_panel_visibility(value: String = "") -> void:
	if hud_bottom_panel == null or not is_instance_valid(hud_bottom_panel):
		return
	var text_value := value
	if value.is_empty() and hint_label != null and is_instance_valid(hint_label):
		text_value = str(hint_label.text)
	var has_hint := not text_value.strip_edges().is_empty()
	if not has_hint or not should_show_hud_hint_panel():
		hud_bottom_panel.visible = false
		hud_bottom_panel.custom_minimum_size = Vector2.ZERO
		hud_bottom_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	else:
		hud_bottom_panel.visible = true
		apply_surface_panel_style(hud_bottom_panel, Color(0.054902, 0.07451, 0.117647, 0.9), Color(0.25098, 0.337255, 0.501961, 0.95))
		apply_touch_safe_area_layout()

func has_hud_hint_text() -> bool:
	return hint_label != null and is_instance_valid(hint_label) and not str(hint_label.text).strip_edges().is_empty()

func should_show_hud_hint_panel() -> bool:
	return not is_game_over and not is_paused_game and not is_choosing_upgrade and not is_choosing_event

func create_margin_container(name: String, parent: Control, left: int, top: int, right: int, bottom: int) -> MarginContainer:
	var margin := MarginContainer.new()
	margin.name = name
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	apply_full_rect_layout(margin)
	margin.add_theme_constant_override("margin_left", left)
	margin.add_theme_constant_override("margin_top", top)
	margin.add_theme_constant_override("margin_right", right)
	margin.add_theme_constant_override("margin_bottom", bottom)
	parent.add_child(margin)
	return margin

func center_control_in_overlay(control: Control, top_left_position: Vector2, rect_size: Vector2 = Vector2.ZERO) -> void:
	control.anchor_left = 0.5
	control.anchor_top = 0.5
	control.anchor_right = 0.5
	control.anchor_bottom = 0.5
	control.grow_horizontal = Control.GROW_DIRECTION_BOTH
	control.grow_vertical = Control.GROW_DIRECTION_BOTH
	control.offset_left = top_left_position.x
	control.offset_top = top_left_position.y
	if rect_size == Vector2.ZERO:
		control.offset_right = top_left_position.x
		control.offset_bottom = top_left_position.y
		return
	control.offset_right = top_left_position.x + rect_size.x
	control.offset_bottom = top_left_position.y + rect_size.y

func set_centered_control_rect(control: Control, rect_size: Vector2) -> void:
	center_control_in_overlay(control, -rect_size / 2.0, rect_size)
	control.custom_minimum_size = rect_size
	control.size = rect_size

func get_responsive_modal_size(base_size: Vector2, min_size: Vector2, margin: float = 36.0) -> Vector2:
	var viewport_size := get_viewport_rect().size
	return Vector2(
		clampf(viewport_size.x - margin, min_size.x, base_size.x),
		clampf(viewport_size.y - margin, min_size.y, base_size.y)
	)

func is_mobile_compact_viewport() -> bool:
	var viewport_size := get_viewport_rect().size
	return viewport_size.x < 1024.0 or viewport_size.y <= 720.0 or is_touch_or_mobile_environment()

func apply_modal_responsive_layout() -> void:
	var compact_mode := is_mobile_compact_viewport()
	var modal_margin := 24.0 if compact_mode else 36.0
	if pause_panel != null and is_instance_valid(pause_panel):
		var pause_base_size := Vector2(460, 640)
		var pause_min_size := Vector2(320, 500)
		if should_use_landscape_pause_layout(compact_mode):
			pause_base_size = Vector2(680, 390)
			pause_min_size = Vector2(620, 374)
		set_centered_control_rect(pause_panel, get_responsive_modal_size(pause_base_size, pause_min_size, modal_margin))
		apply_pause_panel_compact_mode(compact_mode)
	if event_panel != null and is_instance_valid(event_panel):
		var event_base_size := Vector2(900, 470) if compact_mode else Vector2(1000, 560)
		set_centered_control_rect(event_panel, get_responsive_modal_size(event_base_size, Vector2(340, 400), modal_margin))
		apply_event_panel_compact_mode(compact_mode)
	if upgrade_panel != null and is_instance_valid(upgrade_panel):
		var upgrade_base_size := Vector2(900, 456) if compact_mode else Vector2(1000, 576)
		set_centered_control_rect(upgrade_panel, get_responsive_modal_size(upgrade_base_size, Vector2(340, 400), modal_margin))
		apply_upgrade_panel_compact_mode(compact_mode)
	if game_over_panel != null and is_instance_valid(game_over_panel) and game_over_panel.visible:
		apply_game_over_responsive_layout()

func apply_pause_panel_compact_mode(compact_mode: bool) -> void:
	if should_use_landscape_pause_layout(compact_mode):
		apply_pause_panel_landscape_compact_layout()
		return
	var left := 105.0
	var width := 280.0
	var button_height := 50.0
	var title_top := 32.0
	var title_height := 56.0
	var hint_top := 95.0
	var hint_height := 40.0
	var settings_label_top := 138.0
	var resume_top := 170.0
	var hint_mode_top := 235.0
	var touch_size_top := 295.0
	var touch_visibility_top := 355.0
	var volume_top := 415.0
	var danger_label_top := 472.0
	var restart_top := 505.0
	var menu_top := 565.0
	if compact_mode:
		left = 48.0
		width = 244.0
		button_height = 42.0
		title_top = 28.0
		title_height = 44.0
		hint_top = 82.0
		hint_height = 54.0
		settings_label_top = 148.0
		resume_top = 174.0
		hint_mode_top = 222.0
		touch_size_top = 270.0
		touch_visibility_top = 318.0
		volume_top = 366.0
		danger_label_top = 414.0
		restart_top = 440.0
		menu_top = 488.0
	var title_width := width + (36.0 if compact_mode else 0.0)
	var title_left := left - ((title_width - width) * 0.5)
	set_control_rect(pause_title_label, title_left, title_top, title_width, title_height)
	set_control_rect(pause_hint_label, left, hint_top, width, hint_height)
	set_control_rect(pause_settings_label, left, settings_label_top, width, 24.0)
	set_control_rect(resume_button, left, resume_top, width, button_height)
	set_control_rect(pause_hint_mode_button, left, hint_mode_top, width, button_height)
	set_control_rect(pause_touch_size_button, left, touch_size_top, width, button_height)
	set_control_rect(pause_touch_visibility_button, left, touch_visibility_top, width, button_height)
	set_control_rect(pause_volume_button, left, volume_top, width, button_height)
	set_control_rect(pause_danger_label, left, danger_label_top, width, 24.0)
	set_control_rect(pause_restart_button, left, restart_top, width, button_height)
	set_control_rect(pause_menu_button, left, menu_top, width, button_height)
	pause_title_label.add_theme_font_size_override("font_size", 32 if compact_mode else 38)
	pause_hint_label.add_theme_font_size_override("font_size", 13 if compact_mode else 18)
	pause_settings_label.add_theme_font_size_override("font_size", 14 if compact_mode else 16)
	safe_set_text(pause_settings_label, "设置 | 点按切换" if compact_mode else "设置 | 点按循环切换")
	pause_danger_label.add_theme_font_size_override("font_size", 14 if compact_mode else 16)
	for button in [resume_button, pause_hint_mode_button, pause_touch_size_button, pause_touch_visibility_button, pause_volume_button, pause_restart_button, pause_menu_button]:
		button.add_theme_font_size_override("font_size", 20 if compact_mode else 22)
	resume_button.add_theme_font_size_override("font_size", 22 if compact_mode else 26)
	pause_restart_button.add_theme_font_size_override("font_size", 22 if compact_mode else 26)
	pause_menu_button.add_theme_font_size_override("font_size", 20 if compact_mode else 24)
	apply_pause_button_themes()

func should_use_landscape_pause_layout(compact_mode: bool) -> bool:
	var viewport_size := get_viewport_rect().size
	return compact_mode and viewport_size.x > viewport_size.y

func apply_pause_panel_landscape_compact_layout() -> void:
	var left_x := 42.0
	var right_x := 374.0
	var left_width := 268.0
	var right_width := 264.0
	var button_height := 44.0
	set_control_rect(pause_title_label, 250.0, 18.0, 180.0, 40.0)
	set_control_rect(pause_hint_label, left_x, 66.0, left_width, 52.0)
	set_control_rect(pause_settings_label, left_x, 128.0, left_width, 22.0)
	set_control_rect(pause_hint_mode_button, left_x, 158.0, left_width, button_height)
	set_control_rect(pause_touch_size_button, left_x, 208.0, left_width, button_height)
	set_control_rect(pause_touch_visibility_button, left_x, 258.0, left_width, button_height)
	set_control_rect(pause_volume_button, left_x, 308.0, left_width, button_height)
	set_control_rect(resume_button, right_x, 88.0, right_width, 58.0)
	set_control_rect(pause_danger_label, right_x, 176.0, right_width, 22.0)
	set_control_rect(pause_restart_button, right_x, 206.0, right_width, 46.0)
	set_control_rect(pause_menu_button, right_x, 260.0, right_width, 46.0)
	pause_title_label.add_theme_font_size_override("font_size", 30)
	pause_hint_label.add_theme_font_size_override("font_size", 13)
	pause_settings_label.add_theme_font_size_override("font_size", 14)
	safe_set_text(pause_settings_label, "设置 | 点按切换")
	pause_danger_label.add_theme_font_size_override("font_size", 14)
	for button in [pause_hint_mode_button, pause_touch_size_button, pause_touch_visibility_button, pause_volume_button, pause_restart_button, pause_menu_button]:
		button.add_theme_font_size_override("font_size", 17)
	resume_button.add_theme_font_size_override("font_size", 24)
	apply_pause_button_themes()

func set_control_rect(control: Control, left: float, top: float, width: float, height: float) -> void:
	if control == null or not is_instance_valid(control):
		return
	control.offset_left = left
	control.offset_top = top
	control.offset_right = left + width
	control.offset_bottom = top + height

func _on_viewport_size_changed() -> void:
	apply_combat_hud_responsive_layout()
	apply_touch_control_size_setting()
	apply_touch_safe_area_layout()
	if pause_panel.visible or event_panel.visible or upgrade_panel.visible or (game_over_panel != null and is_instance_valid(game_over_panel) and game_over_panel.visible):
		apply_modal_responsive_layout()

func apply_surface_panel_style(panel: PanelContainer, background: Color, border: Color) -> void:
	panel.add_theme_stylebox_override("panel", build_surface_stylebox(background, border, 18, 2))

func apply_surface_stylebox(panel: Panel, background: Color, border: Color) -> void:
	panel.add_theme_stylebox_override("panel", build_surface_stylebox(background, border, 18, 2))

func build_surface_stylebox(background: Color, border: Color, radius: int, border_width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_corner_radius_all(radius)
	style.set_border_width_all(border_width)
	style.set_content_margin_all(14)
	return style

func build_tight_stylebox(background: Color, border: Color, radius: int, border_width: int, padding: int = 8) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_corner_radius_all(radius)
	style.set_border_width_all(border_width)
	style.set_content_margin_all(padding)
	return style

func style_progress_bar(progress_bar: ProgressBar, background: Color, fill: Color, radius: int, min_height: int) -> void:
	progress_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	progress_bar.show_percentage = false
	progress_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	progress_bar.custom_minimum_size = Vector2(0, min_height)
	progress_bar.min_value = 0.0
	progress_bar.max_value = 1.0
	var background_style := StyleBoxFlat.new()
	background_style.bg_color = background
	background_style.border_color = background.lightened(0.08)
	background_style.set_corner_radius_all(radius)
	background_style.set_border_width_all(1)
	progress_bar.add_theme_stylebox_override("background", background_style)
	var fill_style := StyleBoxFlat.new()
	fill_style.bg_color = fill
	fill_style.set_corner_radius_all(radius)
	progress_bar.add_theme_stylebox_override("fill", fill_style)

func apply_detail_scrollbar_style(scroll_container: ScrollContainer, compact_mode: bool) -> void:
	var bar_width := 5 if compact_mode else 8
	var track := StyleBoxFlat.new()
	track.bg_color = Color(0.05098, 0.066667, 0.105882, 0.18)
	track.set_corner_radius_all(bar_width)
	track.set_content_margin_all(0)
	var grabber := StyleBoxFlat.new()
	grabber.bg_color = Color(0.705882, 0.760784, 0.858824, 0.58 if compact_mode else 0.68)
	grabber.set_corner_radius_all(bar_width)
	grabber.set_content_margin_all(0)
	var grabber_hover := StyleBoxFlat.new()
	grabber_hover.bg_color = Color(0.8, 0.858824, 0.956863, 0.82)
	grabber_hover.set_corner_radius_all(bar_width)
	grabber_hover.set_content_margin_all(0)
	var grabber_pressed := StyleBoxFlat.new()
	grabber_pressed.bg_color = Color(0.533333, 0.901961, 0.972549, 0.88)
	grabber_pressed.set_corner_radius_all(bar_width)
	grabber_pressed.set_content_margin_all(0)
	scroll_container.add_theme_constant_override("scrollbar_margin_left", 4 if compact_mode else 6)
	scroll_container.add_theme_constant_override("scrollbar_margin_right", 0)
	var vertical_bar := scroll_container.get_v_scroll_bar()
	if vertical_bar == null:
		return
	vertical_bar.custom_minimum_size = Vector2(bar_width, 0)
	vertical_bar.add_theme_stylebox_override("scroll", track)
	vertical_bar.add_theme_stylebox_override("scroll_focus", track)
	vertical_bar.add_theme_stylebox_override("grabber", grabber)
	vertical_bar.add_theme_stylebox_override("grabber_highlight", grabber_hover)
	vertical_bar.add_theme_stylebox_override("grabber_pressed", grabber_pressed)
	vertical_bar.add_theme_constant_override("width", bar_width)

func setup_top_wave_banner() -> void:
	hud_wave_host = CenterContainer.new()
	hud_wave_host.name = "TopWaveHost"
	hud_wave_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_wave_host.anchor_left = 0.0
	hud_wave_host.anchor_top = 0.0
	hud_wave_host.anchor_right = 1.0
	hud_wave_host.anchor_bottom = 0.0
	hud_wave_host.offset_left = 220.0
	hud_wave_host.offset_top = 10.0
	hud_wave_host.offset_right = -220.0
	hud_wave_host.offset_bottom = 56.0
	hud_root.add_child(hud_wave_host)

	var wave_panel := PanelContainer.new()
	wave_panel.name = "WavePanel"
	wave_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wave_panel.custom_minimum_size = Vector2(228, 40)
	wave_panel.add_theme_stylebox_override("panel", build_tight_stylebox(
		Color(0.05098, 0.090196, 0.145098, 0.92),
		Color(0.270588, 0.737255, 0.878431, 0.95),
		14,
		2,
		8
	))
	hud_wave_host.add_child(wave_panel)

	var wave_margin := MarginContainer.new()
	wave_margin.name = "WaveMargin"
	wave_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wave_margin.add_theme_constant_override("margin_left", 16)
	wave_margin.add_theme_constant_override("margin_top", 6)
	wave_margin.add_theme_constant_override("margin_right", 16)
	wave_margin.add_theme_constant_override("margin_bottom", 6)
	wave_panel.add_child(wave_margin)

	wave_label.reparent(wave_margin, false)
	wave_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wave_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wave_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	wave_label.add_theme_font_size_override("font_size", 19)
	wave_label.add_theme_color_override("font_color", Color(0.533333, 0.901961, 0.972549, 1.0))

func setup_compact_status_card(parent: VBoxContainer) -> void:
	var status_card := PanelContainer.new()
	status_card.name = "StatusCard"
	status_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_card.custom_minimum_size = Vector2(0, 104)
	status_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_card.add_theme_stylebox_override("panel", build_tight_stylebox(
		Color(0.062745, 0.101961, 0.164706, 0.94),
		Color(0.207843, 0.670588, 0.854902, 0.95),
		16,
		2,
		10
	))
	parent.add_child(status_card)

	var margin := MarginContainer.new()
	margin.name = "StatusMargin"
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	status_card.add_child(margin)

	var row := HBoxContainer.new()
	row.name = "StatusRow"
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 10)
	margin.add_child(row)

	var avatar_frame := Panel.new()
	avatar_frame.name = "AvatarFrame"
	avatar_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	avatar_frame.custom_minimum_size = Vector2(70, 70)
	avatar_frame.clip_contents = true
	avatar_frame.add_theme_stylebox_override("panel", build_tight_stylebox(
		Color(0.058824, 0.145098, 0.219608, 1.0),
		Color(0.223529, 0.823529, 0.905882, 1.0),
		14,
		2,
		6
	))
	row.add_child(avatar_frame)

	var avatar_icon := TextureRect.new()
	avatar_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	avatar_icon.texture = PLAYER_AVATAR_TEXTURE
	avatar_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	avatar_icon.modulate = Color(0.313726, 0.92549, 0.980392, 0.28)
	avatar_icon.anchor_left = 0.0
	avatar_icon.anchor_top = 0.0
	avatar_icon.anchor_right = 1.0
	avatar_icon.anchor_bottom = 1.0
	avatar_icon.offset_left = 6.0
	avatar_icon.offset_top = 6.0
	avatar_icon.offset_right = -6.0
	avatar_icon.offset_bottom = -6.0
	avatar_frame.add_child(avatar_icon)

	hud_status_avatar_label = Label.new()
	hud_status_avatar_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_status_avatar_label.anchor_left = 0.0
	hud_status_avatar_label.anchor_top = 0.0
	hud_status_avatar_label.anchor_right = 1.0
	hud_status_avatar_label.anchor_bottom = 1.0
	hud_status_avatar_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_status_avatar_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hud_status_avatar_label.add_theme_font_size_override("font_size", 30)
	hud_status_avatar_label.add_theme_color_override("font_color", Color(0.996078, 0.913725, 0.686275, 1.0))
	avatar_frame.add_child(hud_status_avatar_label)

	var info_column := VBoxContainer.new()
	info_column.name = "StatusInfo"
	info_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_column.add_theme_constant_override("separation", 5)
	row.add_child(info_column)

	var title_row := HBoxContainer.new()
	title_row.name = "StatusTitleRow"
	title_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_theme_constant_override("separation", 8)
	info_column.add_child(title_row)

	hud_status_title_label = Label.new()
	hud_status_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_status_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hud_status_title_label.add_theme_font_size_override("font_size", 16)
	hud_status_title_label.add_theme_color_override("font_color", Color(0.929412, 0.960784, 0.988235, 1.0))
	title_row.add_child(hud_status_title_label)

	health_label.reparent(title_row, false)
	health_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	health_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	health_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	health_label.add_theme_font_size_override("font_size", 16)
	health_label.add_theme_color_override("font_color", Color(0.972549, 0.964706, 0.905882, 1.0))

	hud_status_health_bar = ProgressBar.new()
	style_progress_bar(
		hud_status_health_bar,
		Color(0.113725, 0.192157, 0.266667, 0.96),
		Color(0.286275, 0.827451, 0.905882, 1.0),
		6,
		14
	)
	info_column.add_child(hud_status_health_bar)

	hud_status_skill_bar = ProgressBar.new()
	style_progress_bar(
		hud_status_skill_bar,
		Color(0.113725, 0.160784, 0.25098, 0.92),
		Color(0.454902, 0.968627, 0.556863, 1.0),
		5,
		10
	)
	info_column.add_child(hud_status_skill_bar)

	var meta_row := HBoxContainer.new()
	meta_row.name = "StatusMetaRow"
	meta_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	meta_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meta_row.add_theme_constant_override("separation", 8)
	info_column.add_child(meta_row)

	kill_label.reparent(meta_row, false)
	kill_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kill_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	kill_label.add_theme_font_size_override("font_size", 14)
	kill_label.add_theme_color_override("font_color", Color(0.996078, 0.85098, 0.498039, 1.0))

	time_label.reparent(meta_row, false)
	time_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	time_label.add_theme_font_size_override("font_size", 14)
	time_label.add_theme_color_override("font_color", Color(0.72549, 0.92549, 0.788235, 1.0))

	update_compact_status_display()

func apply_combat_hud_responsive_layout() -> void:
	var compact_mode := is_mobile_compact_viewport()
	var viewport_size := get_viewport_rect().size
	var narrow_landscape := compact_mode and viewport_size.x < 820.0
	if hud_wave_host != null and is_instance_valid(hud_wave_host):
		var wave_side_margin := 220.0
		if compact_mode:
			wave_side_margin = clampf(viewport_size.x * 0.13, 154.0, 310.0)
		hud_wave_host.offset_top = 12.0 if compact_mode else 10.0
		hud_wave_host.offset_left = wave_side_margin
		hud_wave_host.offset_right = -wave_side_margin
		hud_wave_host.offset_bottom = 54.0 if compact_mode else 56.0
		var wave_panel := hud_wave_host.get_node_or_null("WavePanel") as PanelContainer
		if wave_panel != null:
			var wave_panel_width := 184.0 if narrow_landscape else 200.0
			wave_panel.custom_minimum_size = Vector2(wave_panel_width, 38) if compact_mode else Vector2(228, 40)
		var wave_margin := hud_wave_host.get_node_or_null("WavePanel/WaveMargin") as MarginContainer
		if wave_margin != null:
			wave_margin.add_theme_constant_override("margin_left", 10 if narrow_landscape else (14 if compact_mode else 16))
			wave_margin.add_theme_constant_override("margin_top", 5 if compact_mode else 6)
			wave_margin.add_theme_constant_override("margin_right", 10 if narrow_landscape else (14 if compact_mode else 16))
			wave_margin.add_theme_constant_override("margin_bottom", 5 if compact_mode else 6)
	if hud_info_toggle_button != null and is_instance_valid(hud_info_toggle_button):
		hud_info_toggle_button.offset_left = -176.0 if compact_mode else -148.0
		hud_info_toggle_button.offset_top = 20.0 if compact_mode else 78.0
		hud_info_toggle_button.offset_right = -18.0
		hud_info_toggle_button.offset_bottom = 76.0 if compact_mode else 122.0
		hud_info_toggle_button.custom_minimum_size = Vector2(158, 56) if compact_mode else Vector2(130, 44)
		hud_info_toggle_button.add_theme_font_size_override("font_size", 18 if compact_mode else 18)
	if hud_right_panel != null and is_instance_valid(hud_right_panel):
		hud_right_panel.offset_left = -386.0 if compact_mode else -382.0
		hud_right_panel.offset_top = 94.0 if compact_mode else 130.0
		hud_right_panel.offset_right = -76.0 if compact_mode else -18.0
		hud_right_panel.offset_bottom = 428.0 if compact_mode else 594.0
		hud_right_panel.custom_minimum_size = Vector2(310, 334) if compact_mode else Vector2(364, 464)
		var right_margin := hud_right_panel.get_node_or_null("RightMargin") as MarginContainer
		if right_margin != null:
			right_margin.add_theme_constant_override("margin_left", 10 if compact_mode else 16)
			right_margin.add_theme_constant_override("margin_top", 10 if compact_mode else 16)
			right_margin.add_theme_constant_override("margin_right", 10 if compact_mode else 16)
			right_margin.add_theme_constant_override("margin_bottom", 10 if compact_mode else 16)
		var right_content := hud_right_panel.get_node_or_null("RightMargin/RightScroll/RightContent") as VBoxContainer
		var right_scroll := hud_right_panel.get_node_or_null("RightMargin/RightScroll") as ScrollContainer
		if right_scroll != null:
			apply_detail_scrollbar_style(right_scroll, compact_mode)
		if right_content != null:
			right_content.add_theme_constant_override("separation", 5 if compact_mode else 10)
			var right_title := right_content.get_child(0) as Label if right_content.get_child_count() > 0 else null
			if right_title != null:
				right_title.add_theme_font_size_override("font_size", 16 if compact_mode else 20)
				safe_set_text(right_title, "构筑详情" if compact_mode else "构筑与遗物")
			var detail_summary := right_content.get_node_or_null("DetailSummary") as Label
			if detail_summary != null:
				detail_summary.add_theme_font_size_override("font_size", 14 if compact_mode else 17)
				detail_summary.max_lines_visible = 2 if compact_mode else 3
				detail_summary.clip_text = compact_mode
			var bottom_spacer := right_content.get_node_or_null("RightBottomSpacer") as Control
			if bottom_spacer != null:
				bottom_spacer.custom_minimum_size = Vector2(0, 7 if compact_mode else 12)
		var relic_slots_panel := hud_right_panel.get_node_or_null("RightMargin/RightScroll/RightContent/RelicSlots") as Panel
		if relic_slots_panel != null:
			relic_slots_panel.custom_minimum_size = Vector2(0, 74) if compact_mode else Vector2(0, 202)
			var relic_inner := relic_slots_panel.get_node_or_null("RelicInner") as MarginContainer
			if relic_inner != null:
				relic_inner.add_theme_constant_override("margin_left", 5 if compact_mode else 12)
				relic_inner.add_theme_constant_override("margin_top", 5 if compact_mode else 12)
				relic_inner.add_theme_constant_override("margin_right", 5 if compact_mode else 12)
				relic_inner.add_theme_constant_override("margin_bottom", 5 if compact_mode else 12)
			var relic_grid := relic_slots_panel.get_node_or_null("RelicInner/RelicGrid") as GridContainer
			if relic_grid != null:
				relic_grid.columns = 3 if compact_mode else 2
				relic_grid.add_theme_constant_override("h_separation", 4 if compact_mode else 10)
				relic_grid.add_theme_constant_override("v_separation", 4 if compact_mode else 10)
	if wave_label != null and is_instance_valid(wave_label):
		wave_label.add_theme_font_size_override("font_size", 16 if narrow_landscape else (18 if compact_mode else 19))
	if hud_left_panel != null and is_instance_valid(hud_left_panel):
		hud_left_panel.offset_left = 14.0 if compact_mode else 18.0
		hud_left_panel.offset_top = 58.0 if compact_mode else 62.0
		hud_left_panel.offset_right = 306.0 if compact_mode else 344.0
		hud_left_panel.offset_bottom = 250.0 if compact_mode else 306.0
		hud_left_panel.custom_minimum_size = Vector2(292, 192) if compact_mode else Vector2(326, 244)

	var status_card := hud_left_panel.get_node_or_null("LeftMargin/LeftContent/StatusCard") as PanelContainer if hud_left_panel != null else null
	if status_card != null:
		status_card.custom_minimum_size = Vector2(0, 86) if compact_mode else Vector2(0, 104)
	var status_margin := status_card.get_node_or_null("StatusMargin") as MarginContainer if status_card != null else null
	if status_margin != null:
		var margin := 8 if compact_mode else 10
		status_margin.add_theme_constant_override("margin_left", margin)
		status_margin.add_theme_constant_override("margin_top", margin)
		status_margin.add_theme_constant_override("margin_right", margin)
		status_margin.add_theme_constant_override("margin_bottom", margin)
	var status_row := status_card.get_node_or_null("StatusMargin/StatusRow") as HBoxContainer if status_card != null else null
	if status_row != null:
		status_row.add_theme_constant_override("separation", 8 if compact_mode else 10)
	var status_info := status_card.get_node_or_null("StatusMargin/StatusRow/StatusInfo") as VBoxContainer if status_card != null else null
	if status_info != null:
		status_info.add_theme_constant_override("separation", 3 if compact_mode else 5)
	var avatar_frame := status_card.get_node_or_null("StatusMargin/StatusRow/AvatarFrame") as Panel if status_card != null else null
	if avatar_frame != null:
		avatar_frame.custom_minimum_size = Vector2(56, 56) if compact_mode else Vector2(70, 70)
	if hud_status_avatar_label != null and is_instance_valid(hud_status_avatar_label):
		hud_status_avatar_label.add_theme_font_size_override("font_size", 24 if compact_mode else 30)
	if hud_status_title_label != null and is_instance_valid(hud_status_title_label):
		hud_status_title_label.add_theme_font_size_override("font_size", 14 if compact_mode else 16)
	if health_label != null and is_instance_valid(health_label):
		health_label.add_theme_font_size_override("font_size", 14 if compact_mode else 16)
	if kill_label != null and is_instance_valid(kill_label):
		kill_label.add_theme_font_size_override("font_size", 12 if compact_mode else 14)
	if time_label != null and is_instance_valid(time_label):
		time_label.add_theme_font_size_override("font_size", 12 if compact_mode else 14)
	if hud_status_health_bar != null and is_instance_valid(hud_status_health_bar):
		hud_status_health_bar.custom_minimum_size = Vector2(0, 10 if compact_mode else 14)
	if hud_status_skill_bar != null and is_instance_valid(hud_status_skill_bar):
		hud_status_skill_bar.custom_minimum_size = Vector2(0, 8 if compact_mode else 10)

	if threat_panel != null and is_instance_valid(threat_panel):
		threat_panel.custom_minimum_size = Vector2(0, 64) if compact_mode else Vector2(0, 118)
	var threat_inner := threat_panel.get_node_or_null("ThreatInner") as MarginContainer if threat_panel != null else null
	if threat_inner != null:
		threat_inner.add_theme_constant_override("margin_left", 9 if compact_mode else 14)
		threat_inner.add_theme_constant_override("margin_top", 6 if compact_mode else 12)
		threat_inner.add_theme_constant_override("margin_right", 9 if compact_mode else 14)
		threat_inner.add_theme_constant_override("margin_bottom", 6 if compact_mode else 12)
	var threat_content := threat_panel.get_node_or_null("ThreatInner/ThreatContent") as VBoxContainer if threat_panel != null else null
	if threat_content != null:
		threat_content.add_theme_constant_override("separation", 1 if compact_mode else 6)
	if threat_title_label != null and is_instance_valid(threat_title_label):
		threat_title_label.add_theme_font_size_override("font_size", 12 if compact_mode else 16)
	if threat_label != null and is_instance_valid(threat_label):
		threat_label.add_theme_font_size_override("font_size", 11 if compact_mode else 15)
		threat_label.autowrap_mode = TextServer.AUTOWRAP_OFF if compact_mode else TextServer.AUTOWRAP_WORD_SMART
		threat_label.clip_text = compact_mode
		threat_label.max_lines_visible = 1 if compact_mode else -1
	for label in [class_label, route_label, essence_label, skill_label, combat_state_label, build_label, relic_label, relic_status_label]:
		if label == null or not is_instance_valid(label):
			continue
		label.add_theme_font_size_override("font_size", 13 if compact_mode else 16)
		label.max_lines_visible = 2 if compact_mode else -1
	for relic_slot in [relic_slot_phoenix, relic_slot_titan, relic_slot_tempo, relic_slot_echo, relic_slot_mirror, relic_slot_rift]:
		if relic_slot == null or not is_instance_valid(relic_slot):
			continue
		relic_slot.custom_minimum_size = Vector2(0, 31) if compact_mode else Vector2(0, 50)
		relic_slot.add_theme_font_size_override("font_size", 10 if compact_mode else 15)
		relic_slot.max_lines_visible = 2

func get_player_avatar_badge_text() -> String:
	if player != null and is_instance_valid(player) and player.has_method("get_archetype_name"):
		var archetype_name := str(player.get_archetype_name()).strip_edges()
		if not archetype_name.is_empty():
			return archetype_name.left(1)
	return "守"

func update_compact_status_display() -> void:
	if player == null or not is_instance_valid(player):
		return

	if hud_status_title_label != null and is_instance_valid(hud_status_title_label):
		safe_set_text(hud_status_title_label, str(player.get_archetype_name()) if player.has_method("get_archetype_name") else "角色状态")
	if hud_status_avatar_label != null and is_instance_valid(hud_status_avatar_label):
		safe_set_text(hud_status_avatar_label, get_player_avatar_badge_text())

	safe_set_text(health_label, "%d / %d" % [player.current_health, player.max_health])

	if hud_status_health_bar != null and is_instance_valid(hud_status_health_bar):
		hud_status_health_bar.max_value = float(maxi(player.max_health, 1))
		hud_status_health_bar.value = float(player.current_health)

	if hud_status_skill_bar != null and is_instance_valid(hud_status_skill_bar):
		var skill_ratio := 1.0
		if player.skill_cooldown_duration > 0.0:
			skill_ratio = 1.0 - clamp(player.skill_cooldown_remaining / player.skill_cooldown_duration, 0.0, 1.0)
		hud_status_skill_bar.value = skill_ratio

func _on_hud_info_toggle_pressed() -> void:
	set_hud_info_panel_open(not hud_info_panel_open)

func set_hud_info_panel_open(is_open: bool) -> void:
	hud_info_panel_open = is_open
	apply_combat_hud_responsive_layout()
	if is_open:
		update_player_status_labels()
		update_hud_detail_summary()
	if hud_right_panel != null and is_instance_valid(hud_right_panel):
		hud_right_panel.visible = is_open
	if hud_info_toggle_button != null and is_instance_valid(hud_info_toggle_button):
		if is_mobile_compact_viewport():
			safe_set_text(hud_info_toggle_button, "收起" if is_open else "详情")
		else:
			safe_set_text(hud_info_toggle_button, "收起详情" if is_open else "展开详情")

func apply_touch_control_size_setting() -> void:
	var viewport_size := get_viewport_rect().size
	var compact_touch_layout := viewport_size.x < 900.0 or viewport_size.y <= 720.0
	var joystick_size := Vector2(188, 188) if large_touch_controls_enabled else Vector2(156, 156)
	if not compact_touch_layout:
		joystick_size = Vector2(204, 204) if large_touch_controls_enabled else Vector2(172, 172)
	var edge_gap := 14.0 if compact_touch_layout else 18.0
	var joystick_left := edge_gap
	var joystick_bottom := -get_touch_control_bottom_gap()
	if hud_virtual_joystick != null and is_instance_valid(hud_virtual_joystick):
		hud_virtual_joystick.offset_left = joystick_left
		hud_virtual_joystick.offset_right = joystick_left + joystick_size.x
		hud_virtual_joystick.offset_bottom = joystick_bottom
		hud_virtual_joystick.offset_top = joystick_bottom - joystick_size.y
	var action_width := 174.0 if large_touch_controls_enabled else 154.0
	var action_height := 214.0 if large_touch_controls_enabled else 188.0
	if not compact_touch_layout:
		action_width = 188.0 if large_touch_controls_enabled else 166.0
		action_height = 234.0 if large_touch_controls_enabled else 206.0
	var action_bottom_gap := get_touch_control_bottom_gap() + 6.0
	if hud_touch_action_host != null and is_instance_valid(hud_touch_action_host):
		hud_touch_action_host.add_theme_constant_override("separation", 10 if large_touch_controls_enabled else 8)
		hud_touch_action_host.offset_left = -action_width - edge_gap
		hud_touch_action_host.offset_top = -action_height - action_bottom_gap
		hud_touch_action_host.offset_right = -edge_gap
		hud_touch_action_host.offset_bottom = -action_bottom_gap
	if hud_skill_button != null and is_instance_valid(hud_skill_button):
		hud_skill_button.custom_minimum_size = Vector2(174, 76) if large_touch_controls_enabled else Vector2(154, 64)
		if not compact_touch_layout:
			hud_skill_button.custom_minimum_size = Vector2(188, 84) if large_touch_controls_enabled else Vector2(166, 72)
	if hud_attack_button != null and is_instance_valid(hud_attack_button):
		hud_attack_button.custom_minimum_size = Vector2(174, 128) if large_touch_controls_enabled else Vector2(154, 116)
		if not compact_touch_layout:
			hud_attack_button.custom_minimum_size = Vector2(188, 140) if large_touch_controls_enabled else Vector2(166, 126)
	apply_touch_safe_area_layout()

func get_touch_control_bottom_gap() -> float:
	var viewport_height := get_viewport_rect().size.y
	if viewport_height < 620.0:
		return 88.0
	return 66.0

func apply_touch_controls_visibility_setting(combat_hud_is_visible: bool = true) -> void:
	touch_controls_visible_enabled = should_show_touch_controls_for_mode()
	var should_show_touch_controls := combat_hud_is_visible and touch_controls_visible_enabled
	if hud_virtual_joystick != null and is_instance_valid(hud_virtual_joystick):
		hud_virtual_joystick.visible = should_show_touch_controls
		if not should_show_touch_controls and hud_virtual_joystick.has_method("reset_joystick"):
			hud_virtual_joystick.reset_joystick()
	if hud_touch_action_host != null and is_instance_valid(hud_touch_action_host):
		hud_touch_action_host.visible = should_show_touch_controls
	apply_touch_safe_area_layout()
	if not should_show_touch_controls:
		_on_virtual_attack_button_up()

func apply_touch_safe_area_layout() -> void:
	if hud_bottom_margin == null or not is_instance_valid(hud_bottom_margin):
		return
	var viewport_size := get_viewport_rect().size
	var touch_controls_are_visible := false
	if hud_virtual_joystick != null and is_instance_valid(hud_virtual_joystick):
		touch_controls_are_visible = touch_controls_are_visible or hud_virtual_joystick.visible
	if hud_touch_action_host != null and is_instance_valid(hud_touch_action_host):
		touch_controls_are_visible = touch_controls_are_visible or hud_touch_action_host.visible
	var compact_hint := touch_controls_are_visible and (viewport_size.x < 900.0 or viewport_size.y <= 720.0)
	var has_hint_text := has_hud_hint_text()

	var left_margin := 14
	var right_margin := 14
	var bottom_panel_height := 58.0
	var compact_panel_width := 0.0
	if touch_controls_are_visible:
		var compact_width := viewport_size.x < 900.0 or viewport_size.y <= 720.0
		var joystick_width := 188 if large_touch_controls_enabled else 156
		var action_width := 174 if large_touch_controls_enabled else 148
		if not compact_width:
			joystick_width = 204 if large_touch_controls_enabled else 172
			action_width = 188 if large_touch_controls_enabled else 162
		left_margin = joystick_width + (16 if compact_width else 32)
		right_margin = action_width + (20 if compact_width else 40)
		bottom_panel_height = 42.0 if compact_width else 58.0
		if compact_width:
			compact_panel_width = clampf(viewport_size.x - float(left_margin + right_margin), 420.0, 860.0)
			left_margin = 10
			right_margin = 10

	hud_bottom_margin.add_theme_constant_override("margin_left", left_margin)
	var vertical_margin := 3 if compact_hint else 10
	hud_bottom_margin.add_theme_constant_override("margin_top", vertical_margin)
	hud_bottom_margin.add_theme_constant_override("margin_right", right_margin)
	hud_bottom_margin.add_theme_constant_override("margin_bottom", vertical_margin)
	if hud_bottom_panel != null and is_instance_valid(hud_bottom_panel):
		var show_hint_panel := has_hint_text and should_show_hud_hint_panel()
		hud_bottom_panel.visible = show_hint_panel
		if show_hint_panel:
			if compact_hint and compact_panel_width > 0.0:
				hud_bottom_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
				hud_bottom_panel.custom_minimum_size = Vector2(compact_panel_width, bottom_panel_height)
			else:
				hud_bottom_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				hud_bottom_panel.custom_minimum_size = Vector2(0, bottom_panel_height)
			apply_surface_panel_style(hud_bottom_panel, Color(0.054902, 0.07451, 0.117647, 0.9), Color(0.25098, 0.337255, 0.501961, 0.95))
		else:
			hud_bottom_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			hud_bottom_panel.custom_minimum_size = Vector2.ZERO
			hud_bottom_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	if hint_label != null and is_instance_valid(hint_label):
		hint_label.visible = has_hint_text and should_show_hud_hint_panel()
		hint_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
		hint_label.custom_minimum_size = Vector2(0, 30 if compact_hint else 36)
		hint_label.add_theme_font_size_override("font_size", 13 if compact_hint else 18)
		hint_label.add_theme_color_override("font_color", Color(0.847059, 0.901961, 1.0, 1.0) if compact_hint else Color(0.721569, 0.788235, 0.87451, 1.0))
		hint_label.autowrap_mode = TextServer.AUTOWRAP_OFF if compact_hint else TextServer.AUTOWRAP_WORD_SMART
		hint_label.max_lines_visible = 1 if compact_hint else -1
		hint_label.clip_text = compact_hint

func should_show_touch_controls_for_mode() -> bool:
	match touch_controls_mode:
		"show":
			return true
		"hide":
			return false
		_:
			return is_touch_or_mobile_environment()

func is_touch_or_mobile_environment() -> bool:
	var platform_name := OS.get_name()
	if ["Android", "iOS", "Web"].has(platform_name):
		return true
	return DisplayServer.is_touchscreen_available()

func update_touch_action_buttons() -> void:
	apply_touch_control_size_setting()
	apply_touch_controls_visibility_setting(not is_game_over and not is_paused_game)
	if hud_attack_button != null and is_instance_valid(hud_attack_button):
		safe_set_text(hud_attack_button, "普攻\n按住")
		hud_attack_button.add_theme_font_size_override("font_size", 29 if large_touch_controls_enabled else 25)
		apply_action_button_theme(
			hud_attack_button,
			Color(0.905882, 0.45098, 0.196078, 0.96),
			Color(1.0, 0.745098, 0.47451, 0.96),
			Color(1.0, 0.972549, 0.92549, 1.0)
		)
	if hud_skill_button == null or not is_instance_valid(hud_skill_button):
		return
	var skill_ready := true
	var skill_button_text := "技能\n点按"
	if player != null and is_instance_valid(player):
		skill_ready = player.skill_cooldown_remaining <= 0.0
		if player.has_method("get_active_skill_name"):
			var skill_name := str(player.get_active_skill_name())
			if skill_ready:
				skill_button_text = "%s\n点按" % skill_name
			else:
				skill_button_text = "%s\n冷却 %.1fs" % [skill_name, player.skill_cooldown_remaining]
	hud_skill_button.disabled = not skill_ready
	safe_set_text(hud_skill_button, skill_button_text)
	hud_skill_button.add_theme_font_size_override("font_size", 21 if large_touch_controls_enabled else 18)
	if skill_ready:
		apply_action_button_theme(
			hud_skill_button,
			Color(0.137255, 0.396078, 0.733333, 0.96),
			Color(0.482353, 0.764706, 1.0, 0.96),
			Color(0.941176, 0.972549, 1.0, 1.0)
		)
	else:
		apply_action_button_theme(
			hud_skill_button,
			Color(0.113725, 0.156863, 0.235294, 0.9),
			Color(0.301961, 0.396078, 0.564706, 0.88),
			Color(0.772549, 0.827451, 0.901961, 1.0)
		)

func get_run_control_hint_text() -> String:
	var control_text := get_touch_entry_hint_text()
	if control_text.is_empty():
		control_text = GAME_HINT_TEXT
	if is_compact_hud_hint_layout():
		if control_text == GAME_HINT_TEXT:
			return "移动躲包围，按住攻击；技能留给远程、精英或 Boss。"
		return "左摇杆移动 · 右侧按住普攻 · 技能亮起点按"
	if not detailed_control_hints_enabled:
		return "%s\n简洁提示：优先躲开包围，技能留给精英、远程或 Boss 压力点。" % control_text
	var archetype_id := RunState.selected_archetype_id
	var skill_text := "技能就绪时优先打进敌群密集处"
	var build_text := "升级优先补当前短板，拿到职业强化后围绕它成型"
	var loop_text := "清完一波会进入升级或事件选择；Boss 后拿遗物，失败也会带回精华强化营地"
	match archetype_id:
		"warden":
			skill_text = "震地冲击贴近敌群释放，命中后回血"
			build_text = "优先生命、反震和护佑，稳住正面换血"
		"ranger":
			skill_text = "猎手齐射朝精英或火力线释放"
			build_text = "优先射速、移速和追猎连射，保持拉扯输出"
		"arcanist":
			skill_text = "奥术星环等敌群贴近时清场"
			build_text = "优先技能威力、冷却和法术编织，放大爆发窗口"
		"tempest":
			skill_text = "连锁雷印优先点高威胁远程或精英"
			build_text = "优先冷却、移速和雷鸣导流，滚起连锁节奏"
	return "%s\n开局目标：%s；%s。\n循环提示：%s。" % [control_text, skill_text, build_text, loop_text]

func get_touch_entry_hint_text() -> String:
	if hud_virtual_joystick == null or not is_instance_valid(hud_virtual_joystick) or not hud_virtual_joystick.visible:
		return ""
	if is_compact_hud_hint_layout():
		return "触控：左摇杆 · 右普攻 · 技能点按"
	return "触控：左下摇杆移动，右下按住普攻，技能亮起时点按；暂停里可切换大按钮/常显"

func apply_action_button_theme(button: Button, background: Color, border: Color, font_color: Color) -> void:
	var hover_background := background.lightened(0.08)
	var pressed_background := background.darkened(0.08)
	button.add_theme_stylebox_override("normal", build_tight_stylebox(background, border, 18, 2, 10))
	button.add_theme_stylebox_override("hover", build_tight_stylebox(hover_background, border.lightened(0.08), 18, 2, 10))
	button.add_theme_stylebox_override("pressed", build_tight_stylebox(pressed_background, border, 18, 2, 10))
	button.add_theme_stylebox_override("focus", build_tight_stylebox(hover_background, border.lightened(0.12), 18, 2, 10))
	button.add_theme_color_override("font_color", font_color)
	button.add_theme_color_override("font_hover_color", font_color)
	button.add_theme_color_override("font_pressed_color", font_color)
	button.add_theme_color_override("font_focus_color", font_color)

func apply_pause_setting_button_theme(button: Button, active_level: int = 0) -> void:
	if button == null or not is_instance_valid(button):
		return
	var background := Color(0.113725, 0.168627, 0.278431, 0.96)
	var border := Color(0.498039, 0.619608, 0.85098, 0.94)
	var font := Color(0.92549, 0.964706, 1.0, 1.0)
	match active_level:
		1:
			background = Color(0.133333, 0.27451, 0.231373, 0.98)
			border = Color(0.470588, 0.87451, 0.678431, 0.95)
			font = Color(0.898039, 1.0, 0.941176, 1.0)
		2:
			background = Color(0.298039, 0.203922, 0.105882, 0.98)
			border = Color(0.956863, 0.709804, 0.34902, 0.96)
			font = Color(1.0, 0.956863, 0.862745, 1.0)
		3:
			background = Color(0.188235, 0.129412, 0.203922, 0.98)
			border = Color(0.756863, 0.552941, 0.94902, 0.92)
			font = Color(0.964706, 0.917647, 1.0, 1.0)
	apply_action_button_theme(button, background, border, font)

func apply_pause_button_themes() -> void:
	if resume_button != null and is_instance_valid(resume_button):
		apply_action_button_theme(
			resume_button,
			Color(0.905882, 0.45098, 0.196078, 0.96),
			Color(1.0, 0.745098, 0.47451, 0.96),
			Color(1.0, 0.972549, 0.92549, 1.0)
		)
	apply_pause_setting_button_theme(pause_hint_mode_button, 1 if detailed_control_hints_enabled else 0)
	apply_pause_setting_button_theme(pause_touch_size_button, 2 if large_touch_controls_enabled else 0)
	apply_pause_setting_button_theme(pause_touch_visibility_button, 1 if touch_controls_mode == "show" else 3 if touch_controls_mode == "hide" else 0)
	apply_pause_setting_button_theme(pause_volume_button, 3 if master_volume_percent <= 0 else 2 if master_volume_percent < 100 else 0)
	var restart_confirm := pause_restart_confirm_pending
	var menu_confirm := pause_menu_exit_confirm_pending
	if pause_restart_button != null and is_instance_valid(pause_restart_button):
		apply_action_button_theme(
			pause_restart_button,
			Color(0.905882, 0.45098, 0.196078, 0.96) if restart_confirm else Color(0.105882, 0.133333, 0.207843, 0.94),
			Color(1.0, 0.745098, 0.47451, 0.96) if restart_confirm else Color(0.368627, 0.45098, 0.627451, 0.9),
			Color(1.0, 0.972549, 0.92549, 1.0) if restart_confirm else Color(0.835294, 0.878431, 0.945098, 1.0)
		)
	if pause_menu_button != null and is_instance_valid(pause_menu_button):
		apply_action_button_theme(
			pause_menu_button,
			Color(0.905882, 0.45098, 0.196078, 0.96) if menu_confirm else Color(0.105882, 0.133333, 0.207843, 0.94),
			Color(1.0, 0.745098, 0.47451, 0.96) if menu_confirm else Color(0.368627, 0.45098, 0.627451, 0.9),
			Color(1.0, 0.972549, 0.92549, 1.0) if menu_confirm else Color(0.835294, 0.878431, 0.945098, 1.0)
		)
	if pause_danger_label != null and is_instance_valid(pause_danger_label):
		safe_set_text(pause_danger_label, get_pause_danger_label_text())
		pause_danger_label.add_theme_color_override("font_color", Color(1.0, 0.74902, 0.47451, 1.0) if restart_confirm or menu_confirm else Color(0.768627, 0.823529, 0.901961, 0.92))
	if pause_hint_label != null and is_instance_valid(pause_hint_label):
		pause_hint_label.add_theme_color_override("font_color", Color(1.0, 0.843137, 0.658824, 1.0) if restart_confirm or menu_confirm else Color(0.87451, 0.905882, 0.964706, 1.0))

func setup_game_over_screen() -> void:
	game_over_backdrop = ColorRect.new()
	game_over_backdrop.name = "GameOverBackdrop"
	game_over_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	game_over_backdrop.color = Color(0.019608, 0.027451, 0.047059, 0.78)
	apply_full_rect_layout(game_over_backdrop)
	game_over_backdrop.visible = false
	hud_overlay_layer.add_child(game_over_backdrop)

	game_over_panel = PanelContainer.new()
	game_over_panel.name = "GameOverPanel"
	game_over_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	game_over_panel.visible = false
	set_centered_control_rect(game_over_panel, Vector2(920, 560))
	game_over_panel.add_theme_stylebox_override("panel", build_tight_stylebox(
		Color(0.05098, 0.07451, 0.12549, 0.97),
		Color(0.34902, 0.443137, 0.65098, 0.95),
		24,
		2,
		14
	))
	hud_overlay_layer.add_child(game_over_panel)

	var outer_margin := create_margin_container("GameOverMargin", game_over_panel, 28, 26, 28, 24)
	var content := VBoxContainer.new()
	content.name = "GameOverContent"
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 16)
	outer_margin.add_child(content)

	game_over_label.reparent(content, false)
	game_over_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	game_over_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	game_over_label.add_theme_font_size_override("font_size", 46)
	game_over_label.add_theme_color_override("font_color", Color(1.0, 0.784314, 0.286275, 1.0))
	game_over_label.custom_minimum_size = Vector2(0, 58)

	game_over_meta_label = Label.new()
	game_over_meta_label.name = "GameOverMeta"
	game_over_meta_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	game_over_meta_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	game_over_meta_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	game_over_meta_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	game_over_meta_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	game_over_meta_label.add_theme_font_size_override("font_size", 18)
	game_over_meta_label.add_theme_color_override("font_color", Color(0.654902, 0.878431, 0.972549, 1.0))
	content.add_child(game_over_meta_label)

	var summary_panel := PanelContainer.new()
	summary_panel.name = "GameOverSummaryPanel"
	summary_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	summary_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	summary_panel.custom_minimum_size = Vector2(0, 240)
	summary_panel.add_theme_stylebox_override("panel", build_tight_stylebox(
		Color(0.070588, 0.101961, 0.160784, 0.94),
		Color(0.25098, 0.32549, 0.486275, 0.92),
		20,
		1,
		12
	))
	content.add_child(summary_panel)

	var summary_margin := create_margin_container("GameOverSummaryMargin", summary_panel, 18, 18, 18, 18)
	var summary_scroll := ScrollContainer.new()
	summary_scroll.name = "GameOverSummaryScroll"
	summary_scroll.mouse_filter = Control.MOUSE_FILTER_STOP
	summary_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	summary_margin.add_child(summary_scroll)

	game_over_stats.reparent(summary_scroll, false)
	game_over_stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	game_over_stats.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	game_over_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	game_over_stats.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	game_over_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	game_over_stats.add_theme_font_size_override("font_size", 22)
	game_over_stats.add_theme_constant_override("line_spacing", 5)
	game_over_stats.add_theme_color_override("font_color", Color(0.976471, 0.937255, 0.85098, 1.0))
	game_over_stats.custom_minimum_size = Vector2(0, 0)

	game_over_action_hint_label = Label.new()
	game_over_action_hint_label.name = "GameOverActionHint"
	game_over_action_hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	game_over_action_hint_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	game_over_action_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	game_over_action_hint_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	game_over_action_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	game_over_action_hint_label.add_theme_font_size_override("font_size", 15)
	game_over_action_hint_label.add_theme_constant_override("line_spacing", 1)
	game_over_action_hint_label.add_theme_color_override("font_color", Color(1.0, 0.835294, 0.552941, 1.0))
	game_over_action_hint_label.add_theme_stylebox_override("normal", build_tight_stylebox(
		Color(0.121569, 0.14902, 0.207843, 0.82),
		Color(0.486275, 0.384314, 0.231373, 0.82),
		14,
		1,
		8
	))
	game_over_action_hint_label.custom_minimum_size = Vector2(0, 42)
	content.add_child(game_over_action_hint_label)

	var button_row := HBoxContainer.new()
	button_row.name = "GameOverButtons"
	button_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button_row.alignment = BoxContainer.ALIGNMENT_CENTER
	button_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button_row.add_theme_constant_override("separation", 16)
	content.add_child(button_row)

	restart_button.reparent(button_row, false)
	restart_button.custom_minimum_size = Vector2(220, 54)
	restart_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	restart_button.add_theme_font_size_override("font_size", 24)
	apply_action_button_theme(
		restart_button,
		Color(0.905882, 0.45098, 0.196078, 0.96),
		Color(1.0, 0.745098, 0.47451, 0.96),
		Color(1.0, 0.972549, 0.92549, 1.0)
	)

	menu_button.reparent(button_row, false)
	menu_button.custom_minimum_size = Vector2(220, 54)
	menu_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	menu_button.add_theme_font_size_override("font_size", 22)
	apply_action_button_theme(
		menu_button,
		Color(0.113725, 0.168627, 0.278431, 0.96),
		Color(0.498039, 0.619608, 0.85098, 0.94),
		Color(0.92549, 0.964706, 1.0, 1.0)
	)

func set_combat_hud_visible(is_visible: bool) -> void:
	for control in [hud_left_panel, hud_bottom_panel, hud_wave_host, hud_boss_host, hud_info_toggle_button]:
		if control != null and is_instance_valid(control):
			control.visible = is_visible
	apply_touch_controls_visibility_setting(is_visible)
	if hud_right_panel != null and is_instance_valid(hud_right_panel):
		hud_right_panel.visible = is_visible and hud_info_panel_open

func _on_virtual_joystick_vector_changed(input_vector: Vector2) -> void:
	if player == null or not is_instance_valid(player):
		return
	if player.has_method("set_virtual_move_vector"):
		player.set_virtual_move_vector(input_vector)

func _on_virtual_attack_button_down() -> void:
	if player == null or not is_instance_valid(player):
		return
	if player.has_method("set_virtual_attack_pressed"):
		player.set_virtual_attack_pressed(true)

func _on_virtual_attack_button_up() -> void:
	if player == null or not is_instance_valid(player):
		return
	if player.has_method("set_virtual_attack_pressed"):
		player.set_virtual_attack_pressed(false)

func _on_virtual_skill_button_pressed() -> void:
	if player == null or not is_instance_valid(player):
		return
	if player.has_method("trigger_virtual_skill"):
		player.trigger_virtual_skill()
	update_touch_action_buttons()

func set_game_over_screen_visible(is_visible: bool) -> void:
	if game_over_backdrop != null and is_instance_valid(game_over_backdrop):
		game_over_backdrop.visible = is_visible
	if game_over_panel != null and is_instance_valid(game_over_panel):
		if is_visible:
			apply_game_over_responsive_layout()
		game_over_panel.visible = is_visible

func set_pause_screen_visible(is_visible: bool) -> void:
	if pause_backdrop != null and is_instance_valid(pause_backdrop):
		pause_backdrop.visible = is_visible
	if pause_panel != null and is_instance_valid(pause_panel):
		pause_panel.visible = is_visible

func set_choice_screen_visible(is_visible: bool) -> void:
	if choice_backdrop != null and is_instance_valid(choice_backdrop):
		choice_backdrop.visible = is_visible

func apply_game_over_responsive_layout() -> void:
	if game_over_panel == null or not is_instance_valid(game_over_panel):
		return
	var viewport_size := get_viewport_rect().size
	var compact_mode := is_mobile_compact_viewport()
	var panel_width := clampf(viewport_size.x - (40.0 if compact_mode else 36.0), 360.0, 860.0 if compact_mode else 920.0)
	var panel_height := clampf(viewport_size.y - (40.0 if compact_mode else 36.0), 380.0, 444.0 if compact_mode else 560.0)
	set_centered_control_rect(game_over_panel, Vector2(panel_width, panel_height))
	var outer_margin := game_over_panel.get_node_or_null("GameOverMargin") as MarginContainer
	if outer_margin != null:
		var margin := 16 if compact_mode else 28
		outer_margin.add_theme_constant_override("margin_left", margin)
		outer_margin.add_theme_constant_override("margin_top", 14 if compact_mode else 26)
		outer_margin.add_theme_constant_override("margin_right", margin)
		outer_margin.add_theme_constant_override("margin_bottom", 14 if compact_mode else 24)
	var content := game_over_panel.get_node_or_null("GameOverMargin/GameOverContent") as VBoxContainer
	if content != null:
		content.add_theme_constant_override("separation", 7 if compact_mode else 16)
		var summary_panel_for_order := content.get_node_or_null("GameOverSummaryPanel") as PanelContainer
		var action_hint_for_order := content.get_node_or_null("GameOverActionHint") as Label
		var button_row_for_order := content.get_node_or_null("GameOverButtons") as HBoxContainer
		if compact_mode:
			if action_hint_for_order != null:
				content.move_child(action_hint_for_order, 2)
			if summary_panel_for_order != null:
				content.move_child(summary_panel_for_order, 3)
			if button_row_for_order != null:
				content.move_child(button_row_for_order, 4)
		else:
			if summary_panel_for_order != null:
				content.move_child(summary_panel_for_order, 2)
			if action_hint_for_order != null:
				content.move_child(action_hint_for_order, 3)
			if button_row_for_order != null:
				content.move_child(button_row_for_order, 4)
	var summary_panel := game_over_panel.get_node_or_null("GameOverMargin/GameOverContent/GameOverSummaryPanel") as PanelContainer
	if summary_panel != null:
		summary_panel.custom_minimum_size = Vector2(0, 126 if compact_mode else 224)
	var summary_margin := game_over_panel.get_node_or_null("GameOverMargin/GameOverContent/GameOverSummaryPanel/GameOverSummaryMargin") as MarginContainer
	if summary_margin != null:
		var summary_pad := 10 if compact_mode else 18
		summary_margin.add_theme_constant_override("margin_left", summary_pad)
		summary_margin.add_theme_constant_override("margin_top", 8 if compact_mode else summary_pad)
		summary_margin.add_theme_constant_override("margin_right", summary_pad)
		summary_margin.add_theme_constant_override("margin_bottom", 8 if compact_mode else summary_pad)
	var button_row := game_over_panel.get_node_or_null("GameOverMargin/GameOverContent/GameOverButtons") as HBoxContainer
	if button_row != null:
		button_row.add_theme_constant_override("separation", 16 if compact_mode else 16)
	if game_over_label != null and is_instance_valid(game_over_label):
		game_over_label.add_theme_font_size_override("font_size", 27 if compact_mode else 46)
		game_over_label.custom_minimum_size = Vector2(0, 32 if compact_mode else 58)
	if game_over_meta_label != null and is_instance_valid(game_over_meta_label):
		game_over_meta_label.add_theme_font_size_override("font_size", 13 if compact_mode else 18)
	if game_over_stats != null and is_instance_valid(game_over_stats):
		game_over_stats.add_theme_font_size_override("font_size", 13 if compact_mode else 22)
		game_over_stats.add_theme_constant_override("line_spacing", 1 if compact_mode else 5)
	if game_over_action_hint_label != null and is_instance_valid(game_over_action_hint_label):
		game_over_action_hint_label.add_theme_font_size_override("font_size", 12 if compact_mode else 15)
		game_over_action_hint_label.add_theme_constant_override("line_spacing", 0 if compact_mode else 1)
		game_over_action_hint_label.custom_minimum_size = Vector2(0, 42 if compact_mode else 50)
		game_over_action_hint_label.max_lines_visible = 2
		game_over_action_hint_label.clip_text = compact_mode
	if restart_button != null and is_instance_valid(restart_button):
		restart_button.custom_minimum_size = Vector2(216, 50) if compact_mode else Vector2(220, 54)
		restart_button.add_theme_font_size_override("font_size", 20 if compact_mode else 24)
	if menu_button != null and is_instance_valid(menu_button):
		menu_button.custom_minimum_size = Vector2(216, 50) if compact_mode else Vector2(220, 54)
		menu_button.add_theme_font_size_override("font_size", 19 if compact_mode else 22)

func update_game_over_meta_label() -> void:
	if game_over_meta_label == null or not is_instance_valid(game_over_meta_label):
		return
	safe_set_text(game_over_meta_label, "坚持 %s  |  第 %d 波  |  击杀 %d  |  精华 %d" % [
		format_time(elapsed_time),
		current_wave,
		kill_count,
		essence_count
	])

func ellipsize_summary_line(text: String, limit: int) -> String:
	var normalized := text.replace("\n", " ").replace("  ", " ").strip_edges()
	if normalized.length() <= limit:
		return normalized
	return normalized.substr(0, maxi(limit - 3, 0)) + "..."

func append_game_over_section(lines: Array[String], title: String, entries: Array[String]) -> void:
	var visible_entries: Array[String] = []
	for entry in entries:
		var resolved_entry := str(entry).strip_edges()
		if not resolved_entry.is_empty():
			visible_entries.append(resolved_entry)
	if visible_entries.is_empty():
		return
	if not lines.is_empty():
		lines.append("")
	lines.append("【%s】" % title)
	for entry in visible_entries:
		lines.append("  %s" % entry)

func layout_event_panel() -> void:
	event_panel.custom_minimum_size = Vector2(1000, 560)
	event_panel.size = Vector2(1000, 560)

	var inner := MarginContainer.new()
	inner.name = "EventInner"
	apply_full_rect_layout(inner)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_theme_constant_override("margin_left", 26)
	inner.add_theme_constant_override("margin_top", 24)
	inner.add_theme_constant_override("margin_right", 26)
	inner.add_theme_constant_override("margin_bottom", 24)
	event_panel.add_child(inner)

	var content := VBoxContainer.new()
	content.name = "EventContent"
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 14)
	inner.add_child(content)

	event_title_label.reparent(content, false)
	event_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	event_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	event_title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	event_title_label.add_theme_font_size_override("font_size", 38)

	event_info_label.reparent(content, false)
	event_info_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	event_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	event_info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	event_info_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	event_info_label.custom_minimum_size = Vector2(0, 92)
	event_info_label.add_theme_font_size_override("font_size", 18)
	event_info_label.add_theme_color_override("font_color", Color(0.87451, 0.905882, 0.964706, 1.0))
	event_info_label.visible = true

	var cards_scroll := ScrollContainer.new()
	cards_scroll.name = "EventCardsScroll"
	cards_scroll.mouse_filter = Control.MOUSE_FILTER_STOP
	cards_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(cards_scroll)

	var cards_row := HBoxContainer.new()
	cards_row.name = "EventCards"
	cards_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cards_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cards_row.add_theme_constant_override("separation", 18)
	cards_scroll.add_child(cards_row)

	for button in [event_option_a_button, event_option_b_button, event_option_c_button]:
		if button == null or not is_instance_valid(button):
			continue
		button.reparent(cards_row, false)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.size_flags_vertical = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size = Vector2(0, 320)
		button.focus_mode = Control.FOCUS_NONE
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.flat = true
		safe_set_text(button, "")
		ensure_event_card_content(button)

	var scroll_hint := Label.new()
	scroll_hint.name = "EventScrollHint"
	scroll_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scroll_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	scroll_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	scroll_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	scroll_hint.add_theme_font_size_override("font_size", 13)
	scroll_hint.add_theme_color_override("font_color", Color(0.74902, 0.823529, 0.933333, 0.92))
	scroll_hint.visible = false
	content.add_child(scroll_hint)

	event_highlight_label.reparent(content, false)
	event_highlight_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	event_highlight_label.custom_minimum_size = Vector2(0, 52)
	event_highlight_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	event_highlight_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	event_highlight_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	event_highlight_label.add_theme_font_size_override("font_size", 15)
	event_highlight_label.add_theme_color_override("font_color", Color(0.803922, 0.839216, 0.878431, 1.0))

func apply_event_panel_compact_mode(compact_mode: bool) -> void:
	var inner := event_panel.get_node_or_null("EventInner") as MarginContainer
	if inner != null:
		inner.add_theme_constant_override("margin_left", 20 if compact_mode else 26)
		inner.add_theme_constant_override("margin_top", 16 if compact_mode else 24)
		inner.add_theme_constant_override("margin_right", 20 if compact_mode else 26)
		inner.add_theme_constant_override("margin_bottom", 16 if compact_mode else 24)
	var content := event_panel.get_node_or_null("EventInner/EventContent") as VBoxContainer
	if content != null:
		content.add_theme_constant_override("separation", 8 if compact_mode else 14)
	event_title_label.add_theme_font_size_override("font_size", 23 if compact_mode else 38)
	event_info_label.custom_minimum_size = Vector2(0, 28 if compact_mode else 92)
	event_info_label.add_theme_font_size_override("font_size", 12 if compact_mode else 18)
	event_highlight_label.custom_minimum_size = Vector2(0, 36 if compact_mode else 52)
	event_highlight_label.add_theme_font_size_override("font_size", 12 if compact_mode else 15)
	var cards_row := event_panel.get_node_or_null("EventInner/EventContent/EventCardsScroll/EventCards") as HBoxContainer
	if cards_row != null:
		cards_row.add_theme_constant_override("separation", 12 if compact_mode else 18)
		cards_row.custom_minimum_size = Vector2(684, 0) if compact_mode else Vector2.ZERO
	var scroll_hint := event_panel.get_node_or_null("EventInner/EventContent/EventScrollHint") as Label
	if scroll_hint != null:
		scroll_hint.visible = compact_mode
		scroll_hint.custom_minimum_size = Vector2(0, 16 if compact_mode else 0)
		safe_set_text(scroll_hint, get_compact_choice_scroll_hint("event") if compact_mode else "")
	for button in [event_option_a_button, event_option_b_button, event_option_c_button]:
		if button == null or not is_instance_valid(button):
			continue
		button.custom_minimum_size = Vector2(0, 212 if compact_mode else 320)
		apply_card_compact_mode(button, compact_mode, 16, 26, 94, 118)

func ensure_event_card_content(button: Button) -> void:
	if button.has_node("CardMargin"):
		return

	var margin := MarginContainer.new()
	margin.name = "CardMargin"
	apply_full_rect_layout(margin)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	button.add_child(margin)

	var content := VBoxContainer.new()
	content.name = "CardContent"
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 12)
	margin.add_child(content)

	var badge_label := Label.new()
	badge_label.name = "Badge"
	badge_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge_label.add_theme_font_size_override("font_size", 15)
	content.add_child(badge_label)

	var top_spacer := Control.new()
	top_spacer.name = "TopSpacer"
	top_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(top_spacer)

	var title_label := Label.new()
	title_label.name = "Title"
	title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_label.add_theme_font_size_override("font_size", 26)
	content.add_child(title_label)

	var bottom_spacer := Control.new()
	bottom_spacer.name = "BottomSpacer"
	bottom_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(bottom_spacer)

	var divider := ColorRect.new()
	divider.name = "Divider"
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	divider.custom_minimum_size = Vector2(0, 2)
	divider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(divider)

	var description_panel := PanelContainer.new()
	description_panel.name = "DescriptionPanel"
	description_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	description_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	description_panel.custom_minimum_size = Vector2(0, 118)
	content.add_child(description_panel)

	var description_label := Label.new()
	description_label.name = "Description"
	description_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	description_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	description_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	description_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	description_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description_label.add_theme_font_size_override("font_size", 16)
	description_panel.add_child(description_label)

func get_event_card_palette(event_id: String, is_recommended: bool = false, is_disabled: bool = false) -> Dictionary:
	if is_disabled:
		return {
			"card_bg": Color(0.121569, 0.145098, 0.203922, 0.92),
			"card_border": Color(0.313725, 0.352941, 0.439216, 0.72),
			"card_shadow": Color(0.0, 0.0, 0.0, 0.18),
			"desc_bg": Color(0.180392, 0.215686, 0.294118, 0.95),
			"desc_border": Color(0.313725, 0.352941, 0.439216, 0.72),
			"badge_color": Color(0.678431, 0.729412, 0.815686, 0.92),
			"title_color": Color(0.909804, 0.92549, 0.960784, 0.92),
			"body_color": Color(0.760784, 0.796078, 0.870588, 0.9),
			"divider_color": Color(0.345098, 0.380392, 0.470588, 0.72)
		}

	var palette := {}
	match event_id:
		"sanctuary":
			palette = {
				"card_bg": Color(0.133333, 0.219608, 0.239216, 0.98),
				"card_border": Color(0.592157, 0.878431, 0.831373, 0.95),
				"card_shadow": Color(0.062745, 0.141176, 0.145098, 0.30),
				"desc_bg": Color(0.219608, 0.443137, 0.505882, 0.98),
				"desc_border": Color(0.643137, 0.905882, 0.87451, 0.95),
				"badge_color": Color(0.835294, 0.988235, 0.952941, 1.0),
				"title_color": Color(0.956863, 1.0, 0.988235, 1.0),
				"body_color": Color(0.909804, 0.984314, 0.972549, 1.0),
				"divider_color": Color(0.603922, 0.886275, 0.847059, 0.92)
			}
		"supply_cache":
			palette = {
				"card_bg": Color(0.180392, 0.14902, 0.086275, 0.98),
				"card_border": Color(0.960784, 0.784314, 0.470588, 0.95),
				"card_shadow": Color(0.172549, 0.113725, 0.039216, 0.28),
				"desc_bg": Color(0.462745, 0.34902, 0.176471, 0.98),
				"desc_border": Color(0.984314, 0.823529, 0.560784, 0.95),
				"badge_color": Color(1.0, 0.921569, 0.733333, 1.0),
				"title_color": Color(1.0, 0.980392, 0.917647, 1.0),
				"body_color": Color(0.988235, 0.952941, 0.878431, 1.0),
				"divider_color": Color(0.960784, 0.784314, 0.47451, 0.92)
			}
		"overclock_forge":
			palette = {
				"card_bg": Color(0.27451, 0.145098, 0.113725, 0.98),
				"card_border": Color(1.0, 0.65098, 0.447059, 0.95),
				"card_shadow": Color(0.203922, 0.090196, 0.07451, 0.28),
				"desc_bg": Color(0.580392, 0.298039, 0.211765, 0.98),
				"desc_border": Color(1.0, 0.721569, 0.533333, 0.95),
				"badge_color": Color(1.0, 0.85098, 0.760784, 1.0),
				"title_color": Color(1.0, 0.964706, 0.933333, 1.0),
				"body_color": Color(1.0, 0.929412, 0.890196, 1.0),
				"divider_color": Color(1.0, 0.67451, 0.482353, 0.92)
			}
		_:
			var route_border := get_route_color_for_event_id(event_id)
			palette = {
				"card_bg": Color(0.14902, 0.129412, 0.239216, 0.98),
				"card_border": route_border,
				"card_shadow": Color(0.117647, 0.090196, 0.203922, 0.28),
				"desc_bg": route_border.darkened(0.32),
				"desc_border": route_border.lightened(0.06),
				"badge_color": route_border.lightened(0.22),
				"title_color": Color(0.980392, 0.968627, 1.0, 1.0),
				"body_color": Color(0.929412, 0.937255, 1.0, 1.0),
				"divider_color": route_border.lightened(0.08)
			}

	if is_recommended:
		palette["card_bg"] = (palette["card_bg"] as Color).lightened(0.04)
		palette["card_border"] = (palette["card_border"] as Color).lightened(0.12)
		palette["card_shadow"] = (palette["card_border"] as Color).lightened(0.05)
		palette["badge_color"] = (palette["badge_color"] as Color).lightened(0.08)
		palette["divider_color"] = (palette["divider_color"] as Color).lightened(0.08)
	return palette

func apply_event_card_theme(button: Button, event_id: String, is_recommended: bool, is_disabled: bool) -> void:
	if button == null or not is_instance_valid(button):
		return
	var palette: Dictionary = get_event_card_palette(event_id, is_recommended, is_disabled)
	var card_bg := palette["card_bg"] as Color
	var card_border := palette["card_border"] as Color
	var card_shadow := palette["card_shadow"] as Color
	var border_width := 7 if is_recommended and not is_disabled else 4
	var hover_border_width := border_width + 1
	button.modulate = Color.WHITE
	button.self_modulate = Color.WHITE
	button.add_theme_stylebox_override("normal", build_upgrade_card_style(card_bg, card_border, card_shadow, border_width))
	button.add_theme_stylebox_override("hover", build_upgrade_card_style(card_bg.lightened(0.07), card_border.lightened(0.08), card_shadow, hover_border_width))
	button.add_theme_stylebox_override("pressed", build_upgrade_card_style(card_bg.darkened(0.06), card_border, card_shadow.darkened(0.15), border_width))
	button.add_theme_stylebox_override("focus", build_upgrade_card_style(card_bg.lightened(0.05), card_border.lightened(0.12), card_shadow, hover_border_width))
	button.add_theme_stylebox_override("disabled", build_upgrade_card_style(card_bg.darkened(0.08), card_border.darkened(0.04), card_shadow.darkened(0.1), 3))

	var divider := button.get_node_or_null("CardMargin/CardContent/Divider") as ColorRect
	if divider == null or not is_instance_valid(divider):
		return
	divider.color = palette["divider_color"] as Color

	var description_panel := button.get_node_or_null("CardMargin/CardContent/DescriptionPanel") as PanelContainer
	if description_panel == null or not is_instance_valid(description_panel):
		return
	description_panel.add_theme_stylebox_override("panel", build_upgrade_card_description_style(palette["desc_bg"] as Color, palette["desc_border"] as Color))

func update_event_card_content(button: Button, badge_text: String, title_text: String, description_text: String, event_id: String, is_recommended: bool, is_disabled: bool) -> void:
	if button == null or not is_instance_valid(button):
		return
	var palette: Dictionary = get_event_card_palette(event_id, is_recommended, is_disabled)
	var badge_label := button.get_node_or_null("CardMargin/CardContent/Badge") as Label
	var title_label := button.get_node_or_null("CardMargin/CardContent/Title") as Label
	var description_label := button.get_node_or_null("CardMargin/CardContent/DescriptionPanel/Description") as Label
	if badge_label == null or title_label == null or description_label == null:
		return
	badge_label.text = badge_text
	title_label.text = title_text
	description_label.text = description_text
	badge_label.add_theme_color_override("font_color", palette["badge_color"] as Color)
	title_label.add_theme_color_override("font_color", palette["title_color"] as Color)
	description_label.add_theme_color_override("font_color", palette["body_color"] as Color)

func build_event_card_badge_text(event_id: String, is_recommended: bool) -> String:
	var badge_parts: Array[String] = ["事件"]
	if is_recommended:
		badge_parts.append("首选")
	if is_pact_event(event_id):
		badge_parts.append("契约")
	else:
		match event_id:
			"sanctuary":
				badge_parts.append("回复")
			"supply_cache":
				badge_parts.append("资源")
			"overclock_forge":
				badge_parts.append("输出")
	if badge_parts.size() > 3:
		badge_parts.resize(3)
	return " / ".join(badge_parts)

func get_event_card_role_text(event_id: String) -> String:
	match event_id:
		"sanctuary":
			return "定位：稳血线 / 护佑容错"
		"supply_cache":
			return "定位：补资源 / 留重抽"
		"overclock_forge":
			return "定位：补输出 / 技能节奏"
		_:
			return ""

func get_event_risk_reward_text(event_id: String) -> String:
	if is_pact_event(event_id):
		return "风险：立刻失去生命并强化下一波；收益：提高精华与对应遗物牵引。"
	match event_id:
		"sanctuary":
			return "风险：输出成长较慢；收益：血线、上限和护佑更稳。"
		"supply_cache":
			return "风险：当下战力不变；收益：精华和重抽提高后续选择质量。"
		"overclock_forge":
			return "风险：不补血线；收益：立刻提高伤害、技能威力和冷却。"
	return ""

func get_compact_event_decision_text(event_id: String) -> String:
	if is_pact_event(event_id):
		return "路线：" + RunState.get_contract_display_name(event_id)
	match event_id:
		"sanctuary":
			return "决策：稳血线"
		"supply_cache":
			return "决策：补资源"
		"overclock_forge":
			return "决策：提输出"
	return "决策：事件"

func get_compact_event_risk_text(event_id: String) -> String:
	if is_pact_event(event_id):
		return "风险：-2生命，下波增压"
	match event_id:
		"sanctuary":
			return "风险：输出成长较慢"
		"supply_cache":
			return "风险：当下战力不变"
		"overclock_forge":
			return "风险：不补血线"
	return ""

func get_compact_event_reward_text(event_id: String) -> String:
	if is_pact_event(event_id):
		return "收益：精华+遗物牵引"
	match event_id:
		"sanctuary":
			return "收益：治疗+护佑"
		"supply_cache":
			return "收益：精华+重抽"
		"overclock_forge":
			return "收益：伤害+冷却"
	var bonus_text := strip_event_detail_prefix(get_event_reward_bonus_brief_text(event_id))
	if not bonus_text.is_empty():
		return "收益：" + bonus_text
	return ""

func get_event_card_description(event_id: String) -> String:
	var lines: Array[String] = []
	var base_text := ""
	if EVENT_BUTTON_DESCRIPTIONS.has(event_id):
		base_text = str(EVENT_BUTTON_DESCRIPTIONS[event_id]).strip_edges()
	else:
		base_text = str(EVENT_POOL.get(event_id, {}).get("description", "")).strip_edges()
	if is_pact_event(event_id):
		if not base_text.is_empty():
			lines.append(base_text)
		var fit_label := get_event_contract_fit_label(event_id)
		if not fit_label.is_empty():
			lines.append("适配：" + fit_label)
		var risk_reward_text := get_event_risk_reward_text(event_id)
		if not risk_reward_text.is_empty():
			lines.append(risk_reward_text)
	else:
		var role_text := get_event_card_role_text(event_id)
		if not role_text.is_empty():
			lines.append(role_text)
		var risk_reward_text := get_event_risk_reward_text(event_id)
		if not risk_reward_text.is_empty():
			lines.append(risk_reward_text)
		var bonus_text := get_event_reward_bonus_brief_text(event_id)
		var reward_text := strip_event_detail_prefix(bonus_text if not bonus_text.is_empty() else base_text)
		if not reward_text.is_empty():
			lines.append("收益：" + reward_text)
	var reason_text := get_event_button_reason_text(event_id)
	if not reason_text.is_empty():
		lines.append("适配：" + strip_event_detail_prefix(reason_text))
	if lines.size() > 3:
		lines.resize(3)
	return "\n".join(lines)

func get_compact_event_card_description(event_id: String, is_available: bool) -> String:
	if not is_available:
		return make_compact_choice_description("不可选：" + get_event_unavailable_reason(event_id), 2, 28)
	var lines: Array[String] = []
	lines.append(get_compact_event_decision_text(event_id))
	var risk_text := get_compact_event_risk_text(event_id)
	var reward_text := get_compact_event_reward_text(event_id)
	var risk_reward_line := ""
	if not risk_text.is_empty() and not reward_text.is_empty():
		risk_reward_line = "%s | %s" % [risk_text, reward_text]
	elif not risk_text.is_empty():
		risk_reward_line = risk_text
	elif not reward_text.is_empty():
		risk_reward_line = reward_text
	if not risk_reward_line.is_empty():
		lines.append(risk_reward_line)
	if is_pact_event(event_id):
		var fit_label := get_event_contract_fit_label(event_id)
		if not fit_label.is_empty():
			lines.append("适配：" + fit_label)
	else:
		var reason_text := strip_event_detail_prefix(get_event_button_reason_text(event_id))
		if not reason_text.is_empty():
			lines.append("适配：" + reason_text)
	if lines.is_empty():
		lines.append(strip_event_detail_prefix(str(EVENT_POOL.get(event_id, {}).get("description", ""))))
	return make_compact_choice_description("\n".join(lines), 3, 28)

func layout_upgrade_panel() -> void:
	upgrade_panel.custom_minimum_size = Vector2(1000, 576)
	upgrade_panel.size = Vector2(1000, 576)

	var inner := MarginContainer.new()
	inner.name = "UpgradeInner"
	apply_full_rect_layout(inner)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_theme_constant_override("margin_left", 26)
	inner.add_theme_constant_override("margin_top", 24)
	inner.add_theme_constant_override("margin_right", 26)
	inner.add_theme_constant_override("margin_bottom", 24)
	upgrade_panel.add_child(inner)

	var content := VBoxContainer.new()
	content.name = "UpgradeContent"
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 14)
	inner.add_child(content)

	upgrade_title_label.reparent(content, false)
	upgrade_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	upgrade_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	upgrade_title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	upgrade_title_label.add_theme_font_size_override("font_size", 38)

	upgrade_info_label.reparent(content, false)
	upgrade_info_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	upgrade_info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	upgrade_info_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	upgrade_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	upgrade_info_label.custom_minimum_size = Vector2.ZERO
	upgrade_info_label.add_theme_font_size_override("font_size", 18)
	upgrade_info_label.add_theme_color_override("font_color", Color(0.87451, 0.905882, 0.964706, 1.0))
	upgrade_info_label.visible = false

	var cards_scroll := ScrollContainer.new()
	cards_scroll.name = "UpgradeCardsScroll"
	cards_scroll.mouse_filter = Control.MOUSE_FILTER_STOP
	cards_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(cards_scroll)

	var cards_row := HBoxContainer.new()
	cards_row.name = "UpgradeCards"
	cards_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cards_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cards_row.add_theme_constant_override("separation", 18)
	cards_scroll.add_child(cards_row)

	for button in [upgrade_health_button, upgrade_speed_button, upgrade_fire_rate_button]:
		if button == null or not is_instance_valid(button):
			continue
		button.reparent(cards_row, false)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.size_flags_vertical = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size = Vector2(0, 310)
		button.focus_mode = Control.FOCUS_NONE
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.flat = true
		safe_set_text(button, "")
		ensure_upgrade_card_content(button)

	var scroll_hint := Label.new()
	scroll_hint.name = "UpgradeScrollHint"
	scroll_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scroll_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	scroll_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	scroll_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	scroll_hint.add_theme_font_size_override("font_size", 13)
	scroll_hint.add_theme_color_override("font_color", Color(0.74902, 0.823529, 0.933333, 0.92))
	scroll_hint.visible = false
	content.add_child(scroll_hint)

	upgrade_highlight_label.reparent(content, false)
	upgrade_highlight_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	upgrade_highlight_label.custom_minimum_size = Vector2(0, 48)
	upgrade_highlight_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	upgrade_highlight_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	upgrade_highlight_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	upgrade_highlight_label.add_theme_font_size_override("font_size", 15)
	upgrade_highlight_label.add_theme_color_override("font_color", Color(0.803922, 0.839216, 0.878431, 1.0))

	var footer := HBoxContainer.new()
	footer.name = "UpgradeFooter"
	footer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	footer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_theme_constant_override("separation", 14)
	content.add_child(footer)

	var reroll_status_panel := PanelContainer.new()
	reroll_status_panel.name = "RerollStatusPanel"
	reroll_status_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reroll_status_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reroll_status_panel.custom_minimum_size = Vector2(0, 58)
	reroll_status_panel.add_theme_stylebox_override("panel", build_tight_stylebox(Color(0.070588, 0.098039, 0.14902, 0.76), Color(0.278431, 0.372549, 0.541176, 0.72), 14, 1, 10))
	footer.add_child(reroll_status_panel)

	reroll_info_label.reparent(reroll_status_panel, false)
	reroll_info_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reroll_info_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	reroll_info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	reroll_info_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	reroll_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	reroll_info_label.add_theme_font_size_override("font_size", 15)
	reroll_info_label.add_theme_color_override("font_color", Color(0.721569, 0.788235, 0.87451, 1.0))

	reroll_button.reparent(footer, false)
	reroll_button.custom_minimum_size = Vector2(220, 58)
	reroll_button.size_flags_vertical = Control.SIZE_EXPAND_FILL
	reroll_button.focus_mode = Control.FOCUS_NONE
	reroll_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	reroll_button.flat = true
	reroll_button.add_theme_font_size_override("font_size", 18)
	apply_reroll_button_theme()

func apply_upgrade_panel_compact_mode(compact_mode: bool) -> void:
	var boss_reward_compact := compact_mode and pending_boss_reward
	var inner := upgrade_panel.get_node_or_null("UpgradeInner") as MarginContainer
	if inner != null:
		inner.add_theme_constant_override("margin_left", 20 if compact_mode else 26)
		inner.add_theme_constant_override("margin_top", 16 if compact_mode else 24)
		inner.add_theme_constant_override("margin_right", 20 if compact_mode else 26)
		inner.add_theme_constant_override("margin_bottom", 16 if compact_mode else 24)
	var content := upgrade_panel.get_node_or_null("UpgradeInner/UpgradeContent") as VBoxContainer
	if content != null:
		content.add_theme_constant_override("separation", 8 if compact_mode else 14)
	upgrade_title_label.add_theme_font_size_override("font_size", 23 if boss_reward_compact else (24 if compact_mode else 38))
	upgrade_info_label.add_theme_font_size_override("font_size", 13 if compact_mode else 18)
	upgrade_highlight_label.custom_minimum_size = Vector2(0, 38 if boss_reward_compact else (36 if compact_mode else 48))
	upgrade_highlight_label.add_theme_font_size_override("font_size", 12 if compact_mode else 15)
	reroll_info_label.add_theme_font_size_override("font_size", 13 if compact_mode else 15)
	reroll_button.custom_minimum_size = Vector2(176, 46) if compact_mode else Vector2(220, 58)
	reroll_button.add_theme_font_size_override("font_size", 16 if compact_mode else 18)
	var cards_row := upgrade_panel.get_node_or_null("UpgradeInner/UpgradeContent/UpgradeCardsScroll/UpgradeCards") as HBoxContainer
	if cards_row != null:
		cards_row.add_theme_constant_override("separation", 12 if compact_mode else 18)
		cards_row.custom_minimum_size = Vector2(684, 0) if compact_mode else Vector2.ZERO
	var scroll_hint := upgrade_panel.get_node_or_null("UpgradeInner/UpgradeContent/UpgradeScrollHint") as Label
	if scroll_hint != null:
		scroll_hint.visible = compact_mode
		scroll_hint.custom_minimum_size = Vector2(0, 16 if compact_mode else 0)
		safe_set_text(scroll_hint, get_compact_choice_scroll_hint("boss_reward" if pending_boss_reward else "upgrade") if compact_mode else "")
	var footer := upgrade_panel.get_node_or_null("UpgradeInner/UpgradeContent/UpgradeFooter") as HBoxContainer
	if footer != null:
		footer.add_theme_constant_override("separation", 10 if compact_mode else 14)
	var reroll_status_panel := upgrade_panel.get_node_or_null("UpgradeInner/UpgradeContent/UpgradeFooter/RerollStatusPanel") as PanelContainer
	if reroll_status_panel != null:
		reroll_status_panel.custom_minimum_size = Vector2(0, 46 if compact_mode else 58)
		apply_reroll_status_style("", compact_mode)
	for button in [upgrade_health_button, upgrade_speed_button, upgrade_fire_rate_button]:
		if button == null or not is_instance_valid(button):
			continue
		button.custom_minimum_size = Vector2(0, 198 if boss_reward_compact else (212 if compact_mode else 310))
		apply_card_compact_mode(button, compact_mode, 15 if boss_reward_compact else 16, 28, 88 if boss_reward_compact else 96, 108)

func is_compact_choice_layout() -> bool:
	return is_mobile_compact_viewport()

func get_compact_choice_scroll_hint(choice_context: String) -> String:
	match choice_context:
		"event":
			return "横向比较：首选 / 风险 / 收益"
		"boss_reward":
			return "横向比较：首推 / 路线 / 短板"
		_:
			return "横向比较：首选 / 解题 / 协同"

func make_compact_choice_description(description_text: String, max_lines: int, line_limit: int = 34) -> String:
	if max_lines <= 0:
		return description_text.strip_edges()
	var compact_lines: Array[String] = []
	for raw_line in description_text.split("\n", false):
		var line := str(raw_line).strip_edges()
		if line.is_empty():
			continue
		compact_lines.append(ellipsize_summary_line(line, line_limit))
		if compact_lines.size() >= max_lines:
			break
	return "\n".join(compact_lines)

func apply_card_compact_mode(button: Button, compact_mode: bool, compact_title_size: int, regular_title_size: int, compact_description_height: int, regular_description_height: int) -> void:
	var margin := button.get_node_or_null("CardMargin") as MarginContainer
	if margin != null:
		var card_margin := 10 if compact_mode else 18
		margin.add_theme_constant_override("margin_left", card_margin)
		margin.add_theme_constant_override("margin_top", 6 if compact_mode else card_margin)
		margin.add_theme_constant_override("margin_right", card_margin)
		margin.add_theme_constant_override("margin_bottom", 8 if compact_mode else card_margin)
	var content := button.get_node_or_null("CardMargin/CardContent") as VBoxContainer
	if content != null:
		content.add_theme_constant_override("separation", 5 if compact_mode else 12)
	var top_spacer := button.get_node_or_null("CardMargin/CardContent/TopSpacer") as Control
	if top_spacer != null:
		top_spacer.size_flags_vertical = Control.SIZE_SHRINK_CENTER if compact_mode else Control.SIZE_EXPAND_FILL
		top_spacer.custom_minimum_size = Vector2(0, 4 if compact_mode else 0)
	var bottom_spacer := button.get_node_or_null("CardMargin/CardContent/BottomSpacer") as Control
	if bottom_spacer != null:
		bottom_spacer.size_flags_vertical = Control.SIZE_SHRINK_CENTER if compact_mode else Control.SIZE_EXPAND_FILL
		bottom_spacer.custom_minimum_size = Vector2(0, 5 if compact_mode else 0)
	var badge_label := button.get_node_or_null("CardMargin/CardContent/Badge") as Label
	if badge_label != null:
		badge_label.add_theme_font_size_override("font_size", 13 if compact_mode else 15)
		badge_label.custom_minimum_size = Vector2(0, 20 if compact_mode else 0)
	var title_label := button.get_node_or_null("CardMargin/CardContent/Title") as Label
	if title_label != null:
		title_label.add_theme_font_size_override("font_size", compact_title_size if compact_mode else regular_title_size)
		title_label.custom_minimum_size = Vector2(0, 34 if compact_mode else 0)
	var description_panel := button.get_node_or_null("CardMargin/CardContent/DescriptionPanel") as PanelContainer
	if description_panel != null:
		description_panel.custom_minimum_size = Vector2(0, compact_description_height if compact_mode else regular_description_height)
	var description_label := button.get_node_or_null("CardMargin/CardContent/DescriptionPanel/Description") as Label
	if description_label != null:
		description_label.add_theme_font_size_override("font_size", 12 if compact_mode else 16)

func ensure_upgrade_card_content(button: Button) -> void:
	if button.has_node("CardMargin"):
		return

	var margin := MarginContainer.new()
	margin.name = "CardMargin"
	apply_full_rect_layout(margin)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	button.add_child(margin)

	var content := VBoxContainer.new()
	content.name = "CardContent"
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 12)
	margin.add_child(content)

	var badge_label := Label.new()
	badge_label.name = "Badge"
	badge_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge_label.add_theme_font_size_override("font_size", 15)
	content.add_child(badge_label)

	var top_spacer := Control.new()
	top_spacer.name = "TopSpacer"
	top_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(top_spacer)

	var title_label := Label.new()
	title_label.name = "Title"
	title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_label.add_theme_font_size_override("font_size", 28)
	content.add_child(title_label)

	var bottom_spacer := Control.new()
	bottom_spacer.name = "BottomSpacer"
	bottom_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(bottom_spacer)

	var divider := ColorRect.new()
	divider.name = "Divider"
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	divider.custom_minimum_size = Vector2(0, 2)
	divider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(divider)

	var description_panel := PanelContainer.new()
	description_panel.name = "DescriptionPanel"
	description_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	description_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	description_panel.custom_minimum_size = Vector2(0, 108)
	content.add_child(description_panel)

	var description_label := Label.new()
	description_label.name = "Description"
	description_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	description_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	description_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	description_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	description_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description_label.add_theme_font_size_override("font_size", 16)
	description_panel.add_child(description_label)

func build_upgrade_card_style(background: Color, border: Color, shadow: Color, border_width: int = 4) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.shadow_color = shadow
	style.shadow_size = 12
	style.shadow_offset = Vector2(0, 6)
	style.set_corner_radius_all(28)
	style.set_border_width_all(border_width)
	style.set_content_margin_all(0)
	return style

func build_upgrade_card_description_style(background: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_corner_radius_all(18)
	style.set_border_width_all(2)
	style.set_content_margin_all(12)
	return style

func get_upgrade_card_palette(rarity: String, is_recommended: bool = false, is_disabled: bool = false) -> Dictionary:
	if is_disabled:
		return {
			"card_bg": Color(0.121569, 0.145098, 0.203922, 0.92),
			"card_border": Color(0.313725, 0.352941, 0.439216, 0.72),
			"card_shadow": Color(0.0, 0.0, 0.0, 0.18),
			"desc_bg": Color(0.180392, 0.215686, 0.294118, 0.95),
			"desc_border": Color(0.313725, 0.352941, 0.439216, 0.72),
			"badge_color": Color(0.678431, 0.729412, 0.815686, 0.92),
			"title_color": Color(0.909804, 0.92549, 0.960784, 0.92),
			"body_color": Color(0.760784, 0.796078, 0.870588, 0.9),
			"divider_color": Color(0.345098, 0.380392, 0.470588, 0.72)
		}

	var palette := {}
	match rarity:
		"boss":
			palette = {
				"card_bg": Color(0.231373, 0.164706, 0.082353, 0.98),
				"card_border": Color(0.992157, 0.756863, 0.364706, 1.0),
				"card_shadow": Color(0.301961, 0.188235, 0.043137, 0.35),
				"desc_bg": Color(0.258824, 0.360784, 0.529412, 0.98),
				"desc_border": Color(0.960784, 0.831373, 0.478431, 0.95),
				"badge_color": Color(1.0, 0.898039, 0.670588, 1.0),
				"title_color": Color(1.0, 0.964706, 0.890196, 1.0),
				"body_color": Color(0.92549, 0.960784, 1.0, 1.0),
				"divider_color": Color(0.937255, 0.788235, 0.439216, 0.92)
			}
		"epic":
			palette = {
				"card_bg": Color(0.180392, 0.137255, 0.419608, 0.98),
				"card_border": Color(0.898039, 0.694118, 1.0, 0.98),
				"card_shadow": Color(0.219608, 0.121569, 0.345098, 0.34),
				"desc_bg": Color(0.235294, 0.372549, 0.65098, 0.98),
				"desc_border": Color(0.905882, 0.733333, 1.0, 0.95),
				"badge_color": Color(0.956863, 0.85098, 1.0, 1.0),
				"title_color": Color(0.988235, 0.956863, 1.0, 1.0),
				"body_color": Color(0.909804, 0.94902, 1.0, 1.0),
				"divider_color": Color(0.85098, 0.694118, 0.988235, 0.92)
			}
		"rare":
			palette = {
				"card_bg": Color(0.109804, 0.184314, 0.384314, 0.98),
				"card_border": Color(0.631373, 0.862745, 1.0, 0.98),
				"card_shadow": Color(0.070588, 0.14902, 0.298039, 0.32),
				"desc_bg": Color(0.25098, 0.478431, 0.717647, 0.98),
				"desc_border": Color(0.678431, 0.882353, 1.0, 0.95),
				"badge_color": Color(0.866667, 0.952941, 1.0, 1.0),
				"title_color": Color(0.972549, 0.984314, 1.0, 1.0),
				"body_color": Color(0.929412, 0.976471, 1.0, 1.0),
				"divider_color": Color(0.67451, 0.862745, 0.988235, 0.92)
			}
		_:
			palette = {
				"card_bg": Color(0.117647, 0.176471, 0.333333, 0.98),
				"card_border": Color(0.780392, 0.694118, 0.396078, 0.95),
				"card_shadow": Color(0.054902, 0.117647, 0.219608, 0.3),
				"desc_bg": Color(0.243137, 0.427451, 0.662745, 0.98),
				"desc_border": Color(0.756863, 0.682353, 0.419608, 0.92),
				"badge_color": Color(1.0, 0.905882, 0.635294, 1.0),
				"title_color": Color(0.988235, 0.984314, 0.972549, 1.0),
				"body_color": Color(0.941176, 0.972549, 1.0, 1.0),
				"divider_color": Color(0.792157, 0.713725, 0.431373, 0.9)
			}

	if is_recommended:
		palette["card_bg"] = (palette["card_bg"] as Color).lightened(0.04)
		palette["card_border"] = (palette["card_border"] as Color).lightened(0.12)
		palette["card_shadow"] = (palette["card_border"] as Color).lightened(0.05)
		palette["badge_color"] = (palette["badge_color"] as Color).lightened(0.08)
		palette["divider_color"] = (palette["divider_color"] as Color).lightened(0.08)
	return palette

func apply_upgrade_card_theme(button: Button, rarity: String, is_recommended: bool, is_disabled: bool) -> void:
	if button == null or not is_instance_valid(button):
		return
	var palette: Dictionary = get_upgrade_card_palette(rarity, is_recommended, is_disabled)
	var card_bg := palette["card_bg"] as Color
	var card_border := palette["card_border"] as Color
	var card_shadow := palette["card_shadow"] as Color
	var border_width := 7 if is_recommended and not is_disabled else 4
	var hover_border_width := border_width + 1
	button.modulate = Color.WHITE
	button.add_theme_stylebox_override("normal", build_upgrade_card_style(card_bg, card_border, card_shadow, border_width))
	button.add_theme_stylebox_override("hover", build_upgrade_card_style(card_bg.lightened(0.07), card_border.lightened(0.08), card_shadow, hover_border_width))
	button.add_theme_stylebox_override("pressed", build_upgrade_card_style(card_bg.darkened(0.06), card_border, card_shadow.darkened(0.15), border_width))
	button.add_theme_stylebox_override("focus", build_upgrade_card_style(card_bg.lightened(0.05), card_border.lightened(0.12), card_shadow, hover_border_width))
	button.add_theme_stylebox_override("disabled", build_upgrade_card_style(card_bg.darkened(0.08), card_border.darkened(0.04), card_shadow.darkened(0.1), 3))

	var divider := button.get_node_or_null("CardMargin/CardContent/Divider") as ColorRect
	if divider == null or not is_instance_valid(divider):
		return
	divider.color = palette["divider_color"] as Color

	var description_panel := button.get_node_or_null("CardMargin/CardContent/DescriptionPanel") as PanelContainer
	if description_panel == null or not is_instance_valid(description_panel):
		return
	description_panel.add_theme_stylebox_override("panel", build_upgrade_card_description_style(palette["desc_bg"] as Color, palette["desc_border"] as Color))

func update_upgrade_card_content(button: Button, badge_text: String, title_text: String, description_text: String, rarity: String, is_recommended: bool, is_disabled: bool) -> void:
	if button == null or not is_instance_valid(button):
		return
	var palette: Dictionary = get_upgrade_card_palette(rarity, is_recommended, is_disabled)
	var badge_label := button.get_node_or_null("CardMargin/CardContent/Badge") as Label
	var title_label := button.get_node_or_null("CardMargin/CardContent/Title") as Label
	var description_label := button.get_node_or_null("CardMargin/CardContent/DescriptionPanel/Description") as Label
	if badge_label == null or title_label == null or description_label == null:
		return
	badge_label.text = badge_text
	title_label.text = title_text
	description_label.text = description_text
	badge_label.add_theme_color_override("font_color", palette["badge_color"] as Color)
	title_label.add_theme_color_override("font_color", palette["title_color"] as Color)
	description_label.add_theme_color_override("font_color", palette["body_color"] as Color)

func build_upgrade_card_badge_text(upgrade_id: String, rarity: String, is_recommended: bool) -> String:
	var badge_parts: Array[String] = [get_rarity_label(rarity)]
	if is_recommended:
		badge_parts.append("首选")
	if is_event_check_correction_recommendation(upgrade_id):
		badge_parts.append("检定纠偏")
	elif is_boss_prep_recommendation(upgrade_id):
		badge_parts.append("Boss准备")
	elif is_relic_followup_recommendation(upgrade_id):
		badge_parts.append("遗物后续")
	elif is_recent_run_relic_validation_upgrade(upgrade_id):
		badge_parts.append("复盘验证")
	elif is_projectile_followup_recommendation(upgrade_id):
		badge_parts.append("弹幕延续")
	if is_skill_evolution_upgrade(upgrade_id):
		badge_parts.append("进化")
	elif is_archetype_signature_upgrade(upgrade_id):
		badge_parts.append("专属")
	if rarity == "boss":
		if pending_boss_reward and is_route_aligned_reward(upgrade_id):
			badge_parts.append("路线命中")
		badge_parts.append(get_relic_family_label(upgrade_id))
	elif pending_boss_reward and is_route_aligned_reward(upgrade_id):
		badge_parts.append("路线契合")
	if badge_parts.size() > 3:
		badge_parts.resize(3)
	return " / ".join(badge_parts)

func get_upgrade_card_description(upgrade_id: String) -> String:
	var description := get_upgrade_button_description(upgrade_id).replace(" | ", "\n")
	var source_label := get_upgrade_recommendation_source_label(upgrade_id)
	if not source_label.is_empty():
		description += "\n" + source_label
	var relic_followup_badge := get_relic_followup_card_badge_text(upgrade_id)
	if not relic_followup_badge.is_empty():
		description += "\n" + relic_followup_badge
	var relic_validation_badge := get_recent_run_relic_validation_card_badge_text(upgrade_id)
	if not relic_validation_badge.is_empty():
		description += "\n" + relic_validation_badge
	var projectile_followup_badge := get_projectile_followup_card_badge_text(upgrade_id)
	if not projectile_followup_badge.is_empty():
		description += "\n" + projectile_followup_badge
	var beginner_role_text := get_beginner_upgrade_role_text(upgrade_id)
	if not beginner_role_text.is_empty():
		description += "\n解决：" + beginner_role_text
	if pending_boss_reward and UPGRADE_POOL.has(upgrade_id) and bool(UPGRADE_POOL[upgrade_id].get("boss_reward", false)):
		description += "\n家族：" + get_relic_family_summary_text(upgrade_id)
		var focus_text := get_boss_reward_focus_text(upgrade_id)
		if not focus_text.is_empty():
			description += "\n适配：" + focus_text
		if is_route_aligned_reward(upgrade_id):
			description += "\n路线：契约牵引命中"
		description += "\n" + get_boss_reward_next_plan_text(upgrade_id, pending_boss_reward_role)
	return description

func get_relic_followup_card_badge_text(upgrade_id: String) -> String:
	if not is_relic_followup_recommendation(upgrade_id):
		return ""
	var recent_relic_id := get_recent_boss_reward_relic_id()
	if recent_relic_id.is_empty():
		return "后续：放大当前 Boss 遗物"
	return "后续：放大%s" % RunState.get_relic_display_name(recent_relic_id)

func get_recent_run_relic_validation_card_badge_text(upgrade_id: String) -> String:
	if not is_recent_run_relic_validation_upgrade(upgrade_id):
		return ""
	var relic_id := get_recent_run_relic_validation_relic_id()
	if relic_id.is_empty():
		return ""
	return "复盘：接上%s验证" % RunState.get_relic_display_name(relic_id)

func get_projectile_followup_card_badge_text(upgrade_id: String) -> String:
	if not is_projectile_followup_recommendation(upgrade_id):
		return ""
	var title := str(UPGRADE_POOL.get(upgrade_id, {}).get("title", upgrade_id))
	return "弹幕：上一局清场有效，继续用%s放大弹道主轴" % title

func get_projectile_followup_hit_feedback_text(upgrade_id: String) -> String:
	var title := str(UPGRADE_POOL.get(upgrade_id, {}).get("title", upgrade_id))
	return "弹幕延续：命中上一局弹幕主轴，选择%s；本局继续追求高密度清场。" % title

func get_recent_run_relic_validation_hit_feedback_text(upgrade_id: String) -> String:
	var relic_id := get_recent_run_relic_validation_relic_id()
	if relic_id.is_empty():
		return ""
	var upgrade_title := str(UPGRADE_POOL.get(upgrade_id, {}).get("title", upgrade_id))
	return "复盘验证：命中%s，选择%s；本局已执行上一局遗物验证目标。" % [
		RunState.get_relic_display_name(relic_id),
		upgrade_title
	]

func is_recent_run_relic_validation_upgrade(upgrade_id: String) -> bool:
	if pending_boss_reward or is_relic_followup_recommendation(upgrade_id):
		return false
	var relic_id := get_recent_run_relic_validation_relic_id()
	if relic_id.is_empty():
		return false
	match relic_id:
		"phoenix_feather":
			return upgrade_id == "health" or upgrade_id == "hunter_instinct" or upgrade_id == "warden_guard" or upgrade_id == "speed" or upgrade_id == "ranger_stride" or upgrade_id == "tempest_flux"
		"titan_core":
			return upgrade_id == "bullet_damage" or upgrade_id == "fire_rate" or upgrade_id == "multishot" or upgrade_id == "health" or upgrade_id == "hunter_instinct" or upgrade_id == "warden_guard"
		"tempo_reactor":
			return upgrade_id == "fire_rate" or upgrade_id == "skill_haste" or upgrade_id == "combat_frenzy" or upgrade_id == "tempest_conductor" or upgrade_id == "speed" or upgrade_id == "ranger_stride" or upgrade_id == "tempest_flux"
		"echo_prism":
			return upgrade_id == "skill_haste" or upgrade_id == "combat_frenzy" or upgrade_id == "arcanist_surge" or upgrade_id == "tempest_flux" or is_skill_evolution_upgrade(upgrade_id)
		"mirror_sigil":
			return upgrade_id == "skill_haste" or upgrade_id == "combat_frenzy" or upgrade_id == "bullet_damage" or upgrade_id == "ranger_stride" or upgrade_id == "tempest_flux"
		"rift_heart":
			return upgrade_id == "fire_rate" or upgrade_id == "multishot" or upgrade_id == "bullet_damage" or upgrade_id == "ranger_momentum"
	return false

func get_recent_run_relic_validation_relic_id() -> String:
	var validation_summary := RunState.get_recent_run_relic_validation_summary_text()
	if validation_summary.is_empty():
		return ""
	for relic_id in ["phoenix_feather", "titan_core", "tempo_reactor", "echo_prism", "mirror_sigil", "rift_heart"]:
		if validation_summary.contains(RunState.get_relic_display_name(relic_id)):
			return relic_id
	return ""

func get_relic_followup_hit_feedback_text(upgrade_id: String) -> String:
	var recent_relic_id := get_recent_boss_reward_relic_id()
	var upgrade_title := str(UPGRADE_POOL.get(upgrade_id, {}).get("title", upgrade_id))
	if recent_relic_id.is_empty():
		return "协同命中：%s 已接上当前遗物主轴。" % upgrade_title
	return "协同命中：%s + %s\n%s" % [
		RunState.get_relic_display_name(recent_relic_id),
		upgrade_title,
		"%s\n%s" % [
			get_relic_followup_hit_result_text(recent_relic_id),
			get_relic_followup_next_wave_validation_text(recent_relic_id)
		]
	]

func get_relic_followup_hit_result_text(relic_id: String) -> String:
	match relic_id:
		"phoenix_feather":
			return "复苏后容错更稳，下一步继续补血线或机动。"
		"titan_core":
			return "站场压制开始成型，下一步继续补输出或回复。"
		"tempo_reactor":
			return "机动循环被放大，下一步继续补射速或技能急速。"
		"echo_prism":
			return "技能火力窗口变大，下一步继续压冷却和技能威力。"
		"mirror_sigil":
			return "无伤反打链更顺，下一步继续补爆发或技能急速。"
		"rift_heart":
			return "持续普攻触发更稳定，下一步继续补射速和弹道数量。"
		_:
			return "当前遗物主轴被强化，下一步继续追同系收益。"

func get_relic_followup_next_wave_validation_text(relic_id: String) -> String:
	var next_wave := current_wave + 1
	match relic_id:
		"phoenix_feather":
			return "下波验证 W%d：先稳走位，低血时观察复苏容错是否能换回安全窗口。" % next_wave
		"titan_core":
			return "下波验证 W%d：站住前场清杂，观察高生命是否能转成持续压制。" % next_wave
		"tempo_reactor":
			return "下波验证 W%d：保持拉扯不断火，观察机动循环是否能稳定清场。" % next_wave
		"echo_prism":
			return "下波验证 W%d：把主动技能交给密集敌群，观察追加火力是否能清出空地。" % next_wave
		"mirror_sigil":
			return "下波验证 W%d：技能后立刻重置站位，观察安全窗口能否接上反打。" % next_wave
		"rift_heart":
			return "下波验证 W%d：保持普攻不断档，观察裂隙散射触发是否更稳定。" % next_wave
		_:
			return "下波验证 W%d：围绕遗物主轴打法，观察清场或容错是否提升。" % next_wave

func get_beginner_upgrade_role_text(upgrade_id: String) -> String:
	if pending_boss_reward:
		return ""
	match upgrade_id:
		"health", "warden_guard", "titan_core", "phoenix_feather":
			return "血线压力和容错不足"
		"speed", "ranger_stride", "tempest_flux":
			return "被包围、弹幕线或追击压住"
		"fire_rate", "bullet_damage", "multishot", "ranger_momentum", "mirror_sigil":
			return "清怪速度和持续输出偏慢"
		"skill_haste", "arcanist_surge", "combat_frenzy", "echo_prism", "rift_heart", "tempest_conductor":
			return "技能循环、爆发和危险单位处理"
	return ""

func apply_reroll_button_theme() -> void:
	var normal_bg := Color(0.203922, 0.305882, 0.501961, 0.98)
	var normal_border := Color(0.796078, 0.890196, 1.0, 0.98)
	var hover_bg := normal_bg.lightened(0.08)
	var pressed_bg := normal_bg.darkened(0.06)
	var disabled_bg := Color(0.137255, 0.168627, 0.235294, 0.92)
	var disabled_border := Color(0.34902, 0.396078, 0.505882, 0.78)
	reroll_button.add_theme_stylebox_override("normal", build_surface_stylebox(normal_bg, normal_border, 18, 2))
	reroll_button.add_theme_stylebox_override("hover", build_surface_stylebox(hover_bg, normal_border.lightened(0.08), 18, 2))
	reroll_button.add_theme_stylebox_override("pressed", build_surface_stylebox(pressed_bg, normal_border, 18, 2))
	reroll_button.add_theme_stylebox_override("focus", build_surface_stylebox(hover_bg, normal_border.lightened(0.12), 18, 2))
	reroll_button.add_theme_stylebox_override("disabled", build_surface_stylebox(disabled_bg, disabled_border, 18, 2))
	reroll_button.add_theme_color_override("font_color", Color(0.941176, 0.972549, 1.0, 1.0))
	reroll_button.add_theme_color_override("font_disabled_color", Color(0.639216, 0.686275, 0.776471, 0.95))

func get_reroll_status_mode() -> String:
	if free_rerolls_remaining > 0:
		return "free"
	if essence_count >= reroll_cost:
		return "paid"
	return "blocked"

func apply_reroll_status_style(mode: String = "", compact_mode: bool = false) -> void:
	var resolved_mode := mode if not mode.is_empty() else get_reroll_status_mode()
	var background := Color(0.070588, 0.098039, 0.14902, 0.78 if compact_mode else 0.76)
	var border := Color(0.278431, 0.372549, 0.541176, 0.72)
	var text_color := Color(0.721569, 0.788235, 0.87451, 1.0)
	match resolved_mode:
		"free":
			background = Color(0.054902, 0.14902, 0.133333, 0.88)
			border = Color(0.321569, 0.796078, 0.666667, 0.88)
			text_color = Color(0.784314, 0.956863, 0.870588, 1.0)
		"paid":
			background = Color(0.078431, 0.121569, 0.188235, 0.84)
			border = Color(0.470588, 0.631373, 0.905882, 0.82)
			text_color = Color(0.807843, 0.870588, 0.964706, 1.0)
		"blocked":
			background = Color(0.164706, 0.082353, 0.105882, 0.86)
			border = Color(0.733333, 0.360784, 0.423529, 0.86)
			text_color = Color(1.0, 0.788235, 0.815686, 1.0)
	var reroll_status_panel := upgrade_panel.get_node_or_null("UpgradeInner/UpgradeContent/UpgradeFooter/RerollStatusPanel") as PanelContainer
	if reroll_status_panel != null:
		reroll_status_panel.add_theme_stylebox_override("panel", build_tight_stylebox(
			background,
			border,
			12 if compact_mode else 14,
			1,
			8 if compact_mode else 10
		))
	if reroll_info_label != null and is_instance_valid(reroll_info_label):
		reroll_info_label.add_theme_color_override("font_color", text_color)

func layout_threat_panel() -> void:
	var inner := MarginContainer.new()
	inner.name = "ThreatInner"
	apply_full_rect_layout(inner)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_theme_constant_override("margin_left", 14)
	inner.add_theme_constant_override("margin_top", 12)
	inner.add_theme_constant_override("margin_right", 14)
	inner.add_theme_constant_override("margin_bottom", 12)
	threat_panel.add_child(inner)

	var content := VBoxContainer.new()
	content.name = "ThreatContent"
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 6)
	inner.add_child(content)

	threat_title_label.reparent(content, false)
	threat_label.reparent(content, false)
	threat_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	threat_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	threat_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	threat_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	apply_combat_hud_responsive_layout()

func relic_slots_relayout(parent: VBoxContainer) -> void:
	var relic_slots_panel: Panel = $UI/RelicSlots
	relic_slots_setup_panel(relic_slots_panel)
	relic_slots_panel.reparent(parent, false)

func relic_slots_setup_panel(relic_slots_panel: Panel) -> void:
	relic_slots_panel.custom_minimum_size = Vector2(0, 202)
	relic_slots_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	apply_surface_stylebox(relic_slots_panel, Color(0.960784, 0.929412, 0.858824, 0.98), Color(0.741176, 0.65098, 0.490196, 0.95))

	var inner := MarginContainer.new()
	inner.name = "RelicInner"
	apply_full_rect_layout(inner)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_theme_constant_override("margin_left", 12)
	inner.add_theme_constant_override("margin_top", 12)
	inner.add_theme_constant_override("margin_right", 12)
	inner.add_theme_constant_override("margin_bottom", 12)
	relic_slots_panel.add_child(inner)

	var grid := GridContainer.new()
	grid.name = "RelicGrid"
	grid.columns = 2
	grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	inner.add_child(grid)

	for relic_label in [relic_slot_phoenix, relic_slot_titan, relic_slot_tempo, relic_slot_echo, relic_slot_mirror, relic_slot_rift]:
		relic_label.reparent(grid, false)
		relic_label.custom_minimum_size = Vector2(0, 50)
		relic_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		relic_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		relic_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		relic_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func layout_boss_panel() -> void:
	var inner := MarginContainer.new()
	inner.name = "BossInner"
	apply_full_rect_layout(inner)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_theme_constant_override("margin_left", 18)
	inner.add_theme_constant_override("margin_top", 12)
	inner.add_theme_constant_override("margin_right", 18)
	inner.add_theme_constant_override("margin_bottom", 14)
	boss_panel.add_child(inner)

	var content := VBoxContainer.new()
	content.name = "BossContent"
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 8)
	inner.add_child(content)

	var header := HBoxContainer.new()
	header.name = "BossHeader"
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(header)

	boss_name_label.reparent(header, false)
	boss_name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	boss_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	boss_phase_label.reparent(header, false)
	boss_phase_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	boss_health_bar.reparent(content, false)
	boss_health_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if is_game_over or is_choosing_upgrade or is_choosing_event:
			return
		if is_paused_game:
			resume_game()
		else:
			pause_game()
		get_viewport().set_input_as_handled()

func _process(_delta: float) -> void:
	if is_game_over and Input.is_action_just_pressed("restart"):
		get_tree().call_deferred("reload_current_scene")
		return

	if is_paused_game:
		return

	if is_choosing_upgrade:
		return

	if is_choosing_event:
		return

	elapsed_time += _delta
	update_time_label()
	update_player_status_labels()
	update_compact_status_display()
	update_touch_action_buttons()
	track_run_health_pressure(_delta)
	if not threat_preview_override_text.is_empty() and threat_preview_override_duration > 0.0:
		if elapsed_time - threat_preview_override_started_at >= threat_preview_override_duration:
			update_threat_preview()

	if not is_waiting_for_next_wave and not is_wave_spawn_sequence_active() and get_tree().get_nodes_in_group("enemies").is_empty():
		is_waiting_for_next_wave = true
		grant_first_wave_clear_bonus()
		grant_first_event_supply_bonus()
		var wave_clear_text := get_wave_clear_feedback_text()
		safe_set_text(hint_label, wave_clear_text)
		clear_threat_preview_override()
		update_threat_preview()
		start_wave_timer(WAVE_TIMER_MODE_WAVE_END, WAVE_END_DELAY)

func _on_player_health_changed(current_health: int, max_health: int) -> void:
	update_compact_status_display()
	if run_last_health_value >= 0 and run_last_max_health_value > 0:
		if current_health < run_last_health_value:
			run_damage_taken_total += run_last_health_value - current_health
		elif current_health > run_last_health_value:
			run_healing_received_total += current_health - run_last_health_value
	var health_ratio: float = float(current_health) / float(maxi(max_health, 1))
	run_min_health_ratio = min(run_min_health_ratio, health_ratio)
	if health_ratio <= 0.35:
		run_critical_health_events += 1
	run_last_health_value = current_health
	run_last_max_health_value = max_health

func register_player_damage_event(amount: int, source_tag: String, source_detail: String = "") -> void:
	var resolved_tag := source_tag.strip_edges()
	if resolved_tag.is_empty():
		return
	recent_damage_events.append({
		"time_seconds": elapsed_time,
		"wave": current_wave,
		"amount": max(amount, 0),
		"source_tag": resolved_tag,
		"source_detail": source_detail.strip_edges(),
		"boss_phase": last_boss_phase_text,
		"is_boss_wave": is_boss_wave(),
		"is_pact_wave": is_pact_wave_active()
	})
	while recent_damage_events.size() > 8:
		recent_damage_events.remove_at(0)
	show_player_damage_source_hint(amount, resolved_tag, source_detail.strip_edges())

func show_player_damage_source_hint(amount: int, source_tag: String, source_detail: String = "") -> void:
	if is_game_over or is_choosing_upgrade or is_choosing_event:
		return
	if source_tag == last_damage_source_hint_tag and elapsed_time - last_damage_source_hint_at < 2.4:
		return
	last_damage_source_hint_at = elapsed_time
	last_damage_source_hint_tag = source_tag
	var source_text := source_detail if not source_detail.is_empty() else get_damage_source_fallback_text(source_tag)
	var response_text := get_damage_source_response_text(source_tag)
	if response_text.is_empty():
		safe_set_text(hint_label, "受击来源：%s（-%d）" % [source_text, amount])
	else:
		safe_set_text(hint_label, "受击来源：%s（-%d）\n应对：%s" % [source_text, amount, response_text])
	if player != null and is_instance_valid(player) and player.has_method("show_status_text"):
		player.show_status_text(get_damage_source_status_text(source_tag), get_damage_source_hint_color(source_tag))

func get_damage_source_fallback_text(source_tag: String) -> String:
	match source_tag:
		"boss_projectile":
			return "Boss 弹幕"
		"boss_contact":
			return "Boss 贴身压制"
		"ranged_projectile":
			return "远程压制弹幕"
		"bomber_blast":
			return "爆裂自爆"
		"bomber_shrapnel":
			return "爆裂破片"
		"skirmisher_contact":
			return "突进切入"
		"melee_contact":
			return "近战包围"
		"ranged_contact":
			return "远程贴身补刀"
		_:
			return "未识别伤害"

func get_damage_source_response_text(source_tag: String) -> String:
	match source_tag:
		"boss_projectile":
			return "横向穿过弹幕缝隙，二阶段前保留技能或护佑。"
		"boss_contact":
			return "先拉开 Boss 贴身范围，再回头输出。"
		"ranged_projectile":
			return "优先拆远程火力线，不要沿弹道后撤。"
		"bomber_blast":
			return "看到爆点立刻外撤，等冲击结束再清场。"
		"bomber_shrapnel":
			return "远离爆裂单位残留破片，绕圈等弹道散开。"
		"skirmisher_contact":
			return "突进蓄力后侧移，留技能反打贴脸窗口。"
		"melee_contact", "ranged_contact":
			return "把敌群拉成线，边退边清前排，避免站在包围中心。"
		_:
			return ""

func get_damage_source_status_text(source_tag: String) -> String:
	match source_tag:
		"boss_projectile":
			return "弹幕压制"
		"boss_contact":
			return "Boss 贴身"
		"ranged_projectile":
			return "远程火力"
		"bomber_blast", "bomber_shrapnel":
			return "爆裂危险"
		"skirmisher_contact":
			return "突进贴脸"
		"melee_contact", "ranged_contact":
			return "近身换血"
		_:
			return "受击"

func get_damage_source_hint_color(source_tag: String) -> Color:
	match source_tag:
		"boss_projectile", "boss_contact":
			return Color(1.0, 0.721569, 0.482353, 1.0)
		"ranged_projectile":
			return Color(0.505882, 0.87451, 1.0, 1.0)
		"bomber_blast", "bomber_shrapnel":
			return Color(1.0, 0.541176, 0.337255, 1.0)
		"skirmisher_contact":
			return Color(0.788235, 0.568627, 1.0, 1.0)
		_:
			return Color(1.0, 0.552941, 0.552941, 1.0)

func track_run_health_pressure(delta: float) -> void:
	if player == null or not is_instance_valid(player):
		return
	if run_last_max_health_value <= 0:
		return
	var current_ratio: float = float(player.current_health) / float(maxi(player.max_health, 1))
	if current_ratio <= 0.4:
		run_low_health_time_seconds += delta
		if current_danger_window_started_at < 0.0:
			current_danger_window_started_at = elapsed_time
	elif current_danger_window_started_at >= 0.0:
		current_danger_window_started_at = -1.0

func _on_player_died() -> void:
	is_game_over = true
	get_tree().paused = false
	is_paused_game = false
	is_choosing_upgrade = false
	is_choosing_event = false
	is_waiting_for_next_wave = false
	wave_timer.stop()
	clear_pending_wave_spawns()
	wave_timer_mode = WAVE_TIMER_MODE_IDLE
	clear_threat_preview_override()
	RunState.register_run_end(
		current_wave,
		kill_count,
		elapsed_time,
		str(player.get_archetype_id()) if player != null and is_instance_valid(player) and player.has_method("get_archetype_id") else "",
		run_contract_choice_waves.duplicate(true),
		defeated_boss_waves.duplicate()
	)
	RunState.bank_essence(essence_count)
	RunState.register_recent_run_summary(build_recent_run_summary())
	hide_boss_ui()
	set_combat_hud_visible(false)
	set_pause_screen_visible(false)
	set_choice_screen_visible(false)
	event_panel.visible = false
	upgrade_panel.visible = false
	set_game_over_screen_visible(true)
	game_over_label.visible = true
	game_over_stats.visible = true
	restart_button.visible = true
	menu_button.visible = true
	update_game_over_meta_label()
	update_game_over_action_buttons()
	safe_set_text(game_over_stats, build_game_over_summary_text())
	apply_threat_preview("")
	safe_set_text(game_over_action_hint_label, get_game_over_action_hint_text())
	safe_set_text(hint_label, get_game_over_action_hint_text())

func build_game_over_summary_text() -> String:
	if is_mobile_compact_viewport():
		return build_mobile_game_over_summary_text()
	var lines: Array[String] = []
	append_game_over_section(lines, "本局概览", [
		"坚持：%s  |  波次：第 %d 波  |  击杀：%d  |  精华：%d" % [format_time(elapsed_time), current_wave, kill_count, essence_count],
		"职业：%s" % get_run_archetype_summary_text(),
		"路线：%s" % ellipsize_summary_line(get_run_contract_timeline_text(), 42),
		"Boss: %s" % ellipsize_summary_line(get_run_boss_summary_text(), 42)
	])
	var build_entries: Array[String] = [
		ellipsize_summary_line(get_run_build_summary_text(), 54)
	]
	var route_identity_summary := get_run_route_identity_summary_text()
	if not route_identity_summary.is_empty():
		build_entries.append(ellipsize_summary_line(route_identity_summary, 54))
	var relic_summary := ""
	if player != null and is_instance_valid(player) and player.has_method("get_relic_summary_text"):
		relic_summary = str(player.get_relic_summary_text())
	if not relic_summary.is_empty():
		build_entries.append(ellipsize_summary_line(relic_summary, 54))
	var passive_summary := ""
	if player != null and is_instance_valid(player) and player.has_method("get_passive_summary_text"):
		passive_summary = str(player.get_passive_summary_text())
	if not passive_summary.is_empty():
		build_entries.append(ellipsize_summary_line(passive_summary, 54))
	var relic_chain_summary := get_run_relic_synergy_summary_text()
	if not relic_chain_summary.is_empty():
		build_entries.append(ellipsize_summary_line(relic_chain_summary, 54))
	var decision_chain_summary := get_run_decision_chain_summary_text()
	if not decision_chain_summary.is_empty():
		build_entries.append(ellipsize_summary_line(decision_chain_summary, 54))
	append_game_over_section(lines, "构筑总结", build_entries)
	var combat_entries: Array[String] = [
		ellipsize_summary_line(get_run_diagnosis_text(), 58)
	]
	var threat_summary := get_run_threat_summary_text()
	if not threat_summary.is_empty():
		combat_entries.append(ellipsize_summary_line(threat_summary, 58))
	var damage_chain_summary := get_recent_damage_chain_summary_text()
	if not damage_chain_summary.is_empty():
		combat_entries.append(ellipsize_summary_line(damage_chain_summary, 58))
	if is_mobile_compact_viewport() and not lines.is_empty():
		lines.append("")
	append_game_over_section(lines, "战斗复盘", combat_entries)
	var run_record_summary := get_run_record_summary_text()
	if not run_record_summary.is_empty():
		append_game_over_section(lines, "额外收获", [
			ellipsize_summary_line(run_record_summary, 58)
		])
	append_game_over_section(lines, "营地回流", build_game_over_camp_entries())
	append_game_over_section(lines, "下一把目标", [
		ellipsize_summary_line(get_run_followup_goal_text(), 58)
	])
	append_game_over_section(lines, "下一步行动", build_game_over_next_action_entries())
	return "\n".join(lines)

func build_mobile_game_over_summary_text() -> String:
	var lines: Array[String] = []
	var threat_summary := get_run_threat_summary_text()
	var diagnosis_text := get_run_diagnosis_text()
	var cause_text := threat_summary if not threat_summary.is_empty() else diagnosis_text
	if cause_text.is_empty():
		cause_text = "第 %d 波战斗压力过高" % current_wave
	lines.append("死因：" + ellipsize_summary_line(cause_text, 38))
	lines.append("带回：精华 +%d | 营地 %d | 击杀 %d" % [essence_count, RunState.meta_essence, kill_count])
	var route_text := "%s · %s" % [
		get_run_archetype_summary_text(),
		ellipsize_summary_line(get_run_contract_timeline_text(), 18)
	]
	var build_text := get_run_relic_synergy_summary_text()
	if build_text.is_empty():
		build_text = get_run_build_summary_text()
	lines.append("路线：" + ellipsize_summary_line(route_text, 36))
	lines.append("构筑：" + ellipsize_summary_line(build_text, 36))
	lines.append("下局：" + ellipsize_summary_line(get_run_followup_goal_text(), 38))
	return "\n".join(lines)

func append_mobile_game_over_section(lines: Array[String], title: String, entries: Array[String]) -> void:
	var visible_entries: Array[String] = []
	for entry in entries:
		var resolved_entry := str(entry).strip_edges()
		if not resolved_entry.is_empty():
			visible_entries.append(resolved_entry)
	if visible_entries.is_empty():
		return
	lines.append("【%s】" % title)
	for entry in visible_entries:
		lines.append(entry)

func build_game_over_camp_entries() -> Array[String]:
	var entries: Array[String] = []
	entries.append("本局带回：%d 永久精华  |  营地当前：%d" % [essence_count, RunState.meta_essence])
	var archetype_id := str(player.get_archetype_id()) if player != null and is_instance_valid(player) and player.has_method("get_archetype_id") else RunState.selected_archetype_id
	var contract_id := RunState.get_preparation_contract_id(archetype_id)
	var preparation_lines := RunState.get_preparation_summary_text(archetype_id, contract_id).split("\n", false)
	for preparation_line in preparation_lines:
		var cleaned := str(preparation_line).strip_edges()
		if cleaned.is_empty():
			continue
		entries.append(ellipsize_summary_line(cleaned, 58))
		if entries.size() >= 4:
			break
	entries.append("重开收益：营地祝福会直接进入下局，帮助更早扛过前几波并接上核心强化。")
	return entries

func build_game_over_next_action_entries() -> Array[String]:
	var entries: Array[String] = []
	if RunState.meta_essence > 0:
		entries.append("建议：返回主菜单，先进入营地成长，把精华换成永久祝福。")
		entries.append("想立刻练手：也可以直接重开，沿着上面的下一把目标验证调整。")
	else:
		entries.append("建议：直接重开，用本局复盘目标先推进到更高波次。")
		entries.append("如果想换路线：返回主菜单调整职业和推荐契约后再出击。")
	return entries

func update_game_over_action_buttons() -> void:
	var prioritize_camp := should_game_over_prioritize_camp()
	safe_set_text(restart_button, "再来一局" if is_mobile_compact_viewport() and prioritize_camp else "立即重开")
	if prioritize_camp:
		safe_set_text(menu_button, "去营地" if is_mobile_compact_viewport() else "去营地成长")
	else:
		safe_set_text(menu_button, "换准备" if is_mobile_compact_viewport() else "返回主菜单")
	safe_set_text(game_over_action_hint_label, get_game_over_action_hint_text())
	apply_game_over_button_priority_theme(prioritize_camp)

func apply_game_over_button_priority_theme(prioritize_camp: bool) -> void:
	apply_game_over_action_hint_theme(prioritize_camp)
	if prioritize_camp:
		apply_action_button_theme(
			restart_button,
			Color(0.113725, 0.168627, 0.278431, 0.96),
			Color(0.498039, 0.619608, 0.85098, 0.94),
			Color(0.92549, 0.964706, 1.0, 1.0)
		)
		apply_action_button_theme(
			menu_button,
			Color(0.905882, 0.45098, 0.196078, 0.96),
			Color(1.0, 0.745098, 0.47451, 0.96),
			Color(1.0, 0.972549, 0.92549, 1.0)
		)
		return
	apply_action_button_theme(
		restart_button,
		Color(0.905882, 0.45098, 0.196078, 0.96),
		Color(1.0, 0.745098, 0.47451, 0.96),
		Color(1.0, 0.972549, 0.92549, 1.0)
	)
	apply_action_button_theme(
		menu_button,
		Color(0.113725, 0.168627, 0.278431, 0.96),
		Color(0.498039, 0.619608, 0.85098, 0.94),
		Color(0.92549, 0.964706, 1.0, 1.0)
	)

func apply_game_over_action_hint_theme(prioritize_camp: bool) -> void:
	if game_over_action_hint_label == null or not is_instance_valid(game_over_action_hint_label):
		return
	if prioritize_camp:
		game_over_action_hint_label.add_theme_color_override("font_color", Color(1.0, 0.858824, 0.584314, 1.0))
		game_over_action_hint_label.add_theme_stylebox_override("normal", build_tight_stylebox(
			Color(0.129412, 0.105882, 0.066667, 0.84),
			Color(0.682353, 0.462745, 0.231373, 0.9),
			14,
			1,
			8
		))
		return
	game_over_action_hint_label.add_theme_color_override("font_color", Color(0.733333, 0.886275, 0.984314, 1.0))
	game_over_action_hint_label.add_theme_stylebox_override("normal", build_tight_stylebox(
		Color(0.070588, 0.113725, 0.164706, 0.84),
		Color(0.309804, 0.486275, 0.67451, 0.88),
		14,
		1,
		8
	))

func get_game_over_action_hint_text() -> String:
	var compact_mode := is_mobile_compact_viewport()
	var next_goal := get_compact_game_over_goal_text(24 if compact_mode else 54)
	if should_game_over_prioritize_camp():
		var blessing_name := get_recommended_game_over_blessing_name()
		if compact_mode:
			return "下局：%s | 去营地买%s" % [next_goal, blessing_name]
		return "下局目标：%s\n去营地：先买%s，再开始下一局。" % [next_goal, blessing_name]
	if compact_mode:
		return "下局：%s | 重开验证 / 换准备" % next_goal
	return "下局目标：%s\n立即重开：按目标验证，或返回主菜单换准备。" % next_goal

func get_compact_game_over_goal_text(limit: int) -> String:
	var goal_text := get_run_followup_goal_text().strip_edges()
	for prefix in ["下一把", "下局"]:
		if goal_text.begins_with(prefix):
			goal_text = goal_text.substr(prefix.length()).strip_edges()
	if goal_text.begins_with("：") or goal_text.begins_with(":"):
		goal_text = goal_text.substr(1).strip_edges()
	if goal_text.is_empty():
		goal_text = "先推进到更高波次，验证本局复盘调整。"
	return ellipsize_summary_line(goal_text, limit)

func get_recommended_game_over_blessing_name() -> String:
	var archetype_id := str(player.get_archetype_id()) if player != null and is_instance_valid(player) and player.has_method("get_archetype_id") else RunState.selected_archetype_id
	var contract_id := RunState.get_preparation_contract_id(archetype_id)
	match RunState.get_recommended_blessing_id(archetype_id, contract_id):
		"health":
			return "坚韧祝福"
		"speed":
			return "迅捷祝福"
		"focus":
			return "专注祝福"
		"supply":
			return "行囊祝福"
		_:
			return "推荐祝福"

func should_game_over_prioritize_camp() -> bool:
	var archetype_id := str(player.get_archetype_id()) if player != null and is_instance_valid(player) and player.has_method("get_archetype_id") else RunState.selected_archetype_id
	var contract_id := RunState.get_preparation_contract_id(archetype_id)
	var recommended_blessing_id := RunState.get_recommended_blessing_id(archetype_id, contract_id)
	var recommended_cost := RunState.get_blessing_cost(recommended_blessing_id)
	return recommended_cost >= 0 and RunState.meta_essence >= recommended_cost

func get_run_archetype_summary_text() -> String:
	if player != null and is_instance_valid(player) and player.has_method("get_archetype_name"):
		return player.get_archetype_name()
	return RunState.get_archetype_data(RunState.selected_archetype_id).get("display_name", "未记录职业")

func get_run_contract_timeline_text() -> String:
	if run_contract_choice_waves.is_empty():
		return "未签订高压契约"
	var contract_entries: Array[Dictionary] = []
	for contract_id in run_contract_choice_waves.keys():
		contract_entries.append({
			"id": str(contract_id),
			"wave": int(run_contract_choice_waves[contract_id])
		})
	for index in range(contract_entries.size()):
		for compare_index in range(index + 1, contract_entries.size()):
			if int(contract_entries[compare_index].get("wave", 0)) < int(contract_entries[index].get("wave", 0)):
				var swapped_entry: Dictionary = contract_entries[index]
				contract_entries[index] = contract_entries[compare_index]
				contract_entries[compare_index] = swapped_entry
	var parts: Array[String] = []
	for entry in contract_entries:
		parts.append("%s@W%d" % [RunState.get_contract_display_name(str(entry.get("id", ""))), int(entry.get("wave", 0))])
	if not pact_reward_bias.is_empty():
		parts.append("终局锁定：%s" % get_pact_display_name())
	return " / ".join(parts)

func get_run_boss_summary_text() -> String:
	if defeated_boss_waves.is_empty():
		return "未击败 Boss"
	var parts: Array[String] = []
	for boss_wave in defeated_boss_waves:
		var resolved_wave := int(boss_wave)
		parts.append("%s(W%d)" % [RunState.get_boss_display_name(get_boss_role_for_wave_number(resolved_wave)), resolved_wave])
	return " / ".join(parts)

func get_run_build_summary_text() -> String:
	var lines: Array[String] = []
	lines.append("本局成型：%s" % get_run_build_name())
	lines.append(get_run_core_relic_text())
	var keyword_summary := get_run_key_upgrade_text()
	if not keyword_summary.is_empty():
		lines.append(keyword_summary)
	lines.append(get_run_route_identity_summary_text())
	lines.append("作战风格：%s" % get_run_combat_identity_text())
	return "\n".join(lines)

func get_run_build_name() -> String:
	var archetype_name := get_run_archetype_summary_text()
	var contract_label := get_run_contract_build_label(get_primary_run_contract_id())
	var family_label := get_run_primary_family_label()
	if not contract_label.is_empty() and not family_label.is_empty():
		if contract_label.find(family_label) != -1:
			return "%s·%s流" % [archetype_name, contract_label]
		return "%s·%s%s流" % [archetype_name, contract_label, family_label]
	if not family_label.is_empty():
		return "%s·%s流" % [archetype_name, family_label]
	if not contract_label.is_empty():
		return "%s·%s构筑" % [archetype_name, contract_label]
	return "%s·均衡火力构筑" % archetype_name

func get_run_core_relic_text() -> String:
	var ranked_relics := get_ranked_run_relic_ids()
	if ranked_relics.is_empty():
		return "核心遗物：暂无 Boss 遗物定型"
	var parts: Array[String] = []
	for index in range(min(3, ranked_relics.size())):
		var relic_id := ranked_relics[index]
		var relic_text := "%s%s" % [get_relic_badge_text(relic_id), RunState.get_relic_display_name(relic_id)]
		if run_route_aligned_relics.has(relic_id):
			relic_text += "[牵引命中]"
		parts.append(relic_text)
	return "核心遗物：" + " / ".join(parts)

func get_run_key_upgrade_text() -> String:
	var ranked_upgrades := get_ranked_run_upgrade_ids()
	if ranked_upgrades.is_empty():
		return ""
	var parts: Array[String] = []
	for index in range(min(4, ranked_upgrades.size())):
		var upgrade_id := ranked_upgrades[index]
		parts.append(format_run_upgrade_summary(upgrade_id, int(run_selected_upgrade_counts.get(upgrade_id, 0))))
	return "关键词条：" + " / ".join(parts)

func get_run_route_identity_summary_text() -> String:
	var contract_id := get_primary_run_contract_id()
	if contract_id.is_empty():
		return "路线定型：未锁定高压契约，以常规强化推进战线"
	var wave_number := int(run_contract_choice_waves.get(contract_id, 0))
	var detail_parts: Array[String] = []
	var reward_family := get_contract_reward_family_label(contract_id)
	if not reward_family.is_empty():
		detail_parts.append("终局维持%s遗物牵引" % reward_family)
	if not run_route_aligned_relics.is_empty():
		var hit_parts: Array[String] = []
		for index in range(min(2, run_route_aligned_relics.size())):
			hit_parts.append(RunState.get_relic_display_name(run_route_aligned_relics[index]))
		detail_parts.append("并命中 %s" % " / ".join(hit_parts))
	elif current_wave >= 10:
		detail_parts.append("但本局尚未命中牵引遗物")
	var detail_text := ""
	if not detail_parts.is_empty():
		detail_text = "，%s" % "，".join(detail_parts)
	return "路线定型：W%d 锁定%s%s" % [wave_number, RunState.get_contract_display_name(contract_id), detail_text]

func get_run_combat_identity_text() -> String:
	var archetype_id := get_run_archetype_id()
	var base_text := ""
	match archetype_id:
		"warden":
			base_text = "以前线承压与震击清场稳住战线"
		"ranger":
			base_text = "以走位拉扯和箭幕扩散持续滚雪球"
		"arcanist":
			base_text = "以技能爆发串联灌注普攻完成收割"
		"tempest":
			base_text = "以高速穿插和导流连锁维持输出节奏"
		_:
			base_text = "以持续射击和技能循环维持基本压制"
	var family_label := get_run_primary_family_label()
	match family_label:
		"巨像":
			return base_text + "，偏向高容错正面压制。"
		"风暴":
			return base_text + "，更强调提速、远程压制与循环覆盖。"
		"裂隙":
			return base_text + "，主打高机动追击与散射补刀。"
		"复苏":
			return base_text + "，容错更高，适合拉长战斗换取翻盘。"
		"时律":
			return base_text + "，重视节奏连段与技能周转。"
		"回响":
			return base_text + "，会在技能窗口追加成片补伤。"
		"镜纹":
			return base_text + "，偏向无伤突进与短时爆发。"
		_:
			return base_text + "。"

func get_primary_run_contract_id() -> String:
	if not pact_reward_bias.is_empty():
		return get_active_contract_event_id()
	var selected_contract_id := ""
	var selected_wave := -1
	for contract_id in run_contract_choice_waves.keys():
		var wave_value := int(run_contract_choice_waves[contract_id])
		if wave_value > selected_wave:
			selected_wave = wave_value
			selected_contract_id = str(contract_id)
	return selected_contract_id

func get_run_contract_build_label(contract_id: String) -> String:
	if contract_id.is_empty():
		return ""
	return RunState.get_contract_display_name(contract_id).replace("契约", "")

func get_contract_reward_family_label(contract_id: String) -> String:
	match contract_id:
		"blood_pact":
			return "巨像"
		"storm_pact":
			return "风暴"
		"rift_pact":
			return "裂隙"
		_:
			return ""

func get_run_primary_family_label() -> String:
	var family_scores: Dictionary = {}
	var family_order: Array[String] = []
	var contract_family := get_contract_reward_family_label(get_primary_run_contract_id())
	if not contract_family.is_empty():
		family_scores[contract_family] = 2
		family_order.append(contract_family)
	for relic_id in run_route_aligned_relics:
		var route_family := get_relic_family_label(relic_id)
		if not family_scores.has(route_family):
			family_scores[route_family] = 0
			family_order.append(route_family)
		family_scores[route_family] = int(family_scores[route_family]) + 3
	for relic_id in run_selected_relics:
		var family_label := get_relic_family_label(relic_id)
		if not family_scores.has(family_label):
			family_scores[family_label] = 0
			family_order.append(family_label)
		family_scores[family_label] = int(family_scores[family_label]) + 1
	if family_order.is_empty():
		return ""
	var best_family := family_order[0]
	var best_score := int(family_scores[best_family])
	for family_label in family_order:
		var score := int(family_scores[family_label])
		if score > best_score:
			best_score = score
			best_family = family_label
	return best_family

func get_ranked_run_relic_ids() -> Array[String]:
	var ranked: Array[String] = []
	for relic_id in run_route_aligned_relics:
		if not ranked.has(relic_id):
			ranked.append(relic_id)
	for relic_id in run_selected_relics:
		if not ranked.has(relic_id):
			ranked.append(relic_id)
	return ranked

func get_ranked_run_upgrade_ids() -> Array[String]:
	var ranked: Array[String] = []
	for upgrade_id in run_selected_upgrades:
		if ranked.has(upgrade_id):
			continue
		if bool(UPGRADE_POOL.get(upgrade_id, {}).get("boss_reward", false)):
			continue
		ranked.append(upgrade_id)
	for index in range(ranked.size()):
		for compare_index in range(index + 1, ranked.size()):
			var left_id := ranked[index]
			var right_id := ranked[compare_index]
			var left_score := get_run_upgrade_priority_score(left_id, int(run_selected_upgrade_counts.get(left_id, 0)))
			var right_score := get_run_upgrade_priority_score(right_id, int(run_selected_upgrade_counts.get(right_id, 0)))
			if right_score > left_score:
				var swapped_id := ranked[index]
				ranked[index] = ranked[compare_index]
				ranked[compare_index] = swapped_id
	return ranked

func get_run_upgrade_priority_score(upgrade_id: String, count: int) -> int:
	if count <= 0 or not UPGRADE_POOL.has(upgrade_id):
		return -1
	var upgrade_data: Dictionary = UPGRADE_POOL[upgrade_id]
	var score := count * 10
	match str(upgrade_data.get("rarity", "common")):
		"epic":
			score += 40
		"rare":
			score += 24
		"boss":
			score += 18
		_:
			score += 8
	if not Array(upgrade_data.get("archetypes", [])).is_empty():
		score += 16
	if upgrade_id.find("skill_evolution") != -1:
		score += 14
	if upgrade_id in ["multishot", "hunter_instinct", "warden_retaliation", "ranger_momentum", "arcanist_spellweave", "tempest_conductor", "combat_frenzy"]:
		score += 12
	if upgrade_id in ["bullet_damage", "skill_haste", "fire_rate", "health", "speed"]:
		score -= 2
	return score

func format_run_upgrade_summary(upgrade_id: String, count: int) -> String:
	if count <= 0 or not UPGRADE_POOL.has(upgrade_id):
		return ""
	match upgrade_id:
		"bullet_damage":
			return "子弹伤害 +%d" % count
		"health":
			return "最大生命 +%d" % count
		"speed":
			return "移速强化 x%d" % count
		"fire_rate":
			return "快速射击 x%d" % count
		"skill_haste":
			return "冷却压缩 x%d" % count
	var title := str(UPGRADE_POOL[upgrade_id].get("title", upgrade_id))
	if count == 1:
		return title
	if is_level_style_upgrade(upgrade_id):
		return "%s Lv.%d" % [title, count]
	return "%s x%d" % [title, count]

func is_level_style_upgrade(upgrade_id: String) -> bool:
	return upgrade_id in [
		"multishot",
		"hunter_instinct",
		"combat_frenzy",
		"warden_skill_evolution",
		"warden_retaliation",
		"ranger_skill_evolution",
		"ranger_momentum",
		"arcanist_skill_evolution",
		"arcanist_spellweave",
		"tempest_skill_evolution",
		"tempest_conductor"
	]

func get_run_archetype_id() -> String:
	if player != null and is_instance_valid(player) and player.has_method("get_archetype_id"):
		return str(player.get_archetype_id())
	return RunState.selected_archetype_id

func get_run_record_summary_text() -> String:
	var summary_parts: Array[String] = []
	for record_message in run_record_messages:
		if record_message.is_empty():
			continue
		if not summary_parts.has(record_message):
			summary_parts.append(record_message)
	if summary_parts.is_empty():
		return ""
	return " / ".join(summary_parts)

func get_run_relic_synergy_summary_text() -> String:
	if run_relic_synergy_hit_count <= 0 and run_relic_synergy_guarantee_count <= 0 and run_relic_synergy_miss_count <= 0:
		return ""
	var parts: Array[String] = []
	if run_relic_synergy_hit_count > 0:
		parts.append("后续成长命中 %d 次" % run_relic_synergy_hit_count)
	if run_relic_synergy_guarantee_count > 0:
		parts.append("保底接上 %d 次" % run_relic_synergy_guarantee_count)
	if run_relic_synergy_miss_count > 0:
		parts.append("错过协同 %d 次" % run_relic_synergy_miss_count)
	return "遗物链条：" + " / ".join(parts)

func get_run_relic_validation_summary_text() -> String:
	var validation_parts: Array[String] = []
	for record_message in run_record_messages:
		var is_followup_validation := record_message.contains("遗物后续：") and record_message.contains("下波验证")
		var is_recent_run_validation := record_message.contains("复盘验证：")
		if not is_followup_validation and not is_recent_run_validation:
			continue
		var cleaned := record_message.replace("遗物后续：", "").replace("复盘验证：", "").strip_edges()
		if not validation_parts.has(cleaned):
			validation_parts.append(cleaned)
	if validation_parts.is_empty():
		return ""
	return "遗物验证：" + " / ".join(validation_parts)

func get_run_decision_chain_summary_text() -> String:
	var parts: Array[String] = []
	if run_event_correction_hit_count > 0 or run_event_correction_miss_count > 0:
		var correction_parts: Array[String] = []
		if run_event_correction_hit_count > 0:
			correction_parts.append("采纳 %d 次" % run_event_correction_hit_count)
		if run_event_correction_miss_count > 0:
			correction_parts.append("错过 %d 次" % run_event_correction_miss_count)
		parts.append("检定纠偏" + " ".join(correction_parts))
	if run_boss_prep_hit_count > 0 or run_boss_prep_miss_count > 0:
		var boss_prep_parts: Array[String] = []
		if run_boss_prep_hit_count > 0:
			boss_prep_parts.append("采纳 %d 次" % run_boss_prep_hit_count)
		if run_boss_prep_miss_count > 0:
			boss_prep_parts.append("错过 %d 次" % run_boss_prep_miss_count)
		parts.append("Boss 准备" + " ".join(boss_prep_parts))
	if parts.is_empty():
		return ""
	return "决策链条：" + " / ".join(parts)

func get_run_pickup_summary_text() -> String:
	var parts: Array[String] = []
	var essence_count_total := int(run_pickup_counts.get("essence", 0))
	var healing_count_total := int(run_pickup_counts.get("healing", 0))
	var skill_count_total := int(run_pickup_counts.get("skill", 0))
	var ward_count_total := int(run_pickup_counts.get("ward", 0))
	var frenzy_count_total := int(run_pickup_counts.get("frenzy", 0))
	var healing_deferred_total := int(run_pickup_deferred_counts.get("healing", 0))
	var skill_deferred_total := int(run_pickup_deferred_counts.get("skill", 0))
	var ward_deferred_total := int(run_pickup_deferred_counts.get("ward", 0))
	var frenzy_deferred_total := int(run_pickup_deferred_counts.get("frenzy", 0))
	if essence_count_total > 0:
		parts.append("精华 %d" % essence_count_total)
	if healing_count_total > 0:
		parts.append("治疗 %d" % healing_count_total)
	if skill_count_total > 0:
		parts.append("充能 %d" % skill_count_total)
	if ward_count_total > 0:
		parts.append("护佑 %d" % ward_count_total)
	if frenzy_count_total > 0:
		parts.append("狂热 %d" % frenzy_count_total)
	var deferred_parts: Array[String] = []
	if healing_deferred_total > 0:
		deferred_parts.append("治疗 %d" % healing_deferred_total)
	if skill_deferred_total > 0:
		deferred_parts.append("充能 %d" % skill_deferred_total)
	if ward_deferred_total > 0:
		deferred_parts.append("护佑 %d" % ward_deferred_total)
	if frenzy_deferred_total > 0:
		deferred_parts.append("狂热 %d" % frenzy_deferred_total)
	if parts.is_empty():
		return ""
	if not deferred_parts.is_empty():
		parts.append("留球兑现 " + " / ".join(deferred_parts))
	return "战场补给：" + " / ".join(parts)

func get_run_pickup_diagnosis_text() -> String:
	var diagnosis_tags := get_run_pickup_diagnosis_tags()
	if diagnosis_tags.has("deferred_resource_window"):
		return "焦点：开始把留球转成后手收益。"
	if diagnosis_tags.has("survivability_pickup_gap"):
		return "焦点：治疗和护佑明显不足。"
	if diagnosis_tags.has("survivability_deferred_window"):
		return "焦点：开始把回稳资源留到危险时点。"
	if diagnosis_tags.has("survivability_stabilized"):
		return "焦点：血线有接住，下一步转成走位收益。"
	if diagnosis_tags.has("damage_pickup_gap"):
		return "焦点：充能和狂热不足，技能节奏没顶起来。"
	if diagnosis_tags.has("damage_deferred_window"):
		return "焦点：开始把充能和狂热留给强势窗口。"
	if diagnosis_tags.has("damage_window_online"):
		return "焦点：节奏补给有接住，继续围绕技能窗滚雪球。"
	if diagnosis_tags.has("economy_pickup_gap"):
		return "焦点：精华利用偏少，前期仍在卡资源。"
	if diagnosis_tags.has("economy_ready"):
		return "焦点：资源够用，下一步更早转核心强化。"
	if diagnosis_tags.has("tempo_pickup_online"):
		return "焦点：节奏型掉落有接住，构筑开始会滚强势期。"
	return ""

func get_run_pickup_diagnosis_tags() -> Array[String]:
	var diagnosis_tags := get_run_diagnosis_tags()
	var pickup_tags: Array[String] = []
	var essence_count_total := int(run_pickup_counts.get("essence", 0))
	var healing_count_total := int(run_pickup_counts.get("healing", 0))
	var skill_count_total := int(run_pickup_counts.get("skill", 0))
	var ward_count_total := int(run_pickup_counts.get("ward", 0))
	var frenzy_count_total := int(run_pickup_counts.get("frenzy", 0))
	var deferred_total := int(run_pickup_deferred_counts.get("healing", 0)) + int(run_pickup_deferred_counts.get("skill", 0)) + int(run_pickup_deferred_counts.get("ward", 0)) + int(run_pickup_deferred_counts.get("frenzy", 0))
	if deferred_total >= 4:
		pickup_tags.append("deferred_resource_window")
	if diagnosis_tags.has("survivability"):
		if healing_count_total <= 0 and ward_count_total <= 0:
			pickup_tags.append("survivability_pickup_gap")
		elif int(run_pickup_deferred_counts.get("healing", 0)) + int(run_pickup_deferred_counts.get("ward", 0)) >= 2:
			pickup_tags.append("survivability_deferred_window")
		elif healing_count_total + ward_count_total >= 4:
			pickup_tags.append("survivability_stabilized")
	if diagnosis_tags.has("damage_curve"):
		if skill_count_total + frenzy_count_total <= 1:
			pickup_tags.append("damage_pickup_gap")
		elif int(run_pickup_deferred_counts.get("skill", 0)) + int(run_pickup_deferred_counts.get("frenzy", 0)) >= 2:
			pickup_tags.append("damage_deferred_window")
		else:
			pickup_tags.append("damage_window_online")
	if diagnosis_tags.has("economy") or diagnosis_tags.has("reroll_dependence"):
		if essence_count_total <= 3:
			pickup_tags.append("economy_pickup_gap")
		else:
			pickup_tags.append("economy_ready")
	if skill_count_total > 0 or frenzy_count_total > 0:
		pickup_tags.append("tempo_pickup_online")
	return pickup_tags

func get_run_pickup_deferred_summary_text() -> String:
	var parts: Array[String] = []
	var healing_deferred_total := int(run_pickup_deferred_counts.get("healing", 0))
	var skill_deferred_total := int(run_pickup_deferred_counts.get("skill", 0))
	var ward_deferred_total := int(run_pickup_deferred_counts.get("ward", 0))
	var frenzy_deferred_total := int(run_pickup_deferred_counts.get("frenzy", 0))
	if healing_deferred_total > 0:
		parts.append("治疗 %d" % healing_deferred_total)
	if skill_deferred_total > 0:
		parts.append("充能 %d" % skill_deferred_total)
	if ward_deferred_total > 0:
		parts.append("护佑 %d" % ward_deferred_total)
	if frenzy_deferred_total > 0:
		parts.append("狂热 %d" % frenzy_deferred_total)
	if parts.is_empty():
		return ""
	return " / ".join(parts)

func get_run_pickup_deferred_context_summary_text() -> String:
	var parts: Array[String] = []
	var boss_phase_total := int(run_pickup_deferred_context_counts.get("boss_phase", 0))
	var boss_support_total := int(run_pickup_deferred_context_counts.get("boss_support", 0))
	var pact_wave_total := int(run_pickup_deferred_context_counts.get("pact_wave", 0))
	var free_total := int(run_pickup_deferred_context_counts.get("free", 0))
	if boss_phase_total > 0:
		parts.append("二阶段 %d" % boss_phase_total)
	if boss_support_total > 0:
		parts.append("补援拍点 %d" % boss_support_total)
	if pact_wave_total > 0:
		parts.append("高压拍点 %d" % pact_wave_total)
	if free_total > 0:
		parts.append("常态 %d" % free_total)
	if parts.is_empty():
		return ""
	return "场景兑现：" + " / ".join(parts)

func get_run_pickup_deferred_context_focus_id() -> String:
	var best_context_id := ""
	var best_value := 0
	for context_id in ["boss_phase", "boss_support", "pact_wave", "free"]:
		var value := int(run_pickup_deferred_context_counts.get(context_id, 0))
		if value > best_value:
			best_value = value
			best_context_id = context_id
	return best_context_id

func get_run_pickup_context_mastery_goal_text() -> String:
	var focus_id := get_run_pickup_deferred_context_focus_id()
	if focus_id.is_empty():
		return ""
	match get_run_archetype_id():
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
		_:
			return ""

func get_enemy_role_display_name(role: String) -> String:
	match role:
		"ranged":
			return "远程"
		"skirmisher":
			return "突进"
		"bomber":
			return "爆裂"
		_:
			return "近战"

func get_enemy_role_read_text(role: String) -> String:
	match role:
		"ranged":
			return "读法：远程单位先拆火力线，保持横向走位，不要沿弹道后撤。"
		"skirmisher":
			return "读法：突进单位蓄力闪光后再侧移，保留技能反打贴脸窗口。"
		"bomber":
			return "读法：爆裂单位贴近会自爆，先拉开爆点，再用范围火力清掉。"
		_:
			return "读法：近战单位先拉成一条线，边退边清前排，别被包围换血。"

func get_sorted_role_counts(role_counts: Dictionary) -> Array[String]:
	var sorted_roles: Array[String] = []
	for role_key in role_counts.keys():
		var resolved_role := str(role_key)
		if int(role_counts.get(resolved_role, 0)) <= 0:
			continue
		sorted_roles.append(resolved_role)
	for index in range(sorted_roles.size()):
		for compare_index in range(index + 1, sorted_roles.size()):
			var left_role := sorted_roles[index]
			var right_role := sorted_roles[compare_index]
			if int(role_counts.get(right_role, 0)) > int(role_counts.get(left_role, 0)):
				var swapped_role := sorted_roles[index]
				sorted_roles[index] = sorted_roles[compare_index]
				sorted_roles[compare_index] = swapped_role
	return sorted_roles

func get_recent_damage_window_events() -> Array[Dictionary]:
	var window_events: Array[Dictionary] = []
	var window_start: float = maxf(elapsed_time - 6.0, 0.0)
	for event in recent_damage_events:
		if float(event.get("time_seconds", 0.0)) >= window_start:
			window_events.append(event)
	if not window_events.is_empty():
		return window_events
	for index in range(max(recent_damage_events.size() - 4, 0), recent_damage_events.size()):
		window_events.append(recent_damage_events[index])
	return window_events

func get_recent_damage_summary_payload() -> Dictionary:
	var window_events := get_recent_damage_window_events()
	if window_events.is_empty():
		return {}
	var ordered_labels: Array[String] = []
	var damage_totals: Dictionary = {}
	var hit_totals: Dictionary = {}
	var last_event: Dictionary = window_events[window_events.size() - 1]
	for event in window_events:
		var source_label := str(event.get("source_detail", ""))
		if source_label.is_empty():
			source_label = str(event.get("source_tag", "未识别伤害"))
		if not damage_totals.has(source_label):
			damage_totals[source_label] = 0
			hit_totals[source_label] = 0
			ordered_labels.append(source_label)
		damage_totals[source_label] = int(damage_totals.get(source_label, 0)) + int(event.get("amount", 0))
		hit_totals[source_label] = int(hit_totals.get(source_label, 0)) + 1
	var parts: Array[String] = []
	for source_label in ordered_labels:
		parts.append("%s x%d(%d伤)" % [
			source_label,
			int(hit_totals.get(source_label, 0)),
			int(damage_totals.get(source_label, 0))
		])
	var last_source_text := str(last_event.get("source_detail", ""))
	if last_source_text.is_empty():
		last_source_text = str(last_event.get("source_tag", "未识别伤害"))
	var early_read_text := get_recent_early_threat_read_text(window_events)
	var summary := "致命压力链：最后一击 %s | 最近 6 秒 %s" % [last_source_text, " / ".join(parts)]
	if not early_read_text.is_empty():
		summary += " | " + early_read_text
	return {
		"summary": summary,
		"last_source_tag": str(last_event.get("source_tag", "")),
		"last_source_text": last_source_text
	}

func get_recent_early_threat_read_text(events: Array[Dictionary]) -> String:
	for index in range(events.size() - 1, -1, -1):
		var event := events[index]
		var wave := int(event.get("wave", 0))
		if wave < 2 or wave > 4:
			continue
		match str(event.get("source_tag", "")):
			"ranged_projectile":
				return "早期读法：远程火力线压血，下一局先横移拆线"
			"skirmisher_contact":
				return "早期读法：突进贴脸压血，下一局预留侧移和技能反打"
			"bomber_blast", "bomber_shrapnel":
				return "早期读法：爆裂范围压血，下一局看到红圈先拉开"
	return ""

func get_current_danger_window_duration() -> float:
	if current_danger_window_started_at < 0.0:
		return 0.0
	return max(elapsed_time - current_danger_window_started_at, 0.0)

func get_danger_window_summary_payload() -> Dictionary:
	var danger_duration := get_current_danger_window_duration()
	var threat_snapshot := get_run_threat_snapshot()
	var summary_parts: Array[String] = []
	if danger_duration > 0.0:
		var rounded_duration := float(int(round(danger_duration * 10.0))) / 10.0
		summary_parts.append("低血线持续 %.1f 秒" % rounded_duration)
	elif run_low_health_time_seconds >= 8.0:
		summary_parts.append("本局长期处于低血线压力")
	var pressure_text := str(threat_snapshot.get("pressure_text", ""))
	if not pressure_text.is_empty():
		summary_parts.append("敌群组合：" + pressure_text)
	if not recent_boss_warning_text.is_empty():
		summary_parts.append("Boss 压制：" + recent_boss_warning_text)
	if summary_parts.is_empty():
		return {}
	return {
		"summary": "危险窗口：" + " | ".join(summary_parts),
		"danger_window_seconds": danger_duration,
		"boss_warning_text": recent_boss_warning_text
	}

func get_run_threat_snapshot() -> Dictionary:
	var role_counts := {
		"melee": 0,
		"ranged": 0,
		"skirmisher": 0,
		"bomber": 0
	}
	var pressure_boss_id := ""
	var pressure_boss_phase := ""
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy == null or not is_instance_valid(enemy):
			continue
		if bool(enemy.get("is_boss")):
			pressure_boss_id = str(enemy.get("boss_variant_id"))
			pressure_boss_phase = "二阶段" if bool(enemy.get("boss_phase_two_triggered")) else "一阶段"
			continue
		var role := str(enemy.get("enemy_role"))
		if role.is_empty():
			role = "melee"
		role_counts[role] = int(role_counts.get(role, 0)) + 1
	var sorted_roles := get_sorted_role_counts(role_counts)
	var pressure_role := sorted_roles[0] if not sorted_roles.is_empty() else ""
	var pressure_wave_type := "normal"
	if is_boss_wave():
		pressure_wave_type = "boss"
	elif is_pact_wave_active():
		pressure_wave_type = "pact"
	var summary_parts: Array[String] = []
	if pressure_wave_type == "boss" and not pressure_boss_id.is_empty():
		summary_parts.append("崩盘节点：第 %d 波 %s·%s" % [
			current_wave,
			RunState.get_boss_display_name(pressure_boss_id),
			pressure_boss_phase if not pressure_boss_phase.is_empty() else "一阶段"
		])
	elif pressure_wave_type == "pact":
		var pact_name := get_pact_display_name()
		if pact_name.is_empty():
			pact_name = "契约"
		summary_parts.append("崩盘节点：第 %d 波 %s高压波" % [current_wave, pact_name])
	else:
		summary_parts.append("崩盘节点：第 %d 波常规战斗" % current_wave)
	var pressure_parts: Array[String] = []
	for index in range(min(2, sorted_roles.size())):
		var role_id := sorted_roles[index]
		var role_count := int(role_counts.get(role_id, 0))
		if role_count <= 0:
			continue
		pressure_parts.append("%s敌群 x%d" % [get_enemy_role_display_name(role_id), role_count])
	if not pressure_parts.is_empty():
		summary_parts.append("主压力：" + " / ".join(pressure_parts))
	elif pressure_wave_type == "boss" and not pressure_boss_id.is_empty():
		summary_parts.append("主压力：Boss 正面压制")
	return {
		"threat_summary": "战场崩盘：" + " | ".join(summary_parts),
		"pressure_text": " / ".join(pressure_parts),
		"pressure_role": pressure_role,
		"pressure_boss_id": pressure_boss_id,
		"pressure_boss_phase": pressure_boss_phase,
		"pressure_wave_type": pressure_wave_type
	}

func get_run_threat_summary_text() -> String:
	return str(get_run_threat_snapshot().get("threat_summary", ""))

func get_run_encounter_director_focus_id() -> String:
	if is_boss_wave():
		return "boss_support"
	if is_pact_wave_active():
		if not pact_enemy_focus.is_empty():
			return "pact_" + pact_enemy_focus
		return "pact"
	if current_wave < 3:
		return ""
	return get_reactive_wave_focus_role()

func get_player_combat_cue_context_id() -> String:
	if is_boss_wave():
		if last_boss_phase_text == "二阶段":
			return "boss_phase"
		if pending_wave_spawn_context == SPAWN_CONTEXT_BOSS_SUPPORT and pending_wave_spawned_count > 0:
			return "boss_support"
	if is_pact_wave_active():
		return "pact_wave"
	return ""

func get_run_encounter_director_summary_text() -> String:
	var focus_id := get_run_encounter_director_focus_id()
	if focus_id.is_empty():
		return ""
	if focus_id == "boss_support":
		var support_count: int = clampi(current_wave - 3, 2, 4)
		var support_note := get_boss_support_director_note(support_count)
		if support_note.is_empty():
			return ""
		return "遭遇导演：%s波次改成分段增援检定，%s" % [
			RunState.get_boss_display_name(get_boss_role_for_wave()),
			support_note
		]
	if focus_id.begins_with("pact_"):
		return "遭遇导演：%s，本轮高压波会围绕%s展开。" % [
			get_pact_wave_banner_text(),
			get_pact_wave_threat_text()
		]
	var director_summary := get_wave_spawn_director_summary()
	if director_summary.is_empty():
		return ""
	if is_event_choice_check_wave():
		return "遭遇导演：事件后构筑检定，%s" % director_summary
	return "遭遇导演：本局末段转向%s检定，%s" % [
		get_enemy_role_display_name(focus_id),
		director_summary
	]

func clear_threat_preview_override() -> void:
	threat_preview_override_text = ""
	threat_preview_override_title = "战场压力"
	threat_preview_override_started_at = -1.0
	threat_preview_override_duration = 0.0

func set_threat_preview_override(text: String, title: String = "战场压力", duration: float = 0.0) -> void:
	threat_preview_override_text = text.strip_edges()
	threat_preview_override_title = title
	threat_preview_override_started_at = elapsed_time
	threat_preview_override_duration = max(duration, 0.0)

func get_current_threat_preview_title() -> String:
	if is_choosing_event:
		return "契约抉择" if is_contract_crisis_wave() else "事件抉择"
	if is_choosing_upgrade:
		return "Boss 奖励" if pending_boss_reward else "强化决策"
	if is_waiting_for_next_wave:
		return "Boss 收尾" if pending_boss_reward else "战场间隙"
	if is_boss_wave():
		return "Boss 压力"
	if is_pact_wave_active():
		return "契约高压"
	return "战场压力"

func apply_threat_preview_theme(title: String) -> void:
	if threat_panel == null or threat_title_label == null or threat_label == null:
		return
	var panel_color := Color(0.94, 0.9, 0.82, 0.92)
	var title_color := Color(0.992157, 0.780392, 0.52549, 1.0)
	var body_color := Color(0.945098, 0.933333, 0.85098, 1.0)
	match title:
		"Boss 预警":
			panel_color = Color(1.0, 0.86, 0.8, 0.94)
			title_color = Color(1.0, 0.486275, 0.356863, 1.0)
			body_color = Color(0.34, 0.16, 0.12, 1.0)
		"Boss 转阶段":
			panel_color = Color(1.0, 0.82, 0.82, 0.95)
			title_color = Color(1.0, 0.4, 0.3, 1.0)
			body_color = Color(0.34, 0.14, 0.14, 1.0)
		"Boss 压力", "Boss 收尾", "Boss 奖励":
			panel_color = Color(1.0, 0.93, 0.84, 0.94)
			title_color = Color(0.952941, 0.615686, 0.376471, 1.0)
			body_color = Color(0.30, 0.19, 0.12, 1.0)
		"契约高压", "契约抉择":
			panel_color = Color(0.96, 0.9, 1.0, 0.94)
			title_color = Color(0.741176, 0.552941, 0.964706, 1.0)
			body_color = Color(0.22, 0.16, 0.30, 1.0)
		"强化决策":
			panel_color = Color(0.9, 0.96, 1.0, 0.94)
			title_color = Color(0.419608, 0.717647, 0.929412, 1.0)
			body_color = Color(0.14, 0.21, 0.28, 1.0)
		"事件抉择":
			panel_color = Color(0.92, 0.98, 0.94, 0.94)
			title_color = Color(0.443137, 0.756863, 0.584314, 1.0)
			body_color = Color(0.14, 0.25, 0.18, 1.0)
		"战场间隙":
			panel_color = Color(0.94, 0.96, 1.0, 0.92)
			title_color = Color(0.509804, 0.65098, 0.929412, 1.0)
			body_color = Color(0.16, 0.21, 0.30, 1.0)
	threat_panel.modulate = panel_color
	threat_title_label.add_theme_color_override("font_color", title_color)
	threat_label.add_theme_color_override("font_color", body_color)

func get_compact_threat_preview_text(text: String) -> String:
	if not is_mobile_compact_viewport():
		return text
	var normalized_lines: Array[String] = []
	for raw_line in text.split("\n", false):
		var line := str(raw_line).strip_edges()
		if line.is_empty():
			continue
		line = line.replace("敌群预览：", "敌群：")
		line = line.replace("敌群预览:", "敌群：")
		line = line.replace("支援构成：", "补援：")
		line = line.replace("支援构成:", "补援：")
		line = line.replace("资源预案：", "资源：")
		line = line.replace("资源预案:", "资源：")
		normalized_lines.append(line)
	if normalized_lines.is_empty():
		return ""
	if normalized_lines.size() <= 2:
		return ellipsize_summary_line("  |  ".join(normalized_lines), 34)

	var priority_prefixes := [
		"Boss",
		"高压",
		"敌群：",
		"补援：",
		"首要威胁：",
		"读法：",
		"资源：",
		"遗物目标：",
		"事件",
		"强化",
		"战场"
	]
	var selected_lines: Array[String] = []
	for prefix in priority_prefixes:
		for line in normalized_lines:
			if selected_lines.has(line):
				continue
			if line.begins_with(prefix):
				selected_lines.append(line)
				if selected_lines.size() >= 2:
					break
		if selected_lines.size() >= 2:
			break
	for line in normalized_lines:
		if selected_lines.size() >= 2:
			break
		if not selected_lines.has(line):
			selected_lines.append(line)

	var compact_selected_lines: Array[String] = []
	for line in selected_lines:
		compact_selected_lines.append(line)
	return ellipsize_summary_line("  |  ".join(compact_selected_lines), 34)

func get_compact_threat_preview_title(title: String) -> String:
	if not is_mobile_compact_viewport():
		return title
	match title:
		"战场压力":
			return "压力"
		"Boss 压力", "Boss 收尾", "Boss 预警", "Boss 转阶段":
			return "Boss"
		"Boss 奖励":
			return "奖励"
		"契约高压", "契约抉择":
			return "契约"
		"强化决策":
			return "强化"
		"事件抉择":
			return "事件"
		"战场间隙":
			return "间隙"
		_:
			return title

func apply_threat_preview(text: String, title: String = "战场压力") -> void:
	var resolved_text := text.strip_edges()
	if threat_panel == null or threat_title_label == null or threat_label == null:
		return
	resolved_text = get_compact_threat_preview_text(resolved_text)
	apply_threat_preview_theme(title)
	safe_set_text(threat_title_label, get_compact_threat_preview_title(title))
	safe_set_text(threat_label, resolved_text)
	threat_panel.visible = not resolved_text.is_empty()

func get_threat_resource_timing_note(context_id: String = "") -> String:
	if player == null or not is_instance_valid(player):
		return ""
	if player.has_method("get_threat_resource_timing_prompt"):
		return str(player.call("get_threat_resource_timing_prompt", context_id)).strip_edges()
	return ""

func get_recent_relic_threat_preview_text() -> String:
	var recent_relic_id := get_recent_boss_reward_relic_id()
	if recent_relic_id.is_empty() or current_wave < 6 or pending_boss_reward:
		return ""
	var plan_text := get_boss_reward_next_plan_text(recent_relic_id).replace("下一阶段：", "")
	var split_index := plan_text.find("。")
	if split_index >= 0:
		plan_text = plan_text.substr(0, split_index + 1)
	return "遗物目标：%s - %s" % [
		RunState.get_relic_display_name(recent_relic_id),
		plan_text
	]

func show_threat_resource_timing_cue(context_id: String = "") -> void:
	if player == null or not is_instance_valid(player):
		return
	if not player.has_method("get_threat_resource_timing_cue"):
		return
	var cue = player.call("get_threat_resource_timing_cue", context_id)
	if typeof(cue) != TYPE_DICTIONARY:
		return
	var cue_text := str(cue.get("text", "")).strip_edges()
	if cue_text.is_empty():
		return
	var cue_color: Color = cue.get("color", Color.WHITE)
	if player.has_method("show_priority_resource_timing_cue"):
		player.call("show_priority_resource_timing_cue", cue_text, cue_color, context_id)
	elif player.has_method("show_status_text"):
		player.show_status_text(cue_text, cue_color)

func get_current_wave_threat_preview_text() -> String:
	if is_choosing_event:
		if is_contract_crisis_wave():
			return "高压契约节点：先决定路线，再评估下一段 Boss 遗物牵引。"
		return "事件决策中：补血线、补资源，或提前布局后半程路线。"
	if is_choosing_upgrade:
		if pending_boss_reward:
			return "Boss 奖励结算：优先补当前构筑短板，或命中路线牵引遗物。"
		return "强化决策中：优先处理当前短板，再决定本局输出或生存走向。"
	if is_waiting_for_next_wave:
		if pending_boss_reward:
			return "Boss 已击破，准备选择遗物奖励并整理下一波构筑。"
		return "战场已净空，准备进入下一次强化或事件选择。"
	if is_boss_wave():
		var boss_lines: Array[String] = []
		boss_lines.append(get_boss_wave_banner_text(get_boss_role_for_wave()))
		if not recent_boss_warning_text.is_empty():
			boss_lines.append(recent_boss_warning_text)
		else:
			var support_count: int = clampi(current_wave - 3, 2, 4)
			var support_preview := get_boss_support_preview_text(support_count)
			if not support_preview.is_empty():
				boss_lines.append(support_preview)
			var support_director_note := get_boss_support_director_note(support_count)
			if not support_director_note.is_empty():
				boss_lines.append(support_director_note)
			var support_resource_note := get_threat_resource_timing_note("boss_support")
			if not support_resource_note.is_empty():
				boss_lines.append("资源预案：" + support_resource_note)
			var relic_pressure_note := get_recent_relic_threat_preview_text()
			if not relic_pressure_note.is_empty():
				boss_lines.append(relic_pressure_note)
		return "\n".join(boss_lines)
	if is_pact_wave_active():
		var pact_lines := [
			get_pact_wave_banner_text(),
			get_pact_wave_threat_text(),
			get_pact_wave_reward_text()
		]
		var pact_resource_note := get_threat_resource_timing_note("pact_wave")
		if not pact_resource_note.is_empty():
			pact_lines.append("资源预案：" + pact_resource_note)
		var pact_role_read := get_current_wave_role_read_text(current_wave + 2 + pact_bonus_enemies)
		if not pact_role_read.is_empty():
			pact_lines.append(pact_role_read)
		var relic_pressure_note := get_recent_relic_threat_preview_text()
		if not relic_pressure_note.is_empty():
			pact_lines.append(relic_pressure_note)
		return "\n".join(pact_lines)
	var enemy_count := current_wave + 2 + get_reactive_wave_spawn_bonus()
	var parts: Array[String] = []
	var composition_preview := get_wave_composition_preview_text(enemy_count)
	if not composition_preview.is_empty():
		parts.append(composition_preview)
	var director_summary := get_wave_spawn_director_summary()
	if not director_summary.is_empty():
		parts.append(director_summary)
	var role_read_text := get_current_wave_role_read_text(enemy_count)
	if not role_read_text.is_empty():
		parts.append(role_read_text)
	var reactive_note := get_reactive_wave_director_note()
	if not reactive_note.is_empty():
		parts.append(reactive_note)
	var relic_pressure_note := get_recent_relic_threat_preview_text()
	if not relic_pressure_note.is_empty():
		parts.append(relic_pressure_note)
	if parts.is_empty():
		if current_wave <= 1:
			return "开局压力较低，先熟悉走位、射击与技能循环。"
		return "本波以常规敌群为主，优先击落高威胁目标。"
	return "\n".join(parts)

func get_current_wave_role_read_text(enemy_count: int) -> String:
	if enemy_count <= 0 or is_boss_wave():
		return ""
	if is_pact_wave_active():
		match pact_enemy_focus:
			"storm":
				return get_enemy_role_read_text("ranged")
			"rift":
				return get_enemy_role_read_text("skirmisher")
			_:
				return get_enemy_role_read_text("melee")
	var role_counts := get_wave_role_counts(enemy_count)
	var sorted_roles := get_sorted_role_counts(role_counts)
	if sorted_roles.is_empty():
		return ""
	return get_enemy_role_read_text(sorted_roles[0])

func update_threat_preview() -> void:
	if is_game_over:
		apply_threat_preview("")
		return
	if not threat_preview_override_text.is_empty() and threat_preview_override_duration > 0.0:
		if elapsed_time - threat_preview_override_started_at >= threat_preview_override_duration:
			clear_threat_preview_override()
	if not threat_preview_override_text.is_empty():
		apply_threat_preview(threat_preview_override_text, threat_preview_override_title)
		return
	apply_threat_preview(get_current_wave_threat_preview_text(), get_current_threat_preview_title())

func get_recent_damage_chain_summary_text() -> String:
	return str(get_recent_damage_summary_payload().get("summary", ""))

func get_danger_window_summary_text() -> String:
	return str(get_danger_window_summary_payload().get("summary", ""))

func get_recent_damage_followup_goal_text() -> String:
	var payload := get_recent_damage_summary_payload()
	var last_source_tag := str(payload.get("last_source_tag", ""))
	var last_source_text := str(payload.get("last_source_text", ""))
	var danger_payload := get_danger_window_summary_payload()
	var boss_warning_text := str(danger_payload.get("boss_warning_text", ""))
	match last_source_tag:
		"boss_projectile":
			if not boss_warning_text.is_empty():
				return "下一把把%s当成关键死亡点，尤其要提前应对“%s”，Boss 波前优先补移速和位移容错。" % [last_source_text, boss_warning_text]
			return "下一把把%s当成关键死亡点，Boss 波前优先补移速和位移容错，进二阶段前别交空保命技能。" % last_source_text
		"boss_contact":
			return "下一把重点练 Boss 贴身压制处理，Boss 波前优先补生命与爆发，避免被近身连压到死角。"
		"ranged_projectile":
			return "下一把优先补移速或清远程能力，先拆远程火力点，别在弹幕线上久站换血。"
		"bomber_blast", "bomber_shrapnel":
			return "下一把优先补机动和范围清怪，看到爆裂敌群先拉开再输出，别把位移交在爆点附近。"
		"skirmisher_contact":
			return "下一把优先补拉扯空间和瞬时爆发，留技能应对突进切后排，不要让敌人贴脸连段。"
		"melee_contact":
			return "下一把优先补生命与前排清场效率，别在近战堆里硬换血，把怪线先拉开。"
		_:
			return ""

func get_run_threat_followup_goal_text() -> String:
	var threat_snapshot := get_run_threat_snapshot()
	var pressure_wave_type := str(threat_snapshot.get("pressure_wave_type", ""))
	var pressure_role := str(threat_snapshot.get("pressure_role", ""))
	var pressure_boss_id := str(threat_snapshot.get("pressure_boss_id", ""))
	var pressure_boss_phase := str(threat_snapshot.get("pressure_boss_phase", ""))
	if pressure_wave_type == "boss" and not pressure_boss_id.is_empty():
		return "下一把把第 %d 波 %s%s当成关键检定点，Boss 前优先补容错与爆发，进二阶段前保留位移技能。" % [
			current_wave,
			RunState.get_boss_display_name(pressure_boss_id),
			"·%s" % pressure_boss_phase if not pressure_boss_phase.is_empty() else ""
		]
	match pressure_role:
		"ranged":
			return "下一把优先补移速或前排清远程能力，先拆远程压制点，避免被弹幕持续磨血。"
		"bomber":
			return "下一把优先补机动与爆裂清场，看到爆裂敌群先拉开距离，不要在狭窄走位里贪输出。"
		"skirmisher":
			return "下一把优先补瞬时爆发和拉扯空间，提前留技能处理突进切后排的窗口。"
		"melee":
			return "下一把优先补生命与正面清场效率，先稳住前排换血，再去贪中后期成长。"
		_:
			return ""

func build_recent_run_summary() -> Dictionary:
	var record_summary := get_run_record_summary_text()
	var threat_snapshot := get_run_threat_snapshot()
	var damage_summary_payload := get_recent_damage_summary_payload()
	var danger_window_payload := get_danger_window_summary_payload()
	var pickup_summary := get_run_pickup_summary_text()
	var pickup_diagnosis := get_run_pickup_diagnosis_text()
	var pickup_deferred_summary := get_run_pickup_deferred_summary_text()
	var pickup_deferred_context_summary := get_run_pickup_deferred_context_summary_text()
	var pickup_deferred_context_focus_id := get_run_pickup_deferred_context_focus_id()
	var encounter_director_summary := get_run_encounter_director_summary_text()
	var encounter_director_focus_id := get_run_encounter_director_focus_id()
	var relic_synergy_summary := get_run_relic_synergy_summary_text()
	var relic_validation_summary := get_run_relic_validation_summary_text()
	var decision_chain_summary := get_run_decision_chain_summary_text()
	return {
		"archetype_id": get_run_archetype_id(),
		"archetype_name": get_run_archetype_summary_text(),
		"build_name": get_run_build_name(),
		"primary_contract_id": get_primary_run_contract_id(),
		"wave": current_wave,
		"kills": kill_count,
		"duration_seconds": int(round(elapsed_time)),
		"essence_gained": essence_count,
		"contract_timeline": get_run_contract_timeline_text(),
		"boss_summary": get_run_boss_summary_text(),
		"route_summary": get_run_route_identity_summary_text(),
		"core_relics": get_run_core_relic_text(),
		"key_upgrades": get_run_key_upgrade_text(),
		"diagnosis_tags": ",".join(get_run_diagnosis_tags()),
		"pickup_diagnosis_tags": ",".join(get_run_pickup_diagnosis_tags()),
		"run_diagnosis": get_run_diagnosis_text(),
		"threat_summary": str(threat_snapshot.get("threat_summary", "")),
		"encounter_director_summary": encounter_director_summary,
		"encounter_director_focus_id": encounter_director_focus_id,
		"pressure_role": str(threat_snapshot.get("pressure_role", "")),
		"pressure_boss_id": str(threat_snapshot.get("pressure_boss_id", "")),
		"pressure_boss_phase": str(threat_snapshot.get("pressure_boss_phase", "")),
		"pressure_wave_type": str(threat_snapshot.get("pressure_wave_type", "")),
		"damage_chain_summary": str(damage_summary_payload.get("summary", "")),
		"last_damage_source_tag": str(damage_summary_payload.get("last_source_tag", "")),
		"last_damage_source_text": str(damage_summary_payload.get("last_source_text", "")),
		"danger_window_summary": str(danger_window_payload.get("summary", "")),
		"danger_window_seconds": float(danger_window_payload.get("danger_window_seconds", 0.0)),
		"boss_warning_text": str(danger_window_payload.get("boss_warning_text", "")),
		"pickup_summary": pickup_summary,
		"pickup_diagnosis": pickup_diagnosis,
		"pickup_deferred_summary": pickup_deferred_summary,
		"pickup_deferred_context_summary": pickup_deferred_context_summary,
		"pickup_deferred_context_focus_id": pickup_deferred_context_focus_id,
		"relic_synergy_summary": relic_synergy_summary,
		"relic_validation_summary": relic_validation_summary,
		"decision_chain_summary": decision_chain_summary,
		"record_summary": record_summary,
		"next_goal": get_run_followup_goal_text()
	}

func get_run_followup_goal_text() -> String:
	var damage_chain_goal := get_recent_damage_followup_goal_text()
	if not damage_chain_goal.is_empty():
		return damage_chain_goal
	var threat_goal := get_run_threat_followup_goal_text()
	if not threat_goal.is_empty() and (get_run_diagnosis_tags().has("survivability") or is_boss_wave()):
		return threat_goal
	var pickup_context_goal := get_run_pickup_context_mastery_goal_text()
	if not pickup_context_goal.is_empty():
		return pickup_context_goal
	var encounter_director_focus_id := get_run_encounter_director_focus_id()
	match encounter_director_focus_id:
		"boss_support":
			return "下一把把 Boss 支援的分段增援当成检定点，先拆首批援军，再为后续补援保留位移和清场技能。"
		"ranged":
			return "下一把把先远程后包夹当成检定点，开场先拆火力线，再处理补进前排。"
		"skirmisher":
			return "下一把把先前排后突进当成检定点，别太早交位移，留技能反打第二拍切后排。"
		"bomber":
			return "下一把把先占场后爆裂压缩走位当成检定点，先拉开首轮怪线，再处理后续爆点。"
		"melee":
			return "下一把把厚前排推进当成检定点，先稳正面换血，再争取把资源窗口滚出来。"
		"pact_storm", "pact_rift", "pact_melee":
			return "下一把把契约高压波当成固定检定点，提前为那一拍敌群留好血线、位移和爆发。"
	var diagnosis_tags := get_run_diagnosis_tags()
	if diagnosis_tags.has("survivability"):
		return "下一把优先补生命或减压路线，先把前中期血线稳住再追求毕业词条。"
	if diagnosis_tags.has("economy"):
		return "下一把优先补开局资源或更顺手的成长词条，尽量更早拿到核心强化。"
	if diagnosis_tags.has("route_miss"):
		return "下一把继续沿当前契约推进，并优先命中 1 件路线牵引遗物。"
	if diagnosis_tags.has("reroll_dependence"):
		return "下一把尽量先走更顺手的职业与契约组合，减少过度依赖重抽找牌。"
	if not threat_goal.is_empty():
		return threat_goal
	if current_wave < 5:
		return "下一把优先把这套构筑推进到第 5 波，尽快拿到第一轮核心强化。"
	if current_wave < 10:
		return "下一把沿着当前职业与路线继续补强，目标冲到第 10 波 Boss。"
	if current_wave < 15:
		return "下一把尽量延续这条路线的遗物牵引，把构筑推进到第 15 波。"
	if run_route_aligned_relics.is_empty() and not get_primary_run_contract_id().is_empty():
		return "下一把继续走这条契约路线，优先命中 1 件路线牵引遗物。"
	if defeated_boss_waves.size() < 3:
		return "下一把争取击败更多 Boss，补完首领战果并扩大遗物池。"
	return "下一把继续打磨这套成熟构筑，刷新更高波次纪录。"

func get_run_diagnosis_tags() -> Array[String]:
	var tags: Array[String] = []
	if run_critical_health_events >= 3 or run_low_health_time_seconds >= 12.0 or run_min_health_ratio <= 0.18:
		tags.append("survivability")
	if current_wave < 7 and essence_count <= 8:
		tags.append("economy")
	if not get_primary_run_contract_id().is_empty() and run_route_aligned_relics.is_empty() and current_wave >= 10:
		tags.append("route_miss")
	if run_paid_rerolls_used >= 3:
		tags.append("reroll_dependence")
	if current_wave >= 10 and kill_count < 110:
		tags.append("damage_curve")
	return tags

func get_run_diagnosis_text() -> String:
	var parts: Array[String] = []
	for diagnosis_tag in get_run_diagnosis_tags():
		match diagnosis_tag:
			"survivability":
				parts.append("血线压力偏高")
			"economy":
				parts.append("前期成长偏慢")
			"route_miss":
				parts.append("路线牵引未命中")
			"reroll_dependence":
				parts.append("过度依赖重抽")
			"damage_curve":
				parts.append("中后期输出曲线偏弱")
	if parts.is_empty():
		return "重点：成长节奏整体稳定"
	return "重点：" + " / ".join(parts)

func _on_wave_timer_timeout() -> void:
	if wave_timer_mode == WAVE_TIMER_MODE_SPAWN_BATCH:
		wave_timer_mode = WAVE_TIMER_MODE_IDLE
		spawn_next_wave_batch()
		return
	if wave_timer_mode == WAVE_TIMER_MODE_WAVE_END:
		wave_timer_mode = WAVE_TIMER_MODE_IDLE
	if should_offer_event_after_wave():
		show_event_panel()
		return
	show_upgrade_panel()

func spawn_wave(enemy_count: int) -> void:
	var points := spawn_points.get_children()
	if points.is_empty():
		return
	clear_pending_wave_spawns()
	clear_threat_preview_override()
	wave_started_at_time = elapsed_time
	wave_started_damage_total = run_damage_taken_total
	if is_boss_wave():
		spawn_boss_wave(points)
		return

	var base_spawn_count := enemy_count + get_reactive_wave_spawn_bonus()
	var spawn_count := base_spawn_count + pact_bonus_enemies if is_pact_wave_active() else base_spawn_count
	var elite_count := get_elite_count_for_wave()
	var spawn_plan := build_wave_spawn_plan(spawn_count, elite_count)
	queue_spawn_plan(spawn_plan, SPAWN_CONTEXT_WAVE, 0)
	spawn_next_wave_batch(points)
	safe_set_text(hint_label, get_wave_start_hint_text(elite_count, spawn_count))
	update_threat_preview()
	if is_pact_wave_active() and pact_resource_cue_wave != current_wave:
		show_threat_resource_timing_cue("pact_wave")
		pact_resource_cue_wave = current_wave

func start_wave_timer(mode: String, delay: float) -> void:
	wave_timer_mode = mode
	wave_timer.wait_time = max(delay, 0.05)
	wave_timer.start()

func is_wave_spawn_sequence_active() -> bool:
	return wave_timer_mode == WAVE_TIMER_MODE_SPAWN_BATCH or not pending_wave_spawn_roles.is_empty()

func clear_pending_wave_spawns() -> void:
	pending_wave_spawn_roles.clear()
	pending_wave_spawn_elites.clear()
	pending_wave_spawn_total = 0
	pending_wave_spawned_count = 0
	pending_wave_spawn_context = ""
	pending_wave_spawn_point_offset = 0
	if wave_timer_mode == WAVE_TIMER_MODE_SPAWN_BATCH:
		wave_timer.stop()
		wave_timer_mode = WAVE_TIMER_MODE_IDLE

func queue_spawn_plan(spawn_plan: Array[Dictionary], context: String, point_offset: int = 0) -> void:
	pending_wave_spawn_total = spawn_plan.size()
	pending_wave_spawned_count = 0
	pending_wave_spawn_context = context
	pending_wave_spawn_point_offset = max(point_offset, 0)
	for entry in spawn_plan:
		pending_wave_spawn_roles.append(str(entry.get("role", "melee")))
		pending_wave_spawn_elites.append(bool(entry.get("elite", false)))

func spawn_next_wave_batch(points: Array = []) -> void:
	if pending_wave_spawn_roles.is_empty():
		return
	var resolved_points := points if not points.is_empty() else spawn_points.get_children()
	if resolved_points.is_empty():
		clear_pending_wave_spawns()
		return
	var is_boss_support_followup := pending_wave_spawn_context == SPAWN_CONTEXT_BOSS_SUPPORT and pending_wave_spawned_count > 0
	var incoming_roles: Array[String] = []
	var incoming_has_elite := false
	var projected_batch_size: int = mini(get_wave_spawn_batch_size(), pending_wave_spawn_roles.size())
	if is_boss_support_followup:
		for index in range(projected_batch_size):
			incoming_roles.append(pending_wave_spawn_roles[index])
			if bool(pending_wave_spawn_elites[index]):
				incoming_has_elite = true
	if pending_wave_spawn_context == SPAWN_CONTEXT_BOSS_SUPPORT and pending_wave_spawned_count > 0 and boss_support_resource_cue_wave != current_wave:
		show_threat_resource_timing_cue("boss_support")
		boss_support_resource_cue_wave = current_wave
	var batch_size := projected_batch_size
	for _index in range(batch_size):
		var spawn_role := pending_wave_spawn_roles[0]
		pending_wave_spawn_roles.remove_at(0)
		var should_be_elite := pending_wave_spawn_elites[0]
		pending_wave_spawn_elites.remove_at(0)
		spawn_enemy_instance(spawn_role, should_be_elite, resolved_points)
	if is_boss_support_followup:
		set_threat_preview_override(get_boss_support_followup_warning_text(incoming_roles, incoming_has_elite), "Boss 补援", 3.2)
		update_threat_preview()
	if pending_wave_spawn_roles.is_empty():
		wave_timer_mode = WAVE_TIMER_MODE_IDLE
		return
	start_wave_timer(WAVE_TIMER_MODE_SPAWN_BATCH, get_wave_spawn_batch_interval())

func spawn_enemy_instance(role: String, should_be_elite: bool, points: Array) -> void:
	var enemy = ENEMY_SCENE.instantiate()
	var spawn_point_index := (pending_wave_spawn_point_offset + pending_wave_spawned_count) % points.size()
	var spawn_point: Marker2D = points[spawn_point_index]
	var offset := Vector2(randf_range(-40.0, 40.0), randf_range(-40.0, 40.0))
	enemy.global_position = spawn_point.global_position + offset
	add_child(enemy)
	if enemy.has_method("setup_for_wave"):
		enemy.setup_for_wave(current_wave, should_be_elite, false, role)
	if should_be_elite:
		show_elite_spawn_notice(role)
	pending_wave_spawned_count += 1

func show_elite_spawn_notice(role: String) -> void:
	if last_elite_spawn_notice_wave == current_wave:
		return
	if player == null or not is_instance_valid(player):
		return
	if not player.has_method("show_status_text"):
		return
	last_elite_spawn_notice_wave = current_wave
	player.show_status_text("精英入场：%s" % get_enemy_role_display_name(role), Color(1.0, 0.678431, 0.380392, 1.0))

func build_wave_spawn_plan(enemy_count: int, elite_count: int) -> Array[Dictionary]:
	var role_counts := get_wave_role_counts(enemy_count)
	var role_order := get_wave_spawn_role_order()
	var plan: Array[Dictionary] = []
	while plan.size() < enemy_count:
		var spawned_this_pass := false
		for role_id in role_order:
			var remaining := int(role_counts.get(role_id, 0))
			if remaining <= 0:
				continue
			role_counts[role_id] = remaining - 1
			plan.append({
				"role": role_id,
				"elite": false
			})
			spawned_this_pass = true
			if plan.size() >= enemy_count:
				break
		if not spawned_this_pass:
			break
	for elite_offset in range(min(elite_count, plan.size())):
		var plan_index := plan.size() - 1 - elite_offset
		plan[plan_index]["elite"] = true
	return plan

func get_wave_role_counts(enemy_count: int) -> Dictionary:
	var role_counts := {
		"melee": 0,
		"ranged": 0,
		"skirmisher": 0,
		"bomber": 0
	}
	for index in range(enemy_count):
		var role_id := get_enemy_role_for_spawn(index, enemy_count)
		role_counts[role_id] = int(role_counts.get(role_id, 0)) + 1
	return role_counts

func get_wave_spawn_role_order() -> Array[String]:
	if is_pact_wave_active():
		match pact_enemy_focus:
			"storm":
				return build_string_array(["ranged", "melee", "bomber", "skirmisher"])
			"rift":
				return build_string_array(["melee", "ranged", "skirmisher", "bomber"])
			_:
				return build_string_array(["melee", "ranged", "skirmisher", "bomber"])
	var focus_role := get_reactive_wave_focus_role()
	match focus_role:
		"ranged":
			return build_string_array(["ranged", "melee", "skirmisher", "bomber"])
		"skirmisher":
			return build_string_array(["melee", "ranged", "skirmisher", "bomber"])
		"bomber":
			return build_string_array(["melee", "ranged", "skirmisher", "bomber"])
		"melee":
			return build_string_array(["melee", "ranged", "skirmisher", "bomber"])
		_:
			return build_string_array(["melee", "ranged", "skirmisher", "bomber"])

func get_wave_spawn_batch_size() -> int:
	if pending_wave_spawn_context == SPAWN_CONTEXT_BOSS_SUPPORT:
		return get_projected_boss_support_batch_size(pending_wave_spawn_total)
	if current_wave <= 4:
		return 2
	if pending_wave_spawn_total >= 9:
		return 4
	if pending_wave_spawn_total >= 6:
		return 3
	return 2

func get_wave_spawn_batch_interval() -> float:
	if pending_wave_spawn_context == SPAWN_CONTEXT_BOSS_SUPPORT:
		return get_boss_support_spawn_interval()
	var delay := 0.85
	if current_wave >= 10:
		delay = 0.45
	elif current_wave >= 6:
		delay = 0.55
	elif current_wave >= 3:
		delay = 0.8
	elif current_wave >= 2:
		delay = 0.95
	var focus_role := get_reactive_wave_focus_role()
	match focus_role:
		"ranged", "bomber":
			delay -= 0.05
		"melee":
			delay += 0.05
	return clamp(delay, 0.35, 0.95)

func update_wave_label() -> void:
	if is_boss_wave():
		safe_set_text(wave_label, "第 %d 波 Boss" % current_wave)
		return
	safe_set_text(wave_label, "第 %d 波" % current_wave)

func update_kill_label() -> void:
	safe_set_text(kill_label, "击杀：%d" % kill_count)

func update_time_label() -> void:
	safe_set_text(time_label, "生存：%s" % format_time(elapsed_time))

func update_essence_label() -> void:
	if essence_label == null or not is_instance_valid(essence_label):
		return
	safe_set_text(essence_label, get_essence_status_text(is_mobile_compact_viewport()))

func get_essence_status_text(compact: bool = false) -> String:
	var text := "精华：%d" % essence_count
	if starting_essence_from_blessing <= 0:
		return text
	return "%s（行囊+%d）" % [text, starting_essence_from_blessing] if compact else "%s\n营地祝福：行囊开局 +%d 精华" % [text, starting_essence_from_blessing]

func grant_starting_essence(amount: int) -> void:
	if amount <= 0:
		return
	essence_count += amount
	starting_essence_from_blessing += amount
	update_essence_label()
	call_deferred("show_starting_meta_blessing_notice")

func show_starting_meta_blessing_notice() -> void:
	if starting_meta_blessing_notice_shown:
		return
	var notice_text := get_starting_meta_blessing_notice_text(is_compact_hud_hint_layout())
	if notice_text.is_empty():
		return
	starting_meta_blessing_notice_shown = true
	safe_set_text(hint_label, notice_text)
	if player != null and is_instance_valid(player) and player.has_method("show_status_text"):
		player.show_status_text("营地祝福生效", Color(0.996078, 0.913725, 0.686275, 1.0))

func get_starting_meta_blessing_notice_text(compact: bool = false) -> String:
	var parts: Array[String] = []
	var health_level := RunState.get_blessing_level("health")
	if health_level > 0:
		parts.append("坚韧+%d血" % health_level if compact else "坚韧 Lv.%d 生命+%d" % [health_level, health_level])
	var speed_level := RunState.get_blessing_level("speed")
	if speed_level > 0:
		parts.append("迅捷+%d速" % (speed_level * 12) if compact else "迅捷 Lv.%d 移速+%d" % [speed_level, speed_level * 12])
	var focus_level := RunState.get_blessing_level("focus")
	if focus_level > 0:
		var cooldown_text := format_decimal_1(float(focus_level) * 0.6)
		parts.append("专注-%ss" % cooldown_text if compact else "专注 Lv.%d 冷却-%s秒" % [focus_level, cooldown_text])
	var supply_level := RunState.get_blessing_level("supply")
	if supply_level > 0:
		var supply_amount := starting_essence_from_blessing if starting_essence_from_blessing > 0 else supply_level * 2
		parts.append("行囊+%d精华" % supply_amount if compact else "行囊 Lv.%d 开局精华+%d" % [supply_level, supply_amount])
	if parts.is_empty():
		return ""
	if compact:
		var route_text := get_first_wave_compact_route_text()
		var notice := "营地祝福：%s" % " / ".join(parts)
		if not route_text.is_empty():
			notice += " · 验证%s" % route_text
		if notice.length() > 46:
			notice = notice.substr(0, 45) + "…"
		return notice
	return "营地祝福生效：%s" % " / ".join(parts)

func format_decimal_1(value: float) -> String:
	var text := "%.1f" % value
	if text.ends_with(".0"):
		return text.substr(0, text.length() - 2)
	return text

func update_player_status_labels() -> void:
	if player == null or not is_instance_valid(player):
		return
	var compact_details := is_mobile_compact_viewport()
	if player.has_method("get_archetype_name"):
		if compact_details:
			safe_set_text(class_label, get_hud_detail_summary_text(true))
		else:
			safe_set_text(class_label, "职业：%s" % player.get_archetype_name())
	safe_set_text(route_label, get_route_status_text())
	if route_label != null and is_instance_valid(route_label):
		route_label.add_theme_color_override("font_color", get_route_label_color())
	if player.has_method("get_skill_status_text"):
		var skill_status: String = str(player.get_skill_status_text())
		safe_set_text(skill_label, compact_detail_text(skill_status) if compact_details else skill_status)
	if player.has_method("get_combat_state_text"):
		var combat_status: String = str(player.get_combat_state_text())
		safe_set_text(combat_state_label, compact_detail_text(combat_status) if compact_details else combat_status)
	if player.has_method("get_combat_state_style"):
		var combat_state_style = player.get_combat_state_style()
		if typeof(combat_state_style) == TYPE_DICTIONARY and combat_state_label != null and is_instance_valid(combat_state_label):
			combat_state_label.add_theme_color_override("font_color", combat_state_style.get("font_color", Color(0.827451, 0.858824, 0.905882, 1.0)))
			combat_state_label.add_theme_color_override("font_outline_color", combat_state_style.get("outline_color", Color(0.07451, 0.090196, 0.133333, 0.95)))
			combat_state_label.add_theme_constant_override("outline_size", int(combat_state_style.get("outline_size", 0)))
	elif player.has_method("get_combat_state_color") and combat_state_label != null and is_instance_valid(combat_state_label):
		combat_state_label.add_theme_color_override("font_color", player.get_combat_state_color())
	if player.has_method("get_passive_summary_text"):
		var build_status: String = str(player.get_passive_summary_text())
		safe_set_text(build_label, compact_detail_text(build_status) if compact_details else build_status)
	if player.has_method("get_relic_summary_text"):
		var relic_status: String = str(player.get_relic_summary_text())
		safe_set_text(relic_label, compact_detail_text(relic_status) if compact_details else relic_status)
	if player.has_method("get_relic_status_text"):
		var relic_state_status: String = str(player.get_relic_status_text())
		safe_set_text(relic_status_label, compact_detail_text(relic_state_status) if compact_details else relic_state_status)
	update_hud_detail_summary()
	update_relic_slot_ui()

func update_hud_detail_summary() -> void:
	if hud_detail_summary_label == null or not is_instance_valid(hud_detail_summary_label):
		return
	hud_detail_summary_label.visible = not is_mobile_compact_viewport()
	if not hud_detail_summary_label.visible:
		return
	var summary := get_hud_detail_summary_text(is_mobile_compact_viewport())
	safe_set_text(hud_detail_summary_label, summary)
	hud_detail_summary_label.visible = not summary.is_empty()

func get_hud_detail_summary_text(compact: bool) -> String:
	var route_text := get_route_status_text().replace("路线：", "").strip_edges()
	var threat_text := get_compact_threat_preview_text(get_current_wave_threat_preview_text()).strip_edges()
	var action_text := get_combat_detail_action_text()
	if compact:
		var line_one := "当前：W%d  精华%d" % [current_wave, essence_count]
		if not route_text.is_empty():
			line_one += "  " + ellipsize_summary_line(route_text, 12)
		var line_two := action_text
		if not threat_text.is_empty():
			line_two += " · " + threat_text
		return "%s\n%s" % [line_one, ellipsize_summary_line(line_two, 32)]
	var lines := ["当前：第 %d 波 | 击杀 %d | 精华 %d" % [current_wave, kill_count, essence_count]]
	if not route_text.is_empty():
		lines.append("路线：" + route_text)
	if not action_text.is_empty():
		lines.append("下一步：" + action_text)
	return "\n".join(lines)

func get_combat_detail_action_text() -> String:
	if player != null and is_instance_valid(player) and player.has_method("get_combat_state_text"):
		var state_text := str(player.get_combat_state_text())
		if state_text.contains("技能已就绪") or state_text.contains("已就绪"):
			return "技能就绪，先打密集敌群"
		if state_text.contains("冷却") or state_text.contains("未就绪"):
			return "技能冷却，先拉开距离"
	if is_boss_wave():
		return "优先保命，等 Boss 空档输出"
	if current_wave <= 1:
		return "先熟悉走位，稳住射击节奏"
	return "拉成一线，优先清高压目标"

func compact_detail_text(value: String) -> String:
	var text := value.strip_edges()
	text = text.replace("技能[空格/技能键]：", "技能：")
	text = text.replace("遗物状态：", "遗物：")
	text = text.replace("遗物：暂无 Boss 遗物", "遗物：暂无")
	text = text.replace("构筑：暂无被动词条", "构筑：暂无")
	text = text.replace("暂无遗物牵引", "无遗物牵引")
	text = text.replace("暂无 Boss 遗物", "暂无")
	text = text.replace("窗口平稳", "平稳")
	var lines := text.split("\n", false)
	var compact_lines: Array[String] = []
	for line in lines:
		var compact_line := String(line).strip_edges()
		if compact_line.begins_with("提示["):
			compact_line = compact_line.replace("提示[", "→ ")
			var close_index := compact_line.find("]：")
			if close_index >= 0:
				compact_line = compact_line.substr(0, close_index) + "：" + compact_line.substr(close_index + 2)
		if compact_line.length() > 28:
			compact_line = compact_line.left(27) + "…"
		compact_lines.append(compact_line)
		if compact_lines.size() >= 1:
			break
	return "\n".join(compact_lines)

func show_upgrade_panel() -> void:
	if is_game_over:
		return
	apply_modal_responsive_layout()
	is_choosing_event = false
	is_choosing_upgrade = true
	hovered_event_id = ""
	hovered_upgrade_id = ""
	get_tree().paused = true
	apply_touch_controls_visibility_setting(false)
	set_choice_screen_visible(true)
	event_panel.visible = false
	upgrade_panel.visible = true
	if pending_boss_reward and RunState.has_rift_attunement():
		free_rerolls_remaining += 1
	roll_upgrade_choices()
	if pending_boss_reward:
		safe_set_text(hint_label, "")
	else:
		safe_set_text(hint_label, "")
	clear_threat_preview_override()
	update_threat_preview()

func should_offer_event_after_wave() -> bool:
	if pending_boss_reward or is_boss_wave():
		return false
	if current_wave < 3:
		return false
	if ((current_wave - 3) % 4) != 0:
		return false
	return not triggered_event_waves.has(current_wave)

func show_event_panel() -> void:
	if is_game_over:
		return
	apply_modal_responsive_layout()
	is_choosing_event = true
	is_choosing_upgrade = false
	hovered_event_id = ""
	hovered_upgrade_id = ""
	get_tree().paused = true
	apply_touch_controls_visibility_setting(false)
	set_choice_screen_visible(true)
	event_panel.visible = true
	upgrade_panel.visible = false
	current_event_choices = get_event_choices_for_wave()
	if not triggered_event_waves.has(current_wave):
		triggered_event_waves.append(current_wave)
	refresh_event_buttons()
	update_player_status_labels()
	safe_set_text(hint_label, "")
	clear_threat_preview_override()
	update_threat_preview()

func get_event_choices_for_wave() -> Array[String]:
	var choices: Array[String] = []
	choices.append("sanctuary")
	choices.append("supply_cache")
	choices.append("overclock_forge")
	if current_wave >= 7:
		if player != null and is_instance_valid(player) and player.has_method("get_current_health_value") and player.has_method("get_max_health_value"):
			var current_health_value: int = int(player.get_current_health_value())
			var max_health_value: int = int(player.get_max_health_value())
			var archetype_id: String = str(player.get_archetype_id()) if player.has_method("get_archetype_id") else ""
			if is_contract_crisis_wave():
				return build_contract_crisis_event_choices(archetype_id, current_health_value, max_health_value)
			var recommended_contract_id := RunState.get_preparation_contract_id(archetype_id)
			var event_bias := RunState.get_recent_run_event_bias_id()
			if current_health_value <= int(ceil(float(max_health_value) * 0.6)):
				choices = build_string_array(["sanctuary", "supply_cache", recommended_contract_id])
			elif event_bias == "sanctuary":
				choices = build_string_array(["sanctuary", recommended_contract_id, "supply_cache"])
			elif event_bias == "supply_cache":
				choices = build_string_array(["supply_cache", recommended_contract_id, "overclock_forge"])
			elif event_bias == "overclock_forge":
				choices = build_string_array(["overclock_forge", recommended_contract_id, "supply_cache"])
			else:
				choices = build_string_array(["supply_cache", recommended_contract_id, get_secondary_contract_choice(recommended_contract_id, archetype_id)])
	return choices

func is_contract_crisis_wave() -> bool:
	return current_wave >= 11 and ((current_wave - 11) % 8) == 0

func build_contract_crisis_event_choices(archetype_id: String, current_health_value: int, max_health_value: int) -> Array[String]:
	var choices: Array[String] = []
	var safe_event_id := get_safe_event_choice_for_state(current_health_value, max_health_value)
	choices.append(safe_event_id)
	var preparation_contract_id := RunState.get_preparation_contract_id(archetype_id)
	if not preparation_contract_id.is_empty() and not choices.has(preparation_contract_id):
		choices.append(preparation_contract_id)
	for contract_id in RunState.get_ranked_contract_ids_for_archetype(archetype_id):
		if choices.has(contract_id):
			continue
		choices.append(contract_id)
		if choices.size() >= 3:
			break
	while choices.size() < 3:
		if not choices.has("supply_cache"):
			choices.append("supply_cache")
		elif not choices.has("sanctuary"):
			choices.append("sanctuary")
		else:
			choices.append("overclock_forge")
	return choices

func get_safe_event_choice_for_state(current_health_value: int, max_health_value: int) -> String:
	var meta_event_bias := RunState.get_recent_run_event_bias_id()
	if current_health_value <= int(ceil(float(max_health_value) * 0.65)):
		return "sanctuary"
	if meta_event_bias == "sanctuary":
		return "sanctuary"
	if meta_event_bias == "supply_cache":
		return "supply_cache"
	if meta_event_bias == "overclock_forge":
		return "overclock_forge"
	if essence_count < reroll_cost or free_rerolls_remaining <= 0 and current_wave >= 6:
		return "supply_cache"
	return "overclock_forge"

func get_secondary_contract_choice(primary_contract_id: String, archetype_id: String) -> String:
	var ranked_contract_ids := RunState.get_ranked_contract_ids_for_archetype(archetype_id)
	for contract_id in ranked_contract_ids:
		if contract_id == primary_contract_id:
			continue
		return contract_id
	return "storm_pact"

func refresh_event_buttons() -> void:
	var buttons: Array[Button] = [event_option_a_button, event_option_b_button, event_option_c_button]
	var recommended_event_id := get_recommended_event_id()
	for index in range(buttons.size()):
		var button := buttons[index]
		if button == null or not is_instance_valid(button):
			continue
		if index >= current_event_choices.size():
			button.disabled = true
			apply_event_card_theme(button, "sanctuary", false, true)
			update_event_card_content(button, "空位", "事件未就绪", "等待新的战场事件", "sanctuary", false, true)
			continue
		var event_id := current_event_choices[index]
		var event_data: Dictionary = EVENT_POOL.get(event_id, {})
		var is_available := can_select_event_choice(event_id)
		var is_recommended := event_id == recommended_event_id
		var description_text := get_event_card_description(event_id)
		if is_compact_choice_layout():
			description_text = get_compact_event_card_description(event_id, is_available)
		elif not is_available:
			description_text += "\n当前不可选：" + get_event_unavailable_reason(event_id)
		button.disabled = not is_available
		apply_event_card_theme(button, event_id, is_recommended, not is_available)
		update_event_card_content(
			button,
			build_event_card_badge_text(event_id, is_recommended),
			str(event_data.get("title", "未知事件")),
			description_text,
			event_id,
			is_recommended,
			not is_available
		)
	refresh_event_panel_copy()

func refresh_event_panel_copy(preview_event_id: String = "") -> void:
	var recommended_event_id := get_recommended_event_id()
	if is_contract_crisis_wave():
		safe_set_text(event_title_label, "高压契约节点")
	else:
		safe_set_text(event_title_label, "选择一项战场事件")
	event_panel.modulate = Color.WHITE
	safe_set_text(event_info_label, get_event_panel_info_text(recommended_event_id))
	if is_contract_crisis_wave():
		var crisis_text := "高压节点：先稳状态，或提前锁定契约路线。"
		if is_pact_event(recommended_event_id):
			crisis_text += "\n首选：%s" % strip_event_detail_prefix(get_event_recommendation_reason_text(recommended_event_id))
		if is_compact_choice_layout():
			crisis_text = build_compact_event_highlight_text(recommended_event_id)
		safe_set_text(event_highlight_label, crisis_text)
		return
	var highlight_text := get_event_choice_intro_text(recommended_event_id)
	var build_context_text := get_event_build_context_text()
	if not build_context_text.is_empty():
		highlight_text += "\n" + build_context_text
	if not recommended_event_id.is_empty():
		highlight_text += "\n首选：%s" % strip_event_detail_prefix(get_event_recommendation_reason_text(recommended_event_id))
	if is_compact_choice_layout():
		highlight_text = build_compact_event_highlight_text(recommended_event_id)
	safe_set_text(event_highlight_label, highlight_text)

func get_event_panel_info_text(recommended_event_id: String = "") -> String:
	if is_compact_choice_layout():
		if is_pact_event(recommended_event_id):
			return "事件节点会补路线收益；血线低时先稳。"
		return "事件节点会补充路线取舍：稳血线、补资源或拉高输出。"
	return "事件节点会补充路线取舍：稳血线、补资源，或直接拉高输出"

func build_compact_event_highlight_text(recommended_event_id: String) -> String:
	var lines: Array[String] = []
	var build_context_text := get_event_build_context_text()
	if not build_context_text.is_empty():
		lines.append(ellipsize_summary_line(build_context_text, 32))
	else:
		lines.append(get_event_choice_intro_text(recommended_event_id))
	if not recommended_event_id.is_empty():
		var reason_text := strip_event_detail_prefix(get_event_recommendation_reason_text(recommended_event_id))
		if not reason_text.is_empty():
			lines.append("首选：" + ellipsize_summary_line(reason_text, 38))
	if lines.size() > 2:
		lines.resize(2)
	return "\n".join(lines)

func get_event_choice_intro_text(recommended_event_id: String = "") -> String:
	if is_pact_event(recommended_event_id):
		return "事件是风险收益节点：契约会花生命换更高收益和路线牵引；状态差时先选安全项。"
	if current_wave <= 3 and RunState.total_runs <= 0:
		return "第一次事件：事件前补给已给你一次免费重抽；血线危险选医站，想攒资源选补给，想更快清怪选锻台。"
	return "三选一：医站稳血线，补给留资源，锻台提输出，契约用生命换路线收益。"

func get_event_build_context_text() -> String:
	var context_lines: Array[String] = []
	var keyword_summary := get_run_key_upgrade_text()
	if not keyword_summary.is_empty():
		context_lines.append("当前构筑：" + strip_event_detail_prefix(keyword_summary))
	var build_name := get_run_build_name()
	if context_lines.is_empty() and not build_name.is_empty():
		context_lines.append("当前构筑：" + build_name)
	var recent_relic_id := get_recent_boss_reward_relic_id()
	if not recent_relic_id.is_empty():
		context_lines.append("核心遗物：%s，事件优先服务它的后续成长。" % RunState.get_relic_display_name(recent_relic_id))
	return "\n".join(context_lines)

func get_contract_crisis_info_text(recommended_event_id: String) -> String:
	if is_pact_event(recommended_event_id):
		var archetype_id: String = str(player.get_archetype_id()) if player != null and is_instance_valid(player) and player.has_method("get_archetype_id") else RunState.selected_archetype_id
		var preparation_reason := RunState.get_contract_preparation_reason_text(recommended_event_id, archetype_id)
		if not preparation_reason.is_empty():
			return "重点：" + preparation_reason
	return "重点：先走安全选项，把路线拖到 Boss 奖励节点。"

func get_contract_crisis_highlight_text(recommended_event_id: String) -> String:
	if is_pact_event(recommended_event_id):
		var archetype_id: String = str(player.get_archetype_id()) if player != null and is_instance_valid(player) and player.has_method("get_archetype_id") else RunState.selected_archetype_id
		var reason_text := RunState.get_contract_preparation_brief_text(recommended_event_id, archetype_id)
		var pickup_focus_badge := RunState.get_recent_run_pickup_focus_badge_text()
		var lines: Array[String] = []
		if not pickup_focus_badge.is_empty():
			lines.append("焦点：%s" % pickup_focus_badge)
		lines.append("首选：%s %s" % [
			get_route_badge_text(recommended_event_id),
			get_contract_alignment_brief_text(recommended_event_id, archetype_id)
		])
		if not reason_text.is_empty():
			lines.append("重点：" + reason_text)
		return "\n".join(lines)
	return "首选：先走安全选项。"

func get_event_contract_fit_label(event_id: String) -> String:
	if not is_pact_event(event_id):
		return ""
	var archetype_id: String = str(player.get_archetype_id()) if player != null and is_instance_valid(player) and player.has_method("get_archetype_id") else RunState.selected_archetype_id
	return RunState.get_contract_fit_label(event_id, archetype_id)

func get_event_button_description(event_id: String) -> String:
	var reason_text := get_event_button_reason_text(event_id)
	var bonus_text := get_event_reward_bonus_brief_text(event_id)
	if not bonus_text.is_empty():
		reason_text += " " + bonus_text
	if not reason_text.is_empty():
		return reason_text
	if EVENT_BUTTON_DESCRIPTIONS.has(event_id):
		return str(EVENT_BUTTON_DESCRIPTIONS[event_id])
	var event_data: Dictionary = EVENT_POOL.get(event_id, {})
	return str(event_data.get("description", ""))

func get_event_recommendation_reason_text(event_id: String) -> String:
	if is_pact_event(event_id):
		var archetype_id: String = str(player.get_archetype_id()) if player != null and is_instance_valid(player) and player.has_method("get_archetype_id") else RunState.selected_archetype_id
		var reason_text := RunState.get_contract_preparation_reason_text(event_id, archetype_id)
		if not reason_text.is_empty():
			return reason_text
		return "适合当前职业的契约路线，可提前锁定后续遗物与事件收益。"
	var event_bias_reason := RunState.get_recent_run_event_bias_reason_text(event_id)
	if not event_bias_reason.is_empty():
		return event_bias_reason
	var event_bias_brief := RunState.get_recent_run_event_bias_brief_text(event_id)
	if not event_bias_brief.is_empty():
		return event_bias_brief
	match event_id:
		"sanctuary":
			return "先补血线、回复与容错，适合准备穿过高压波次前做一次稳定修整。"
		"supply_cache":
			return "先补资源与重抽弹性，适合在构筑未定型前为后续节点留操作空间。"
		"overclock_forge":
			return "先做伤害投资，适合准备把构筑更快推入中后期强势阶段。"
		_:
			return ""

func strip_event_detail_prefix(text: String) -> String:
	for prefix in ["执行：", "路线重点：", "购买理由：", "高压重点：", "高压建议：", "系统建议：", "重点：", "原因：", "定位：", "解决问题：", "收益：", "本局偏向补短板："]:
		if text.begins_with(prefix):
			return text.substr(prefix.length())
	return text

func get_merged_source_badge_text(source_badges: Array[String]) -> String:
	var source_parts: Array[String] = []
	for source_badge in source_badges:
		var resolved_badge := str(source_badge).strip_edges()
		if resolved_badge.is_empty():
			continue
		if resolved_badge.begins_with("来源："):
			resolved_badge = resolved_badge.substr(3)
		if resolved_badge.is_empty() or source_parts.has(resolved_badge):
			continue
		source_parts.append(resolved_badge)
	if source_parts.is_empty():
		return ""
	return "来源：" + " / ".join(source_parts)

func append_unique_text_line(lines: Array[String], text: String) -> void:
	var resolved_text := str(text).strip_edges()
	if resolved_text.is_empty() or lines.has(resolved_text):
		return
	lines.append(resolved_text)

func append_focus_summary_line(lines: Array[String], focus_badge: String, focus_brief: String = "", prefix: String = "资源预案：") -> void:
	if focus_badge.is_empty():
		return
	var focus_line := prefix + focus_badge
	if not focus_brief.is_empty():
		focus_line += " | " + focus_brief
	append_unique_text_line(lines, focus_line)

func append_prefixed_detail_line(lines: Array[String], prefix: String, text: String) -> void:
	if text.is_empty():
		return
	append_unique_text_line(lines, prefix + text)

func append_recommendation_summary_lines(lines: Array[String], source_badges: Array[String], brief_text: String = "", reason_text: String = "", bonus_text: String = "") -> void:
	append_unique_text_line(lines, get_merged_source_badge_text(source_badges))
	append_unique_text_line(lines, brief_text)
	append_prefixed_detail_line(lines, "重点：", reason_text)
	append_prefixed_detail_line(lines, "收益：", bonus_text)

func get_inline_summary_text(source_badges: Array[String], focus_text: String = "", brief_text: String = "", bonus_text: String = "", separator: String = " / ") -> String:
	var parts: Array[String] = []
	append_unique_text_line(parts, get_merged_source_badge_text(source_badges))
	append_unique_text_line(parts, focus_text)
	append_unique_text_line(parts, brief_text)
	append_unique_text_line(parts, bonus_text)
	return separator.join(parts)

func get_event_button_reason_text(event_id: String) -> String:
	if is_pact_event(event_id):
		var archetype_id: String = str(player.get_archetype_id()) if player != null and is_instance_valid(player) and player.has_method("get_archetype_id") else RunState.selected_archetype_id
		return strip_event_detail_prefix(RunState.get_contract_preparation_brief_text(event_id, archetype_id))
	return strip_event_detail_prefix(get_event_recommendation_reason_text(event_id))

func get_event_preview_info_text(event_id: String) -> String:
	var event_data: Dictionary = EVENT_POOL.get(event_id, {})
	var base_text := str(event_data.get("description", ""))
	var reason_text := get_event_recommendation_reason_text(event_id)
	var bonus_text := get_event_reward_bonus_text(event_id)
	var pickup_focus_badge := RunState.get_recent_run_pickup_focus_badge_text()
	var pickup_focus_brief := RunState.get_recent_run_pickup_focus_brief_text()
	if is_pact_event(event_id):
		var lines: Array[String] = []
		lines.append(base_text)
		lines.append("适配：" + get_event_contract_fit_label(event_id))
		append_unique_text_line(lines, get_event_relic_route_context_text(event_id))
		append_unique_text_line(lines, get_event_risk_reward_text(event_id))
		append_focus_summary_line(lines, pickup_focus_badge, pickup_focus_brief)
		append_prefixed_detail_line(lines, "重点：", reason_text)
		return "\n".join(lines)
	var lines: Array[String] = []
	lines.append(base_text)
	append_unique_text_line(lines, get_event_risk_reward_text(event_id))
	append_focus_summary_line(lines, pickup_focus_badge, pickup_focus_brief)
	var event_sources: Array[String] = []
	event_sources.append(RunState.get_recent_run_event_bias_source_badge_text(event_id))
	event_sources.append(get_event_reward_bonus_source_badge_text(event_id))
	append_recommendation_summary_lines(lines, event_sources, "", reason_text, bonus_text)
	return "\n".join(lines)

func get_event_preview_highlight_text(event_id: String, is_recommended: bool) -> String:
	if is_pact_event(event_id):
		var archetype_id: String = str(player.get_archetype_id()) if player != null and is_instance_valid(player) and player.has_method("get_archetype_id") else RunState.selected_archetype_id
		var prefix := "首选预览：" if is_recommended else "路线预览："
		var pickup_focus_badge := RunState.get_recent_run_pickup_focus_badge_text()
		var lines: Array[String] = []
		if not pickup_focus_badge.is_empty():
			lines.append("焦点：%s" % pickup_focus_badge)
		lines.append("%s%s %s" % [prefix, get_route_badge_text(event_id), get_contract_alignment_brief_text(event_id, archetype_id)])
		append_unique_text_line(lines, get_event_relic_route_context_text(event_id))
		var reason_text := RunState.get_contract_preparation_brief_text(event_id, archetype_id)
		append_prefixed_detail_line(lines, "重点：", reason_text)
		return "\n".join(lines)
	var pickup_focus_badge := RunState.get_recent_run_pickup_focus_badge_text()
	var event_bias_brief := RunState.get_recent_run_event_bias_brief_text(event_id)
	var event_sources: Array[String] = []
	event_sources.append(RunState.get_recent_run_event_bias_source_badge_text(event_id))
	event_sources.append(get_event_reward_bonus_source_badge_text(event_id))
	match event_id:
		"sanctuary":
			var sanctuary_lines: Array[String] = []
			append_focus_summary_line(sanctuary_lines, pickup_focus_badge, "", "焦点：")
			sanctuary_lines.append("预览：先稳血线与容错。")
			var sanctuary_bonus_text := get_event_reward_bonus_text(event_id)
			append_recommendation_summary_lines(sanctuary_lines, event_sources, event_bias_brief, get_event_recommendation_reason_text(event_id), sanctuary_bonus_text)
			return "\n".join(sanctuary_lines)
		"supply_cache":
			var supply_lines: Array[String] = []
			append_focus_summary_line(supply_lines, pickup_focus_badge, "", "焦点：")
			supply_lines.append("预览：补资源并保留重抽弹性。")
			var supply_bonus_text := get_event_reward_bonus_text(event_id)
			append_recommendation_summary_lines(supply_lines, event_sources, event_bias_brief, get_event_recommendation_reason_text(event_id), supply_bonus_text)
			return "\n".join(supply_lines)
		"overclock_forge":
			var forge_lines: Array[String] = []
			append_focus_summary_line(forge_lines, pickup_focus_badge, "", "焦点：")
			forge_lines.append("预览：直接抬高输出与技能节奏。")
			var forge_bonus_text := get_event_reward_bonus_text(event_id)
			append_recommendation_summary_lines(forge_lines, event_sources, event_bias_brief, get_event_recommendation_reason_text(event_id), forge_bonus_text)
			return "\n".join(forge_lines)
		_:
			return get_event_recommendation_text(event_id)

func get_event_relic_route_context_text(event_id: String) -> String:
	if not is_pact_event(event_id):
		return ""
	var recent_relic_id := get_recent_boss_reward_relic_id()
	if recent_relic_id.is_empty():
		return "遗物牵引：该契约会提高%s系 Boss 遗物倾向。" % get_contract_reward_family_label(event_id)
	var relic_family := get_relic_family_label(recent_relic_id)
	var contract_family := get_contract_reward_family_label(event_id)
	if relic_family == contract_family:
		return "遗物牵引：延续%s，后续更容易补齐同系遗物。" % RunState.get_relic_display_name(recent_relic_id)
	return "遗物牵引：当前%s偏%s；该契约转向%s系，属于中期转型。" % [
		RunState.get_relic_display_name(recent_relic_id),
		relic_family,
		contract_family
	]

func make_event_reward_bonus_payload(parts: Array[String], detail: String = "", brief: String = "", source: String = "") -> Dictionary:
	return {
		"parts": parts,
		"detail": detail,
		"brief": brief,
		"source": source
	}

func get_event_reward_bonus_payload(event_id: String) -> Dictionary:
	if is_pact_event(event_id):
		return make_event_reward_bonus_payload([])
	var bonus_parts: Array[String] = []
	var diagnosis_tags := RunState.get_recent_run_diagnosis_tags()
	var last_damage_source_tag := RunState.get_recent_run_last_damage_source_tag()
	match event_id:
		"sanctuary":
			var has_danger_window := not str(RunState.recent_run_summary.get("danger_window_summary", "")).is_empty()
			var has_fireline_pressure := last_damage_source_tag == "boss_projectile" or last_damage_source_tag == "ranged_projectile" or last_damage_source_tag == "bomber_blast" or last_damage_source_tag == "bomber_shrapnel" or last_damage_source_tag == "skirmisher_contact"
			if not str(RunState.recent_run_summary.get("danger_window_summary", "")).is_empty():
				bonus_parts.append("护佑时间延长")
			if has_fireline_pressure:
				bonus_parts.append("额外机动")
			if bonus_parts.is_empty():
				return make_event_reward_bonus_payload([])
			var sanctuary_source_id := "danger_window"
			if not has_danger_window and has_fireline_pressure:
				sanctuary_source_id = "fireline_pressure"
			return make_event_reward_bonus_payload(bonus_parts, "护佑与机动补强：" + "，".join(bonus_parts), "收益+" + "，".join(bonus_parts), sanctuary_source_id)
		"supply_cache":
			var has_economy_gap := diagnosis_tags.has("economy")
			var has_reroll_dependence := diagnosis_tags.has("reroll_dependence")
			if diagnosis_tags.has("economy"):
				bonus_parts.append("额外精华")
			if diagnosis_tags.has("reroll_dependence"):
				bonus_parts.append("额外免费重抽")
			if bonus_parts.is_empty():
				return make_event_reward_bonus_payload([])
			var supply_source_id := "economy_gap"
			if has_economy_gap and has_reroll_dependence:
				supply_source_id = "economy_reroll"
			elif has_reroll_dependence:
				supply_source_id = "reroll_dependence"
			return make_event_reward_bonus_payload(bonus_parts, "资源补强：" + "，".join(bonus_parts), "收益+" + "，".join(bonus_parts), supply_source_id)
		"overclock_forge":
			var has_damage_curve := diagnosis_tags.has("damage_curve")
			var has_boss_pressure := not str(RunState.recent_run_summary.get("pressure_boss_id", "")).is_empty()
			if diagnosis_tags.has("damage_curve"):
				bonus_parts.append("额外射速")
			if has_boss_pressure:
				bonus_parts.append("额外冷却加速")
			if bonus_parts.is_empty():
				return make_event_reward_bonus_payload([])
			var forge_source_id := "damage_curve"
			if has_damage_curve and has_boss_pressure:
				forge_source_id = "damage_boss_check"
			elif has_boss_pressure:
				forge_source_id = "pressure_boss"
			return make_event_reward_bonus_payload(bonus_parts, "输出补强：" + "，".join(bonus_parts), "收益+" + "，".join(bonus_parts), forge_source_id)
		_:
			return make_event_reward_bonus_payload([])

func get_event_reward_bonus_text(event_id: String) -> String:
	return str(get_event_reward_bonus_payload(event_id).get("detail", ""))

func get_event_reward_bonus_brief_text(event_id: String) -> String:
	return str(get_event_reward_bonus_payload(event_id).get("brief", ""))

func get_event_reward_bonus_source_id(event_id: String) -> String:
	return str(get_event_reward_bonus_payload(event_id).get("source", ""))

func get_event_reward_bonus_source_badge_text(event_id: String) -> String:
	match get_event_reward_bonus_source_id(event_id):
		"danger_window":
			return "来源：危险窗口"
		"fireline_pressure":
			return "来源：火力压制"
		"economy_gap":
			return "来源：资源缺口"
		"economy_reroll":
			return "来源：资源与重抽"
		"reroll_dependence":
			return "来源：重抽依赖"
		"damage_curve":
			return "来源：输出曲线"
		"damage_boss_check":
			return "来源：Boss 检定"
		"pressure_boss":
			return "来源：Boss 压制"
		_:
			return ""

func get_event_reward_bonus_parts(event_id: String) -> Array[String]:
	var raw_parts = get_event_reward_bonus_payload(event_id).get("parts", [])
	var resolved_parts: Array[String] = []
	for part in raw_parts:
		resolved_parts.append(str(part))
	return resolved_parts

func get_event_base_reward_text(event_id: String) -> String:
	if EVENT_BUTTON_DESCRIPTIONS.has(event_id):
		return str(EVENT_BUTTON_DESCRIPTIONS[event_id]).strip_edges()
	return str(EVENT_POOL.get(event_id, {}).get("description", "")).strip_edges()

func get_event_choice_result_hint(event_id: String, bonus_parts: Array[String]) -> String:
	var lines: Array[String] = []
	var event_title := str(EVENT_POOL.get(event_id, {}).get("title", event_id))
	if is_pact_event(event_id):
		lines.append("路线锁定：%s %s" % [get_route_badge_text(event_id), RunState.get_contract_display_name(event_id)])
		var fit_label := get_event_contract_fit_label(event_id)
		if not fit_label.is_empty():
			lines.append("适配：" + fit_label)
		lines.append("下波重点：" + strip_event_detail_prefix(get_event_button_reason_text(event_id)))
		return "\n".join(lines)
	lines.append("事件处理完成：%s" % event_title)
	var reward_text := get_event_base_reward_text(event_id)
	var bonus_text := get_event_reward_bonus_brief_text(event_id)
	if not bonus_text.is_empty():
		reward_text += " | " + strip_event_detail_prefix(bonus_text)
	elif not bonus_parts.is_empty():
		reward_text += " | 追加：" + "、".join(bonus_parts)
	if not reward_text.is_empty():
		lines.append("收益：" + strip_event_detail_prefix(reward_text))
	var reason_text := get_event_button_reason_text(event_id)
	if not reason_text.is_empty():
		lines.append("适配：" + strip_event_detail_prefix(reason_text))
	if lines.size() > 3:
		lines.resize(3)
	return "\n".join(lines)

func can_select_event_choice(event_id: String) -> bool:
	if is_pact_event(event_id):
		return player != null and is_instance_valid(player) and player.has_method("can_take_risk_contract") and player.can_take_risk_contract()
	return true

func get_event_unavailable_reason(event_id: String) -> String:
	if is_pact_event(event_id):
		return "生命过低，无法承受契约代价"
	return "当前条件不足"

func is_pact_event(event_id: String) -> bool:
	return event_id == "blood_pact" or event_id == "storm_pact" or event_id == "rift_pact"

func get_recommended_event_id() -> String:
	if player == null or not is_instance_valid(player):
		return "supply_cache"
	var current_health_value: int = int(player.get_current_health_value()) if player.has_method("get_current_health_value") else int(player.get("current_health"))
	var max_health_value: int = int(player.get_max_health_value()) if player.has_method("get_max_health_value") else int(player.get("max_health"))
	var meta_event_bias := RunState.get_recent_run_event_bias_id()
	if current_health_value <= max(2, int(ceil(float(max_health_value) * 0.5))):
		return "sanctuary"
	if is_contract_crisis_wave():
		if player.has_method("get_archetype_id"):
			var crisis_archetype_id: String = str(player.get_archetype_id())
			var preparation_contract_id := RunState.get_preparation_contract_id(crisis_archetype_id)
			if can_select_event_choice(preparation_contract_id):
				return preparation_contract_id
			for fallback_contract_id in RunState.get_ranked_contract_ids_for_archetype(crisis_archetype_id):
				if can_select_event_choice(fallback_contract_id):
					return fallback_contract_id
		return get_safe_event_choice_for_state(current_health_value, max_health_value)
	if meta_event_bias == "sanctuary":
		return "sanctuary"
	if meta_event_bias == "supply_cache":
		return "supply_cache"
	if meta_event_bias == "overclock_forge":
		return "overclock_forge"
	if current_wave >= 7 and player.has_method("get_archetype_id"):
		var archetype_id: String = str(player.get_archetype_id())
		var preparation_contract_id := RunState.get_preparation_contract_id(archetype_id)
		if can_select_event_choice(preparation_contract_id):
			return preparation_contract_id
		for fallback_contract_id in RunState.get_ranked_contract_ids_for_archetype(archetype_id):
			if can_select_event_choice(fallback_contract_id):
				return fallback_contract_id
	if essence_count < reroll_cost or free_rerolls_remaining <= 0 and current_wave >= 6:
		return "supply_cache"
	if player.has_method("get_archetype_id"):
		var archetype_id: String = str(player.get_archetype_id())
		if archetype_id == "arcanist" or archetype_id == "tempest":
			return "overclock_forge"
	return "supply_cache" if current_wave >= 11 else "overclock_forge"

func get_event_recommendation_text(recommended_event_id: String) -> String:
	if is_pact_event(recommended_event_id):
		var archetype_id: String = str(player.get_archetype_id()) if player != null and is_instance_valid(player) and player.has_method("get_archetype_id") else RunState.selected_archetype_id
		return "首选：%s %s" % [
			get_route_badge_text(recommended_event_id),
			get_contract_alignment_brief_text(recommended_event_id, archetype_id)
		]
	var pickup_focus_badge := RunState.get_recent_run_pickup_focus_badge_text()
	var focus_prefix := ""
	if not pickup_focus_badge.is_empty():
		focus_prefix = "%s | " % pickup_focus_badge
	var event_bias_brief := RunState.get_recent_run_event_bias_brief_text(recommended_event_id)
	var event_source_badge := RunState.get_recent_run_event_bias_source_badge_text(recommended_event_id)
	var detail_parts: Array[String] = []
	if not event_source_badge.is_empty():
		detail_parts.append(event_source_badge)
	if not event_bias_brief.is_empty():
		detail_parts.append(strip_event_detail_prefix(event_bias_brief))
	elif not get_event_button_reason_text(recommended_event_id).is_empty():
		detail_parts.append(get_event_button_reason_text(recommended_event_id))
	if detail_parts.is_empty():
		return "首选：%s按当前短板补强。" % focus_prefix
	return "首选：%s%s" % [focus_prefix, " | ".join(detail_parts)]

func get_pact_display_name() -> String:
	if not pact_reward_bias.is_empty():
		return RunState.get_contract_display_name(get_active_contract_event_id())
	match pact_enemy_focus:
		"melee":
			return "血誓契约"
		"storm":
			return "风暴契约"
		"rift":
			return "裂隙契约"
		_:
			return ""

func get_pact_status_text() -> String:
	if is_pact_wave_active():
		return "%s生效" % get_pact_display_name()
	if pact_empowered_wave > current_wave and not get_pact_display_name().is_empty():
		return "%s待生效" % get_pact_display_name()
	return ""

func get_contract_alignment_brief_text(contract_id: String, archetype_id: String) -> String:
	match RunState.get_contract_fit_label(contract_id, archetype_id):
		"强适配":
			return "当前职业强适配，可直接锁定。"
		"可转型":
			return "可作为中期转型路线。"
		_:
			return "实验向路线，更依赖操作与补强。"

func get_route_status_text() -> String:
	if is_contract_crisis_wave() and pact_reward_bias.is_empty():
		return "路线：待决断 | 高压窗口开启"
	if pact_reward_bias.is_empty():
		var archetype_id := get_run_archetype_id()
		var contract_id := RunState.get_preparation_contract_id(archetype_id)
		if not contract_id.is_empty():
			var route_name := RunState.get_contract_display_name(contract_id)
			if is_mobile_compact_viewport():
				return "路线：验证%s | 待锁定" % route_name
			return "路线：验证%s | 暂未锁定遗物牵引" % route_name
		return "路线：未锁定 | 暂无遗物牵引"
	var phase_text := "已锁定"
	if is_pact_wave_active():
		phase_text = "本波生效"
	elif pact_empowered_wave > current_wave:
		phase_text = "下波生效"
	return "路线：%s %s | %s牵引 | %s" % [
		get_route_badge_text(get_active_contract_event_id()),
		get_pact_display_name(),
		get_pact_reward_bias_label(),
		phase_text
	]

func get_route_reward_lock_text() -> String:
	if pact_reward_bias.is_empty():
		return ""
	return "路线已锁定：%s %s | %s遗物更易出现" % [
		get_route_badge_text(get_active_contract_event_id()),
		get_pact_display_name(),
		get_pact_reward_bias_label()
	]

func get_route_label_color() -> Color:
	if pact_reward_bias.is_empty():
		return Color(0.992157, 0.780392, 0.52549, 1.0) if is_contract_crisis_wave() else Color(0.803922, 0.839216, 0.878431, 1.0)
	return get_route_color_for_event_id(get_active_contract_event_id())

func get_active_contract_event_id() -> String:
	match pact_reward_bias:
		"juggernaut":
			return "blood_pact"
		"storm_oracle":
			return "storm_pact"
		"rift_tyrant":
			return "rift_pact"
		_:
			return ""

func get_route_color_for_event_id(event_id: String) -> Color:
	return ROUTE_THEME_COLORS.get(event_id, Color.WHITE)

func get_route_soft_color_for_event_id(event_id: String) -> Color:
	return ROUTE_THEME_SOFT_COLORS.get(event_id, Color.WHITE)

func get_route_badge_text(event_id: String) -> String:
	return str(ROUTE_BADGES.get(event_id, ""))

func style_event_button(button: Button, event_id: String, is_recommended: bool) -> void:
	if is_pact_event(event_id):
		button.modulate = get_route_soft_color_for_event_id(event_id)
		button.add_theme_color_override("font_color", get_route_color_for_event_id(event_id))
		if is_recommended:
			button.self_modulate = Color(1.0, 1.0, 1.0, 1.0)
		else:
			button.self_modulate = Color(0.94, 0.94, 0.94, 1.0)
		return
	button.modulate = Color.WHITE
	button.self_modulate = Color(1.0, 1.0, 1.0, 1.0)
	button.add_theme_color_override("font_color", Color(0.16, 0.16, 0.16, 1.0))

func get_pact_reward_hint_suffix() -> String:
	if pact_reward_bias.is_empty():
		return ""
	return "，当前契约会额外牵引%s系遗物" % get_pact_reward_bias_label()

func get_pact_reward_bias_label() -> String:
	match pact_reward_bias:
		"juggernaut":
			return "巨像"
		"storm_oracle":
			return "风暴"
		"rift_tyrant":
			return "裂隙"
		_:
			return "未知"

func get_route_reward_focus_badge() -> String:
	if pact_reward_bias.is_empty():
		return ""
	return "[牵引:%s]" % get_pact_reward_bias_label()

func _on_event_option_pressed(index: int) -> void:
	if not is_choosing_event:
		return
	if index < 0 or index >= current_event_choices.size():
		return
	lock_event_choice_buttons()
	apply_event_choice(current_event_choices[index])

func _on_event_option_hovered(index: int) -> void:
	if index < 0 or index >= current_event_choices.size():
		return
	hovered_event_id = current_event_choices[index]
	safe_set_text(event_info_label, get_event_preview_info_text(hovered_event_id))
	safe_set_text(event_highlight_label, get_event_preview_highlight_text(hovered_event_id, hovered_event_id == get_recommended_event_id()))

func _on_event_option_unhovered() -> void:
	hovered_event_id = ""
	safe_set_text(event_info_label, "")
	refresh_event_panel_copy()

func lock_event_choice_buttons() -> void:
	for button in [event_option_a_button, event_option_b_button, event_option_c_button]:
		if button != null and is_instance_valid(button):
			button.disabled = true

func apply_event_choice(event_id: String) -> void:
	if player == null or not is_instance_valid(player):
		return
	var event_title := str(EVENT_POOL.get(event_id, {}).get("title", event_id))
	var bonus_parts := get_event_reward_bonus_parts(event_id)
	match event_id:
		"sanctuary":
			player.upgrade_max_health()
			player.heal(2)
			player.apply_guard_pickup(1.2)
			if bonus_parts.has("护佑时间延长"):
				player.apply_guard_pickup(0.6)
			if bonus_parts.has("额外机动"):
				player.upgrade_speed()
		"supply_cache":
			essence_count += 8
			free_rerolls_remaining += 1
			if bonus_parts.has("额外精华"):
				essence_count += 4
			if bonus_parts.has("额外免费重抽"):
				free_rerolls_remaining += 1
			update_essence_label()
			if player.has_method("show_status_text"):
				player.show_status_text("+8 精华", Color(0.454902, 0.909804, 0.964706, 1.0))
				if bonus_parts.has("额外精华"):
					player.show_status_text("战备补给 +4", Color(0.454902, 0.909804, 0.964706, 1.0))
				if bonus_parts.has("额外免费重抽"):
					player.show_status_text("免费重抽 +1", Color(0.670588, 0.898039, 1.0, 1.0))
		"overclock_forge":
			player.upgrade_bullet_damage()
			player.upgrade_skill_power()
			player.upgrade_skill_haste(0.6)
			if bonus_parts.has("额外射速"):
				player.upgrade_fire_rate()
			if bonus_parts.has("额外冷却加速"):
				player.upgrade_skill_haste(0.4)
		"blood_pact":
			if not can_select_event_choice(event_id):
				safe_set_text(hint_label, get_event_unavailable_reason(event_id))
				return
			player.apply_risk_contract(RunState.get_contract_display_name(event_id), get_route_color_for_event_id(event_id))
			register_contract_for_run(event_id)
			free_rerolls_remaining += 1
			pact_empowered_wave = current_wave + 1
			pact_bonus_elites = 1
			pact_bonus_enemies = 2
			pact_essence_bonus_percent = 0.5
			pact_enemy_focus = "melee"
			pact_reward_bias = "juggernaut"
			show_route_lock_feedback(event_id, "巨像")
		"storm_pact":
			if not can_select_event_choice(event_id):
				safe_set_text(hint_label, get_event_unavailable_reason(event_id))
				return
			player.apply_risk_contract(RunState.get_contract_display_name(event_id), get_route_color_for_event_id(event_id))
			register_contract_for_run(event_id)
			free_rerolls_remaining += 1
			pact_empowered_wave = current_wave + 1
			pact_bonus_elites = 1
			pact_bonus_enemies = 2
			pact_essence_bonus_percent = 0.45
			pact_enemy_focus = "storm"
			pact_reward_bias = "storm_oracle"
			show_route_lock_feedback(event_id, "风暴")
		"rift_pact":
			if not can_select_event_choice(event_id):
				safe_set_text(hint_label, get_event_unavailable_reason(event_id))
				return
			player.apply_risk_contract(RunState.get_contract_display_name(event_id), get_route_color_for_event_id(event_id))
			register_contract_for_run(event_id)
			free_rerolls_remaining += 1
			pact_empowered_wave = current_wave + 1
			pact_bonus_elites = 1
			pact_bonus_enemies = 2
			pact_essence_bonus_percent = 0.5
			pact_enemy_focus = "rift"
			pact_reward_bias = "rift_tyrant"
			show_route_lock_feedback(event_id, "裂隙")
		_:
			return
	var event_choice_result_hint := get_event_choice_result_hint(event_id, bonus_parts)
	if not is_pact_event(event_id):
		recent_event_choice_id = event_id
		recent_event_choice_wave = current_wave
		var event_record_parts: Array[String] = []
		event_record_parts.append(str(EVENT_POOL.get(event_id, {}).get("title", event_id)))
		var merged_source_parts: Array[String] = []
		merged_source_parts.append(RunState.get_recent_run_event_bias_source_badge_text(event_id))
		merged_source_parts.append(get_event_reward_bonus_source_badge_text(event_id))
		var merged_sources := get_merged_source_badge_text(merged_source_parts)
		append_unique_text_line(event_record_parts, merged_sources)
		var reward_text := get_event_reward_bonus_text(event_id)
		if not reward_text.is_empty():
			append_unique_text_line(event_record_parts, reward_text)
		elif not bonus_parts.is_empty():
			append_unique_text_line(event_record_parts, "、".join(bonus_parts))
		else:
			append_unique_text_line(event_record_parts, get_event_base_reward_text(event_id))
		push_run_record_message("事件收益：%s" % " + ".join(event_record_parts))
	event_panel.visible = false
	is_choosing_event = false
	hovered_event_id = ""
	get_tree().paused = false
	update_player_status_labels()
	safe_set_text(hint_label, with_choice_confirmation("事件", event_title, event_choice_result_hint))
	show_upgrade_panel()

func with_choice_confirmation(choice_type: String, choice_title: String, detail_text: String) -> String:
	var title := choice_title.strip_edges()
	var prefix := "已选择%s：%s" % [choice_type, title] if not title.is_empty() else "已完成选择"
	var detail := detail_text.strip_edges()
	if detail.is_empty():
		return prefix
	return "%s\n%s" % [prefix, detail]

func register_contract_for_run(contract_id: String) -> void:
	RunState.register_contract_choice(contract_id)
	if not run_contract_choice_waves.has(contract_id):
		run_contract_choice_waves[contract_id] = current_wave
	push_run_record_message("路线：已签订 %s" % RunState.get_contract_display_name(contract_id))

func show_route_lock_feedback(event_id: String, reward_family_label: String) -> void:
	if player != null and is_instance_valid(player) and player.has_method("show_status_text"):
		player.show_status_text("%s %s路线锁定" % [get_route_badge_text(event_id), RunState.get_contract_display_name(event_id)], get_route_color_for_event_id(event_id))
	safe_set_text(hint_label, "路线已锁定：%s %s | 牵引%s遗物" % [
		get_route_badge_text(event_id),
		RunState.get_contract_display_name(event_id),
		reward_family_label
	])

func update_relic_slot_ui() -> void:
	var relic_slots := {
		"phoenix": relic_slot_phoenix,
		"titan": relic_slot_titan,
		"tempo": relic_slot_tempo,
		"echo": relic_slot_echo,
		"mirror": relic_slot_mirror,
		"rift": relic_slot_rift
	}
	if player == null or not is_instance_valid(player):
		return
	for relic_id in relic_slots.keys():
		var slot: Label = relic_slots[relic_id]
		if slot == null or not is_instance_valid(slot):
			continue
		if player.has_method("get_relic_slot_text"):
			safe_set_text(slot, player.get_relic_slot_text(relic_id))
		var is_owned := false
		if player.has_method("has_relic"):
			is_owned = player.has_relic(relic_id)
		slot.modulate = get_relic_slot_color(relic_id, is_owned)

func apply_upgrade(upgrade_type: String) -> void:
	if is_game_over:
		return
	var upgrade_title := str(UPGRADE_POOL.get(upgrade_type, {}).get("title", upgrade_type))
	var was_boss_reward := pending_boss_reward and UPGRADE_POOL.has(upgrade_type) and bool(UPGRADE_POOL[upgrade_type].get("boss_reward", false))
	var claimed_boss_reward_role := pending_boss_reward_role
	var is_route_aligned_choice := was_boss_reward and is_route_aligned_reward(upgrade_type)
	var discovered_new_relic := false

	match upgrade_type:
		"health":
			player.upgrade_max_health()
		"speed":
			player.upgrade_speed()
		"fire_rate":
			player.upgrade_fire_rate()
		"bullet_damage":
			player.upgrade_bullet_damage()
		"skill_haste":
			player.upgrade_skill_haste()
		"multishot":
			player.upgrade_multishot()
		"hunter_instinct":
			player.upgrade_hunter_instinct()
		"combat_frenzy":
			player.speed += 20.0
			player.upgrade_fire_rate()
			player.upgrade_skill_haste(0.5)
		"phoenix_feather":
			discovered_new_relic = register_relic_discovery(upgrade_type)
			player.grant_phoenix_relic()
		"titan_core":
			discovered_new_relic = register_relic_discovery(upgrade_type)
			player.grant_titan_relic()
		"tempo_reactor":
			discovered_new_relic = register_relic_discovery(upgrade_type)
			player.grant_tempo_relic()
		"echo_prism":
			discovered_new_relic = register_relic_discovery(upgrade_type)
			player.grant_echo_prism()
		"mirror_sigil":
			discovered_new_relic = register_relic_discovery(upgrade_type)
			player.grant_mirror_sigil()
		"rift_heart":
			discovered_new_relic = register_relic_discovery(upgrade_type)
			player.grant_rift_heart()
		"warden_skill_evolution", "ranger_skill_evolution", "arcanist_skill_evolution", "tempest_skill_evolution":
			player.evolve_active_skill()
		"warden_guard":
			player.upgrade_max_health()
			player.upgrade_max_health()
			player.upgrade_skill_haste()
		"warden_retaliation":
			player.upgrade_warden_retaliation()
		"ranger_stride":
			player.upgrade_speed()
			player.speed += 25.0
			player.upgrade_bullet_damage()
		"ranger_momentum":
			player.upgrade_ranger_momentum()
		"arcanist_surge":
			player.upgrade_skill_power()
			player.upgrade_fire_rate()
		"arcanist_spellweave":
			player.upgrade_arcanist_spellweave()
		"tempest_flux":
			player.upgrade_skill_power()
			player.upgrade_speed()
			player.upgrade_skill_haste(0.8)
		"tempest_conductor":
			player.upgrade_tempest_conductor()
		_:
			return

	show_upgrade_impact_feedback(upgrade_type)
	var used_event_check_correction := is_event_check_correction_recommendation(upgrade_type)
	var used_boss_prep := is_boss_prep_recommendation(upgrade_type)
	var used_relic_followup := is_relic_followup_recommendation(upgrade_type)
	var used_recent_relic_validation := is_recent_run_relic_validation_upgrade(upgrade_type)
	var used_projectile_followup := is_projectile_followup_recommendation(upgrade_type)
	var correction_source_label := get_event_check_correction_label()
	var relic_followup_feedback_text := get_relic_followup_hit_feedback_text(upgrade_type) if used_relic_followup else ""
	var recent_relic_validation_feedback_text := get_recent_run_relic_validation_hit_feedback_text(upgrade_type) if used_recent_relic_validation else ""
	var projectile_followup_feedback_text := get_projectile_followup_hit_feedback_text(upgrade_type) if used_projectile_followup else ""
	record_run_upgrade_choice(upgrade_type, was_boss_reward, is_route_aligned_choice)
	if used_event_check_correction:
		run_event_correction_hit_count += 1
		push_run_record_message("检定纠偏：命中%s，选择%s" % [
			correction_source_label,
			str(UPGRADE_POOL.get(upgrade_type, {}).get("title", upgrade_type))
		])
	if used_boss_prep:
		run_boss_prep_hit_count += 1
		push_run_record_message("Boss 准备：命中%s，选择%s" % [
			get_boss_prep_priority_text(get_boss_role_for_wave_number(current_wave + 1)),
			str(UPGRADE_POOL.get(upgrade_type, {}).get("title", upgrade_type))
		])
	if used_relic_followup:
		run_relic_synergy_hit_count += 1
		var recent_relic_id := get_recent_boss_reward_relic_id()
		var validation_text := get_relic_followup_next_wave_validation_text(recent_relic_id) if not recent_relic_id.is_empty() else ""
		var record_text := "遗物后续：命中后续成长，选择%s" % str(UPGRADE_POOL.get(upgrade_type, {}).get("title", upgrade_type))
		if not validation_text.is_empty():
			record_text += "；" + validation_text
		push_run_record_message(record_text)
		if player != null and is_instance_valid(player):
			if player.has_method("show_relic_followup_feedback"):
				player.show_relic_followup_feedback()
			elif player.has_method("show_status_text"):
				player.show_status_text("遗物协同", Color(1.0, 0.847059, 0.505882, 1.0))
	if used_recent_relic_validation:
		push_run_record_message(recent_relic_validation_feedback_text)
		if player != null and is_instance_valid(player) and player.has_method("show_status_text"):
			player.show_status_text("复盘验证", Color(0.854902, 0.901961, 1.0, 1.0))
	if used_projectile_followup:
		run_projectile_followup_hit_count += 1
		push_run_record_message(projectile_followup_feedback_text)
		if player != null and is_instance_valid(player) and player.has_method("show_status_text"):
			player.show_status_text("弹幕延续", Color(1.0, 0.886275, 0.552941, 1.0))
	recent_event_check_correction_id = ""
	if was_boss_reward:
		apply_boss_reward_bonus_effect(upgrade_type)
		relic_followup_guarantee_relic_id = upgrade_type
		push_run_record_message("构筑方向：%s" % get_boss_reward_next_plan_text(upgrade_type, claimed_boss_reward_role).replace("下一阶段：", ""))
	upgrade_panel.visible = false
	set_choice_screen_visible(false)
	is_choosing_upgrade = false
	is_choosing_event = false
	is_waiting_for_next_wave = false
	pending_boss_reward = false
	pending_boss_reward_role = ""
	get_tree().paused = false
	apply_touch_controls_visibility_setting(true)
	current_wave += 1
	if pact_empowered_wave > 0 and current_wave > pact_empowered_wave:
		clear_pact_wave_effects()
	update_wave_label()
	spawn_wave(current_wave + 2)
	if was_boss_reward:
		if is_route_aligned_choice and player != null and is_instance_valid(player) and player.has_method("show_status_text"):
			player.show_status_text("牵引命中", get_route_color_for_event_id(get_active_contract_event_id()))
		safe_set_text(hint_label, with_choice_confirmation("遗物", upgrade_title, get_boss_reward_claim_text(upgrade_type, discovered_new_relic, is_route_aligned_choice, claimed_boss_reward_role)))
	elif used_relic_followup and not relic_followup_feedback_text.is_empty():
		safe_set_text(hint_label, with_choice_confirmation("强化", upgrade_title, "%s\n第 %d 波开始" % [relic_followup_feedback_text, current_wave]))
	elif used_recent_relic_validation and not recent_relic_validation_feedback_text.is_empty():
		safe_set_text(hint_label, with_choice_confirmation("强化", upgrade_title, "%s\n第 %d 波开始" % [recent_relic_validation_feedback_text, current_wave]))
	elif used_projectile_followup and not projectile_followup_feedback_text.is_empty():
		safe_set_text(hint_label, with_choice_confirmation("强化", upgrade_title, "%s\n第 %d 波开始" % [projectile_followup_feedback_text, current_wave]))
	elif run_record_messages.is_empty():
		safe_set_text(hint_label, with_choice_confirmation("强化", upgrade_title, "第 %d 波开始" % current_wave))
	else:
		safe_set_text(hint_label, with_choice_confirmation("强化", upgrade_title, "%s\n第 %d 波开始" % [run_record_messages[run_record_messages.size() - 1], current_wave]))

func show_upgrade_impact_feedback(upgrade_id: String) -> void:
	if player == null or not is_instance_valid(player) or not player.has_method("show_status_text"):
		return
	var impact_text := get_upgrade_impact_feedback_text(upgrade_id)
	if impact_text.is_empty():
		return
	player.show_status_text(impact_text, get_upgrade_impact_feedback_color(upgrade_id))

func get_upgrade_impact_feedback_text(upgrade_id: String) -> String:
	match upgrade_id:
		"health":
			return "血量上限提升"
		"speed":
			return "移速提升"
		"fire_rate":
			return "普攻提速"
		"bullet_damage":
			return "子弹更痛"
		"skill_haste":
			return "技能循环加快"
		"multishot":
			return "弹幕扩展"
		"hunter_instinct":
			return "连杀续航上线"
		"combat_frenzy":
			return "清场节奏提升"
		"phoenix_feather", "titan_core", "tempo_reactor", "echo_prism", "mirror_sigil", "rift_heart":
			return "遗物已激活"
		"warden_skill_evolution", "ranger_skill_evolution", "arcanist_skill_evolution", "tempest_skill_evolution":
			return "主动技能进化"
		"warden_guard":
			return "前排容错提升"
		"warden_retaliation":
			return "反震构筑上线"
		"ranger_stride":
			return "拉扯输出提升"
		"ranger_momentum":
			return "追猎连射上线"
		"arcanist_surge":
			return "法术爆发提升"
		"arcanist_spellweave":
			return "技能后普攻强化"
		"tempest_flux":
			return "风暴循环提速"
		"tempest_conductor":
			return "导流连锁上线"
	return ""

func get_upgrade_impact_feedback_color(upgrade_id: String) -> Color:
	var rarity := str(UPGRADE_POOL.get(upgrade_id, {}).get("rarity", "common"))
	match rarity:
		"boss":
			return Color(1.0, 0.760784, 0.47451, 1.0)
		"epic":
			return Color(0.92549, 0.729412, 1.0, 1.0)
		"rare":
			return Color(0.584314, 0.839216, 1.0, 1.0)
		_:
			return Color(0.984314, 0.87451, 0.560784, 1.0)

func record_run_upgrade_choice(upgrade_id: String, was_boss_reward: bool, is_route_aligned_choice: bool) -> void:
	if upgrade_id.is_empty():
		return
	run_selected_upgrades.append(upgrade_id)
	run_selected_upgrade_counts[upgrade_id] = int(run_selected_upgrade_counts.get(upgrade_id, 0)) + 1
	if was_boss_reward and not run_selected_relics.has(upgrade_id):
		run_selected_relics.append(upgrade_id)
	if is_route_aligned_choice and not run_route_aligned_relics.has(upgrade_id):
		run_route_aligned_relics.append(upgrade_id)

func _on_upgrade_health_pressed() -> void:
	if current_upgrade_choices.size() > 0:
		lock_upgrade_choice_buttons()
		apply_upgrade(current_upgrade_choices[0])

func _on_upgrade_speed_pressed() -> void:
	if current_upgrade_choices.size() > 1:
		lock_upgrade_choice_buttons()
		apply_upgrade(current_upgrade_choices[1])

func _on_upgrade_fire_rate_pressed() -> void:
	if current_upgrade_choices.size() > 2:
		lock_upgrade_choice_buttons()
		apply_upgrade(current_upgrade_choices[2])

func lock_upgrade_choice_buttons() -> void:
	for button in [upgrade_health_button, upgrade_speed_button, upgrade_fire_rate_button, reroll_button]:
		if button != null and is_instance_valid(button):
			button.disabled = true

func _on_reroll_button_pressed() -> void:
	if not is_choosing_upgrade:
		return
	if free_rerolls_remaining > 0:
		free_rerolls_remaining -= 1
		run_free_rerolls_used += 1
		roll_upgrade_choices()
		safe_set_text(hint_label, "免费重抽生效，本次重抽免费")
		return
	if essence_count < reroll_cost:
		safe_set_text(hint_label, "精华不足，无法重抽强化")
		return
	essence_count -= reroll_cost
	run_paid_rerolls_used += 1
	update_essence_label()
	roll_upgrade_choices()
	safe_set_text(hint_label, "消耗 %d 精华，已重抽强化" % reroll_cost)

func _on_restart_button_pressed() -> void:
	is_paused_game = false
	pause_menu_exit_confirm_pending = false
	pause_restart_confirm_pending = false
	get_tree().paused = false
	get_tree().call_deferred("reload_current_scene")

func _on_menu_button_pressed() -> void:
	is_paused_game = false
	pause_menu_exit_confirm_pending = false
	pause_restart_confirm_pending = false
	if is_game_over and should_game_over_prioritize_camp():
		RunState.request_menu_focus("camp")
	get_tree().paused = false
	get_tree().call_deferred("change_scene_to_file", MENU_SCENE_PATH)

func get_pause_hint_text() -> String:
	if is_mobile_compact_viewport():
		return "暂停中 | 设置即时生效\n危险操作需二次确认"
	var mode_text := "当前提示：详细战斗建议" if detailed_control_hints_enabled else "当前提示：简洁操作提示"
	var touch_text := "触控大小：大按钮" if large_touch_controls_enabled else "触控大小：标准"
	var touch_visibility_text := get_touch_controls_mode_label()
	return "按 Esc 继续游戏\n触控：左下摇杆移动，右下按住普攻，技能亮起时点按\n%s | %s | %s | 音量：%s" % [mode_text, touch_text, touch_visibility_text, get_master_volume_label()]

func get_pause_danger_label_text() -> String:
	if pause_restart_confirm_pending or pause_menu_exit_confirm_pending:
		return "确认放弃本局" if is_mobile_compact_viewport() else "确认危险操作"
	return "危险操作 | 二次确认" if is_mobile_compact_viewport() else "本局操作（需二次确认）"

func update_pause_settings_buttons() -> void:
	safe_set_text(pause_hint_mode_button, get_pause_setting_cycle_text("提示", get_pause_hint_mode_value_text(), get_next_pause_hint_mode_value_text()))
	safe_set_text(pause_touch_size_button, get_pause_setting_cycle_text("按钮", get_touch_size_value_text(), get_next_touch_size_value_text()))
	safe_set_text(pause_touch_visibility_button, get_pause_setting_cycle_text("显示", get_touch_mode_short_label(touch_controls_mode), get_touch_mode_short_label(get_next_touch_controls_mode())))
	safe_set_text(pause_volume_button, get_pause_setting_cycle_text("音量", get_master_volume_label(), get_master_volume_label_for_percent(get_next_master_volume_percent())))
	apply_pause_button_themes()

func get_pause_hint_mode_button_text() -> String:
	if is_mobile_compact_viewport():
		return "提示：详细" if detailed_control_hints_enabled else "提示：简洁"
	return "提示：详细" if detailed_control_hints_enabled else "提示：简洁"

func get_pause_setting_cycle_text(label: String, current_value: String, next_value: String) -> String:
	return "%s：%s > %s" % [label, current_value, next_value]

func get_pause_hint_mode_value_text() -> String:
	return "详细" if detailed_control_hints_enabled else "简洁"

func get_next_pause_hint_mode_value_text() -> String:
	return "简洁" if detailed_control_hints_enabled else "详细"

func get_touch_size_value_text() -> String:
	return "大" if large_touch_controls_enabled else "标准"

func get_next_touch_size_value_text() -> String:
	return "标准" if large_touch_controls_enabled else "大"

func get_touch_size_button_text() -> String:
	if is_mobile_compact_viewport():
		return "按钮：大" if large_touch_controls_enabled else "按钮：标准"
	if large_touch_controls_enabled:
		return "触控大小：切到标准"
	return "触控大小：切到大按钮"

func get_touch_visibility_button_text() -> String:
	if is_mobile_compact_viewport():
		match touch_controls_mode:
			"auto":
				return "触控：自动"
			"show":
				return "触控：常显"
			_:
				return "触控：隐藏"
	match touch_controls_mode:
		"auto":
			return "触控UI：切到常显"
		"show":
			return "触控UI：切到隐藏"
		_:
			return "触控UI：切到自动"

func get_touch_controls_mode_label() -> String:
	match touch_controls_mode:
		"show":
			return "触控UI：常显"
		"hide":
			return "触控UI：隐藏"
		_:
			return "触控UI：自动"

func get_touch_mode_short_label(mode: String) -> String:
	match mode:
		"show":
			return "常显"
		"hide":
			return "隐藏"
		_:
			return "自动"

func get_next_touch_controls_mode() -> String:
	match touch_controls_mode:
		"auto":
			return "show"
		"show":
			return "hide"
		_:
			return "auto"

func get_master_volume_label() -> String:
	return "静音" if master_volume_percent <= 0 else "%d%%" % master_volume_percent

func get_master_volume_label_for_percent(percent: int) -> String:
	var clamped_percent: int = clamp(percent, 0, 100)
	return "静音" if clamped_percent <= 0 else "%d%%" % clamped_percent

func get_next_master_volume_percent() -> int:
	match master_volume_percent:
		100:
			return 70
		70:
			return 40
		40:
			return 0
		_:
			return 100

func apply_master_volume_setting() -> void:
	var bus_index := AudioServer.get_bus_index("Master")
	if bus_index < 0:
		return
	var clamped_volume: int = clamp(master_volume_percent, 0, 100)
	AudioServer.set_bus_mute(bus_index, clamped_volume <= 0)
	if clamped_volume > 0:
		AudioServer.set_bus_volume_db(bus_index, linear_to_db(float(clamped_volume) / 100.0))

func reset_pause_danger_buttons() -> void:
	pause_menu_exit_confirm_pending = false
	pause_restart_confirm_pending = false
	safe_set_text(pause_hint_label, get_pause_hint_text())
	safe_set_text(pause_restart_button, "重开本局" if is_mobile_compact_viewport() else "重新开始")
	safe_set_text(pause_menu_button, "回主菜单" if is_mobile_compact_viewport() else "返回主菜单")
	apply_pause_button_themes()

func _on_pause_hint_mode_button_pressed() -> void:
	detailed_control_hints_enabled = not detailed_control_hints_enabled
	RunState.set_detailed_control_hints_enabled(detailed_control_hints_enabled)
	reset_pause_danger_buttons()
	update_pause_settings_buttons()
	safe_set_text(pause_hint_label, get_pause_hint_text())
	safe_set_text(hint_label, get_run_control_hint_text())

func _on_pause_touch_size_button_pressed() -> void:
	large_touch_controls_enabled = not large_touch_controls_enabled
	RunState.set_large_touch_controls_enabled(large_touch_controls_enabled)
	reset_pause_danger_buttons()
	update_pause_settings_buttons()
	update_touch_action_buttons()
	safe_set_text(pause_hint_label, get_pause_hint_text())
	safe_set_text(hint_label, "触控大小已切换：%s；暂停菜单可继续切回。" % ("大按钮" if large_touch_controls_enabled else "标准大小"))

func _on_pause_touch_visibility_button_pressed() -> void:
	touch_controls_mode = get_next_touch_controls_mode()
	RunState.set_touch_controls_mode(touch_controls_mode)
	touch_controls_visible_enabled = should_show_touch_controls_for_mode()
	reset_pause_danger_buttons()
	update_pause_settings_buttons()
	apply_touch_controls_visibility_setting(false)
	safe_set_text(pause_hint_label, get_pause_hint_text())
	safe_set_text(hint_label, "%s；当前%s，暂停菜单可继续循环切换。" % [get_touch_controls_mode_label(), "显示" if touch_controls_visible_enabled else "隐藏"])

func _on_pause_volume_button_pressed() -> void:
	master_volume_percent = get_next_master_volume_percent()
	RunState.set_master_volume_percent(master_volume_percent)
	reset_pause_danger_buttons()
	apply_master_volume_setting()
	update_pause_settings_buttons()
	safe_set_text(pause_hint_label, get_pause_hint_text())
	safe_set_text(hint_label, "主音量已切换为%s" % get_master_volume_label())

func _on_pause_restart_button_pressed() -> void:
	if not pause_restart_confirm_pending:
		pause_restart_confirm_pending = true
		pause_menu_exit_confirm_pending = false
		safe_set_text(pause_hint_label, "确认重开？再次点击执行\n本局进度会被放弃" if is_mobile_compact_viewport() else "再次点击重新开始确认放弃本局\n触控：左下摇杆移动，右下按住普攻，技能亮起时点按")
		safe_set_text(pause_restart_button, "确认重开")
		safe_set_text(pause_menu_button, "回主菜单" if is_mobile_compact_viewport() else "返回主菜单")
		apply_pause_button_themes()
		return
	_on_restart_button_pressed()

func _on_pause_menu_button_pressed() -> void:
	if not pause_menu_exit_confirm_pending:
		pause_menu_exit_confirm_pending = true
		pause_restart_confirm_pending = false
		safe_set_text(pause_hint_label, "确认返回？再次点击执行\n会离开当前战斗" if is_mobile_compact_viewport() else "再次点击返回主菜单确认退出本局\n触控：左下摇杆移动，右下按住普攻，技能亮起时点按")
		safe_set_text(pause_restart_button, "重开本局" if is_mobile_compact_viewport() else "重新开始")
		safe_set_text(pause_menu_button, "确认返回")
		apply_pause_button_themes()
		return
	_on_menu_button_pressed()

func _on_resume_button_pressed() -> void:
	resume_game()

func register_kill() -> void:
	kill_count += 1
	update_kill_label()
	if player != null and is_instance_valid(player) and player.has_method("register_enemy_kill"):
		player.register_enemy_kill()
	update_early_kill_chain_feedback()

func register_projectile_clear_feedback(source_label: String) -> void:
	var resolved_source := source_label.strip_edges()
	if resolved_source.is_empty():
		resolved_source = "高弹道构筑"
	push_run_record_message("弹幕清场：%s 连续清怪 x6" % resolved_source)

func update_early_kill_chain_feedback() -> void:
	if current_wave > 3 or is_game_over or is_choosing_upgrade or is_choosing_event:
		return
	var now_msec := Time.get_ticks_msec()
	if early_kill_chain_last_msec > 0 and now_msec - early_kill_chain_last_msec <= 2200:
		early_kill_chain_count += 1
	else:
		early_kill_chain_count = 1
		early_kill_chain_last_notice_count = 0
	early_kill_chain_last_msec = now_msec
	if early_kill_chain_count < 3:
		return
	if early_kill_chain_count < early_kill_chain_last_notice_count + 2:
		return
	early_kill_chain_last_notice_count = early_kill_chain_count
	var chain_text := "连杀 x%d" % early_kill_chain_count
	if player != null and is_instance_valid(player) and player.has_method("show_status_text"):
		player.show_status_text(chain_text, Color(1.0, 0.839216, 0.407843, 1.0))
	safe_set_text(hint_label, "%s\n%s" % [chain_text, get_early_kill_chain_guidance_text()])

func get_early_kill_chain_guidance_text() -> String:
	match current_wave:
		1:
			return "节奏提示：绕圈把近战拉成一线，技能留给贴脸包围。"
		2:
			return "节奏提示：保持横向移动拆远程火力线，再回头清前排。"
		3:
			return "节奏提示：先清干扰单位腾走位，再把技能交给发光精英。"
		_:
			return "节奏提示：继续边移动边按住普攻，技能留给下一团敌人。"

func register_pickup(pickup_type: String, amount: int, was_deferred: bool = false) -> void:
	if run_pickup_counts.has(pickup_type):
		run_pickup_counts[pickup_type] = int(run_pickup_counts.get(pickup_type, 0)) + amount
	if was_deferred and run_pickup_deferred_counts.has(pickup_type):
		run_pickup_deferred_counts[pickup_type] = int(run_pickup_deferred_counts.get(pickup_type, 0)) + amount
		var deferred_context_id := "free"
		if has_method("get_player_combat_cue_context_id"):
			var resolved_context_id := str(call("get_player_combat_cue_context_id")).strip_edges()
			if run_pickup_deferred_context_counts.has(resolved_context_id):
				deferred_context_id = resolved_context_id
		run_pickup_deferred_context_counts[deferred_context_id] = int(run_pickup_deferred_context_counts.get(deferred_context_id, 0)) + amount
	match pickup_type:
		"essence":
			var final_amount := amount
			if is_pact_wave_active():
				final_amount += max(1, int(ceil(float(amount) * pact_essence_bonus_percent)))
			essence_count += final_amount
			update_essence_label()
			if is_pact_wave_active():
				safe_set_text(hint_label, get_pact_reward_gain_hint())
			else:
				safe_set_text(hint_label, "收集到战场精华，可用于后续成长系统\n" + get_pickup_guidance_text(pickup_type))
		"healing":
			safe_set_text(hint_label, "拾取治疗球，恢复生命\n" + get_pickup_guidance_text(pickup_type))
		"skill":
			safe_set_text(hint_label, "拾取充能球，缩短技能冷却\n" + get_pickup_guidance_text(pickup_type))
		"ward":
			safe_set_text(hint_label, "拾取护盾球，获得短暂护佑窗口\n" + get_pickup_guidance_text(pickup_type))
		"frenzy":
			safe_set_text(hint_label, "拾取狂热球，短时间内提升移速与射速\n" + get_pickup_guidance_text(pickup_type))
		_:
			safe_set_text(hint_label, get_run_control_hint_text())

func get_pickup_guidance_text(pickup_type: String) -> String:
	var diagnosis_tags := RunState.get_recent_run_diagnosis_tags()
	var last_damage_source_tag := RunState.get_recent_run_last_damage_source_tag()
	var danger_window_summary := str(RunState.recent_run_summary.get("danger_window_summary", ""))
	match pickup_type:
		"essence":
			if diagnosis_tags.has("economy") or diagnosis_tags.has("reroll_dependence"):
				return "重点：先补资源，提早成型。"
			return "重点：优先留给强化和重抽。"
		"healing":
			if diagnosis_tags.has("survivability") or not danger_window_summary.is_empty():
				return "重点：先稳血线，缩短危险窗口。"
			return "重点：用于回稳血线，避免换血崩盘。"
		"skill":
			if diagnosis_tags.has("damage_curve"):
				return "重点：先抢技能节奏。"
			return "重点：高压波前刷新技能。"
		"ward":
			if last_damage_source_tag == "boss_projectile" or last_damage_source_tag == "ranged_projectile" or last_damage_source_tag == "bomber_blast" or last_damage_source_tag == "bomber_shrapnel":
				return "重点：用护佑穿危险区。"
			return "重点：用护佑换站位或补刀高威胁。"
		"frenzy":
			if diagnosis_tags.has("damage_curve") or last_damage_source_tag == "skirmisher_contact":
				return "重点：用狂热抢清场和反打。"
			return "重点：趁狂热主动提速。"
		_:
			return ""

func get_reactive_wave_focus_role() -> String:
	if is_event_choice_check_wave():
		match recent_event_choice_id:
			"sanctuary":
				return "skirmisher"
			"supply_cache":
				return "ranged"
			"overclock_forge":
				return "bomber"
	if RunState.total_runs <= 0 and current_wave <= 3:
		return ""
	var pickup_diagnosis_tags := RunState.get_recent_run_pickup_diagnosis_tags()
	var last_damage_source_tag := RunState.get_recent_run_last_damage_source_tag()
	var pressure_role := RunState.get_recent_run_pressure_role()
	if pickup_diagnosis_tags.has("economy_pickup_gap"):
		return "melee"
	if pickup_diagnosis_tags.has("damage_pickup_gap"):
		return "bomber"
	match last_damage_source_tag:
		"boss_projectile", "ranged_projectile":
			return "ranged"
		"bomber_blast", "bomber_shrapnel":
			return "bomber"
		"skirmisher_contact":
			return "skirmisher"
		"melee_contact", "boss_contact":
			return "melee"
	if pressure_role == "ranged" or pressure_role == "bomber" or pressure_role == "skirmisher" or pressure_role == "melee":
		return pressure_role
	return ""

func get_reactive_wave_director_note() -> String:
	if current_wave < 3 or is_pact_wave_active():
		return ""
	var event_check_note := get_event_choice_check_director_note()
	if not event_check_note.is_empty():
		return event_check_note
	var focus_role := get_reactive_wave_focus_role()
	var pickup_diagnosis_tags := RunState.get_recent_run_pickup_diagnosis_tags()
	match focus_role:
		"ranged":
			return "战场演练：本轮偏重远程火力线，继续练横向走位和拆火力点。"
		"bomber":
			if pickup_diagnosis_tags.has("damage_pickup_gap"):
				return "战场演练：本轮偏重爆裂单位，逼你更主动地把技能窗口转成清场节奏。"
			return "战场演练：本轮偏重爆裂压制，继续练拉爆点和提前解场。"
		"skirmisher":
			return "战场演练：本轮偏重突进切后排，继续练留技能反打和拉扯空间。"
		"melee":
			if pickup_diagnosis_tags.has("economy_pickup_gap"):
				return "战场演练：本轮前排敌群更厚，给你更稳定的清场和资源兑现节奏。"
			return "战场演练：本轮近战堆更厚，继续练正面换血与站场节奏。"
		_:
			return ""

func get_reactive_wave_spawn_bonus() -> int:
	if current_wave < 4 or is_pact_wave_active():
		return 0
	if is_event_choice_check_wave():
		return 0
	var focus_role := get_reactive_wave_focus_role()
	match focus_role:
		"ranged", "bomber", "skirmisher":
			return 1
		"melee":
			return 1 if current_wave >= 5 else 0
		_:
			return 0

func get_adaptive_enemy_mix_counts(enemy_count: int) -> Dictionary:
	var ranged_count: int = clampi(int(enemy_count / 3), 1, 3)
	var skirmisher_count := 0
	var bomber_count := 0
	if current_wave >= 4:
		skirmisher_count = clampi(int((enemy_count - 1) / 4), 1, 2)
	if current_wave >= 6:
		bomber_count = clampi(int(enemy_count / 5), 1, 2)
	var focus_role := get_reactive_wave_focus_role()
	if not is_pact_wave_active() and current_wave >= 3:
		match focus_role:
			"ranged":
				ranged_count += 1
			"bomber":
				if current_wave >= 5:
					bomber_count += 1
				else:
					ranged_count += 1
			"skirmisher":
				if current_wave >= 4:
					skirmisher_count += 1
				else:
					ranged_count += 1
			"melee":
				ranged_count = maxi(ranged_count - 1, 1 if current_wave >= 2 else 0)
				if bomber_count > 0:
					bomber_count = maxi(bomber_count - 1, 0)
	var max_special_count: int = maxi(enemy_count - 1, 1)
	while ranged_count + skirmisher_count + bomber_count > max_special_count:
		if focus_role != "ranged" and ranged_count > 1:
			ranged_count -= 1
		elif focus_role != "skirmisher" and skirmisher_count > 0:
			skirmisher_count -= 1
		elif focus_role != "bomber" and bomber_count > 0:
			bomber_count -= 1
		elif ranged_count > 1:
			ranged_count -= 1
		elif skirmisher_count > 0:
			skirmisher_count -= 1
		elif bomber_count > 0:
			bomber_count -= 1
		else:
			break
	return {
		"ranged": ranged_count,
		"skirmisher": skirmisher_count,
		"bomber": bomber_count
	}

func is_event_choice_check_wave() -> bool:
	if recent_event_choice_id.is_empty() or is_pact_wave_active() or is_boss_wave():
		return false
	var wave_delta := current_wave - recent_event_choice_wave
	return wave_delta >= 1 and wave_delta <= 2

func get_event_choice_check_director_note() -> String:
	if not is_event_choice_check_wave():
		return ""
	match recent_event_choice_id:
		"sanctuary":
			return "事件检定：战地医站给了血线和护佑，本轮用突进压力验证容错是否能转成反打窗口。"
		"supply_cache":
			return "事件检定：补给黑箱给了资源和重抽，本轮用远程火力线验证你能否把构筑选择转成清场效率。"
		"overclock_forge":
			return "事件检定：过载锻台抬高输出和技能节奏，本轮用爆裂压制验证能否提前解场。"
		_:
			return ""

func get_event_choice_check_clear_text() -> String:
	if not is_event_choice_check_wave():
		return ""
	var event_title := str(EVENT_POOL.get(recent_event_choice_id, {}).get("title", recent_event_choice_id))
	var rating_text := get_event_choice_check_rating_text()
	var result_line := ""
	match recent_event_choice_id:
		"sanctuary":
			result_line = "%s：血线和护佑已撑过突进压力。" % rating_text
		"supply_cache":
			result_line = "%s：补给与重抽已换成更稳的清场窗口。" % rating_text
		"overclock_forge":
			result_line = "%s：伤害与技能节奏已压住爆裂单位。" % rating_text
		_:
			result_line = "%s：事件选择已通过本波压力验证。" % rating_text
	var clear_text := "事件检定完成：%s\n%s\n准备选择本波强化" % [event_title, result_line]
	if not recent_event_check_completed_waves.has(current_wave):
		recent_event_check_completed_waves.append(current_wave)
		recent_event_check_correction_id = get_event_check_correction_id_for_rating(rating_text)
		push_run_record_message("事件检定：第 %d 波 %s" % [current_wave, get_event_choice_check_report_text(result_line)])
	return clear_text

func get_event_check_correction_id_for_rating(rating_text: String) -> String:
	if rating_text != "险胜通过" and rating_text != "需要补短板":
		return ""
	match recent_event_choice_id:
		"sanctuary":
			return "survival"
		"supply_cache":
			return "clear_speed"
		"overclock_forge":
			return "skill_output"
		_:
			return ""

func get_event_choice_check_rating_text() -> String:
	var wave_damage := maxi(run_damage_taken_total - wave_started_damage_total, 0)
	var wave_duration := maxf(elapsed_time - wave_started_at_time, 0.0)
	if wave_damage <= 0 and wave_duration <= 18.0:
		return "稳定通过"
	if wave_damage <= 1 and wave_duration <= 28.0:
		return "通过"
	if wave_damage <= 3:
		return "险胜通过"
	return "需要补短板"

func get_event_choice_check_report_text(result_line: String) -> String:
	var wave_damage := maxi(run_damage_taken_total - wave_started_damage_total, 0)
	var wave_duration := maxf(elapsed_time - wave_started_at_time, 0.0)
	return "%s（耗时%s，受伤%d）" % [result_line, format_time(wave_duration), wave_damage]

func get_wave_clear_feedback_text() -> String:
	var event_check_text := get_event_choice_check_clear_text()
	if not event_check_text.is_empty():
		var combined_boss_prep_text := get_next_wave_boss_prep_clear_text()
		if not combined_boss_prep_text.is_empty():
			push_run_record_message("Boss 预告：%s" % get_next_wave_boss_prep_record_text())
			return "%s\n%s" % [event_check_text, combined_boss_prep_text]
		return event_check_text
	var boss_prep_text := get_next_wave_boss_prep_clear_text()
	if not boss_prep_text.is_empty():
		push_run_record_message("Boss 预告：%s" % get_next_wave_boss_prep_record_text())
		return boss_prep_text
	if is_pact_wave_active():
		return get_pact_wave_clear_feedback_text()
	if is_first_run_first_wave_clear():
		return "第 1 波已清空\n首胜补给：额外获得 2 精华，下一步选择第一项强化。"
	if is_first_run_first_event_supply_clear():
		return "第 3 波已清空\n事件前补给：额外获得 2 精华和 1 次免费重抽，先读风险收益再选择路线。"
	return "第 %d 波已清空，准备选择强化" % current_wave

func is_first_run_first_wave_clear() -> bool:
	return RunState.total_runs <= 0 and current_wave == 1

func is_first_run_first_event_supply_clear() -> bool:
	return RunState.total_runs <= 0 and current_wave == 3 and not first_event_supply_granted

func grant_first_wave_clear_bonus() -> void:
	if not is_first_run_first_wave_clear():
		return
	var bonus_amount := 2
	essence_count += bonus_amount
	update_essence_label()
	run_pickup_counts["essence"] = int(run_pickup_counts.get("essence", 0)) + bonus_amount
	push_run_record_message("首胜补给：第 1 波清空后获得 %d 精华" % bonus_amount)

func grant_first_event_supply_bonus() -> void:
	if not is_first_run_first_event_supply_clear():
		return
	first_event_supply_granted = true
	var bonus_amount := 2
	essence_count += bonus_amount
	free_rerolls_remaining += 1
	update_essence_label()
	run_pickup_counts["essence"] = int(run_pickup_counts.get("essence", 0)) + bonus_amount
	push_run_record_message("事件前补给：第 3 波清空后获得 %d 精华与 1 次免费重抽" % bonus_amount)

func get_next_wave_boss_prep_clear_text() -> String:
	var next_wave := current_wave + 1
	if next_wave <= 0 or next_wave % 5 != 0:
		return ""
	var boss_role := get_boss_role_for_wave_number(next_wave)
	return "第 %d 波已清空\nBoss 预告：第 %d 波 %s\n最后一次强化优先补%s\n资源预案：%s" % [
		current_wave,
		next_wave,
		RunState.get_boss_display_name(boss_role),
		get_boss_prep_priority_text(boss_role),
		get_boss_prep_resource_plan_text(boss_role)
	]

func get_next_wave_boss_prep_record_text() -> String:
	var next_wave := current_wave + 1
	var boss_role := get_boss_role_for_wave_number(next_wave)
	return "第 %d 波将遭遇%s，强化优先补%s" % [
		next_wave,
		RunState.get_boss_display_name(boss_role),
		get_boss_prep_priority_text(boss_role)
	]

func get_boss_prep_priority_text(boss_role: String) -> String:
	match boss_role:
		"storm_oracle":
			return "移速、技能循环或远程清场"
		"rift_tyrant":
			return "位移容错、爆发和穿线能力"
		_:
			return "血线、正面输出和冲锋反打"

func get_boss_prep_resource_plan_text(boss_role: String) -> String:
	match boss_role:
		"storm_oracle":
			return "进场前留主动技能和充能球，二阶段用护佑或狂热穿过星矢压场。"
		"rift_tyrant":
			return "进场前留技能与护佑，追袭封路时先斜向撤离，再用爆发反打。"
		_:
			return "进场前留技能处理冲锋蓄力，治疗或护佑留到第一次正面换血后再吃。"

func get_wave_composition_preview_text(enemy_count: int) -> String:
	if enemy_count <= 0 or is_boss_wave() or is_pact_wave_active():
		return ""
	var adaptive_counts := get_adaptive_enemy_mix_counts(enemy_count)
	var ranged_count := int(adaptive_counts.get("ranged", 0))
	var skirmisher_count := int(adaptive_counts.get("skirmisher", 0))
	var bomber_count := int(adaptive_counts.get("bomber", 0))
	var melee_count: int = maxi(enemy_count - ranged_count - skirmisher_count - bomber_count, 0)
	var parts: Array[String] = []
	if melee_count > 0:
		parts.append("近战×%d" % melee_count)
	if ranged_count > 0:
		parts.append("远程×%d" % ranged_count)
	if skirmisher_count > 0:
		parts.append("突进×%d" % skirmisher_count)
	if bomber_count > 0:
		parts.append("爆裂×%d" % bomber_count)
	if parts.is_empty():
		return ""
	return "敌群预览：" + " / ".join(parts)

func get_boss_support_preview_text(support_count: int) -> String:
	if support_count <= 0:
		return ""
	var role_counts := {
		"melee": 0,
		"ranged": 0,
		"skirmisher": 0,
		"bomber": 0
	}
	for index in range(support_count):
		var support_role := get_boss_support_role(index)
		role_counts[support_role] = int(role_counts.get(support_role, 0)) + 1
	var parts: Array[String] = []
	for role_id in ["melee", "ranged", "skirmisher", "bomber"]:
		var count := int(role_counts.get(role_id, 0))
		if count <= 0:
			continue
		parts.append("%s×%d" % [get_enemy_role_display_name(role_id), count])
	if parts.is_empty():
		return ""
	return "支援构成：" + " / ".join(parts)

func get_elite_count_for_wave() -> int:
	if current_wave < 3:
		return 0
	if current_wave == 4 and not is_pact_wave_active():
		return 0
	if current_wave < 6:
		return 1 + pact_bonus_elites if is_pact_wave_active() else 1
	var elite_count: int = mini(1 + int(current_wave / 4), 3)
	if is_pact_wave_active():
		elite_count += pact_bonus_elites
	return elite_count

func is_pact_wave_active() -> bool:
	return pact_empowered_wave == current_wave

func clear_pact_wave_effects() -> void:
	pact_empowered_wave = -1
	pact_bonus_elites = 0
	pact_bonus_enemies = 0
	pact_essence_bonus_percent = 0.0
	pact_enemy_focus = ""

func get_wave_start_hint_text(elite_count: int, enemy_count: int = -1) -> String:
	if is_boss_wave():
		var boss_role := get_boss_role_for_wave()
		var support_count: int = clampi(current_wave - 3, 2, 4)
		if is_compact_hud_hint_layout():
			return get_compact_boss_wave_start_hint_text(boss_role, support_count)
		var boss_lines := [
			get_boss_wave_banner_text(boss_role),
			get_boss_prep_carryover_text(boss_role),
			get_boss_intro_brief_text(boss_role),
			get_boss_skill_timing_text(boss_role),
			get_boss_reward_preview_text(boss_role)
		]
		var support_preview := get_boss_support_preview_text(support_count)
		if not support_preview.is_empty():
			boss_lines.append(support_preview)
		var support_director_note := get_boss_support_director_note(support_count)
		if not support_director_note.is_empty():
			boss_lines.append(support_director_note)
		return "\n".join(boss_lines)
	if is_pact_wave_active():
		return "%s\n%s\n%s" % [
			get_pact_wave_banner_text(),
			get_pact_wave_threat_text(),
			get_pact_wave_reward_text()
		]
	var reactive_note := get_reactive_wave_director_note()
	var resolved_enemy_count := enemy_count if enemy_count > 0 else current_wave + 2 + get_reactive_wave_spawn_bonus()
	var composition_preview := get_wave_composition_preview_text(resolved_enemy_count)
	var director_summary := get_wave_spawn_director_summary()
	var relic_entry_text := get_recent_relic_wave_entry_text()
	if current_wave >= 2 and current_wave <= 4 and is_compact_hud_hint_layout():
		return get_compact_early_wave_start_hint_text(resolved_enemy_count)
	if elite_count > 0:
		var elite_text := "第 %d 波精英来袭\n本波出现 %d 个精英目标\n优先处理高压单位，争取更高掉落" % [current_wave, elite_count]
		if not relic_entry_text.is_empty():
			elite_text += "\n" + relic_entry_text
		if not composition_preview.is_empty():
			elite_text += "\n" + composition_preview
		elite_text += "\n" + get_elite_wave_priority_text()
		if not director_summary.is_empty():
			elite_text += "\n" + director_summary
		return elite_text + ("\n" + reactive_note if not reactive_note.is_empty() else "")
	if current_wave >= 6:
		var late_wave_text := "第 %d 波危险升级\n爆裂信徒已混入敌群\n注意拉开距离并避开自爆波纹" % current_wave
		if not relic_entry_text.is_empty():
			late_wave_text += "\n" + relic_entry_text
		if not composition_preview.is_empty():
			late_wave_text += "\n" + composition_preview
		if not director_summary.is_empty():
			late_wave_text += "\n" + director_summary
		return late_wave_text + ("\n" + reactive_note if not reactive_note.is_empty() else "")
	if current_wave >= 4:
		var mid_wave_text := "第 %d 波节奏加快\n突进怪开始切入后排\n注意预留走位和技能反打" % current_wave
		if not composition_preview.is_empty():
			mid_wave_text += "\n" + composition_preview
		var primary_threat_text := get_wave_primary_threat_text()
		if not primary_threat_text.is_empty():
			mid_wave_text += "\n" + primary_threat_text
		if current_wave == 4:
			mid_wave_text += "\n入场节奏：先清前排，看到突进蓄力闪光再侧移或交技能反打。"
			mid_wave_text += "\n" + get_wave_four_boss_prep_hint_text()
		if not director_summary.is_empty():
			mid_wave_text += "\n" + director_summary
		return mid_wave_text + ("\n" + reactive_note if not reactive_note.is_empty() else "")
	if current_wave >= 2:
		var early_wave_text := "第 %d 波出现远程敌人\n优先集火高威胁目标\n保持横向走位压低弹幕风险" % current_wave
		if not composition_preview.is_empty():
			early_wave_text += "\n" + composition_preview
		var beginner_read_text := get_beginner_wave_read_text(resolved_enemy_count)
		if not beginner_read_text.is_empty():
			early_wave_text += "\n" + beginner_read_text
		var primary_threat_text := get_wave_primary_threat_text()
		if not primary_threat_text.is_empty():
			early_wave_text += "\n" + primary_threat_text
		early_wave_text += "\n入场节奏：先处理前排，再接远程火力线。"
		if not director_summary.is_empty():
			early_wave_text += "\n" + director_summary
		return early_wave_text + ("\n" + reactive_note if not reactive_note.is_empty() else "")
	return get_first_wave_guidance_text()

func get_wave_four_boss_prep_hint_text() -> String:
	var boss_role := get_boss_role_for_wave_number(5)
	return "Boss 预告：第 5 波 %s\n本波目标：练突进读法，同时为 Boss 前最后一次强化攒资源。\n补强优先：%s；资源预案：%s" % [
		RunState.get_boss_display_name(boss_role),
		get_boss_prep_priority_text(boss_role),
		get_boss_prep_resource_plan_text(boss_role)
	]

func is_compact_hud_hint_layout() -> bool:
	var viewport_size := get_viewport_rect().size
	return viewport_size.x < 900.0 or viewport_size.y <= 720.0 or touch_controls_visible_enabled

func make_compact_hud_status_line(lines: Array[String], limit: int = 58) -> String:
	var cleaned_lines: Array[String] = []
	for line in lines:
		var clean_line := String(line).strip_edges().replace("\n", " ")
		if clean_line.is_empty():
			continue
		cleaned_lines.append(clean_line)
	return ellipsize_summary_line(" · ".join(cleaned_lines), limit)

func get_compact_early_wave_start_hint_text(enemy_count: int) -> String:
	var lines: Array[String] = ["W%d 入场" % current_wave]
	var primary_threat_text := get_wave_primary_threat_text(true)
	if not primary_threat_text.is_empty():
		lines.append(primary_threat_text)
	var compact_read := get_compact_wave_read_text(enemy_count)
	if not compact_read.is_empty():
		lines.append(compact_read)
	if current_wave == 4:
		lines.append("Boss 前：留技能，补机动/爆发。")
	return make_compact_hud_status_line(lines)

func get_compact_boss_wave_start_hint_text(boss_role: String, support_count: int) -> String:
	var lines: Array[String] = [
		get_boss_wave_banner_text(boss_role),
		get_boss_prep_carryover_text(boss_role),
		get_boss_compact_entry_read_text(boss_role)
	]
	var support_preview := get_boss_support_preview_text(support_count)
	if not support_preview.is_empty():
		lines.append(support_preview.replace("支援构成：", "补援："))
	lines.append(get_boss_compact_goal_text(boss_role))
	return make_compact_hud_status_line(lines, 64)

func get_boss_compact_entry_read_text(boss_role: String) -> String:
	if boss_role == "storm_oracle":
		return "读法：横移穿星矢，环阵预警先绕圈。"
	if boss_role == "rift_tyrant":
		return "读法：斜向拉开，十字裂界后再反打。"
	if current_wave == 5:
		return "读法：横移躲冲锋，弹幕后贴近反打。"
	return "读法：先躲冲锋与环弹，再找输出窗口。"

func get_boss_compact_goal_text(boss_role: String) -> String:
	var reward_family := get_boss_reward_family_label(boss_role)
	return "目标：留技能处理预警，击破后选%s遗物定主轴。" % reward_family

func get_elite_wave_priority_text() -> String:
	if current_wave <= 3:
		return "精英读法：先清杂兵腾出走位，再集火发光精英；击败后必掉精华，并可能追加技能、狂热或治疗补给。"
	if current_wave <= 5:
		var build_check_text := get_early_build_check_text()
		var base_text := "精英读法：先拆远程和突进压力，再围绕精英绕圈输出；精英掉落能补下一轮强化节奏。"
		return "%s\n%s" % [base_text, build_check_text] if not build_check_text.is_empty() else base_text
	return "精英读法：把精英当作本波最高优先级目标，先清干扰单位，再用技能窗口集中击破。"

func get_early_build_check_text() -> String:
	if current_wave != 5 or run_selected_upgrades.is_empty():
		return ""
	var names: Array[String] = []
	var start_index: int = max(run_selected_upgrades.size() - 2, 0)
	for index in range(start_index, run_selected_upgrades.size()):
		var upgrade_id := run_selected_upgrades[index]
		if not UPGRADE_POOL.has(upgrade_id):
			continue
		names.append(str(UPGRADE_POOL[upgrade_id].get("title", upgrade_id)))
	if names.is_empty():
		return ""
	return "构筑检定：用%s验证你的前两轮强化是否能处理精英压力。" % " / ".join(names)

func get_recent_relic_wave_entry_text() -> String:
	var recent_relic_id := get_recent_boss_reward_relic_id()
	if recent_relic_id.is_empty() or current_wave < 6 or pending_boss_reward:
		return ""
	var lines: Array[String] = []
	lines.append("遗物生效：%s。%s" % [
		RunState.get_relic_display_name(recent_relic_id),
		get_boss_reward_next_plan_text(recent_relic_id).replace("下一阶段：", "")
	])
	lines.append(get_boss_reward_next_wave_execution_text(recent_relic_id))
	var priority_text := get_relic_followup_priority_text(recent_relic_id)
	if not priority_text.is_empty():
		lines.append(priority_text)
	return "\n".join(lines)

func get_relic_followup_priority_text(relic_id: String) -> String:
	match relic_id:
		"phoenix_feather":
			return "强化优先：生命/回复/移速，先保证复苏后能拉回安全血线。"
		"titan_core":
			return "强化优先：子弹伤害/射速/回复，把高生命转成正面压制。"
		"tempo_reactor":
			return "强化优先：射速/技能急速/移速，继续放大机动循环。"
		"echo_prism":
			return "强化优先：技能急速/技能威力/技能进化，让每次施法都变成清场窗口。"
		"mirror_sigil":
			return "强化优先：技能急速/爆发伤害/机动，用无伤窗口重置站位后反打。"
		"rift_heart":
			return "强化优先：射速/多重射击/子弹伤害，更快触发裂隙散射。"
		_:
			return ""

func get_first_wave_guidance_text() -> String:
	if is_compact_hud_hint_layout():
		return get_compact_first_wave_guidance_text()
	var archetype_name := get_run_archetype_summary_text()
	var skill_name := "主动技能"
	if player != null and is_instance_valid(player) and player.has_method("get_active_skill_name"):
		skill_name = str(player.get_active_skill_name())
	var lines: Array[String] = []
	lines.append("第 1 波试炼开始")
	var preparation_text := get_first_wave_preparation_plan_text()
	if not preparation_text.is_empty():
		lines.append(preparation_text)
	var blessing_text := get_first_wave_blessing_summary_text()
	if not blessing_text.is_empty():
		lines.append(blessing_text)
	var relic_validation_text := get_first_wave_relic_validation_text()
	if not relic_validation_text.is_empty():
		lines.append(relic_validation_text)
	var touch_entry_hint := get_touch_entry_hint_text()
	if not touch_entry_hint.is_empty():
		lines.append(touch_entry_hint)
	lines.append("%s：边移动边按住攻击，保留%s处理贴脸敌群。" % [archetype_name, skill_name])
	lines.append(get_first_wave_archetype_tip_text())
	lines.append(get_beginner_wave_read_text(current_wave + 2 + get_reactive_wave_spawn_bonus()))
	lines.append("目标：清完敌群后选择第一项强化，优先补当前短板。")
	return "\n".join(lines)

func get_compact_first_wave_guidance_text() -> String:
	var skill_name := "技能"
	if player != null and is_instance_valid(player) and player.has_method("get_active_skill_name"):
		skill_name = str(player.get_active_skill_name())
	var route_text := get_first_wave_compact_route_text()
	var read_text := get_compact_wave_read_text(current_wave + 2 + get_reactive_wave_spawn_bonus())
	var line_one := "W1 开始"
	if not route_text.is_empty():
		line_one += " · " + route_text
	var line_two := "左摇杆移动，右侧按住普攻；%s解围。%s" % [skill_name, read_text]
	return make_compact_hud_status_line([line_one, line_two], 64)

func get_first_wave_compact_route_text() -> String:
	var archetype_id := get_run_archetype_id()
	var contract_id := RunState.get_preparation_contract_id(archetype_id)
	if contract_id.is_empty():
		return "清怪后选强化"
	return "%s路线" % RunState.get_contract_display_name(contract_id)

func get_first_wave_relic_validation_text() -> String:
	var validation_summary := RunState.get_recent_run_relic_validation_summary_text()
	if validation_summary.is_empty():
		return ""
	return validation_summary.replace("遗物验证：", "本局遗物验证：")

func get_first_wave_preparation_plan_text() -> String:
	var archetype_id := get_run_archetype_id()
	var contract_id := RunState.get_preparation_contract_id(archetype_id)
	if contract_id.is_empty():
		return ""
	var contract_name := RunState.get_contract_display_name(contract_id)
	var contract_focus := RunState.get_contract_preparation_brief_text(contract_id, archetype_id).replace("重点：", "")
	if contract_focus.is_empty():
		return "本局路线预案：优先找%s，建立契约牵引。" % contract_name
	return "本局路线预案：优先找%s，%s。" % [contract_name, contract_focus]

func get_first_wave_blessing_summary_text() -> String:
	var blessing_text := get_starting_meta_blessing_notice_text()
	if blessing_text.is_empty():
		return "营地祝福：暂无永久加成；本局先带回精华解锁成长。"
	return blessing_text.replace("营地祝福生效：", "营地祝福：")

func get_beginner_wave_read_text(enemy_count: int) -> String:
	if current_wave > 3:
		return ""
	var adaptive_counts := get_adaptive_enemy_mix_counts(enemy_count)
	var ranged_count := int(adaptive_counts.get("ranged", 0))
	var skirmisher_count := int(adaptive_counts.get("skirmisher", 0))
	var bomber_count := int(adaptive_counts.get("bomber", 0))
	if bomber_count > 0:
		return "新手读法：看到爆裂单位先拉开红色爆点，再绕圈清剩余敌人。"
	if skirmisher_count > 0:
		return "新手读法：突进单位蓄力时不要直线后退，横向侧移后用技能反打。"
	if ranged_count > 0:
		return "新手读法：先横向移动拆远程火力线，再回头清近战前排。"
	return "新手读法：保持绕圈，把近战拉成一条线，按住攻击边退边清。"

func get_compact_wave_read_text(enemy_count: int) -> String:
	var adaptive_counts := get_adaptive_enemy_mix_counts(enemy_count)
	if int(adaptive_counts.get("bomber", 0)) > 0:
		return "读法：见红圈先外撤。"
	if int(adaptive_counts.get("skirmisher", 0)) > 0:
		return "读法：蓄力时侧移反打。"
	if int(adaptive_counts.get("ranged", 0)) > 0:
		return "读法：横移拆火力线。"
	return "读法：绕圈拉线，边退边清。"

func get_wave_primary_threat_text(compact: bool = false) -> String:
	if current_wave < 2 or current_wave > 4:
		return ""
	match get_wave_spawn_primary_threat_role():
		"ranged":
			if compact:
				return "首要威胁：远程线"
			return "本波首要威胁：远程火力线，先拆弹幕再清前排。"
		"skirmisher":
			if compact:
				return "首要威胁：突进"
			return "本波首要威胁：突进切后排，先留侧移窗口和反打技能。"
		"bomber":
			if compact:
				return "首要威胁：爆裂圈"
			return "本波首要威胁：爆裂红圈，先拉开再回头清怪。"
		_:
			return ""

func get_wave_spawn_primary_threat_role() -> String:
	var adaptive_counts := get_adaptive_enemy_mix_counts(current_wave + 2 + get_reactive_wave_spawn_bonus())
	var role_priority := ["skirmisher", "bomber", "ranged", "melee"]
	for role_id in role_priority:
		if int(adaptive_counts.get(role_id, 0)) > 0:
			return role_id
	return ""

func get_first_wave_archetype_tip_text() -> String:
	match get_run_archetype_id():
		"warden":
			return "守望者提示：被包围时再交震地冲击，用命中回复把血线拉回来。"
		"ranger":
			return "游侠提示：保持横向移动，用齐射清正面密集敌群。"
		"arcanist":
			return "奥术师提示：等敌群贴近后开星环，能把第一波清得更干净。"
		"tempest":
			return "风暴使提示：把雷印留给高威胁目标，靠移速拉开弹幕线。"
		_:
			return "提示：先稳住走位，再把技能交给最危险的一拍。"

func get_wave_spawn_director_summary() -> String:
	if current_wave < 3 or is_pact_wave_active():
		return ""
	var focus_role := get_reactive_wave_focus_role()
	match focus_role:
		"ranged":
			return "入场节奏：先远程火力线，随后前排包夹。"
		"skirmisher":
			return "入场节奏：先前排牵制，随后突进切后排。"
		"bomber":
			return "入场节奏：先常规敌群占场，随后爆裂单位压缩走位。"
		"melee":
			return "入场节奏：先厚前排推进，后排威胁随后补入。"
		_:
			return ""

func build_boss_support_spawn_plan(support_count: int) -> Array[Dictionary]:
	var plan: Array[Dictionary] = []
	for index in range(support_count):
		plan.append({
			"role": get_boss_support_role(index),
			"elite": index == support_count - 1
		})
	return plan

func get_projected_boss_support_batch_size(support_count: int) -> int:
	if support_count >= 4:
		return 2
	return 1

func get_boss_support_spawn_interval() -> float:
	var delay := 1.15
	if current_wave >= 15:
		delay = 0.85
	elif current_wave >= 10:
		delay = 0.95
	var boss_role := get_boss_role_for_wave()
	if boss_role == "storm_oracle" or boss_role == "rift_tyrant":
		delay -= 0.05
	return clamp(delay, 0.7, 1.2)

func get_boss_support_director_note(support_count: int) -> String:
	if support_count <= 0:
		return ""
	var support_roles: Array[String] = []
	for index in range(support_count):
		support_roles.append(get_boss_support_role(index))
	var first_batch_size: int = mini(get_projected_boss_support_batch_size(support_count), support_roles.size())
	var first_batch_roles: Array[String] = []
	var reserve_roles: Array[String] = []
	for index in range(support_roles.size()):
		if index < first_batch_size:
			first_batch_roles.append(support_roles[index])
		else:
			reserve_roles.append(support_roles[index])
	if reserve_roles.is_empty():
		return "支援节奏：%s同步入场。" % get_role_batch_summary_text(first_batch_roles)
	return "支援节奏：先%s，后续补入%s。" % [
		get_role_batch_summary_text(first_batch_roles),
		get_role_batch_summary_text(reserve_roles)
	]

func get_boss_support_followup_warning_text(incoming_roles: Array[String], has_elite: bool = false) -> String:
	var lines: Array[String] = []
	var elite_prefix := "精英补援入场" if has_elite else "第二批补援入场"
	lines.append("%s：%s。" % [elite_prefix, get_role_batch_summary_text(incoming_roles)])
	if has_elite:
		lines.append("高威胁标记：先集火发光精英，避免它和 Boss 预警叠压。")
	if not incoming_roles.is_empty():
		lines.append(get_enemy_role_read_text(incoming_roles[0]))
	var resource_note := get_threat_resource_timing_note("boss_support")
	if not resource_note.is_empty():
		lines.append("资源预案：" + resource_note)
	else:
		lines.append("资源预案：先拆补援，再把技能留给 Boss 下一次预警。")
	return "\n".join(lines)

func get_role_batch_summary_text(role_ids: Array[String]) -> String:
	if role_ids.is_empty():
		return ""
	var role_counts := {
		"melee": 0,
		"ranged": 0,
		"skirmisher": 0,
		"bomber": 0
	}
	for role_id in role_ids:
		role_counts[role_id] = int(role_counts.get(role_id, 0)) + 1
	var parts: Array[String] = []
	for role_id in ["melee", "ranged", "skirmisher", "bomber"]:
		var count := int(role_counts.get(role_id, 0))
		if count <= 0:
			continue
		parts.append("%s×%d" % [get_enemy_role_display_name(role_id), count])
	return "、".join(parts)

func is_boss_wave() -> bool:
	return current_wave > 0 and current_wave % 5 == 0

func spawn_boss_wave(points: Array) -> void:
	var center_point: Marker2D = points[0]
	var boss = ENEMY_SCENE.instantiate()
	boss.global_position = center_point.global_position
	recent_boss_warning_text = ""
	clear_threat_preview_override()
	var boss_role := get_boss_role_for_wave()
	add_child(boss)
	if boss.has_signal("boss_status_changed"):
		boss.boss_status_changed.connect(_on_boss_status_changed)
	if boss.has_signal("boss_defeated"):
		boss.boss_defeated.connect(_on_boss_defeated)
	if boss.has_method("setup_for_wave"):
		boss.setup_for_wave(current_wave, false, true, boss_role)
	active_boss = boss
	show_boss_ui()

	var support_count: int = clampi(current_wave - 3, 2, 4)
	var support_plan := build_boss_support_spawn_plan(support_count)
	if not support_plan.is_empty():
		queue_spawn_plan(support_plan, SPAWN_CONTEXT_BOSS_SUPPORT, 1)
		spawn_next_wave_batch(points)
	safe_set_text(hint_label, get_wave_start_hint_text(0))
	update_threat_preview()

func show_boss_warning(message: String) -> void:
	safe_set_text(hint_label, message)
	recent_boss_warning_text = message
	set_threat_preview_override(message, "Boss 预警", 2.5)
	update_threat_preview()

func show_boss_ui() -> void:
	boss_panel.visible = true
	safe_set_text(boss_name_label, get_active_boss_name())
	safe_set_text(boss_phase_label, "一阶段")
	if boss_phase_label != null and is_instance_valid(boss_phase_label):
		boss_phase_label.add_theme_color_override("font_color", Color(1.0, 0.878431, 0.615686, 1.0))
	boss_health_bar.max_value = max(1, get_active_boss_max_health())
	boss_health_bar.value = boss_health_bar.max_value
	last_boss_phase_text = "一阶段"

func hide_boss_ui() -> void:
	active_boss = null
	boss_panel.visible = false
	last_boss_phase_text = ""

func _on_boss_status_changed(current_health: int, max_health: int, phase_text: String) -> void:
	boss_panel.visible = true
	safe_set_text(boss_name_label, get_active_boss_name())
	boss_health_bar.max_value = max_health
	boss_health_bar.value = current_health
	if phase_text != last_boss_phase_text:
		handle_boss_phase_transition(phase_text)
	safe_set_text(boss_phase_label, phase_text)
	last_boss_phase_text = phase_text

func handle_boss_phase_transition(phase_text: String) -> void:
	if phase_text == "二阶段":
		if boss_phase_label != null and is_instance_valid(boss_phase_label):
			boss_phase_label.add_theme_color_override("font_color", Color(1.0, 0.615686, 0.458824, 1.0))
		var transition_hint := get_boss_phase_transition_hint(get_boss_role_for_wave())
		var transition_resource_note := get_threat_resource_timing_note("boss_phase")
		if not transition_resource_note.is_empty():
			transition_hint += "\n资源预案：" + transition_resource_note
		safe_set_text(hint_label, transition_hint)
		set_threat_preview_override(transition_hint, "Boss 转阶段", 4.0)
		update_threat_preview()
		show_threat_resource_timing_cue("boss_phase")
		if player != null and is_instance_valid(player) and player.has_method("show_status_text"):
			player.show_status_text("%s·二阶段" % get_active_boss_name(), Color(1.0, 0.721569, 0.482353, 1.0))
		return
	if boss_phase_label != null and is_instance_valid(boss_phase_label):
		boss_phase_label.add_theme_color_override("font_color", Color(1.0, 0.878431, 0.615686, 1.0))

func _on_boss_defeated() -> void:
	if not defeated_boss_waves.has(current_wave):
		defeated_boss_waves.append(current_wave)
	check_boss_unlocks()
	hide_boss_ui()
	clear_pending_wave_spawns()
	clear_non_boss_enemies()
	is_waiting_for_next_wave = true
	wave_timer.stop()
	wave_timer_mode = WAVE_TIMER_MODE_IDLE
	pending_boss_reward = true
	pending_boss_reward_role = get_boss_role_for_wave()
	clear_threat_preview_override()
	update_threat_preview()
	var reward_preview := get_boss_reward_preview_text(pending_boss_reward_role)
	var reward_transition := get_boss_reward_transition_text(pending_boss_reward_role)
	if latest_unlock_message.is_empty():
		if run_record_messages.is_empty():
			safe_set_text(hint_label, "Boss 已击破\n%s\n%s\n准备选择遗物" % [reward_preview, reward_transition])
		else:
			safe_set_text(hint_label, "%s\nBoss 已击破\n%s\n%s\n准备选择遗物" % [run_record_messages[run_record_messages.size() - 1], reward_preview, reward_transition])
	else:
		safe_set_text(hint_label, "%s\nBoss 已击破\n%s\n%s\n准备选择遗物" % [latest_unlock_message, reward_preview, reward_transition])
	call_deferred("show_upgrade_panel")

func clear_non_boss_enemies() -> void:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy == null or not is_instance_valid(enemy):
			continue
		if bool(enemy.get("is_boss")):
			continue
		enemy.queue_free()

func check_boss_unlocks() -> void:
	var boss_role := get_boss_role_for_wave()
	if RunState.register_boss_defeat(boss_role):
		push_run_record_message("Boss：首次击败 %s" % RunState.get_boss_display_name(boss_role))
	if boss_role == "storm_oracle" and RunState.unlock_archetype("tempest"):
		latest_unlock_message = "解锁：新职业 风暴使"
		push_run_record_message(latest_unlock_message)
		safe_set_text(hint_label, latest_unlock_message)
	if boss_role == "storm_oracle" and RunState.unlock_storm_mastery():
		push_run_record_message("解锁：风暴预案")
		if latest_unlock_message.is_empty():
			latest_unlock_message = "解锁：风暴预案"
			safe_set_text(hint_label, latest_unlock_message)
	if boss_role == "rift_tyrant" and RunState.unlock_rift_attunement():
		push_run_record_message("解锁：裂隙观测")
		if latest_unlock_message.is_empty():
			latest_unlock_message = "解锁：裂隙观测"
			safe_set_text(hint_label, latest_unlock_message)

func register_relic_discovery(relic_id: String) -> bool:
	if RunState.discover_relic(relic_id):
		push_run_record_message("图鉴：首次发现 %s" % RunState.get_relic_display_name(relic_id))
		if player != null and is_instance_valid(player) and player.has_method("show_status_text"):
			player.show_status_text("图鉴解锁", Color(1.0, 0.866667, 0.564706, 1.0))
		return true
	return false

func push_run_record_message(message: String) -> void:
	if message.is_empty() or run_record_messages.has(message):
		return
	run_record_messages.append(message)

func get_boss_role_for_wave() -> String:
	if current_wave >= 15 and current_wave % 15 == 0:
		return "rift_tyrant"
	if current_wave >= 10 and current_wave % 10 == 0:
		return "storm_oracle"
	return "juggernaut"

func get_boss_role_for_wave_number(wave_number: int) -> String:
	if wave_number >= 15 and wave_number % 15 == 0:
		return "rift_tyrant"
	if wave_number >= 10 and wave_number % 10 == 0:
		return "storm_oracle"
	return "juggernaut"

func get_boss_support_role(index: int) -> String:
	var adaptive_focus := get_reactive_wave_focus_role()
	if index == 0 and not adaptive_focus.is_empty() and pact_reward_bias.is_empty():
		return adaptive_focus
	if pact_reward_bias == "storm_oracle":
		return "ranged" if index % 2 == 0 else "bomber"
	if pact_reward_bias == "rift_tyrant":
		return "skirmisher" if index % 2 == 0 else "bomber"
	var boss_role := get_boss_role_for_wave()
	if boss_role == "storm_oracle":
		if index == 0:
			return "ranged"
		if index % 2 == 0:
			return "bomber"
		return "skirmisher"
	if boss_role == "rift_tyrant":
		if index == 0:
			return "bomber"
		if index % 2 == 0:
			return "skirmisher"
		return "ranged"
	return "ranged" if index == 0 else "melee"

func get_boss_intro_hint(boss_role: String) -> String:
	if boss_role == "storm_oracle":
		return "Boss 波次来袭，风暴先知会维持距离并布下星矢弹幕"
	if boss_role == "rift_tyrant":
		return "Boss 波次来袭，裂隙君王会追袭并撕开十字裂界，注意预留走位"
	return "Boss 波次来袭，优先躲避冲锋并争夺高额掉落"

func get_boss_wave_banner_text(boss_role: String) -> String:
	return "第 %d 波 Boss：%s" % [current_wave, RunState.get_boss_display_name(boss_role)]

func get_boss_prep_carryover_text(boss_role: String) -> String:
	if current_wave != 5:
		return ""
	return "承接第 4 波预案：先验证%s；资源按预案保留到第一次预警或补援叠压。" % get_boss_prep_priority_text(boss_role)

func get_boss_intro_brief_text(boss_role: String) -> String:
	if boss_role == "storm_oracle":
		return "远程弹幕与爆破增援会持续压制中场。"
	if boss_role == "rift_tyrant":
		return "高机动追袭配合裂界切割，注意保留撤离路线。"
	return "冲锋 Boss 配合前场增援，优先稳住正面换血。"

func get_boss_skill_timing_text(boss_role: String) -> String:
	if boss_role == "storm_oracle":
		return "技能时机：看到扇形星矢或环阵预警再交技能，先横移穿线，不要开场空放。"
	if boss_role == "rift_tyrant":
		return "技能时机：保留给追袭封路或十字裂界，先斜向拉开，再用技能清出撤离线。"
	if current_wave == 5:
		return "首个 Boss 检定：技能留给冲锋蓄力或被前排包夹时，躲过冲锋后立刻反打。"
	return "技能时机：保留给冲锋蓄力、环形弹幕或补援叠压时，先稳血线再输出。"

func get_boss_reward_family_label(boss_role: String) -> String:
	match boss_role:
		"storm_oracle":
			return "风暴"
		"rift_tyrant":
			return "裂隙"
		_:
			return "巨像"

func get_boss_reward_preview_text(boss_role: String) -> String:
	var reward_family := get_boss_reward_family_label(boss_role)
	var base_text := ""
	if pact_reward_bias.is_empty():
		base_text = "奖励预告：可选%s遗物。" % reward_family
	elif pact_reward_bias == boss_role:
		base_text = "奖励预告：可选%s遗物，当前路线已同调。" % reward_family
	else:
		base_text = "奖励预告：可选%s遗物，当前路线额外牵引%s系。" % [reward_family, get_pact_reward_bias_label()]
	var round_guidance := get_boss_reward_round_guidance_text(boss_role)
	if not round_guidance.is_empty():
		base_text += "\n" + round_guidance
	return base_text

func get_boss_reward_transition_text(boss_role: String) -> String:
	var family := get_boss_reward_family_label(boss_role)
	return "战利品读法：%s遗物会定下一阶段主轴，优先选能放大当前打法或补刚才 Boss 暴露短板的那件。" % family

func get_boss_phase_transition_hint(boss_role: String) -> String:
	var response_text := get_boss_phase_response_text(boss_role)
	if boss_role == "storm_oracle":
		return "Boss 进入二阶段\n风暴先知开始更频繁地铺设星潮环阵\n%s" % response_text
	if boss_role == "rift_tyrant":
		return "Boss 进入二阶段\n裂隙君王会连续撕开多重裂界\n%s" % response_text
	return "Boss 进入二阶段\n冲锋与环形弹幕开始交替施压\n%s" % response_text

func get_boss_phase_response_text(boss_role: String) -> String:
	if boss_role == "storm_oracle":
		return "应对：横向穿过星矢缺口，环阵预警时绕圈；补援入场先拆远程或爆裂。"
	if boss_role == "rift_tyrant":
		return "应对：斜向撤出十字裂界，追袭后反打；补援压场时用技能清出撤离线。"
	if current_wave == 5:
		return "应对：先横移躲冲锋，环形弹幕后贴近反打；补援叠压时先清杂。"
	return "应对：先稳血线并横移躲冲锋，环形弹幕后反打；补援叠压时优先清场。"

func get_pact_wave_banner_text() -> String:
	return "契约试炼：%s" % get_pact_display_name()

func get_pact_wave_threat_text() -> String:
	match pact_enemy_focus:
		"storm":
			return "远程、爆破与精英增援更密集，场地压力更高。"
		"rift":
			return "裂隙突袭与高机动敌群更活跃，注意拉开身位。"
		_:
			return "近战与精英增援更凶险，正面换血压力显著提升。"

func get_pact_wave_reward_text() -> String:
	return "回报预告：本波精华收益 +%d%%，并继续牵引%s遗物。" % [
		int(round(pact_essence_bonus_percent * 100.0)),
		get_pact_reward_bias_label()
	]

func get_pact_reward_gain_hint() -> String:
	match pact_enemy_focus:
		"storm":
			return "风暴契约回报生效：本次精华获得额外增幅"
		"rift":
			return "裂隙契约回报生效：本次精华获得额外增幅"
		_:
			return "血誓契约回报生效：本次精华获得额外增幅"

func get_pact_wave_clear_feedback_text() -> String:
	return "契约试炼已清空：%s\n回报兑现：本波精华收益 +%d%%，%s遗物牵引持续生效。\n下一步选择强化，把风险收益转成构筑成长。" % [
		get_pact_display_name(),
		int(round(pact_essence_bonus_percent * 100.0)),
		get_pact_reward_bias_label()
	]

func get_relic_family_label(relic_id: String) -> String:
	return str(RELIC_FAMILY_LABELS.get(relic_id, "遗物"))

func get_relic_badge_text(relic_id: String) -> String:
	return "【%s】" % get_relic_family_label(relic_id)

func is_relic_discovered(relic_id: String) -> bool:
	return RunState.discovered_relics.has(relic_id)

func get_relic_archive_badge(relic_id: String) -> String:
	return "[已收录]" if is_relic_discovered(relic_id) else "[新发现]"

func get_relic_archive_status_text(relic_id: String) -> String:
	return "图鉴：已收录" if is_relic_discovered(relic_id) else "图鉴：新发现后录入"

func get_relic_family_summary_text(relic_id: String) -> String:
	match relic_id:
		"phoenix_feather":
			return "首个致命伤会被遗物复苏改写。"
		"titan_core":
			return "偏向高生命与正面压制构筑。"
		"tempo_reactor":
			return "偏向机动、射速与技能循环。"
		"echo_prism":
			return "偏向技能释放后的追加火力。"
		"mirror_sigil":
			return "偏向技能后无伤窗口与爆发追击。"
		"rift_heart":
			return "偏向持续普攻触发的裂隙散射。"
		_:
			return "可显著改变当前构筑节奏。"

func get_boss_reward_focus_text(relic_id: String) -> String:
	return str(get_boss_reward_recommendation_payload(relic_id).get("focus", ""))

func get_boss_reward_next_plan_text(relic_id: String, boss_role: String = "") -> String:
	var plan_text := ""
	match relic_id:
		"phoenix_feather":
			plan_text = "围绕复苏容错，下一阶段优先补生命、回复或机动，避免复活后再次被压死。"
		"titan_core":
			plan_text = "围绕高生命站场，下一阶段优先补子弹伤害、射速或回复，把正面换血转成压制。"
		"tempo_reactor":
			plan_text = "围绕机动循环，下一阶段优先补射速、技能急速或移速，拉开距离持续清场。"
		"echo_prism":
			plan_text = "围绕技能追加火力，下一阶段优先补技能急速、技能威力或技能进化。"
		"mirror_sigil":
			plan_text = "围绕技能后安全窗口，下一阶段优先补技能急速、爆发伤害或机动。"
		"rift_heart":
			plan_text = "围绕持续普攻触发，下一阶段优先补射速、多重射击或子弹伤害。"
		_:
			plan_text = "围绕新遗物节奏，下一阶段优先补能放大它的核心属性。"
	var boss_tip := ""
	match boss_role:
		"storm_oracle":
			boss_tip = "继续保留机动和清援能力，应对后续弹幕压场。"
		"rift_tyrant":
			boss_tip = "继续保留爆发和位移容错，应对后续追袭封路。"
		"juggernaut":
			boss_tip = "继续保留正面反打能力，应对后续冲锋换血。"
	if not boss_tip.is_empty():
		plan_text += " " + boss_tip
	return "下一阶段：" + plan_text

func get_boss_reward_next_wave_execution_text(relic_id: String, boss_role: String = "") -> String:
	var next_wave_text := "第 %d 波执行：" % current_wave
	match relic_id:
		"phoenix_feather":
			return next_wave_text + "先稳血线和走位，等复苏容错真正兑现后再贪输出。"
		"titan_core":
			return next_wave_text + "站住前场清杂，把强化优先投向伤害或射速。"
		"tempo_reactor":
			return next_wave_text + "拉开距离持续清场，优先补射速、急速或移速。"
		"echo_prism":
			return next_wave_text + "围绕主动技能开清场窗口，优先补技能循环。"
		"mirror_sigil":
			return next_wave_text + "用技能后的安全窗口重置站位，再接爆发反打。"
		"rift_heart":
			return next_wave_text + "保持普攻不断档，优先补射速、多重或子弹伤害。"
		_:
			return next_wave_text + "围绕新遗物补强核心属性，先验证清场节奏。"

func make_boss_reward_bonus_payload(parts: Array[String], detail: String = "", brief: String = "", source: String = "") -> Dictionary:
	return {
		"parts": parts,
		"detail": detail,
		"brief": brief,
		"source": source
	}

func get_boss_reward_bonus_payload(reward_id: String) -> Dictionary:
	var bonus_parts: Array[String] = []
	var diagnosis_tags := RunState.get_recent_run_diagnosis_tags()
	var pressure_role := RunState.get_recent_run_pressure_role()
	var last_damage_source_tag := RunState.get_recent_run_last_damage_source_tag()
	match reward_id:
		"phoenix_feather":
			if diagnosis_tags.has("survivability"):
				bonus_parts.append("附带护佑")
				return make_boss_reward_bonus_payload(bonus_parts, "容错补强：" + "，".join(bonus_parts), "收益+" + "，".join(bonus_parts), "diagnosis_survivability")
		"titan_core":
			if pressure_role == "melee" or last_damage_source_tag == "melee_contact" or last_damage_source_tag == "boss_contact":
				bonus_parts.append("额外生命")
				return make_boss_reward_bonus_payload(bonus_parts, "站场补强：" + "，".join(bonus_parts), "收益+" + "，".join(bonus_parts), "pressure_melee")
		"tempo_reactor":
			if last_damage_source_tag == "boss_projectile" or last_damage_source_tag == "ranged_projectile" or last_damage_source_tag == "bomber_blast" or last_damage_source_tag == "bomber_shrapnel" or last_damage_source_tag == "skirmisher_contact":
				bonus_parts.append("额外移速")
				return make_boss_reward_bonus_payload(bonus_parts, "机动补强：" + "，".join(bonus_parts), "收益+" + "，".join(bonus_parts), "damage_fireline")
		"echo_prism":
			if diagnosis_tags.has("damage_curve"):
				bonus_parts.append("额外技能威力")
				return make_boss_reward_bonus_payload(bonus_parts, "技能补强：" + "，".join(bonus_parts), "收益+" + "，".join(bonus_parts), "diagnosis_damage_curve")
		"mirror_sigil":
			if last_damage_source_tag == "boss_projectile" or last_damage_source_tag == "skirmisher_contact":
				bonus_parts.append("附带护佑")
				return make_boss_reward_bonus_payload(bonus_parts, "换位补强：" + "，".join(bonus_parts), "收益+" + "，".join(bonus_parts), "damage_boss_window")
		"rift_heart":
			if diagnosis_tags.has("damage_curve"):
				bonus_parts.append("额外子弹伤害")
				return make_boss_reward_bonus_payload(bonus_parts, "持续输出补强：" + "，".join(bonus_parts), "收益+" + "，".join(bonus_parts), "diagnosis_damage_curve")
	return make_boss_reward_bonus_payload([])

func get_boss_reward_bonus_source_id(reward_id: String) -> String:
	return str(get_boss_reward_bonus_payload(reward_id).get("source", ""))

func get_boss_reward_bonus_source_badge_text(reward_id: String) -> String:
	match get_boss_reward_bonus_source_id(reward_id):
		"diagnosis_survivability":
			return "来源：血线压力"
		"pressure_melee":
			return "来源：正面换血"
		"damage_fireline":
			return "来源：火力压制"
		"diagnosis_damage_curve":
			return "来源：输出曲线"
		"damage_boss_window":
			return "来源：Boss 压制"
		_:
			return ""

func get_boss_reward_bonus_parts(reward_id: String) -> Array[String]:
	var raw_parts = get_boss_reward_bonus_payload(reward_id).get("parts", [])
	var resolved_parts: Array[String] = []
	for part in raw_parts:
		resolved_parts.append(str(part))
	return resolved_parts

func get_boss_reward_bonus_text(reward_id: String) -> String:
	return str(get_boss_reward_bonus_payload(reward_id).get("detail", ""))

func get_boss_reward_bonus_brief_text(reward_id: String) -> String:
	return str(get_boss_reward_bonus_payload(reward_id).get("brief", ""))

func make_boss_reward_recommendation_payload(reason: String, brief: String, focus: String, source: String = "") -> Dictionary:
	return {
		"reason": reason,
		"brief": brief,
		"focus": focus,
		"source": source
	}

func get_boss_reward_recommendation_payload(reward_id: String, boss_role: String = "") -> Dictionary:
	var diagnosis_tags := RunState.get_recent_run_diagnosis_tags()
	var pressure_role := RunState.get_recent_run_pressure_role()
	var pressure_boss_id := RunState.get_recent_run_pressure_boss_id()
	var last_damage_source_tag := RunState.get_recent_run_last_damage_source_tag()
	var archetype_id: String = str(player.get_archetype_id()) if player != null and is_instance_valid(player) and player.has_method("get_archetype_id") else RunState.selected_archetype_id
	match reward_id:
		"phoenix_feather":
			if diagnosis_tags.has("survivability"):
				return make_boss_reward_recommendation_payload("上一局容错不足，这件能把首次致命伤改写成复苏，最适合先补硬保命。", "重点：先补硬保命", "补保命容错", "diagnosis_survivability")
			if last_damage_source_tag == "boss_projectile" or last_damage_source_tag == "boss_contact":
				return make_boss_reward_recommendation_payload("上一局倒在 Boss 收尾阶段，这件能给高压节点多一次失误缓冲。", "重点：给高压波多一次失误缓冲", "补 Boss 收尾", "damage_boss_finish")
			return make_boss_reward_recommendation_payload("适合先补一次硬保命，避免中后期被单次失误直接终结。", "重点：给高压波多一次失误缓冲", "补保命容错", "generic_survival")
		"titan_core":
			if pressure_role == "melee" or last_damage_source_tag == "melee_contact" or last_damage_source_tag == "boss_contact":
				return make_boss_reward_recommendation_payload("上一局主要崩在正面换血，这件同时补生命和普攻伤害，更适合扛住贴身压制。", "重点：先补站场和正面换血", "补站场换血", "pressure_melee")
			if diagnosis_tags.has("survivability"):
				return make_boss_reward_recommendation_payload("上一局血线压力偏大，这件能同时补站场与稳定输出。", "重点：补高生命正面压制", "补站场换血", "diagnosis_survivability")
			return make_boss_reward_recommendation_payload("适合把构筑往高生命、正面压制的方向推进。", "重点：补高生命正面压制", "补高生命压制", "generic_frontline")
		"tempo_reactor":
			if last_damage_source_tag == "boss_projectile" or last_damage_source_tag == "ranged_projectile" or last_damage_source_tag == "bomber_blast" or last_damage_source_tag == "bomber_shrapnel" or last_damage_source_tag == "skirmisher_contact":
				return make_boss_reward_recommendation_payload("上一局主要倒在弹幕或追压，这件会同时补移速、射速和技能循环，最适合先解走位压力。", "重点：先解走位压力", "补走位循环", "damage_fireline")
			if pressure_boss_id == "storm_oracle" or pressure_boss_id == "rift_tyrant":
				return make_boss_reward_recommendation_payload("上一局高压节点走位容错不够，这件能明显改善 Boss 波的拉扯与解场节奏。", "重点：补机动和循环节奏", "补 Boss 拉扯", "pressure_boss")
			return make_boss_reward_recommendation_payload("适合把构筑推向机动和循环更顺的节奏。", "重点：补机动和循环节奏", "补走位循环", "generic_mobility")
		"echo_prism":
			if diagnosis_tags.has("damage_curve"):
				return make_boss_reward_recommendation_payload("上一局中后期火力不足，这件能把主动技能转成额外清场火力，适合补技能输出曲线。", "重点：补技能输出曲线", "补技能火力", "diagnosis_damage_curve")
			if archetype_id == "arcanist" or archetype_id == "tempest":
				return make_boss_reward_recommendation_payload("当前职业很吃主动技能频率，这件更容易把技能窗口滚成持续输出。", "重点：放大技能清场", "补技能火力", "archetype_skill")
			return make_boss_reward_recommendation_payload("适合想用技能窗口扩大清场和爆发的构筑。", "重点：放大技能清场", "补技能火力", "generic_skill")
		"mirror_sigil":
			if last_damage_source_tag == "boss_projectile" or last_damage_source_tag == "skirmisher_contact":
				return make_boss_reward_recommendation_payload("上一局倒在突脸或 Boss 压制窗口，这件给技能后无伤和追击，更适合处理高压换位。", "重点：补换位和无伤窗口", "补 Boss 窗口", "damage_boss_window")
			if not str(RunState.recent_run_summary.get("boss_warning_text", "")).is_empty():
				return make_boss_reward_recommendation_payload("上一局 Boss 预警窗口处理吃力，这件能把技能释放直接转成安全输出窗口。", "重点：重置站位并接爆发", "补预警处理", "boss_warning")
			return make_boss_reward_recommendation_payload("适合需要短暂无伤来重置站位并补爆发的构筑。", "重点：重置站位并接爆发", "补换位爆发", "generic_reposition")
		"rift_heart":
			if diagnosis_tags.has("damage_curve"):
				return make_boss_reward_recommendation_payload("上一局持续输出偏弱，这件能把普攻节奏滚成稳定的额外散射伤害。", "重点：补持续输出", "补持续输出", "diagnosis_damage_curve")
			if archetype_id == "ranger" or archetype_id == "warden":
				return make_boss_reward_recommendation_payload("当前职业普攻占比更高，这件更容易稳定触发持续火力收益。", "重点：放大持续普攻收益", "补持续输出", "archetype_basic")
			return make_boss_reward_recommendation_payload("适合补持续普攻输出，强化清杂与站场压制。", "重点：补持续输出", "补持续输出", "generic_sustain")
		_:
			return make_boss_reward_recommendation_payload("适合稳定补强当前构筑。", "重点：稳定补强当前构筑", "", "generic")

func get_boss_reward_recommendation_source_id(reward_id: String, boss_role: String = "") -> String:
	return str(get_boss_reward_recommendation_payload(reward_id, boss_role).get("source", ""))

func get_boss_reward_recommendation_source_badge_text(reward_id: String, boss_role: String = "") -> String:
	match get_boss_reward_recommendation_source_id(reward_id, boss_role):
		"diagnosis_survivability":
			return "来源：血线压力"
		"damage_boss_finish":
			return "来源：Boss 收尾"
		"generic_survival":
			return "来源：通用回稳"
		"pressure_melee":
			return "来源：正面换血"
		"generic_frontline":
			return "来源：前排压制"
		"damage_fireline":
			return "来源：火力压制"
		"pressure_boss":
			return "来源：Boss 检定"
		"generic_mobility":
			return "来源：机动循环"
		"diagnosis_damage_curve":
			return "来源：输出曲线"
		"archetype_skill":
			return "来源：职业契合"
		"generic_skill":
			return "来源：技能节奏"
		"damage_boss_window":
			return "来源：Boss 压制"
		"boss_warning":
			return "来源：预警处理"
		"generic_reposition":
			return "来源：换位爆发"
		"archetype_basic":
			return "来源：普攻契合"
		"generic_sustain":
			return "来源：持续输出"
		"generic":
			return "来源：通用补强"
		_:
			return ""

func get_boss_reward_recommendation_brief_text(reward_id: String, boss_role: String = "") -> String:
	return str(get_boss_reward_recommendation_payload(reward_id, boss_role).get("brief", ""))

func get_boss_reward_offer_score(reward_id: String, boss_role: String = "") -> int:
	var score := 0
	var resolved_boss_role := boss_role if not boss_role.is_empty() else pending_boss_reward_role
	var diagnosis_tags := RunState.get_recent_run_diagnosis_tags()
	var pressure_role := RunState.get_recent_run_pressure_role()
	var pressure_boss_id := RunState.get_recent_run_pressure_boss_id()
	var last_damage_source_tag := RunState.get_recent_run_last_damage_source_tag()
	var archetype_id: String = str(player.get_archetype_id()) if player != null and is_instance_valid(player) and player.has_method("get_archetype_id") else RunState.selected_archetype_id
	if is_route_aligned_reward(reward_id):
		score += 4
	match resolved_boss_role:
		"juggernaut":
			if reward_id == "phoenix_feather" or reward_id == "titan_core":
				score += 2
		"storm_oracle":
			if reward_id == "tempo_reactor" or reward_id == "echo_prism" or reward_id == "mirror_sigil":
				score += 2
		"rift_tyrant":
			if reward_id == "rift_heart" or reward_id == "mirror_sigil" or reward_id == "echo_prism":
				score += 2
	match reward_id:
		"phoenix_feather":
			if diagnosis_tags.has("survivability"):
				score += 6
			if last_damage_source_tag == "boss_projectile" or last_damage_source_tag == "boss_contact":
				score += 3
		"titan_core":
			if pressure_role == "melee" or last_damage_source_tag == "melee_contact" or last_damage_source_tag == "boss_contact":
				score += 6
			elif diagnosis_tags.has("survivability"):
				score += 4
		"tempo_reactor":
			if last_damage_source_tag == "boss_projectile" or last_damage_source_tag == "ranged_projectile" or last_damage_source_tag == "bomber_blast" or last_damage_source_tag == "bomber_shrapnel" or last_damage_source_tag == "skirmisher_contact":
				score += 6
			elif pressure_role == "ranged" or pressure_role == "bomber" or pressure_role == "skirmisher":
				score += 4
			elif pressure_boss_id == "storm_oracle" or pressure_boss_id == "rift_tyrant":
				score += 2
		"echo_prism":
			if diagnosis_tags.has("damage_curve"):
				score += 5
			if archetype_id == "arcanist" or archetype_id == "tempest":
				score += 2
		"mirror_sigil":
			if last_damage_source_tag == "boss_projectile" or last_damage_source_tag == "skirmisher_contact":
				score += 6
			elif not str(RunState.recent_run_summary.get("boss_warning_text", "")).is_empty():
				score += 4
			elif diagnosis_tags.has("survivability"):
				score += 2
		"rift_heart":
			if diagnosis_tags.has("damage_curve"):
				score += 5
			if archetype_id == "ranger" or archetype_id == "warden":
				score += 2
	if not is_relic_discovered(reward_id):
		score += 1
	return score

func get_boss_reward_recommendation_reason(reward_id: String, boss_role: String = "") -> String:
	return str(get_boss_reward_recommendation_payload(reward_id, boss_role).get("reason", ""))

func get_boss_reward_round_guidance_text(boss_role: String) -> String:
	var ordered_rewards := get_eligible_boss_rewards_for_role(boss_role)
	if ordered_rewards.is_empty():
		return ""
	var top_reward_id := ordered_rewards[0]
	var parts: Array[String] = []
	parts.append("首推：%s" % RunState.get_relic_display_name(top_reward_id))
	var source_badges: Array[String] = []
	source_badges.append(get_boss_reward_recommendation_source_badge_text(top_reward_id, boss_role))
	source_badges.append(get_boss_reward_bonus_source_badge_text(top_reward_id))
	var inline_text := get_inline_summary_text(source_badges, "", get_boss_reward_recommendation_brief_text(top_reward_id, boss_role), "", " | ")
	append_unique_text_line(parts, inline_text)
	return " | ".join(parts)

func get_boss_reward_family_roster_text() -> String:
	if not pending_boss_reward:
		return ""
	var family_labels: Array[String] = []
	for upgrade_id in current_upgrade_choices:
		if not UPGRADE_POOL.has(upgrade_id):
			continue
		if not bool(UPGRADE_POOL[upgrade_id].get("boss_reward", false)):
			continue
		var family_label := get_relic_family_label(upgrade_id)
		if not family_labels.has(family_label):
			family_labels.append(family_label)
	if family_labels.is_empty():
		return ""
	return "本轮战利品：%s" % " / ".join(family_labels)

func get_boss_reward_claim_text(relic_id: String, is_new_relic: bool, is_route_aligned_choice: bool, boss_role: String = "") -> String:
	var resolved_boss_role := boss_role if not boss_role.is_empty() else pending_boss_reward_role
	var lines: Array[String] = []
	lines.append("战利品结算：收下%s %s" % [get_relic_badge_text(relic_id), RunState.get_relic_display_name(relic_id)])
	lines.append("遗物效果：%s" % get_relic_family_summary_text(relic_id))
	var source_badges: Array[String] = []
	source_badges.append(get_boss_reward_recommendation_source_badge_text(relic_id, resolved_boss_role))
	source_badges.append(get_boss_reward_bonus_source_badge_text(relic_id))
	append_recommendation_summary_lines(lines, source_badges, get_boss_reward_recommendation_brief_text(relic_id, resolved_boss_role), "", get_boss_reward_bonus_text(relic_id))
	var focus_text := get_boss_reward_focus_text(relic_id)
	if not focus_text.is_empty():
		lines.append("适配：" + focus_text)
	if is_route_aligned_choice:
		lines.append("路线：契约牵引命中")
	lines.append(get_boss_reward_next_plan_text(relic_id, resolved_boss_role))
	lines.append(get_boss_reward_next_wave_execution_text(relic_id, resolved_boss_role))
	if is_new_relic:
		lines.append("图鉴：新遗物已录入")
	else:
		lines.append("图鉴：该遗物已收录")
	lines.append("第 %d 波开始" % current_wave)
	return "\n".join(lines)

func get_active_boss_name() -> String:
	if active_boss != null and is_instance_valid(active_boss) and active_boss.has_method("get_boss_display_name"):
		return active_boss.get_boss_display_name()
	return "深渊看守者"

func get_active_boss_max_health() -> int:
	if active_boss != null and is_instance_valid(active_boss):
		return int(active_boss.get("max_health"))
	return 100

func get_enemy_role_for_spawn(index: int, enemy_count: int) -> String:
	if current_wave < 2:
		return "melee"
	if is_pact_wave_active():
		if pact_enemy_focus == "melee":
			if index < max(enemy_count - 1, 1):
				return "melee"
			return "ranged"
		if pact_enemy_focus == "storm":
			if index < clamp(int(enemy_count / 2), 1, enemy_count):
				return "ranged"
			return "bomber" if index % 2 == 0 else "skirmisher"
		if pact_enemy_focus == "rift":
			if index < clamp(int(enemy_count / 3), 1, enemy_count):
				return "skirmisher"
			return "bomber" if index % 2 == 0 else "ranged"
	var adaptive_counts := get_adaptive_enemy_mix_counts(enemy_count)
	var ranged_count := int(adaptive_counts.get("ranged", 1))
	var skirmisher_count := int(adaptive_counts.get("skirmisher", 0))
	var bomber_count := int(adaptive_counts.get("bomber", 0))
	if index < ranged_count:
		return "ranged"
	if bomber_count > 0 and index >= enemy_count - bomber_count:
		return "bomber"
	if skirmisher_count > 0 and index >= enemy_count - skirmisher_count - bomber_count:
		return "skirmisher"
	return "melee"

func roll_upgrade_choices() -> void:
	var eligible_ids: Array[String] = []
	var class_specific_ids: Array[String] = []
	var player_archetype_id: String = ""
	if player != null and is_instance_valid(player) and player.has_method("get_archetype_id"):
		player_archetype_id = str(player.get_archetype_id())

	for upgrade_id in UPGRADE_POOL.keys():
		var data: Dictionary = UPGRADE_POOL[upgrade_id]
		if bool(data.get("boss_reward", false)):
			continue
		if int(data.get("min_wave", 1)) > current_wave:
			continue
		var is_class_specific := false
		if data.has("archetypes"):
			var allowed: Array = data["archetypes"]
			if not allowed.has(player_archetype_id):
				continue
			is_class_specific = true
		if player != null and is_instance_valid(player) and player.has_method("can_receive_upgrade"):
			if not player.can_receive_upgrade(upgrade_id):
				continue
		eligible_ids.append(upgrade_id)
		if is_class_specific:
			class_specific_ids.append(upgrade_id)

	current_upgrade_choices.clear()
	if pending_boss_reward:
		var boss_rewards := get_eligible_boss_rewards_for_role(pending_boss_reward_role)
		while current_upgrade_choices.size() < 3 and not boss_rewards.is_empty():
			current_upgrade_choices.append(boss_rewards.pop_front())
	elif current_wave >= 2 and not class_specific_ids.is_empty():
		var guaranteed_class_upgrade := pop_weighted_upgrade_choice(class_specific_ids)
		if not guaranteed_class_upgrade.is_empty():
			current_upgrade_choices.append(guaranteed_class_upgrade)
			remove_upgrade_id(eligible_ids, guaranteed_class_upgrade)
	if not pending_boss_reward:
		inject_relic_followup_guarantee(eligible_ids)
	while current_upgrade_choices.size() < 3 and not eligible_ids.is_empty():
		var rolled_upgrade_id := pop_weighted_upgrade_choice(eligible_ids)
		if rolled_upgrade_id.is_empty():
			break
		current_upgrade_choices.append(rolled_upgrade_id)

	while current_upgrade_choices.size() < 3 and not eligible_ids.is_empty():
		current_upgrade_choices.append(eligible_ids[current_upgrade_choices.size() % eligible_ids.size()])

	refresh_upgrade_buttons()

func refresh_upgrade_buttons() -> void:
	current_upgrade_recommendations = build_upgrade_recommendations()
	var best_upgrade_id := get_best_recommended_upgrade_id()
	var buttons: Array[Button] = [upgrade_health_button, upgrade_speed_button, upgrade_fire_rate_button]
	for index in range(buttons.size()):
		var button := buttons[index]
		if button == null or not is_instance_valid(button):
			continue
		if index >= current_upgrade_choices.size():
			button.disabled = true
			apply_upgrade_card_theme(button, "common", false, true)
			update_upgrade_card_content(button, "空位", "强化未就绪", "等待新的强化选项", "common", false, true)
			continue
		var upgrade_id := current_upgrade_choices[index]
		var upgrade_data: Dictionary = UPGRADE_POOL[upgrade_id]
		var rarity := str(upgrade_data.get("rarity", "common"))
		var is_recommended := upgrade_id == best_upgrade_id and get_upgrade_recommendation_score(upgrade_id) > 0
		var description_text := get_upgrade_card_description(upgrade_id)
		if is_compact_choice_layout():
			description_text = make_compact_choice_description(description_text, 2 if pending_boss_reward else 3)
		button.disabled = false
		apply_upgrade_card_theme(button, rarity, is_recommended, false)
		update_upgrade_card_content(
			button,
			build_upgrade_card_badge_text(upgrade_id, rarity, is_recommended),
			str(upgrade_data.get("title", "未知强化")),
			description_text,
			rarity,
			is_recommended,
			false
		)
	var compact_choice_layout := is_compact_choice_layout()
	var reroll_mode := get_reroll_status_mode()
	reroll_button.disabled = reroll_mode == "blocked"
	apply_reroll_status_style(reroll_mode, compact_choice_layout)
	if free_rerolls_remaining > 0:
		reroll_button.disabled = false
		safe_set_text(reroll_button, "免费重抽 x%d" % free_rerolls_remaining if compact_choice_layout else "免费重抽")
		reroll_button.tooltip_text = "本次可不消耗精华刷新三个选项。"
		var reroll_text := "%s：可免费刷新 %d 次\n当前精华：%d" % [get_free_reroll_source_label(), free_rerolls_remaining, essence_count]
		var correction_miss_text := get_event_check_correction_miss_text()
		if not correction_miss_text.is_empty():
			reroll_text += "\n" + correction_miss_text
		var boss_prep_miss_text := get_boss_prep_miss_text()
		if not boss_prep_miss_text.is_empty():
			reroll_text += "\n" + boss_prep_miss_text
		var relic_followup_miss_text := get_relic_followup_miss_text()
		if not relic_followup_miss_text.is_empty():
			reroll_text += "\n" + relic_followup_miss_text
		var projectile_followup_miss_text := get_projectile_followup_miss_text()
		if not projectile_followup_miss_text.is_empty():
			reroll_text += "\n" + projectile_followup_miss_text
		safe_set_text(reroll_info_label, make_compact_reroll_status_text(reroll_text) if compact_choice_layout else reroll_text)
	else:
		safe_set_text(reroll_button, "重抽 %d 精华" % reroll_cost if compact_choice_layout else "重抽强化")
		reroll_button.tooltip_text = "消耗精华刷新三个选项。" if reroll_mode == "paid" else "当前精华不足，暂时不能重抽。"
		var reroll_text := "可花费重抽：%d 精华\n当前精华：%d" % [reroll_cost, essence_count]
		if reroll_mode == "blocked":
			reroll_text = "精华不足：需要 %d / 当前 %d\n清波或事件可补精华" % [reroll_cost, essence_count]
		var correction_miss_text := get_event_check_correction_miss_text()
		if not correction_miss_text.is_empty():
			reroll_text += "\n" + correction_miss_text
		var boss_prep_miss_text := get_boss_prep_miss_text()
		if not boss_prep_miss_text.is_empty():
			reroll_text += "\n" + boss_prep_miss_text
		var relic_followup_miss_text := get_relic_followup_miss_text()
		if not relic_followup_miss_text.is_empty():
			reroll_text += "\n" + relic_followup_miss_text
		var projectile_followup_miss_text := get_projectile_followup_miss_text()
		if not projectile_followup_miss_text.is_empty():
			reroll_text += "\n" + projectile_followup_miss_text
		safe_set_text(reroll_info_label, make_compact_reroll_status_text(reroll_text) if compact_choice_layout else reroll_text)
	update_upgrade_info(best_upgrade_id)
	update_upgrade_highlight()

func make_compact_reroll_status_text(reroll_text: String) -> String:
	var lines: Array[String] = []
	for raw_line in reroll_text.split("\n", false):
		var line := str(raw_line).strip_edges()
		if line.is_empty():
			continue
		lines.append(ellipsize_summary_line(line, 30))
		if lines.size() >= 2:
			break
	return "  |  ".join(lines)

func get_free_reroll_source_label() -> String:
	if pending_boss_reward and RunState.has_rift_attunement():
		return "裂隙调律"
	if RunState.total_runs <= 0 and first_event_supply_granted and current_wave >= 3:
		return "事件前补给"
	if not get_primary_run_contract_id().is_empty():
		return "契约筹码"
	if RunState.has_storm_mastery():
		return "营地特权"
	return "免费重抽"

func build_upgrade_recommendations() -> Dictionary:
	var recommendations := {}
	for upgrade_id in current_upgrade_choices:
		var recommendation := {
			"score": 0,
			"reason": "适合稳定补强当前构筑"
		}
		if player != null and is_instance_valid(player) and player.has_method("get_upgrade_recommendation"):
			var raw_recommendation = player.get_upgrade_recommendation(upgrade_id)
			if typeof(raw_recommendation) == TYPE_DICTIONARY:
				recommendation = raw_recommendation
		var beginner_recommendation := get_beginner_upgrade_recommendation(upgrade_id)
		if not beginner_recommendation.is_empty() and int(beginner_recommendation.get("score", 0)) > int(recommendation.get("score", 0)):
			recommendation = beginner_recommendation
		if pending_boss_reward and bool(UPGRADE_POOL.get(upgrade_id, {}).get("boss_reward", false)):
			var boss_reward_score := get_boss_reward_offer_score(upgrade_id, pending_boss_reward_role)
			if boss_reward_score > int(recommendation.get("score", 0)):
				recommendation = {
					"score": boss_reward_score,
					"reason": get_boss_reward_recommendation_reason(upgrade_id, pending_boss_reward_role)
				}
		var correction_recommendation := get_event_check_correction_upgrade_recommendation(upgrade_id)
		if not correction_recommendation.is_empty() and int(correction_recommendation.get("score", 0)) > int(recommendation.get("score", 0)):
			recommendation = correction_recommendation
		var boss_prep_recommendation := get_boss_prep_upgrade_recommendation(upgrade_id)
		if not boss_prep_recommendation.is_empty() and int(boss_prep_recommendation.get("score", 0)) > int(recommendation.get("score", 0)):
			recommendation = boss_prep_recommendation
		var relic_followup_recommendation := get_relic_followup_upgrade_recommendation(upgrade_id)
		if not relic_followup_recommendation.is_empty() and int(relic_followup_recommendation.get("score", 0)) > int(recommendation.get("score", 0)):
			recommendation = relic_followup_recommendation
		var projectile_followup_recommendation := get_projectile_followup_upgrade_recommendation(upgrade_id)
		if not projectile_followup_recommendation.is_empty() and int(projectile_followup_recommendation.get("score", 0)) > int(recommendation.get("score", 0)):
			recommendation = projectile_followup_recommendation
		recommendations[upgrade_id] = recommendation
	return recommendations

func get_beginner_upgrade_recommendation(upgrade_id: String) -> Dictionary:
	if pending_boss_reward or RunState.total_runs > 0 or current_wave > 2:
		return {}
	match current_wave:
		1:
			if upgrade_id == "fire_rate" or upgrade_id == "bullet_damage" or upgrade_id == "speed" or upgrade_id == "multishot" or upgrade_id == "ranger_stride" or upgrade_id == "tempest_flux":
				return {
					"score": 5,
					"reason": "新手读法：下一波开始出现远程，先补转火、弹道质量或横向走位空间",
					"source": "beginner_read"
				}
		2:
			if upgrade_id == "skill_haste" or upgrade_id == "bullet_damage" or upgrade_id == "health" or upgrade_id == "combat_frenzy" or upgrade_id == "arcanist_surge" or upgrade_id == "warden_guard":
				return {
					"score": 5,
					"reason": "新手读法：下一波进入精英检定，先补爆发、技能循环或容错",
					"source": "beginner_read"
				}
	return {}

func get_event_check_correction_upgrade_recommendation(upgrade_id: String) -> Dictionary:
	if pending_boss_reward or recent_event_check_correction_id.is_empty():
		return {}
	match recent_event_check_correction_id:
		"survival":
			if upgrade_id == "health" or upgrade_id == "hunter_instinct" or upgrade_id == "warden_guard":
				return {
					"score": 5,
					"reason": "事件检定提示容错偏紧，先补血线或回复把下一波失误空间拉回来",
					"source": "event_check_correction"
				}
			if upgrade_id == "speed" or upgrade_id == "ranger_stride" or upgrade_id == "tempest_flux":
				return {
					"score": 4,
					"reason": "事件检定提示突进压力偏高，先补机动拉开反打空间",
					"source": "event_check_correction"
				}
		"clear_speed":
			if upgrade_id == "fire_rate" or upgrade_id == "multishot" or upgrade_id == "ranger_momentum" or upgrade_id == "tempest_conductor":
				return {
					"score": 5,
					"reason": "事件检定提示清场效率不足，先补持续火力把资源转成杀敌速度",
					"source": "event_check_correction"
				}
			if upgrade_id == "bullet_damage" or upgrade_id == "ranger_stride" or upgrade_id == "arcanist_surge":
				return {
					"score": 4,
					"reason": "事件检定提示远程火力线处理偏慢，先补子弹质量和转火效率",
					"source": "event_check_correction"
				}
		"skill_output":
			if upgrade_id == "skill_haste" or upgrade_id == "combat_frenzy" or upgrade_id == "arcanist_surge" or upgrade_id == "tempest_flux":
				return {
					"score": 5,
					"reason": "事件检定提示爆裂压制仍吃紧，先补技能循环把危险单位提前解掉",
					"source": "event_check_correction"
				}
			if upgrade_id == "bullet_damage" or upgrade_id == "fire_rate" or is_skill_evolution_upgrade(upgrade_id):
				return {
					"score": 4,
					"reason": "事件检定提示输出窗口不够硬，先补伤害质量提高压制力",
					"source": "event_check_correction"
				}
	return {}

func get_boss_prep_upgrade_recommendation(upgrade_id: String) -> Dictionary:
	if pending_boss_reward:
		return {}
	var next_wave := current_wave + 1
	if next_wave <= 0 or next_wave % 5 != 0:
		return {}
	var boss_role := get_boss_role_for_wave_number(next_wave)
	match boss_role:
		"storm_oracle":
			if upgrade_id == "speed" or upgrade_id == "skill_haste" or upgrade_id == "combat_frenzy" or upgrade_id == "ranger_stride" or upgrade_id == "tempest_flux":
				return {
					"score": 5,
					"reason": "Boss 前准备：风暴先知会用星矢和爆裂增援压中场，先补机动或技能循环更稳",
					"source": "boss_prep"
				}
			if upgrade_id == "fire_rate" or upgrade_id == "multishot" or upgrade_id == "arcanist_surge" or upgrade_id == "tempest_conductor":
				return {
					"score": 4,
					"reason": "Boss 前准备：补远程清场和持续火力，能更快拆掉风暴增援压力",
					"source": "boss_prep"
				}
		"rift_tyrant":
			if upgrade_id == "speed" or upgrade_id == "skill_haste" or upgrade_id == "combat_frenzy" or upgrade_id == "ranger_stride" or upgrade_id == "tempest_flux":
				return {
					"score": 5,
					"reason": "Boss 前准备：裂隙君王会追袭封路，先补位移容错和技能循环",
					"source": "boss_prep"
				}
			if upgrade_id == "bullet_damage" or upgrade_id == "fire_rate" or is_skill_evolution_upgrade(upgrade_id):
				return {
					"score": 4,
					"reason": "Boss 前准备：补爆发和压制力，缩短裂隙追袭窗口",
					"source": "boss_prep"
				}
		_:
			if upgrade_id == "health" or upgrade_id == "hunter_instinct" or upgrade_id == "warden_guard":
				return {
					"score": 5,
					"reason": "Boss 前准备：冲锋 Boss 会考验正面换血，先补血线和回复容错",
					"source": "boss_prep"
				}
			if upgrade_id == "bullet_damage" or upgrade_id == "fire_rate" or upgrade_id == "multishot":
				return {
					"score": 4,
					"reason": "Boss 前准备：补正面输出，抓住冲锋后的反打窗口",
					"source": "boss_prep"
				}
	return {}

func get_recent_boss_reward_relic_id() -> String:
	if run_selected_relics.is_empty():
		return ""
	return run_selected_relics[run_selected_relics.size() - 1]

func get_relic_followup_upgrade_recommendation(upgrade_id: String) -> Dictionary:
	if pending_boss_reward:
		return {}
	var recent_relic_id := get_recent_boss_reward_relic_id()
	if recent_relic_id.is_empty():
		return {}
	match recent_relic_id:
		"phoenix_feather":
			if upgrade_id == "health" or upgrade_id == "hunter_instinct" or upgrade_id == "warden_guard":
				return {
					"score": 4,
					"reason": "遗物协同：复苏遗物需要更高血线或回复，避免复活后再次被压死",
					"source": "relic_followup"
				}
			if upgrade_id == "speed" or upgrade_id == "ranger_stride" or upgrade_id == "tempest_flux":
				return {
					"score": 3,
					"reason": "遗物协同：复苏后需要拉开距离，补机动能把容错转成重整窗口",
					"source": "relic_followup"
				}
		"titan_core":
			if upgrade_id == "bullet_damage" or upgrade_id == "fire_rate" or upgrade_id == "multishot":
				return {
					"score": 4,
					"reason": "遗物协同：泰坦站场需要持续输出，把高生命转成正面压制",
					"source": "relic_followup"
				}
			if upgrade_id == "health" or upgrade_id == "hunter_instinct" or upgrade_id == "warden_guard":
				return {
					"score": 3,
					"reason": "遗物协同：继续堆高站场容错，强化正面换血路线",
					"source": "relic_followup"
				}
		"tempo_reactor":
			if upgrade_id == "fire_rate" or upgrade_id == "skill_haste" or upgrade_id == "combat_frenzy" or upgrade_id == "tempest_conductor":
				return {
					"score": 4,
					"reason": "遗物协同：节奏核心需要射速和技能循环，把机动转成持续清场",
					"source": "relic_followup"
				}
			if upgrade_id == "speed" or upgrade_id == "ranger_stride" or upgrade_id == "tempest_flux":
				return {
					"score": 3,
					"reason": "遗物协同：继续补机动，让节奏核心更容易保持安全输出距离",
					"source": "relic_followup"
				}
		"echo_prism":
			if upgrade_id == "skill_haste" or upgrade_id == "combat_frenzy" or upgrade_id == "arcanist_surge" or upgrade_id == "tempest_flux" or is_skill_evolution_upgrade(upgrade_id):
				return {
					"score": 4,
					"reason": "遗物协同：回声棱镜吃技能窗口，优先补技能循环或进化来扩大追加火力",
					"source": "relic_followup"
				}
		"mirror_sigil":
			if upgrade_id == "skill_haste" or upgrade_id == "combat_frenzy" or upgrade_id == "bullet_damage" or upgrade_id == "ranger_stride" or upgrade_id == "tempest_flux":
				return {
					"score": 4,
					"reason": "遗物协同：镜印需要更频繁的技能后安全窗口，并接上爆发反打",
					"source": "relic_followup"
				}
		"rift_heart":
			if upgrade_id == "fire_rate" or upgrade_id == "multishot" or upgrade_id == "bullet_damage" or upgrade_id == "ranger_momentum":
				return {
					"score": 4,
					"reason": "遗物协同：裂隙之心吃持续普攻触发，优先补射速、多重或子弹质量",
					"source": "relic_followup"
				}
	return {}

func get_projectile_followup_upgrade_recommendation(upgrade_id: String) -> Dictionary:
	if pending_boss_reward or RunState.get_recent_run_projectile_clear_badge_text().is_empty():
		return {}
	if not is_projectile_followup_candidate(upgrade_id):
		return {}
	if upgrade_id == "multishot" or upgrade_id == "fire_rate":
		return {
			"score": 4,
			"reason": "弹幕延续：上一局弹幕清场有效，继续补弹道数量和触发频率，能更稳定滚起清屏节奏",
			"source": "projectile_followup"
		}
	if upgrade_id == "bullet_damage" or upgrade_id == "ranger_momentum" or upgrade_id == "tempest_conductor":
		return {
			"score": 3,
			"reason": "弹幕延续：上一局已经验证高弹道构筑，补子弹质量或连锁触发可提高后续波次清场密度",
			"source": "projectile_followup"
		}
	if upgrade_id == "combat_frenzy" or upgrade_id == "ranger_stride" or upgrade_id == "tempest_flux":
		return {
			"score": 3,
			"reason": "弹幕延续：用机动和攻速窗口维持压场，减少贴脸波打断输出节奏",
			"source": "projectile_followup"
		}
	return {}

func is_projectile_followup_candidate(upgrade_id: String) -> bool:
	return upgrade_id == "multishot" \
		or upgrade_id == "fire_rate" \
		or upgrade_id == "bullet_damage" \
		or upgrade_id == "ranger_momentum" \
		or upgrade_id == "tempest_conductor" \
		or upgrade_id == "combat_frenzy" \
		or upgrade_id == "ranger_stride" \
		or upgrade_id == "tempest_flux"

func inject_relic_followup_guarantee(eligible_ids: Array[String]) -> void:
	if relic_followup_guarantee_relic_id.is_empty():
		return
	var guaranteed_relic_id := relic_followup_guarantee_relic_id
	relic_followup_guarantee_relic_id = ""
	if guaranteed_relic_id != get_recent_boss_reward_relic_id():
		return
	for existing_upgrade_id in current_upgrade_choices:
		if not get_relic_followup_upgrade_recommendation(existing_upgrade_id).is_empty():
			return
	var followup_ids: Array[String] = []
	for upgrade_id in eligible_ids:
		if not get_relic_followup_upgrade_recommendation(upgrade_id).is_empty():
			followup_ids.append(upgrade_id)
	if followup_ids.is_empty():
		return
	var followup_upgrade_id := pop_weighted_upgrade_choice(followup_ids)
	if followup_upgrade_id.is_empty():
		return
	if current_upgrade_choices.size() < 3:
		current_upgrade_choices.append(followup_upgrade_id)
	else:
		current_upgrade_choices[current_upgrade_choices.size() - 1] = followup_upgrade_id
	remove_upgrade_id(eligible_ids, followup_upgrade_id)
	run_relic_synergy_guarantee_count += 1
	push_run_record_message("遗物协同：已保底出现 %s" % str(UPGRADE_POOL.get(followup_upgrade_id, {}).get("title", followup_upgrade_id)))

func get_best_recommended_upgrade_id() -> String:
	var best_upgrade_id := ""
	var best_score := -9999
	for upgrade_id in current_upgrade_choices:
		var score := get_upgrade_recommendation_score(upgrade_id)
		if score > best_score:
			best_score = score
			best_upgrade_id = upgrade_id
	return best_upgrade_id

func get_upgrade_recommendation_score(upgrade_id: String) -> int:
	if not current_upgrade_recommendations.has(upgrade_id):
		return 0
	var recommendation = current_upgrade_recommendations[upgrade_id]
	if typeof(recommendation) != TYPE_DICTIONARY:
		return 0
	return int(recommendation.get("score", 0))

func get_upgrade_recommendation_reason(upgrade_id: String) -> String:
	if not current_upgrade_recommendations.has(upgrade_id):
		return "适合稳定补强当前构筑"
	var recommendation = current_upgrade_recommendations[upgrade_id]
	if typeof(recommendation) != TYPE_DICTIONARY:
		return "适合稳定补强当前构筑"
	return str(recommendation.get("reason", "适合稳定补强当前构筑"))

func is_event_check_correction_recommendation(upgrade_id: String) -> bool:
	if not current_upgrade_recommendations.has(upgrade_id):
		return false
	var recommendation = current_upgrade_recommendations[upgrade_id]
	if typeof(recommendation) != TYPE_DICTIONARY:
		return false
	return str(recommendation.get("source", "")) == "event_check_correction"

func is_boss_prep_recommendation(upgrade_id: String) -> bool:
	if not current_upgrade_recommendations.has(upgrade_id):
		return false
	var recommendation = current_upgrade_recommendations[upgrade_id]
	if typeof(recommendation) != TYPE_DICTIONARY:
		return false
	return str(recommendation.get("source", "")) == "boss_prep"

func is_relic_followup_recommendation(upgrade_id: String) -> bool:
	if not current_upgrade_recommendations.has(upgrade_id):
		return false
	var recommendation = current_upgrade_recommendations[upgrade_id]
	if typeof(recommendation) != TYPE_DICTIONARY:
		return false
	return str(recommendation.get("source", "")) == "relic_followup"

func is_beginner_read_recommendation(upgrade_id: String) -> bool:
	if not current_upgrade_recommendations.has(upgrade_id):
		return false
	var recommendation = current_upgrade_recommendations[upgrade_id]
	if typeof(recommendation) != TYPE_DICTIONARY:
		return false
	return str(recommendation.get("source", "")) == "beginner_read"

func is_projectile_followup_recommendation(upgrade_id: String) -> bool:
	if not current_upgrade_recommendations.has(upgrade_id):
		return false
	var recommendation = current_upgrade_recommendations[upgrade_id]
	if typeof(recommendation) != TYPE_DICTIONARY:
		return false
	return str(recommendation.get("source", "")) == "projectile_followup"

func get_upgrade_recommendation_source_label(upgrade_id: String) -> String:
	if is_event_check_correction_recommendation(upgrade_id):
		return "来源：事件检定纠偏"
	if is_boss_prep_recommendation(upgrade_id):
		return "来源：Boss 前准备"
	if is_relic_followup_recommendation(upgrade_id):
		return "来源：遗物后续"
	if is_projectile_followup_recommendation(upgrade_id):
		return "来源：弹幕主轴"
	if is_beginner_read_recommendation(upgrade_id):
		return "来源：新手读法"
	return ""

func get_upgrade_recommendation_prefix(upgrade_id: String) -> String:
	if is_event_check_correction_recommendation(upgrade_id):
		return "首选（检定纠偏）"
	if is_boss_prep_recommendation(upgrade_id):
		return "首选（Boss准备）"
	if is_relic_followup_recommendation(upgrade_id):
		return "首选（遗物后续）"
	if is_projectile_followup_recommendation(upgrade_id):
		return "首选（弹幕延续）"
	if is_beginner_read_recommendation(upgrade_id):
		return "首选（新手读法）"
	return "首选"

func has_boss_prep_offer() -> bool:
	if not is_boss_prep_upgrade_window():
		return false
	for upgrade_id in current_upgrade_choices:
		if is_boss_prep_recommendation(upgrade_id):
			return true
	return false

func is_boss_prep_upgrade_window() -> bool:
	var next_wave := current_wave + 1
	return not pending_boss_reward and next_wave > 0 and next_wave % 5 == 0

func get_boss_prep_miss_text() -> String:
	if not is_boss_prep_upgrade_window() or has_boss_prep_offer():
		return ""
	var next_wave := current_wave + 1
	var boss_role := get_boss_role_for_wave_number(next_wave)
	var miss_text := "Boss 准备未命中：本轮缺少%s，可考虑重抽。" % get_boss_prep_priority_text(boss_role)
	var miss_key := "%s:%d" % [boss_role, current_wave]
	if miss_key != last_boss_prep_miss_key:
		last_boss_prep_miss_key = miss_key
		run_boss_prep_miss_count += 1
	push_run_record_message("Boss 准备：%s" % miss_text.replace("。", ""))
	return miss_text

func has_event_check_correction_offer() -> bool:
	if recent_event_check_correction_id.is_empty():
		return false
	for upgrade_id in current_upgrade_choices:
		if is_event_check_correction_recommendation(upgrade_id):
			return true
	return false

func get_event_check_correction_miss_text() -> String:
	if recent_event_check_correction_id.is_empty() or has_event_check_correction_offer():
		return ""
	var miss_text := ""
	match recent_event_check_correction_id:
		"survival":
			miss_text = "检定纠偏未命中：本轮缺少生存/机动补强，可考虑重抽。"
		"clear_speed":
			miss_text = "检定纠偏未命中：本轮缺少清场效率补强，可考虑重抽。"
		"skill_output":
			miss_text = "检定纠偏未命中：本轮缺少技能输出补强，可考虑重抽。"
		_:
			miss_text = "检定纠偏未命中：本轮可考虑重抽找短板补强。"
	if not miss_text.is_empty():
		var miss_key := "%s:%d" % [recent_event_check_correction_id, current_wave]
		if miss_key != last_event_correction_miss_key:
			last_event_correction_miss_key = miss_key
			run_event_correction_miss_count += 1
		push_run_record_message("检定纠偏：%s" % miss_text.replace("。", ""))
	return miss_text

func has_relic_followup_offer() -> bool:
	if pending_boss_reward or get_recent_boss_reward_relic_id().is_empty():
		return false
	for upgrade_id in current_upgrade_choices:
		if is_relic_followup_recommendation(upgrade_id):
			return true
	return false

func get_relic_followup_miss_text() -> String:
	var recent_relic_id := get_recent_boss_reward_relic_id()
	if pending_boss_reward or recent_relic_id.is_empty() or has_relic_followup_offer():
		return ""
	var fallback_text := get_relic_followup_fallback_pick_text(recent_relic_id)
	var miss_text := "遗物协同未命中：本轮缺少%s的后续成长，可考虑重抽。" % RunState.get_relic_display_name(recent_relic_id)
	if not fallback_text.is_empty():
		miss_text += "\n备选选择：" + fallback_text
	var miss_key := "%s:%d" % [recent_relic_id, current_wave]
	if miss_key != last_relic_synergy_miss_key:
		last_relic_synergy_miss_key = miss_key
		run_relic_synergy_miss_count += 1
	push_run_record_message("遗物协同：%s" % miss_text.replace("。", ""))
	return miss_text

func has_projectile_followup_offer() -> bool:
	if pending_boss_reward or RunState.get_recent_run_projectile_clear_badge_text().is_empty():
		return false
	for upgrade_id in current_upgrade_choices:
		if is_projectile_followup_candidate(upgrade_id):
			return true
	return false

func has_higher_priority_upgrade_recommendation() -> bool:
	for upgrade_id in current_upgrade_choices:
		if is_event_check_correction_recommendation(upgrade_id) or is_boss_prep_recommendation(upgrade_id) or is_relic_followup_recommendation(upgrade_id):
			return true
	return false

func get_projectile_followup_miss_text() -> String:
	if pending_boss_reward \
		or RunState.get_recent_run_projectile_clear_badge_text().is_empty() \
		or has_projectile_followup_offer() \
		or has_higher_priority_upgrade_recommendation():
		return ""
	var miss_text := "弹幕延续未命中：本轮缺少射速、多重或子弹质量，可考虑重抽接上上一局弹幕主轴。"
	var miss_key := "projectile:%d" % current_wave
	if miss_key != last_projectile_followup_miss_key:
		last_projectile_followup_miss_key = miss_key
		run_projectile_followup_miss_count += 1
		push_run_record_message("弹幕延续：%s" % miss_text.replace("。", ""))
	return miss_text

func get_relic_followup_fallback_pick_text(relic_id: String) -> String:
	match relic_id:
		"phoenix_feather":
			return "没有生命/回复时，先拿移速或冷却，保证复苏后能脱离包围。"
		"titan_core":
			return "没有伤害/射速时，先拿生命或回复，把站场优势继续做厚。"
		"tempo_reactor":
			return "没有射速/冷却时，先拿移速或普攻质量，维持拉扯节奏。"
		"echo_prism":
			return "没有冷却/技能威力时，先拿伤害或射速，填补技能真空期。"
		"mirror_sigil":
			return "没有冷却/爆发时，先拿移速或生命，扩大技能后安全窗口。"
		"rift_heart":
			return "没有射速/多重时，先拿子弹伤害或移速，保证普攻不断档。"
		_:
			return "优先拿能补当前最大短板的强化，下一轮再找遗物主轴。"

func get_event_check_correction_label() -> String:
	match recent_event_check_correction_id:
		"survival":
			return "生存/机动补强"
		"clear_speed":
			return "清场效率补强"
		"skill_output":
			return "技能输出补强"
		_:
			return "短板补强"

func get_upgrade_button_description(upgrade_id: String) -> String:
	if UPGRADE_BUTTON_DESCRIPTIONS.has(upgrade_id):
		var base_description := str(UPGRADE_BUTTON_DESCRIPTIONS[upgrade_id])
		if pending_boss_reward and bool(UPGRADE_POOL.get(upgrade_id, {}).get("boss_reward", false)):
			var source_badges: Array[String] = []
			source_badges.append(get_boss_reward_recommendation_source_badge_text(upgrade_id, pending_boss_reward_role))
			source_badges.append(get_boss_reward_bonus_source_badge_text(upgrade_id))
			var suffix_text := get_inline_summary_text(source_badges, get_boss_reward_focus_text(upgrade_id), "", get_boss_reward_bonus_brief_text(upgrade_id))
			if not suffix_text.is_empty():
				return "%s | %s" % [base_description, suffix_text]
		return base_description
	if not UPGRADE_POOL.has(upgrade_id):
		return ""
	var upgrade_data: Dictionary = UPGRADE_POOL[upgrade_id]
	return str(upgrade_data.get("description", ""))

func update_upgrade_panel_preview(upgrade_id: String) -> void:
	if upgrade_id.is_empty() or not UPGRADE_POOL.has(upgrade_id):
		update_upgrade_info(get_best_recommended_upgrade_id())
		update_upgrade_highlight()
		return
	var upgrade_data: Dictionary = UPGRADE_POOL[upgrade_id]
	var upgrade_title := str(upgrade_data.get("title", "该强化"))
	var rarity := str(upgrade_data.get("rarity", "common"))
	var preview_prefix := "遗物预览" if rarity == "boss" else "强化预览"
	safe_set_text(upgrade_info_label, "%s：%s\n%s" % [preview_prefix, upgrade_title, get_upgrade_card_description(upgrade_id)])
	var highlight_parts: Array[String] = []
	if rarity == "boss":
		highlight_parts.append("遗物家族：%s" % get_relic_family_summary_text(upgrade_id))
	if get_upgrade_recommendation_score(upgrade_id) > 0:
		append_unique_text_line(highlight_parts, get_upgrade_recommendation_source_label(upgrade_id))
		highlight_parts.append("构筑建议：%s" % get_upgrade_recommendation_reason(upgrade_id))
	if pending_boss_reward and is_route_aligned_reward(upgrade_id):
		highlight_parts.append("路线牵引命中：当前路线更容易拿到相关收益。")
	if pending_boss_reward and rarity == "boss":
		var boss_response_text := get_current_boss_reward_response_text(upgrade_id)
		if not boss_response_text.is_empty():
			highlight_parts.append(boss_response_text)
	if is_skill_evolution_upgrade(upgrade_id):
		highlight_parts.append("这是改变核心技能形态的关键节点。")
	elif is_archetype_signature_upgrade(upgrade_id):
		highlight_parts.append("这是当前职业的专属强化。")
	if highlight_parts.is_empty():
		highlight_parts.append("适合当前阶段的稳定补强。")
	safe_set_text(upgrade_highlight_label, "\n".join(highlight_parts))

func _on_upgrade_option_hovered(index: int) -> void:
	if index < 0 or index >= current_upgrade_choices.size():
		return
	hovered_upgrade_id = current_upgrade_choices[index]
	update_upgrade_panel_preview(hovered_upgrade_id)

func _on_upgrade_option_unhovered() -> void:
	hovered_upgrade_id = ""
	update_upgrade_panel_preview("")

func update_upgrade_info(best_upgrade_id: String) -> void:
	if best_upgrade_id.is_empty() or not UPGRADE_POOL.has(best_upgrade_id):
		safe_set_text(upgrade_info_label, "从三项强化中选择 1 个，不满意时也可以消耗精华重抽。")
		return
	var best_score := get_upgrade_recommendation_score(best_upgrade_id)
	if best_score <= 0:
		if pending_boss_reward:
			safe_set_text(upgrade_info_label, "优先拿最契合当前流派的遗物，避免功能重叠。")
		else:
			var correction_miss_text := get_event_check_correction_miss_text()
			if not correction_miss_text.is_empty():
				safe_set_text(upgrade_info_label, correction_miss_text)
			else:
				var boss_prep_miss_text := get_boss_prep_miss_text()
				if not boss_prep_miss_text.is_empty():
					safe_set_text(upgrade_info_label, boss_prep_miss_text)
				else:
					var relic_followup_miss_text := get_relic_followup_miss_text()
					if not relic_followup_miss_text.is_empty():
						safe_set_text(upgrade_info_label, relic_followup_miss_text)
					else:
						var projectile_followup_miss_text := get_projectile_followup_miss_text()
						if not projectile_followup_miss_text.is_empty():
							safe_set_text(upgrade_info_label, projectile_followup_miss_text)
						else:
							safe_set_text(upgrade_info_label, "优先补足短板，必要时再考虑重抽。")
		return
	var upgrade_title := str(UPGRADE_POOL[best_upgrade_id].get("title", "该强化"))
	var source_label := get_upgrade_recommendation_source_label(best_upgrade_id)
	var prefix := get_upgrade_recommendation_prefix(best_upgrade_id)
	var bridge_text := get_upgrade_dual_pressure_bridge_text(best_upgrade_id)
	safe_set_text(upgrade_info_label, "%s：%s\n%s%s%s" % [
		prefix,
		upgrade_title,
		source_label + "\n" if not source_label.is_empty() else "",
		get_upgrade_recommendation_reason(best_upgrade_id),
		"\n" + bridge_text if not bridge_text.is_empty() else ""
	])

func get_upgrade_dual_pressure_bridge_text(best_upgrade_id: String) -> String:
	if recent_event_check_correction_id.is_empty() or not is_boss_prep_upgrade_window():
		return ""
	if is_event_check_correction_recommendation(best_upgrade_id):
		var boss_role := get_boss_role_for_wave_number(current_wave + 1)
		return "同时准备 Boss：若三选项差距不大，优先保留%s。" % get_boss_prep_priority_text(boss_role)
	if is_boss_prep_recommendation(best_upgrade_id):
		return "同时回应检定：这次选择也要补上上一波暴露的短板。"
	return ""

func pop_weighted_upgrade_choice(eligible_ids: Array[String]) -> String:
	var total_weight: float = 0.0
	for upgrade_id in eligible_ids:
		total_weight += get_upgrade_rarity_weight(str(UPGRADE_POOL[upgrade_id].get("rarity", "common")))
	if total_weight <= 0.0:
		return ""
	var roll := randf() * total_weight
	var cumulative := 0.0
	for index in range(eligible_ids.size()):
		var upgrade_id := eligible_ids[index]
		cumulative += get_upgrade_rarity_weight(str(UPGRADE_POOL[upgrade_id].get("rarity", "common")))
		if roll <= cumulative:
			eligible_ids.remove_at(index)
			return upgrade_id
	return ""

func remove_upgrade_id(upgrade_ids: Array[String], target_upgrade_id: String) -> void:
	var remove_index := upgrade_ids.find(target_upgrade_id)
	if remove_index >= 0:
		upgrade_ids.remove_at(remove_index)

func get_upgrade_rarity_weight(rarity: String) -> float:
	match rarity:
		"boss":
			return 0.0
		"epic":
			return 0.5
		"rare":
			return 1.2
		_:
			return 3.0

func get_rarity_label(rarity: String) -> String:
	match rarity:
		"boss":
			return "遗物"
		"epic":
			return "史诗"
		"rare":
			return "稀有"
		_:
			return "普通"

func get_upgrade_button_color(rarity: String) -> Color:
	match rarity:
		"boss":
			return Color(1.0, 0.913725, 0.788235, 1.0)
		"epic":
			return Color(0.956863, 0.823529, 1.0, 1.0)
		"rare":
			return Color(0.835294, 0.929412, 1.0, 1.0)
		_:
			return Color.WHITE

func get_upgrade_font_color(rarity: String) -> Color:
	match rarity:
		"boss":
			return Color(0.52, 0.26, 0.12, 1.0)
		"epic":
			return Color(0.4, 0.2, 0.52, 1.0)
		"rare":
			return Color(0.18, 0.32, 0.48, 1.0)
		_:
			return Color(0.16, 0.16, 0.16, 1.0)

func get_relic_slot_color(relic_id: String, is_owned: bool) -> Color:
	if not is_owned:
		return Color(0.62, 0.66, 0.72, 0.92)
	match relic_id:
		"phoenix":
			return Color(1.0, 0.772549, 0.505882, 1.0)
		"titan":
			return Color(0.988235, 0.847059, 0.556863, 1.0)
		"tempo":
			return Color(0.847059, 0.760784, 1.0, 1.0)
		"echo":
			return Color(0.603922, 0.94902, 1.0, 1.0)
		"mirror":
			return Color(0.87451, 0.905882, 1.0, 1.0)
		"rift":
			return Color(0.788235, 0.568627, 1.0, 1.0)
		_:
			return Color.WHITE

func is_route_aligned_reward(upgrade_id: String) -> bool:
	if pact_reward_bias.is_empty():
		return false
	if not BOSS_ROUTE_REWARD_MAP.has(pact_reward_bias):
		return false
	var route_rewards = BOSS_ROUTE_REWARD_MAP[pact_reward_bias]
	return route_rewards is Array and route_rewards.has(upgrade_id)

func get_route_reward_pool_text() -> String:
	if pact_reward_bias.is_empty() or not BOSS_ROUTE_REWARD_MAP.has(pact_reward_bias):
		return ""
	var route_rewards = BOSS_ROUTE_REWARD_MAP[pact_reward_bias]
	if not (route_rewards is Array):
		return ""
	var reward_names: Array[String] = []
	for reward_id in route_rewards:
		var resolved_reward_id := str(reward_id)
		if not UPGRADE_POOL.has(resolved_reward_id):
			continue
		reward_names.append(RunState.get_relic_display_name(resolved_reward_id))
	if reward_names.is_empty():
		return ""
	return "本轮牵引池：%s" % " / ".join(reward_names)

func is_skill_evolution_upgrade(upgrade_id: String) -> bool:
	return upgrade_id.ends_with("_skill_evolution")

func is_archetype_signature_upgrade(upgrade_id: String) -> bool:
	if not UPGRADE_POOL.has(upgrade_id):
		return false
	var upgrade_data: Dictionary = UPGRADE_POOL[upgrade_id]
	return upgrade_data.has("archetypes")

func get_boss_reward_choice_highlight_text(boss_name: String) -> String:
	var lines: Array[String] = []
	lines.append("%s 遗物会决定后续构筑方向，优先看首推、路线命中和当前短板。" % boss_name)
	lines.append("承接 Boss 实战：把刚才最吃紧的走位、容错或输出窗口，转成下一阶段遗物主轴。")
	var best_reward_id := get_best_recommended_upgrade_id()
	if is_compact_choice_layout():
		return build_compact_boss_reward_highlight_text(boss_name, best_reward_id)
	if best_reward_id.is_empty() or not UPGRADE_POOL.has(best_reward_id):
		var boss_guidance := get_boss_reward_round_guidance_text(pending_boss_reward_role)
		if not boss_guidance.is_empty():
			lines.append(boss_guidance)
	else:
		lines.append("首推：%s %s" % [get_relic_badge_text(best_reward_id), RunState.get_relic_display_name(best_reward_id)])
		var source_badges: Array[String] = []
		source_badges.append(get_boss_reward_recommendation_source_badge_text(best_reward_id, pending_boss_reward_role))
		source_badges.append(get_boss_reward_bonus_source_badge_text(best_reward_id))
		var source_text := get_inline_summary_text(source_badges, get_boss_reward_focus_text(best_reward_id), get_boss_reward_recommendation_brief_text(best_reward_id, pending_boss_reward_role), "", " | ")
		append_unique_text_line(lines, source_text)
		var boss_exposure_text := get_current_boss_reward_exposure_text()
		if not boss_exposure_text.is_empty():
			lines.append(boss_exposure_text)
		var boss_response_text := get_current_boss_reward_response_text(best_reward_id)
		if not boss_response_text.is_empty():
			lines.append(boss_response_text)
		lines.append("家族：" + get_relic_family_summary_text(best_reward_id))
		if is_route_aligned_reward(best_reward_id):
			lines.append("路线：契约牵引命中，优先级上升。")
	if not pact_reward_bias.is_empty():
		lines.append(get_route_reward_lock_text())
		var route_pool_text := get_route_reward_pool_text()
		if not route_pool_text.is_empty():
			lines.append(route_pool_text)
	return "\n".join(lines)

func build_compact_boss_reward_highlight_text(boss_name: String, best_reward_id: String) -> String:
	var lines: Array[String] = []
	if best_reward_id.is_empty() or not UPGRADE_POOL.has(best_reward_id):
		lines.append("%s遗物：优先补刚才最吃紧的短板。" % boss_name)
		var boss_guidance := get_boss_reward_round_guidance_text(pending_boss_reward_role)
		if not boss_guidance.is_empty():
			lines.append(ellipsize_summary_line(boss_guidance, 42))
		return "\n".join(lines)
	lines.append("%s遗物：首推 %s" % [boss_name, RunState.get_relic_display_name(best_reward_id)])
	var decision_parts: Array[String] = []
	append_unique_text_line(decision_parts, get_boss_reward_focus_text(best_reward_id))
	append_unique_text_line(decision_parts, get_boss_reward_recommendation_brief_text(best_reward_id, pending_boss_reward_role))
	if is_route_aligned_reward(best_reward_id):
		append_unique_text_line(decision_parts, "路线命中")
	if not decision_parts.is_empty():
		lines.append(ellipsize_summary_line(" / ".join(decision_parts), 42))
	var boss_response_text := get_current_boss_reward_response_text(best_reward_id)
	if boss_response_text.is_empty():
		boss_response_text = get_current_boss_reward_exposure_text()
	if not boss_response_text.is_empty():
		lines.append(ellipsize_summary_line(strip_event_detail_prefix(boss_response_text), 42))
	if lines.size() > 3:
		lines.resize(3)
	return "\n".join(lines)

func get_current_boss_reward_exposure_text() -> String:
	if not pending_boss_reward:
		return ""
	var boss_damage := maxi(run_damage_taken_total - wave_started_damage_total, 0)
	var payload := get_recent_damage_summary_payload()
	var last_source_tag := str(payload.get("last_source_tag", ""))
	var last_source_text := str(payload.get("last_source_text", ""))
	if boss_damage <= 0 and last_source_tag.is_empty():
		return "刚才暴露：Boss 战没有明显承伤，优先选择能放大当前输出节奏的遗物。"
	if last_source_text.is_empty():
		last_source_text = "Boss 压力"
	if boss_damage >= 4:
		return "刚才暴露：Boss 战承伤 %d，主要压力来自%s。" % [boss_damage, last_source_text]
	if boss_damage > 0:
		return "刚才暴露：Boss 战承伤 %d，%s需要更稳的应对窗口。" % [boss_damage, last_source_text]
	return ""

func get_current_boss_reward_response_text(relic_id: String) -> String:
	if not pending_boss_reward or relic_id.is_empty():
		return ""
	var boss_damage := maxi(run_damage_taken_total - wave_started_damage_total, 0)
	var payload := get_recent_damage_summary_payload()
	var last_source_tag := str(payload.get("last_source_tag", ""))
	if boss_damage <= 0 and last_source_tag.is_empty():
		match relic_id:
			"echo_prism":
				return "回应：把干净的技能释放继续放大成清场火力。"
			"rift_heart":
				return "回应：把稳定普攻节奏滚成持续散射输出。"
			"tempo_reactor":
				return "回应：继续放大机动、射速和技能循环。"
			_:
				return ""
	match relic_id:
		"phoenix_feather":
			return "回应：给下一次 Boss 高压节点一次硬容错，避免单次失误直接终结。"
		"titan_core":
			if last_source_tag == "boss_contact" or last_source_tag == "melee_contact" or boss_damage >= 3:
				return "回应：用更高生命和基础伤害稳住正面换血。"
		"tempo_reactor":
			if last_source_tag == "boss_projectile" or last_source_tag == "ranged_projectile" or last_source_tag == "bomber_blast" or last_source_tag == "bomber_shrapnel" or last_source_tag == "skirmisher_contact":
				return "回应：用移速和循环缩短弹幕、追压和补援造成的走位压力。"
		"echo_prism":
			return "回应：把主动技能变成额外清场火力，缩短 Boss 补援停留时间。"
		"mirror_sigil":
			if last_source_tag == "boss_projectile" or last_source_tag == "boss_contact" or last_source_tag == "skirmisher_contact":
				return "回应：用技能后无伤窗口重置站位，再接安全反打。"
		"rift_heart":
			return "回应：补持续普攻输出，让 Boss 战拖长时仍有稳定伤害来源。"
	return ""

func update_upgrade_highlight() -> void:
	upgrade_panel.modulate = Color.WHITE
	if pending_boss_reward:
		var boss_name := RunState.get_boss_display_name(pending_boss_reward_role)
		safe_set_text(upgrade_title_label, "选择 %s 的遗物" % boss_name)
		if upgrade_title_label != null and is_instance_valid(upgrade_title_label):
			upgrade_title_label.add_theme_color_override("font_color", Color(1.0, 0.760784, 0.47451, 1.0))
		var reward_hint := get_boss_reward_choice_highlight_text(boss_name)
		safe_set_text(upgrade_highlight_label, reward_hint)
		if upgrade_highlight_label != null and is_instance_valid(upgrade_highlight_label):
			upgrade_highlight_label.add_theme_color_override("font_color", Color(1.0, 0.847059, 0.662745, 1.0))
		return

	if is_beginner_upgrade_choice():
		safe_set_text(upgrade_title_label, "第一次强化：先补最明显短板")
		if upgrade_title_label != null and is_instance_valid(upgrade_title_label):
			upgrade_title_label.add_theme_color_override("font_color", Color(0.984314, 0.933333, 0.733333, 1.0))
		safe_set_text(upgrade_highlight_label, get_beginner_upgrade_highlight_text())
		if upgrade_highlight_label != null and is_instance_valid(upgrade_highlight_label):
			upgrade_highlight_label.add_theme_color_override("font_color", Color(0.984314, 0.87451, 0.662745, 1.0))
		return

	var relic_followup_highlight := get_relic_followup_upgrade_highlight_text()
	if not relic_followup_highlight.is_empty():
		safe_set_text(upgrade_title_label, "遗物后续成长")
		if upgrade_title_label != null and is_instance_valid(upgrade_title_label):
			upgrade_title_label.add_theme_color_override("font_color", Color(0.960784, 0.815686, 0.560784, 1.0))
		safe_set_text(upgrade_highlight_label, relic_followup_highlight)
		if upgrade_highlight_label != null and is_instance_valid(upgrade_highlight_label):
			upgrade_highlight_label.add_theme_color_override("font_color", Color(1.0, 0.847059, 0.662745, 1.0))
		return

	var route_growth_highlight := get_route_growth_upgrade_highlight_text()
	if not route_growth_highlight.is_empty():
		safe_set_text(upgrade_title_label, "契约后续成长")
		if upgrade_title_label != null and is_instance_valid(upgrade_title_label):
			upgrade_title_label.add_theme_color_override("font_color", get_route_color_for_event_id(get_active_contract_event_id()))
		safe_set_text(upgrade_highlight_label, route_growth_highlight)
		if upgrade_highlight_label != null and is_instance_valid(upgrade_highlight_label):
			upgrade_highlight_label.add_theme_color_override("font_color", Color(1.0, 0.847059, 0.662745, 1.0))
		return

	var boss_prep_highlight := get_boss_prep_upgrade_highlight_text()
	if not boss_prep_highlight.is_empty():
		safe_set_text(upgrade_title_label, "Boss 前最后一次强化")
		if upgrade_title_label != null and is_instance_valid(upgrade_title_label):
			upgrade_title_label.add_theme_color_override("font_color", Color(1.0, 0.760784, 0.47451, 1.0))
		safe_set_text(upgrade_highlight_label, boss_prep_highlight)
		if upgrade_highlight_label != null and is_instance_valid(upgrade_highlight_label):
			upgrade_highlight_label.add_theme_color_override("font_color", Color(1.0, 0.847059, 0.662745, 1.0))
		return

	var has_evolution := false
	var has_signature_upgrade := false
	var best_rarity := "common"
	for upgrade_id in current_upgrade_choices:
		if is_skill_evolution_upgrade(upgrade_id):
			has_evolution = true
		elif is_archetype_signature_upgrade(upgrade_id):
			has_signature_upgrade = true
		var rarity := str(UPGRADE_POOL[upgrade_id].get("rarity", "common"))
		if rarity == "epic":
			best_rarity = "epic"
		elif rarity == "rare" and best_rarity == "common":
			best_rarity = "rare"

	if has_evolution:
		safe_set_text(upgrade_title_label, "选择一项技能进化")
		if upgrade_title_label != null and is_instance_valid(upgrade_title_label):
			upgrade_title_label.add_theme_color_override("font_color", Color(1.0, 0.768627, 0.509804, 1.0))
		safe_set_text(upgrade_highlight_label, "史诗进化已出现：优先判断它是否能直接改变你的核心输出方式。")
		if upgrade_highlight_label != null and is_instance_valid(upgrade_highlight_label):
			upgrade_highlight_label.add_theme_color_override("font_color", Color(1.0, 0.854902, 0.666667, 1.0))
		return

	if has_signature_upgrade and best_rarity != "epic":
		safe_set_text(upgrade_title_label, "选择一项职业强化")
		if upgrade_title_label != null and is_instance_valid(upgrade_title_label):
			upgrade_title_label.add_theme_color_override("font_color", Color(0.992157, 0.839216, 0.580392, 1.0))
		safe_set_text(upgrade_highlight_label, "本次出现职业专属强化：它会更直接决定当前角色的流派方向。")
		if upgrade_highlight_label != null and is_instance_valid(upgrade_highlight_label):
			upgrade_highlight_label.add_theme_color_override("font_color", Color(0.984314, 0.862745, 0.662745, 1.0))
		return

	match best_rarity:
		"epic":
			safe_set_text(upgrade_title_label, "选择一项史诗强化")
			if upgrade_title_label != null and is_instance_valid(upgrade_title_label):
				upgrade_title_label.add_theme_color_override("font_color", Color(0.92549, 0.729412, 1.0, 1.0))
			safe_set_text(upgrade_highlight_label, "本次出现史诗强化：它会显著改变本局构筑节奏。")
			if upgrade_highlight_label != null and is_instance_valid(upgrade_highlight_label):
				upgrade_highlight_label.add_theme_color_override("font_color", Color(0.92549, 0.8, 1.0, 1.0))
		"rare":
			safe_set_text(upgrade_title_label, "选择一项强化")
			if upgrade_title_label != null and is_instance_valid(upgrade_title_label):
				upgrade_title_label.add_theme_color_override("font_color", Color(0.733333, 0.87451, 1.0, 1.0))
			safe_set_text(upgrade_highlight_label, "本次出现稀有强化：可以更明确地拉开你的成长方向。")
			if upgrade_highlight_label != null and is_instance_valid(upgrade_highlight_label):
				upgrade_highlight_label.add_theme_color_override("font_color", Color(0.772549, 0.87451, 0.980392, 1.0))
		_:
			safe_set_text(upgrade_title_label, "选择一个强化")
			if upgrade_title_label != null and is_instance_valid(upgrade_title_label):
				upgrade_title_label.add_theme_color_override("font_color", Color.WHITE)
			safe_set_text(upgrade_highlight_label, "普通强化更适合稳定补强，用来补短板最稳。")
			if upgrade_highlight_label != null and is_instance_valid(upgrade_highlight_label):
				upgrade_highlight_label.add_theme_color_override("font_color", Color(0.803922, 0.839216, 0.878431, 1.0))

func is_beginner_upgrade_choice() -> bool:
	return RunState.total_runs <= 0 and current_wave <= 2 and not pending_boss_reward

func get_beginner_upgrade_highlight_text() -> String:
	var best_upgrade_id := get_best_recommended_upgrade_id()
	var learned_read_text := get_beginner_upgrade_read_to_pick_text()
	if not best_upgrade_id.is_empty() and get_upgrade_recommendation_score(best_upgrade_id) > 0:
		var upgrade_title := str(UPGRADE_POOL.get(best_upgrade_id, {}).get("title", "推荐强化"))
		return "首选：%s\n%s\n原因：%s\n读法：血线吃紧选生存，清怪慢选伤害/射速，技能救场少选冷却。" % [
			upgrade_title,
			learned_read_text,
			get_upgrade_recommendation_reason(best_upgrade_id)
		]
	return "%s\n读法：血线吃紧选生存，清怪慢选伤害/射速，技能救场少选冷却。\n如果三项都能用，优先拿能立刻解决下一波压力的那张。" % learned_read_text

func get_beginner_upgrade_read_to_pick_text() -> String:
	var next_wave := current_wave + 1
	match current_wave:
		1:
			return "刚学到：近战会被绕圈拉成线；下一波开始出现远程，优先补射速、伤害或移速。"
		2:
			return "刚学到：远程要横向拆火力线；下一波有精英检定，优先补爆发、冷却或容错。"
		3:
			return "刚学到：精英前先清干扰单位；下一波会加入突进压力，优先补移速、技能循环或稳定输出。"
		_:
			return "下一波 W%d：优先拿能处理当前最大压力的强化。" % next_wave

func get_relic_followup_upgrade_highlight_text() -> String:
	var recent_relic_id := get_recent_boss_reward_relic_id()
	if recent_relic_id.is_empty() or pending_boss_reward:
		return ""
	var followup_ids: Array[String] = []
	for upgrade_id in current_upgrade_choices:
		if is_relic_followup_recommendation(upgrade_id):
			followup_ids.append(str(UPGRADE_POOL.get(upgrade_id, {}).get("title", upgrade_id)))
	var priority_text := get_relic_followup_priority_text(recent_relic_id)
	if followup_ids.is_empty():
		var miss_lines: Array[String] = [
			"围绕%s继续成型。" % RunState.get_relic_display_name(recent_relic_id),
			"本轮协同：未命中直接后续，可重抽找主轴强化。"
		]
		var fallback_text := get_relic_followup_fallback_pick_text(recent_relic_id)
		if not fallback_text.is_empty():
			miss_lines.append("备选选择：" + fallback_text)
		if not priority_text.is_empty():
			miss_lines.append(priority_text)
		return "\n".join(miss_lines)
	var lines: Array[String] = [
		"围绕%s继续成型。" % RunState.get_relic_display_name(recent_relic_id),
		"本轮协同：%s" % " / ".join(followup_ids),
		"读法：优先选能放大遗物主轴的强化；若当前血线危险，再改拿保命。"
	]
	if not priority_text.is_empty():
		lines.append(priority_text)
	return "\n".join(lines)

func get_route_growth_upgrade_highlight_text() -> String:
	if pact_reward_bias.is_empty() or pending_boss_reward:
		return ""
	var route_event_id := get_active_contract_event_id()
	var best_upgrade_id := get_best_recommended_upgrade_id()
	var best_title := str(UPGRADE_POOL.get(best_upgrade_id, {}).get("title", "当前首选")) if not best_upgrade_id.is_empty() else "当前首选"
	var recent_relic_id := get_recent_boss_reward_relic_id()
	var relic_line := ""
	if not recent_relic_id.is_empty():
		relic_line = "\n当前遗物：%s，后续强化尽量服务这条主轴。" % RunState.get_relic_display_name(recent_relic_id)
	return "%s已锁定%s遗物牵引。\n本轮首选：%s\n读法：先保证能清掉契约增压后的敌群，再把资源投向该路线的 Boss 遗物。%s" % [
		RunState.get_contract_display_name(route_event_id),
		get_pact_reward_bias_label(),
		best_title,
		relic_line
	]

func get_boss_prep_upgrade_highlight_text() -> String:
	var next_wave := current_wave + 1
	if next_wave <= 0 or next_wave % 5 != 0 or pending_boss_reward:
		return ""
	var boss_role := get_boss_role_for_wave_number(next_wave)
	var lines: Array[String] = []
	lines.append("第 %d 波 Boss：%s" % [next_wave, RunState.get_boss_display_name(boss_role)])
	match boss_role:
		"storm_oracle":
			lines.append("读法：远程星矢和爆裂增援会压中场，二阶段需要保留位移或技能解场。")
		"rift_tyrant":
			lines.append("读法：追袭裂矢和十字裂界会封路，二阶段优先保留撤离路线。")
		_:
			lines.append("读法：冲锋和环形弹幕会交替施压，先稳血线再找输出窗口。")
	lines.append("补强优先：%s。" % get_boss_prep_priority_text(boss_role))
	lines.append("资源预案：%s" % get_boss_prep_resource_plan_text(boss_role))
	return "\n".join(lines)

func roll_boss_reward_choice() -> String:
	var boss_role := pending_boss_reward_role if not pending_boss_reward_role.is_empty() else get_boss_role_for_wave()
	var eligible_boss_rewards := get_eligible_boss_rewards_for_role(boss_role)
	if eligible_boss_rewards.is_empty():
		return ""
	return eligible_boss_rewards[0]

func get_eligible_boss_rewards() -> Array[String]:
	var eligible_boss_rewards: Array[String] = []
	for upgrade_id in UPGRADE_POOL.keys():
		var data: Dictionary = UPGRADE_POOL[upgrade_id]
		if not bool(data.get("boss_reward", false)):
			continue
		if player != null and is_instance_valid(player) and player.has_method("can_receive_upgrade"):
			if not player.can_receive_upgrade(upgrade_id):
				continue
		eligible_boss_rewards.append(upgrade_id)
	return eligible_boss_rewards

func get_eligible_boss_rewards_for_role(boss_role: String) -> Array[String]:
	var ordered_rewards: Array[String] = []
	var fallback_rewards := get_eligible_boss_rewards()
	for reward_id in fallback_rewards:
		if ordered_rewards.has(reward_id):
			continue
		var insert_index := ordered_rewards.size()
		var reward_score := get_boss_reward_offer_score(reward_id, boss_role)
		for index in range(ordered_rewards.size()):
			if reward_score > get_boss_reward_offer_score(ordered_rewards[index], boss_role):
				insert_index = index
				break
		ordered_rewards.insert(insert_index, reward_id)
	return ordered_rewards

func apply_boss_reward_bonus_effect(reward_id: String) -> void:
	var bonus_parts := get_boss_reward_bonus_parts(reward_id)
	if bonus_parts.is_empty() or player == null or not is_instance_valid(player):
		return
	for bonus_part in bonus_parts:
		match bonus_part:
			"附带护佑":
				player.apply_guard_pickup(1.2)
				if player.has_method("show_status_text"):
					player.show_status_text("遗物护佑", Color(0.588235, 0.905882, 1.0, 1.0))
			"额外生命":
				player.upgrade_max_health()
			"额外移速":
				player.upgrade_speed()
			"额外技能威力":
				player.upgrade_skill_power()
			"额外子弹伤害":
				player.upgrade_bullet_damage()
	if not bonus_parts.is_empty():
		var reward_record_parts: Array[String] = []
		reward_record_parts.append(RunState.get_relic_display_name(reward_id))
		var reward_source_badge := get_boss_reward_bonus_source_badge_text(reward_id)
		if not reward_source_badge.is_empty():
			reward_record_parts.append(reward_source_badge)
		reward_record_parts.append("、".join(bonus_parts))
		push_run_record_message("遗物收益：%s" % " + ".join(reward_record_parts))

func can_offer_boss_reward(reward_id: String) -> bool:
	if not UPGRADE_POOL.has(reward_id):
		return false
	var data: Dictionary = UPGRADE_POOL[reward_id]
	if not bool(data.get("boss_reward", false)):
		return false
	if player != null and is_instance_valid(player) and player.has_method("can_receive_upgrade"):
		return player.can_receive_upgrade(reward_id)
	return true

func pause_game() -> void:
	if is_game_over or is_choosing_upgrade:
		return
	if is_choosing_event:
		return
	apply_modal_responsive_layout()
	reset_pause_danger_buttons()
	update_pause_settings_buttons()
	is_paused_game = true
	get_tree().paused = true
	apply_touch_controls_visibility_setting(false)
	set_pause_screen_visible(true)
	safe_set_text(pause_hint_label, get_pause_hint_text())
	safe_set_text(hint_label, "游戏已暂停")
	apply_threat_preview("暂停中：恢复后继续处理当前波次压力。")

func resume_game() -> void:
	if is_game_over:
		return
	is_paused_game = false
	reset_pause_danger_buttons()
	get_tree().paused = false
	set_pause_screen_visible(false)
	apply_touch_controls_visibility_setting(true)
	safe_set_text(hint_label, get_run_control_hint_text())
	update_threat_preview()

func initialize_run() -> void:
	is_game_over = false
	is_waiting_for_next_wave = false
	is_choosing_upgrade = false
	is_choosing_event = false
	is_paused_game = false
	current_wave = 1
	kill_count = 0
	elapsed_time = 0.0
	essence_count = 0
	reroll_cost = 3
	current_upgrade_choices.clear()
	current_event_choices.clear()
	triggered_event_waves.clear()
	run_contract_choice_waves.clear()
	recent_event_choice_id = ""
	recent_event_choice_wave = -1
	recent_event_check_completed_waves.clear()
	recent_event_check_correction_id = ""
	relic_followup_guarantee_relic_id = ""
	defeated_boss_waves.clear()
	run_selected_upgrades.clear()
	run_selected_upgrade_counts.clear()
	run_selected_relics.clear()
	run_route_aligned_relics.clear()
	run_relic_synergy_hit_count = 0
	run_relic_synergy_guarantee_count = 0
	run_relic_synergy_miss_count = 0
	last_relic_synergy_miss_key = ""
	run_event_correction_hit_count = 0
	run_event_correction_miss_count = 0
	last_event_correction_miss_key = ""
	run_boss_prep_hit_count = 0
	run_boss_prep_miss_count = 0
	last_boss_prep_miss_key = ""
	run_damage_taken_total = 0
	run_healing_received_total = 0
	run_critical_health_events = 0
	wave_started_at_time = 0.0
	wave_started_damage_total = 0
	run_pickup_counts = {
		"essence": 0,
		"healing": 0,
		"skill": 0,
		"ward": 0,
		"frenzy": 0
	}
	run_pickup_deferred_counts = {
		"healing": 0,
		"skill": 0,
		"ward": 0,
		"frenzy": 0
	}
	run_pickup_deferred_context_counts = {
		"boss_phase": 0,
		"boss_support": 0,
		"pact_wave": 0,
		"free": 0
	}
	run_paid_rerolls_used = 0
	run_free_rerolls_used = 0
	run_low_health_time_seconds = 0.0
	run_min_health_ratio = 1.0
	run_last_health_value = -1
	run_last_max_health_value = -1
	early_kill_chain_count = 0
	early_kill_chain_last_msec = 0
	early_kill_chain_last_notice_count = 0
	recent_damage_events.clear()
	last_damage_source_hint_at = -10.0
	last_damage_source_hint_tag = ""
	current_danger_window_started_at = -1.0
	recent_boss_warning_text = ""
	pact_resource_cue_wave = -1
	boss_support_resource_cue_wave = -1
	first_event_supply_granted = false
	starting_essence_from_blessing = 0
	starting_meta_blessing_notice_shown = false
	clear_threat_preview_override()
	clear_pact_wave_effects()
	pact_reward_bias = ""
	clear_pending_wave_spawns()
	wave_timer_mode = WAVE_TIMER_MODE_IDLE
	game_over_label.visible = false
	game_over_stats.visible = false
	restart_button.visible = false
	menu_button.visible = false
	set_game_over_screen_visible(false)
	set_combat_hud_visible(true)
	set_pause_screen_visible(false)
	set_choice_screen_visible(false)
	event_panel.visible = false
	upgrade_panel.visible = false
	pending_boss_reward = false
	pending_boss_reward_role = ""
	latest_unlock_message = ""
	run_record_messages.clear()
	free_rerolls_remaining = 1 if RunState.has_storm_mastery() else 0
	hide_boss_ui()
	wave_timer.stop()
	clear_existing_enemies()
	apply_threat_preview("")
	_on_player_health_changed(player.current_health, player.max_health)
	update_wave_label()
	update_kill_label()
	update_time_label()
	update_essence_label()
	update_player_status_labels()
	refresh_upgrade_buttons()
	update_touch_action_buttons()
	safe_set_text(hint_label, get_run_control_hint_text())
	if free_rerolls_remaining > 0:
		safe_set_text(hint_label, "风暴预案已就绪：本局首次强化可免费重抽 1 次")
	call_deferred("show_starting_meta_blessing_notice")
	spawn_wave(current_wave + 2)

func clear_existing_enemies() -> void:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy != null and is_instance_valid(enemy):
			enemy.queue_free()

func format_time(total_seconds: float) -> String:
	var total: int = int(total_seconds)
	var minutes: int = total / 60
	var seconds: int = total % 60
	return "%02d:%02d" % [minutes, seconds]
