extends Control

const GAME_SCENE_PATH := "res://scenes/main/Main.tscn"
const ARCHETYPE_ORDER := ["warden", "ranger", "arcanist", "tempest"]
const CONTRACT_THEME_COLORS := {
	"blood_pact": Color(1.0, 0.564706, 0.458824, 1.0),
	"storm_pact": Color(0.505882, 0.87451, 1.0, 1.0),
	"rift_pact": Color(0.788235, 0.568627, 1.0, 1.0)
}

func get_project_version_text() -> String:
	var version := str(ProjectSettings.get_setting("application/config/version", "0.1.0"))
	if version.is_empty():
		version = "0.1.0"
	return "版本：v%s" % version

@onready var glow: ColorRect = $Glow
@onready var panel: Panel = $Panel
@onready var fade_overlay: ColorRect = $FadeOverlay

var is_transitioning: bool = false
var transition_start_button_text: String = ""
var transition_status_label: Label = null
var selected_archetype_id: String = "warden"
var selected_contract_id: String = "blood_pact"
var pending_archetype_id: String = "warden"
var is_confirming_reset: bool = false
var recently_purchased_blessing_id: String = ""

var home_root: Control = null
var home_archetype_name_label: Label = null
var home_contract_label: Label = null
var home_meta_label: Label = null
var home_records_label: Label = null
var open_archetype_button: Button = null
var open_camp_button: Button = null
var open_report_button: Button = null
var start_game_button: Button = null
var quit_game_button: Button = null
var home_root_margin: MarginContainer = null
var home_frame: VBoxContainer = null
var home_hero_box: VBoxContainer = null
var home_title_label: Label = null
var home_subtitle_label: Label = null
var home_brief_title_label: Label = null
var home_main_margin: MarginContainer = null
var home_content_row: HBoxContainer = null
var home_left_column: VBoxContainer = null
var home_right_column: VBoxContainer = null
var home_action_title_label: Label = null
var home_settings_hint_label: Label = null
var home_utility_column: VBoxContainer = null
var home_action_column: VBoxContainer = null
var home_action_spacer: Control = null

var archetype_overlay: Control = null
var archetype_card: PanelContainer = null
var archetype_title_label: Label = null
var archetype_subtitle_label: Label = null
var archetype_grid: GridContainer = null
var archetype_detail_panel: PanelContainer = null
var archetype_detail_label: Label = null
var archetype_actions: HBoxContainer = null
var archetype_confirm_button: Button = null
var archetype_cancel_button: Button = null
var archetype_buttons: Dictionary = {}

var camp_overlay: Control = null
var camp_card: PanelContainer = null
var camp_title_label: Label = null
var camp_meta_label: Label = null
var camp_hint_panel: PanelContainer = null
var camp_hint_label: Label = null
var camp_blessing_grid: GridContainer = null
var camp_actions: HBoxContainer = null
var camp_reset_button: Button = null
var camp_close_button: Button = null
var blessing_buttons: Dictionary = {}

var report_overlay: Control = null
var report_card: PanelContainer = null
var report_title_label: Label = null
var report_summary_panel: PanelContainer = null
var report_summary_label: Label = null
var report_text_label: RichTextLabel = null
var report_close_button: Button = null

func _ready() -> void:
	get_tree().paused = false
	if not get_viewport().size_changed.is_connected(_on_viewport_size_changed):
		get_viewport().size_changed.connect(_on_viewport_size_changed)
	selected_archetype_id = RunState.selected_archetype_id
	if not RunState.is_archetype_unlocked(selected_archetype_id):
		selected_archetype_id = RunState.get_default_archetype_id()
	pending_archetype_id = selected_archetype_id
	setup_base_chrome()
	hide_legacy_panel_children()
	build_menu_ui()
	refresh_all()
	await get_tree().process_frame
	consume_pending_menu_focus()
	prepare_intro_state()
	if should_launch_mobile_smoke_panel():
		call_deferred("launch_mobile_smoke_game_scene")
		return
	play_intro()

func should_launch_mobile_smoke_panel() -> bool:
	return get_mobile_smoke_panel_mode() != ""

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

func launch_mobile_smoke_game_scene() -> void:
	RunState.set_selected_archetype(selected_archetype_id)
	get_tree().change_scene_to_file(GAME_SCENE_PATH)

func consume_pending_menu_focus() -> void:
	var focus_id := RunState.consume_menu_focus()
	if focus_id == "camp":
		_on_open_camp_pressed()

func setup_base_chrome() -> void:
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = 0.0
	panel.offset_top = 0.0
	panel.offset_right = 0.0
	panel.offset_bottom = 0.0
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())

	glow.anchor_left = 0.5
	glow.anchor_top = 0.0
	glow.anchor_right = 0.5
	glow.anchor_bottom = 0.0
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glow.color = Color(0.094118, 0.133333, 0.215686, 0.42)
	apply_home_glow_layout(is_compact_home_layout())
	setup_transition_status_label()

func setup_transition_status_label() -> void:
	fade_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var center := CenterContainer.new()
	center.name = "TransitionStatusCenter"
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	apply_full_rect_layout(center)
	fade_overlay.add_child(center)

	transition_status_label = Label.new()
	transition_status_label.text = "正在进入地牢..."
	transition_status_label.visible = false
	transition_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	transition_status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	transition_status_label.add_theme_font_size_override("font_size", 24)
	transition_status_label.add_theme_color_override("font_color", Color(0.984314, 0.933333, 0.8, 1.0))
	transition_status_label.add_theme_color_override("font_shadow_color", Color(0.015686, 0.023529, 0.043137, 0.95))
	transition_status_label.add_theme_constant_override("shadow_offset_x", 0)
	transition_status_label.add_theme_constant_override("shadow_offset_y", 2)
	center.add_child(transition_status_label)

func hide_legacy_panel_children() -> void:
	for child in panel.get_children():
		child.visible = false

func build_menu_ui() -> void:
	home_root = Control.new()
	home_root.name = "HomeRoot"
	apply_full_rect_layout(home_root)
	panel.add_child(home_root)

	home_root_margin = MarginContainer.new()
	home_root_margin.name = "RootMargin"
	apply_full_rect_layout(home_root_margin)
	home_root_margin.add_theme_constant_override("margin_left", 22)
	home_root_margin.add_theme_constant_override("margin_top", 22)
	home_root_margin.add_theme_constant_override("margin_right", 22)
	home_root_margin.add_theme_constant_override("margin_bottom", 22)
	home_root.add_child(home_root_margin)

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	home_root_margin.add_child(center)

	home_frame = VBoxContainer.new()
	home_frame.name = "RootContent"
	home_frame.custom_minimum_size = Vector2(980, 560)
	home_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	home_frame.add_theme_constant_override("separation", 18)
	center.add_child(home_frame)

	home_hero_box = VBoxContainer.new()
	home_hero_box.name = "HeroBox"
	home_hero_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home_hero_box.add_theme_constant_override("separation", 8)
	home_frame.add_child(home_hero_box)

	home_title_label = Label.new()
	home_title_label.text = "地牢试炼"
	home_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	home_title_label.add_theme_font_size_override("font_size", 50)
	home_title_label.add_theme_color_override("font_color", Color(0.984314, 0.933333, 0.8, 1.0))
	home_hero_box.add_child(home_title_label)

	home_subtitle_label = Label.new()
	home_subtitle_label.text = "横屏手游准备页，左看配置，右侧直接操作。"
	home_subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	home_subtitle_label.add_theme_font_size_override("font_size", 20)
	home_subtitle_label.add_theme_color_override("font_color", Color(0.796078, 0.839216, 0.913725, 1.0))
	home_hero_box.add_child(home_subtitle_label)

	var main_card := PanelContainer.new()
	main_card.name = "MainCard"
	main_card.custom_minimum_size = Vector2(0, 0)
	main_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_card.add_theme_stylebox_override("panel", make_panel_stylebox(
		Color(0.117647, 0.14902, 0.227451, 0.94),
		Color(0.286275, 0.392157, 0.592157, 0.94),
		20,
		2
	))
	home_frame.add_child(main_card)

	home_main_margin = MarginContainer.new()
	apply_full_rect_layout(home_main_margin)
	home_main_margin.add_theme_constant_override("margin_left", 22)
	home_main_margin.add_theme_constant_override("margin_top", 22)
	home_main_margin.add_theme_constant_override("margin_right", 22)
	home_main_margin.add_theme_constant_override("margin_bottom", 22)
	main_card.add_child(home_main_margin)

	var main_content := VBoxContainer.new()
	main_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_content.add_theme_constant_override("separation", 16)
	home_main_margin.add_child(main_content)

	home_content_row = HBoxContainer.new()
	home_content_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home_content_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	home_content_row.add_theme_constant_override("separation", 18)
	main_content.add_child(home_content_row)

	home_left_column = VBoxContainer.new()
	home_left_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home_left_column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	home_left_column.add_theme_constant_override("separation", 14)
	home_content_row.add_child(home_left_column)

	var current_label := Label.new()
	current_label.text = "本局出击配置"
	current_label.add_theme_font_size_override("font_size", 18)
	current_label.add_theme_color_override("font_color", Color(0.968627, 0.87451, 0.670588, 1.0))
	home_left_column.add_child(current_label)

	home_archetype_name_label = Label.new()
	home_archetype_name_label.add_theme_font_size_override("font_size", 40)
	home_archetype_name_label.add_theme_color_override("font_color", Color(1.0, 0.945098, 0.835294, 1.0))
	home_left_column.add_child(home_archetype_name_label)

	var route_card := PanelContainer.new()
	route_card.add_theme_stylebox_override("panel", make_panel_stylebox(
		Color(0.109804, 0.137255, 0.207843, 0.92),
		Color(0.211765, 0.270588, 0.407843, 0.92),
		14,
		1
	))
	home_left_column.add_child(route_card)

	var route_margin := MarginContainer.new()
	apply_full_rect_layout(route_margin)
	route_margin.add_theme_constant_override("margin_left", 18)
	route_margin.add_theme_constant_override("margin_top", 14)
	route_margin.add_theme_constant_override("margin_right", 18)
	route_margin.add_theme_constant_override("margin_bottom", 14)
	route_card.add_child(route_margin)

	home_contract_label = Label.new()
	home_contract_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	home_contract_label.add_theme_font_size_override("font_size", 18)
	route_margin.add_child(home_contract_label)

	var quick_brief := PanelContainer.new()
	quick_brief.add_theme_stylebox_override("panel", make_panel_stylebox(
		Color(0.082353, 0.117647, 0.180392, 0.96),
		Color(0.239216, 0.313726, 0.466667, 0.92),
		16,
		1
	))
	quick_brief.size_flags_vertical = Control.SIZE_EXPAND_FILL
	home_left_column.add_child(quick_brief)

	var quick_brief_margin := MarginContainer.new()
	apply_full_rect_layout(quick_brief_margin)
	quick_brief_margin.add_theme_constant_override("margin_left", 18)
	quick_brief_margin.add_theme_constant_override("margin_top", 14)
	quick_brief_margin.add_theme_constant_override("margin_right", 18)
	quick_brief_margin.add_theme_constant_override("margin_bottom", 14)
	quick_brief.add_child(quick_brief_margin)

	var quick_brief_content := VBoxContainer.new()
	quick_brief_content.add_theme_constant_override("separation", 8)
	quick_brief_margin.add_child(quick_brief_content)

	home_brief_title_label = Label.new()
	home_brief_title_label.text = "收起的战报摘要"
	home_brief_title_label.add_theme_font_size_override("font_size", 17)
	home_brief_title_label.add_theme_color_override("font_color", Color(0.968627, 0.87451, 0.670588, 1.0))
	quick_brief_content.add_child(home_brief_title_label)

	home_meta_label = Label.new()
	home_meta_label.add_theme_font_size_override("font_size", 19)
	home_meta_label.add_theme_color_override("font_color", Color(0.407843, 0.901961, 0.960784, 1.0))
	quick_brief_content.add_child(home_meta_label)

	home_records_label = Label.new()
	home_records_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	home_records_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	home_records_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	home_records_label.add_theme_font_size_override("font_size", 16)
	home_records_label.add_theme_color_override("font_color", Color(0.854902, 0.901961, 0.972549, 1.0))
	quick_brief_content.add_child(home_records_label)

	home_right_column = VBoxContainer.new()
	home_right_column.custom_minimum_size = Vector2(300, 0)
	home_right_column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	home_right_column.add_theme_constant_override("separation", 12)
	home_content_row.add_child(home_right_column)

	home_action_title_label = Label.new()
	home_action_title_label.text = "快速操作"
	home_action_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	home_action_title_label.add_theme_font_size_override("font_size", 18)
	home_action_title_label.add_theme_color_override("font_color", Color(0.968627, 0.87451, 0.670588, 1.0))
	home_right_column.add_child(home_action_title_label)

	home_utility_column = VBoxContainer.new()
	home_utility_column.add_theme_constant_override("separation", 12)
	home_right_column.add_child(home_utility_column)

	open_archetype_button = Button.new()
	open_archetype_button.text = "选择职业"
	open_archetype_button.custom_minimum_size = Vector2(0, 54)
	open_archetype_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	style_button(open_archetype_button, "accent")
	open_archetype_button.pressed.connect(_on_open_archetype_pressed)
	home_utility_column.add_child(open_archetype_button)

	open_camp_button = Button.new()
	open_camp_button.text = "营地成长"
	open_camp_button.custom_minimum_size = Vector2(0, 54)
	open_camp_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	style_button(open_camp_button, "secondary")
	open_camp_button.pressed.connect(_on_open_camp_pressed)
	home_utility_column.add_child(open_camp_button)

	open_report_button = Button.new()
	open_report_button.text = "展开完整战报"
	open_report_button.custom_minimum_size = Vector2(0, 50)
	open_report_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	style_button(open_report_button, "secondary")
	open_report_button.pressed.connect(_on_open_report_pressed)
	home_utility_column.add_child(open_report_button)

	home_settings_hint_label = Label.new()
	home_settings_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	home_settings_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	home_settings_hint_label.add_theme_font_size_override("font_size", 14)
	home_settings_hint_label.add_theme_color_override("font_color", Color(0.756863, 0.823529, 0.917647, 0.92))
	home_right_column.add_child(home_settings_hint_label)

	home_action_spacer = Control.new()
	home_action_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	home_right_column.add_child(home_action_spacer)

	home_action_column = VBoxContainer.new()
	home_action_column.add_theme_constant_override("separation", 12)
	home_right_column.add_child(home_action_column)

	start_game_button = Button.new()
	start_game_button.text = "开始游戏"
	start_game_button.custom_minimum_size = Vector2(0, 66)
	start_game_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	style_button(start_game_button, "primary")
	start_game_button.pressed.connect(_on_start_button_pressed)
	home_action_column.add_child(start_game_button)

	quit_game_button = Button.new()
	quit_game_button.text = "退出游戏"
	quit_game_button.custom_minimum_size = Vector2(0, 54)
	quit_game_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	style_button(quit_game_button, "ghost")
	quit_game_button.pressed.connect(_on_quit_button_pressed)
	home_action_column.add_child(quit_game_button)

	build_archetype_overlay(self)
	build_camp_overlay(self)
	build_report_overlay(self)
	apply_home_responsive_layout()

func build_archetype_overlay(parent: Control) -> void:
	archetype_overlay = create_overlay_root("ArchetypeOverlay", parent, _on_archetype_backdrop_gui_input)
	archetype_card = create_center_card(archetype_overlay, Vector2(760, 500))

	var margin := create_card_margin(archetype_card, 24, 20, 24, 20)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 16)
	margin.add_child(content)

	archetype_title_label = Label.new()
	archetype_title_label.text = "选择职业"
	archetype_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	archetype_title_label.add_theme_font_size_override("font_size", 34)
	archetype_title_label.add_theme_color_override("font_color", Color(0.984314, 0.933333, 0.8, 1.0))
	content.add_child(archetype_title_label)

	archetype_subtitle_label = Label.new()
	archetype_subtitle_label.text = "先预览，再确认，确认后返回首页。"
	archetype_subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	archetype_subtitle_label.add_theme_font_size_override("font_size", 18)
	archetype_subtitle_label.add_theme_color_override("font_color", Color(0.780392, 0.823529, 0.898039, 1.0))
	content.add_child(archetype_subtitle_label)

	archetype_grid = GridContainer.new()
	archetype_grid.columns = 2
	archetype_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	archetype_grid.add_theme_constant_override("h_separation", 14)
	archetype_grid.add_theme_constant_override("v_separation", 14)
	content.add_child(archetype_grid)

	for archetype_id in ARCHETYPE_ORDER:
		var button := Button.new()
		button.custom_minimum_size = Vector2(0, 72)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_on_archetype_option_pressed.bind(archetype_id))
		archetype_grid.add_child(button)
		archetype_buttons[archetype_id] = button

	archetype_detail_panel = PanelContainer.new()
	archetype_detail_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	archetype_detail_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	archetype_detail_panel.add_theme_stylebox_override("panel", make_panel_stylebox(
		Color(0.105882, 0.129412, 0.196078, 0.94),
		Color(0.239216, 0.301961, 0.447059, 0.9),
		14,
		1
	))
	content.add_child(archetype_detail_panel)

	var detail_margin := create_card_margin(archetype_detail_panel, 18, 16, 18, 16)
	archetype_detail_label = Label.new()
	archetype_detail_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	archetype_detail_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	archetype_detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	archetype_detail_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	archetype_detail_label.add_theme_font_size_override("font_size", 18)
	archetype_detail_label.add_theme_color_override("font_color", Color(0.87451, 0.917647, 0.980392, 1.0))
	detail_margin.add_child(archetype_detail_label)

	archetype_actions = HBoxContainer.new()
	archetype_actions.add_theme_constant_override("separation", 14)
	content.add_child(archetype_actions)

	archetype_cancel_button = Button.new()
	archetype_cancel_button.text = "返回首页"
	archetype_cancel_button.custom_minimum_size = Vector2(0, 50)
	archetype_cancel_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	style_button(archetype_cancel_button, "ghost")
	archetype_cancel_button.pressed.connect(_on_archetype_cancel_pressed)
	archetype_actions.add_child(archetype_cancel_button)

	archetype_confirm_button = Button.new()
	archetype_confirm_button.text = "确认职业"
	archetype_confirm_button.custom_minimum_size = Vector2(0, 50)
	archetype_confirm_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	style_button(archetype_confirm_button, "primary")
	archetype_confirm_button.pressed.connect(_on_archetype_confirm_pressed)
	archetype_actions.add_child(archetype_confirm_button)

func build_camp_overlay(parent: Control) -> void:
	camp_overlay = create_overlay_root("CampOverlay", parent, _on_camp_backdrop_gui_input)
	camp_card = create_center_card(camp_overlay, Vector2(760, 520))

	var margin := create_card_margin(camp_card, 24, 20, 24, 20)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 14)
	margin.add_child(content)

	camp_title_label = Label.new()
	camp_title_label.text = "营地成长"
	camp_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	camp_title_label.add_theme_font_size_override("font_size", 34)
	camp_title_label.add_theme_color_override("font_color", Color(0.984314, 0.933333, 0.8, 1.0))
	content.add_child(camp_title_label)

	camp_meta_label = Label.new()
	camp_meta_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	camp_meta_label.add_theme_font_size_override("font_size", 20)
	camp_meta_label.add_theme_color_override("font_color", Color(0.407843, 0.901961, 0.960784, 1.0))
	content.add_child(camp_meta_label)

	camp_blessing_grid = GridContainer.new()
	camp_blessing_grid.columns = 2
	camp_blessing_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	camp_blessing_grid.add_theme_constant_override("h_separation", 14)
	camp_blessing_grid.add_theme_constant_override("v_separation", 14)
	content.add_child(camp_blessing_grid)

	for blessing_id in ["health", "speed", "focus", "supply"]:
		var button := Button.new()
		button.custom_minimum_size = Vector2(0, 92)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_on_blessing_button_pressed.bind(blessing_id))
		camp_blessing_grid.add_child(button)
		blessing_buttons[blessing_id] = button

	camp_hint_panel = PanelContainer.new()
	camp_hint_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	camp_hint_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	camp_hint_panel.custom_minimum_size = Vector2(0, 82)
	camp_hint_panel.add_theme_stylebox_override("panel", make_panel_stylebox(
		Color(0.105882, 0.129412, 0.196078, 0.94),
		Color(0.239216, 0.301961, 0.447059, 0.9),
		14,
		1
	))
	content.add_child(camp_hint_panel)

	var hint_margin := create_card_margin(camp_hint_panel, 18, 12, 18, 12)
	camp_hint_label = Label.new()
	camp_hint_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	camp_hint_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	camp_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	camp_hint_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	camp_hint_label.add_theme_font_size_override("font_size", 17)
	camp_hint_label.add_theme_color_override("font_color", Color(0.854902, 0.901961, 0.972549, 1.0))
	camp_hint_label.custom_minimum_size = Vector2(0, 58)
	hint_margin.add_child(camp_hint_label)

	camp_actions = HBoxContainer.new()
	camp_actions.add_theme_constant_override("separation", 14)
	content.add_child(camp_actions)

	camp_reset_button = Button.new()
	camp_reset_button.custom_minimum_size = Vector2(0, 48)
	camp_reset_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	style_button(camp_reset_button, "ghost")
	camp_reset_button.pressed.connect(_on_reset_progress_button_pressed)
	camp_actions.add_child(camp_reset_button)

	camp_close_button = Button.new()
	camp_close_button.text = "返回首页"
	camp_close_button.custom_minimum_size = Vector2(0, 48)
	camp_close_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	style_button(camp_close_button, "primary")
	camp_close_button.pressed.connect(_on_camp_close_pressed)
	camp_actions.add_child(camp_close_button)

func build_report_overlay(parent: Control) -> void:
	report_overlay = create_overlay_root("ReportOverlay", parent, _on_report_backdrop_gui_input)
	report_card = create_center_card(report_overlay, Vector2(760, 540))

	var margin := create_card_margin(report_card, 24, 20, 24, 20)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 14)
	margin.add_child(content)

	report_title_label = Label.new()
	report_title_label.text = "试炼战报"
	report_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	report_title_label.add_theme_font_size_override("font_size", 34)
	report_title_label.add_theme_color_override("font_color", Color(0.984314, 0.933333, 0.8, 1.0))
	content.add_child(report_title_label)

	report_summary_panel = PanelContainer.new()
	report_summary_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	report_summary_panel.add_theme_stylebox_override("panel", make_panel_stylebox(
		Color(0.105882, 0.129412, 0.196078, 0.94),
		Color(0.317647, 0.396078, 0.572549, 0.9),
		14,
		1
	))
	content.add_child(report_summary_panel)

	var summary_margin := MarginContainer.new()
	apply_full_rect_layout(summary_margin)
	apply_card_margin(summary_margin, 16, 10, 16, 10)
	report_summary_panel.add_child(summary_margin)

	report_summary_label = Label.new()
	report_summary_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	report_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	report_summary_label.add_theme_font_size_override("font_size", 15)
	report_summary_label.add_theme_color_override("font_color", Color(0.894118, 0.937255, 1.0, 1.0))
	report_summary_label.add_theme_constant_override("line_spacing", 2)
	summary_margin.add_child(report_summary_label)

	report_text_label = RichTextLabel.new()
	report_text_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	report_text_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	report_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	report_text_label.bbcode_enabled = true
	report_text_label.scroll_active = true
	report_text_label.add_theme_font_size_override("normal_font_size", 17)
	report_text_label.add_theme_color_override("default_color", Color(0.854902, 0.901961, 0.972549, 1.0))
	content.add_child(report_text_label)

	report_close_button = Button.new()
	report_close_button.text = "返回首页"
	report_close_button.custom_minimum_size = Vector2(0, 48)
	style_button(report_close_button, "primary")
	report_close_button.pressed.connect(_on_report_close_pressed)
	content.add_child(report_close_button)

func create_overlay_root(name: String, parent: Control, gui_input_handler: Callable) -> Control:
	var overlay := Control.new()
	overlay.name = name
	overlay.visible = false
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	parent.add_child(overlay)
	apply_viewport_overlay_layout(overlay)
	parent.move_child(overlay, parent.get_child_count() - 1)

	var backdrop := ColorRect.new()
	backdrop.name = "Backdrop"
	apply_full_rect_layout(backdrop)
	backdrop.color = Color(0.031373, 0.043137, 0.070588, 0.8)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	backdrop.gui_input.connect(gui_input_handler)
	overlay.add_child(backdrop)
	return overlay

func create_center_card(parent: Control, size: Vector2) -> PanelContainer:
	var card := PanelContainer.new()
	apply_center_card_layout(card, size)
	card.add_theme_stylebox_override("panel", make_panel_stylebox(
		Color(0.082353, 0.105882, 0.168627, 0.98),
		Color(0.317647, 0.396078, 0.572549, 0.95),
		18,
		2
	))
	parent.add_child(card)
	return card

func create_card_margin(card: Control, left: int, top: int, right: int, bottom: int) -> MarginContainer:
	var margin := MarginContainer.new()
	apply_full_rect_layout(margin)
	apply_card_margin(margin, left, top, right, bottom)
	card.add_child(margin)
	return margin

func apply_card_margin(margin: MarginContainer, left: int, top: int, right: int, bottom: int) -> void:
	if margin == null or not is_instance_valid(margin):
		return
	margin.add_theme_constant_override("margin_left", left)
	margin.add_theme_constant_override("margin_top", top)
	margin.add_theme_constant_override("margin_right", right)
	margin.add_theme_constant_override("margin_bottom", bottom)

func apply_existing_card_margin(card: Control, left: int, top: int, right: int, bottom: int) -> void:
	if card == null or not is_instance_valid(card) or card.get_child_count() <= 0:
		return
	var margin := card.get_child(0) as MarginContainer
	apply_card_margin(margin, left, top, right, bottom)

func apply_full_rect_layout(control: Control) -> void:
	control.set_anchors_preset(Control.PRESET_FULL_RECT)
	control.offset_left = 0.0
	control.offset_top = 0.0
	control.offset_right = 0.0
	control.offset_bottom = 0.0

func apply_viewport_overlay_layout(overlay: Control) -> void:
	overlay.set_anchors_preset(Control.PRESET_TOP_LEFT)
	overlay.offset_left = 0.0
	overlay.offset_top = 0.0
	overlay.offset_right = 0.0
	overlay.offset_bottom = 0.0
	overlay.position = Vector2.ZERO
	overlay.size = get_viewport_rect().size

func apply_center_card_layout(card: Control, card_size: Vector2) -> void:
	var viewport_size := get_viewport_rect().size
	var safe_margin := Vector2(28, 28) if is_compact_home_layout() else Vector2(56, 56)
	var resolved_size := Vector2(
		minf(card_size.x, maxf(viewport_size.x - safe_margin.x * 2.0, 320.0)),
		minf(card_size.y, maxf(viewport_size.y - safe_margin.y * 2.0, 360.0))
	)
	card.set_anchors_preset(Control.PRESET_TOP_LEFT)
	card.size = resolved_size
	card.custom_minimum_size = resolved_size
	card.position = (viewport_size - resolved_size) * 0.5

func safe_set_text(target: Object, value: String) -> void:
	if target == null or not is_instance_valid(target):
		return
	target.set("text", value)

func focus_menu_button(button: Button) -> void:
	if button == null or not is_instance_valid(button):
		return
	if button.disabled or not button.visible:
		return
	button.grab_focus()

func focus_menu_button_deferred(button: Button) -> void:
	call_deferred("focus_menu_button", button)

func get_camp_primary_focus_button() -> Button:
	var recommended_blessing_id := RunState.get_recommended_blessing_id(selected_archetype_id, selected_contract_id)
	var recommended_button: Button = blessing_buttons.get(recommended_blessing_id, null)
	if recommended_button != null and is_instance_valid(recommended_button) and not recommended_button.disabled:
		return recommended_button
	return camp_close_button

func make_panel_stylebox(background: Color, border: Color, radius: int, border_width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_corner_radius_all(radius)
	style.set_border_width_all(border_width)
	style.set_content_margin_all(10)
	return style

func style_button(button: Button, variant: String) -> void:
	button.add_theme_font_size_override("font_size", 24 if variant == "primary" else 20)
	var background := Color(0.172549, 0.219608, 0.333333, 0.96)
	var hover := Color(0.231373, 0.290196, 0.423529, 0.98)
	var pressed := Color(0.337255, 0.4, 0.564706, 1.0)
	var border := Color(0.364706, 0.458824, 0.654902, 0.95)
	var font := Color(0.917647, 0.945098, 0.984314, 1.0)
	match variant:
		"primary":
			background = Color(0.996078, 0.72549, 0.341176, 1.0)
			hover = Color(1.0, 0.780392, 0.454902, 1.0)
			pressed = Color(0.94902, 0.619608, 0.243137, 1.0)
			border = Color(0.992157, 0.843137, 0.552941, 1.0)
			font = Color(0.223529, 0.129412, 0.031373, 1.0)
		"accent":
			background = Color(0.14902, 0.25098, 0.431373, 1.0)
			hover = Color(0.215686, 0.329412, 0.545098, 1.0)
			pressed = Color(0.113725, 0.196078, 0.337255, 1.0)
			border = Color(0.454902, 0.721569, 0.984314, 1.0)
		"ghost":
			background = Color(0.113725, 0.141176, 0.211765, 0.94)
			hover = Color(0.172549, 0.203922, 0.298039, 0.98)
			pressed = Color(0.235294, 0.270588, 0.388235, 1.0)
			border = Color(0.298039, 0.364706, 0.517647, 0.9)
		"danger":
			background = Color(0.329412, 0.105882, 0.098039, 0.96)
			hover = Color(0.443137, 0.137255, 0.121569, 1.0)
			pressed = Color(0.247059, 0.078431, 0.070588, 1.0)
			border = Color(0.811765, 0.309804, 0.266667, 0.95)
			font = Color(1.0, 0.87451, 0.839216, 1.0)
	button.add_theme_stylebox_override("normal", make_panel_stylebox(background, border, 14, 2))
	button.add_theme_stylebox_override("hover", make_panel_stylebox(hover, border, 14, 2))
	button.add_theme_stylebox_override("pressed", make_panel_stylebox(pressed, border, 14, 2))
	button.add_theme_stylebox_override("focus", make_panel_stylebox(hover, border, 14, 2))
	button.add_theme_stylebox_override("disabled", make_panel_stylebox(background.lerp(Color(0.6, 0.62, 0.68, 1.0), 0.45), border, 14, 2))
	button.add_theme_color_override("font_color", font)
	button.add_theme_color_override("font_hover_color", font)
	button.add_theme_color_override("font_pressed_color", font)
	button.add_theme_color_override("font_focus_color", font)
	button.add_theme_color_override("font_disabled_color", font.lerp(Color(0.768627, 0.807843, 0.870588, 1.0), 0.58))

func refresh_all() -> void:
	selected_archetype_id = resolve_selected_archetype_id(selected_archetype_id)
	if pending_archetype_id.is_empty():
		pending_archetype_id = selected_archetype_id
	update_home_view()
	update_archetype_overlay()
	update_camp_overlay()
	update_report_overlay()

func resolve_selected_archetype_id(archetype_id: String) -> String:
	if RunState.is_archetype_unlocked(archetype_id):
		return archetype_id
	return RunState.get_default_archetype_id()

func update_home_view() -> void:
	apply_home_responsive_layout()
	var archetype := RunState.get_archetype_data(selected_archetype_id)
	var recommended_contract_id := RunState.get_preparation_contract_id(selected_archetype_id)
	selected_contract_id = recommended_contract_id
	var recommended_contract_name := RunState.get_contract_display_name(recommended_contract_id)
	var contract_reason := RunState.get_contract_preparation_reason_text(recommended_contract_id, selected_archetype_id)

	safe_set_text(home_archetype_name_label, str(archetype.get("display_name", "未选择职业")))
	safe_set_text(home_contract_label, "推荐路线：%s\n%s" % [
		recommended_contract_name,
		shorten_summary_line(contract_reason, 48)
	])
	if home_contract_label != null and is_instance_valid(home_contract_label):
		home_contract_label.add_theme_color_override("font_color", CONTRACT_THEME_COLORS.get(recommended_contract_id, Color(0.854902, 0.901961, 0.972549, 1.0)))
	safe_set_text(home_meta_label, "营地精华：%d" % RunState.meta_essence)
	if home_records_label != null and is_instance_valid(home_records_label):
		home_records_label.add_theme_font_size_override("font_size", 13 if is_compact_home_layout() else 16)
	update_home_camp_button_text()
	update_start_game_button_text()
	update_home_preflight_title_text()
	update_home_settings_hint_text()
	apply_home_action_priority_theme()
	safe_set_text(home_records_label, build_home_records_text())

func apply_home_responsive_layout() -> void:
	var compact_mode := is_compact_home_layout()
	var viewport_size := get_viewport_rect().size
	var portrait_or_narrow := viewport_size.x < 760.0
	var root_margin := 12 if compact_mode else 22
	var card_margin := 14 if compact_mode else 22
	apply_home_glow_layout(compact_mode)
	if home_root_margin != null and is_instance_valid(home_root_margin):
		home_root_margin.add_theme_constant_override("margin_left", root_margin)
		home_root_margin.add_theme_constant_override("margin_top", root_margin)
		home_root_margin.add_theme_constant_override("margin_right", root_margin)
		home_root_margin.add_theme_constant_override("margin_bottom", root_margin)
	if home_frame != null and is_instance_valid(home_frame):
		home_frame.custom_minimum_size = Vector2(640, 430) if compact_mode else Vector2(980, 560)
		home_frame.add_theme_constant_override("separation", 10 if compact_mode else 18)
	if home_hero_box != null and is_instance_valid(home_hero_box):
		home_hero_box.add_theme_constant_override("separation", 4 if compact_mode else 8)
	if home_title_label != null and is_instance_valid(home_title_label):
		home_title_label.add_theme_font_size_override("font_size", 36 if compact_mode else 50)
	if home_subtitle_label != null and is_instance_valid(home_subtitle_label):
		home_subtitle_label.add_theme_font_size_override("font_size", 15 if compact_mode else 20)
		safe_set_text(home_subtitle_label, "选路线，进营地，开局验证。" if compact_mode else "横屏手游准备页，左看配置，右侧直接操作。")
	if home_main_margin != null and is_instance_valid(home_main_margin):
		home_main_margin.add_theme_constant_override("margin_left", card_margin)
		home_main_margin.add_theme_constant_override("margin_top", card_margin)
		home_main_margin.add_theme_constant_override("margin_right", card_margin)
		home_main_margin.add_theme_constant_override("margin_bottom", card_margin)
	if home_content_row != null and is_instance_valid(home_content_row):
		home_content_row.add_theme_constant_override("separation", 10 if compact_mode else 18)
	if home_left_column != null and is_instance_valid(home_left_column):
		home_left_column.add_theme_constant_override("separation", 9 if compact_mode else 14)
	if home_right_column != null and is_instance_valid(home_right_column):
		home_right_column.custom_minimum_size = Vector2(0, 0) if portrait_or_narrow else Vector2(260 if compact_mode else 300, 0)
		home_right_column.add_theme_constant_override("separation", 8 if compact_mode else 12)
	if home_utility_column != null and is_instance_valid(home_utility_column):
		home_utility_column.add_theme_constant_override("separation", 8 if compact_mode else 12)
	if home_action_column != null and is_instance_valid(home_action_column):
		home_action_column.add_theme_constant_override("separation", 8 if compact_mode else 12)
	apply_home_action_order(compact_mode)
	if home_action_spacer != null and is_instance_valid(home_action_spacer):
		home_action_spacer.visible = not compact_mode
	if home_action_title_label != null and is_instance_valid(home_action_title_label):
		home_action_title_label.add_theme_font_size_override("font_size", 15 if compact_mode else 18)
	if home_settings_hint_label != null and is_instance_valid(home_settings_hint_label):
		home_settings_hint_label.add_theme_font_size_override("font_size", 12 if compact_mode else 14)
		home_settings_hint_label.add_theme_color_override("font_color", Color(0.756863, 0.823529, 0.917647, 0.88))
		update_home_settings_hint_text()
	if home_archetype_name_label != null and is_instance_valid(home_archetype_name_label):
		home_archetype_name_label.add_theme_font_size_override("font_size", 30 if compact_mode else 40)
	if home_contract_label != null and is_instance_valid(home_contract_label):
		home_contract_label.add_theme_font_size_override("font_size", 15 if compact_mode else 18)
	if home_meta_label != null and is_instance_valid(home_meta_label):
		home_meta_label.add_theme_font_size_override("font_size", 16 if compact_mode else 19)
	if home_brief_title_label != null and is_instance_valid(home_brief_title_label):
		home_brief_title_label.add_theme_font_size_override("font_size", 15 if compact_mode else 17)
		safe_set_text(home_brief_title_label, "下一步优先" if compact_mode else "收起的战报摘要")
	if home_records_label != null and is_instance_valid(home_records_label):
		home_records_label.add_theme_font_size_override("font_size", 13 if compact_mode else 16)
	for button in [open_archetype_button, open_camp_button, open_report_button, quit_game_button]:
		if button == null or not is_instance_valid(button):
			continue
		button.custom_minimum_size = Vector2(0, 44 if compact_mode else 54)
		button.add_theme_font_size_override("font_size", 16 if compact_mode else 20)
	if quit_game_button != null and is_instance_valid(quit_game_button):
		quit_game_button.visible = not compact_mode
	if start_game_button != null and is_instance_valid(start_game_button):
		start_game_button.custom_minimum_size = Vector2(0, 74 if compact_mode else 66)
		start_game_button.add_theme_font_size_override("font_size", 24 if compact_mode else 24)

func apply_home_glow_layout(compact_mode: bool) -> void:
	if glow == null or not is_instance_valid(glow):
		return
	var width := 520.0 if compact_mode else 680.0
	var height := 132.0 if compact_mode else 176.0
	glow.offset_left = -width * 0.5
	glow.offset_top = 10.0 if compact_mode else 12.0
	glow.offset_right = width * 0.5
	glow.offset_bottom = glow.offset_top + height
	glow.color = Color(0.094118, 0.133333, 0.215686, 0.28 if compact_mode else 0.34)

func apply_home_action_order(compact_mode: bool) -> void:
	if start_game_button == null or not is_instance_valid(start_game_button):
		return
	if compact_mode and home_utility_column != null and is_instance_valid(home_utility_column):
		if start_game_button.get_parent() != home_utility_column:
			start_game_button.reparent(home_utility_column, false)
		var target_index := 2
		if open_camp_button != null and is_instance_valid(open_camp_button):
			target_index = max(home_utility_column.get_children().find(open_camp_button) + 1, 0)
		home_utility_column.move_child(start_game_button, target_index)
	elif home_action_column != null and is_instance_valid(home_action_column):
		if start_game_button.get_parent() != home_action_column:
			start_game_button.reparent(home_action_column, false)
		home_action_column.move_child(start_game_button, 0)

func update_archetype_overlay() -> void:
	apply_archetype_compact_layout()
	var compact_mode := is_compact_home_layout()
	var detail_id := pending_archetype_id if not pending_archetype_id.is_empty() else selected_archetype_id
	for archetype_id in ARCHETYPE_ORDER:
		var button: Button = archetype_buttons[archetype_id]
		var is_unlocked := RunState.is_archetype_unlocked(archetype_id)
		var data := RunState.get_archetype_data(archetype_id)
		var button_text := str(data.get("display_name", archetype_id))
		if not is_unlocked:
			button_text += "\n未解锁"
		safe_set_text(button, button_text)
		button.tooltip_text = RunState.get_archetype_unlock_hint(archetype_id) if not is_unlocked else RunState.get_archetype_menu_detail_text(archetype_id)
		style_button(button, "accent" if archetype_id == detail_id else "ghost")

	var detail_data := RunState.get_archetype_data(detail_id)
	var detail_lines: Array[String] = []
	detail_lines.append(str(detail_data.get("display_name", detail_id)))
	if RunState.is_archetype_unlocked(detail_id):
		if compact_mode:
			detail_lines.append("定位：%s · %s" % [
				str(detail_data.get("role_text", "")),
				str(detail_data.get("skill_name", ""))
			])
			detail_lines.append("路线：%s" % RunState.get_contract_display_name(RunState.get_preparation_contract_id(detail_id)))
			detail_lines.append("下一步：确认后返回首页开局。")
		else:
			detail_lines.append(str(detail_data.get("summary", "")))
			detail_lines.append("定位：%s" % str(detail_data.get("role_text", "")))
			detail_lines.append("技能：%s" % str(detail_data.get("skill_name", "")))
			detail_lines.append("推荐路线：%s" % RunState.get_contract_display_name(RunState.get_preparation_contract_id(detail_id)))
		archetype_confirm_button.disabled = false
	else:
		detail_lines.append("状态：尚未解锁")
		detail_lines.append("条件：" + shorten_summary_line(RunState.get_archetype_unlock_hint(detail_id), 30 if compact_mode else 64))
		archetype_confirm_button.disabled = true
	safe_set_text(archetype_detail_label, "\n".join(detail_lines))

func apply_archetype_compact_layout() -> void:
	var compact_mode := is_compact_home_layout()
	if archetype_card != null and is_instance_valid(archetype_card):
		var card_size := Vector2(720, 480) if compact_mode else Vector2(760, 500)
		apply_center_card_layout(archetype_card, card_size)
		apply_existing_card_margin(archetype_card, 20 if compact_mode else 24, 16 if compact_mode else 20, 20 if compact_mode else 24, 16 if compact_mode else 20)
	if archetype_title_label != null and is_instance_valid(archetype_title_label):
		archetype_title_label.add_theme_font_size_override("font_size", 24 if compact_mode else 34)
	if archetype_subtitle_label != null and is_instance_valid(archetype_subtitle_label):
		archetype_subtitle_label.add_theme_font_size_override("font_size", 13 if compact_mode else 18)
		safe_set_text(archetype_subtitle_label, "点选预览，确认后回首页。" if compact_mode else "先预览，再确认，确认后返回首页。")
	if archetype_grid != null and is_instance_valid(archetype_grid):
		archetype_grid.add_theme_constant_override("h_separation", 10 if compact_mode else 14)
		archetype_grid.add_theme_constant_override("v_separation", 6 if compact_mode else 14)
	if archetype_detail_panel != null and is_instance_valid(archetype_detail_panel):
		archetype_detail_panel.custom_minimum_size = Vector2(0, 118 if compact_mode else 0)
		archetype_detail_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER if compact_mode else Control.SIZE_EXPAND_FILL
		apply_existing_card_margin(archetype_detail_panel, 16 if compact_mode else 18, 10 if compact_mode else 16, 16 if compact_mode else 18, 10 if compact_mode else 16)
	if archetype_detail_label != null and is_instance_valid(archetype_detail_label):
		archetype_detail_label.add_theme_font_size_override("font_size", 14 if compact_mode else 18)
		archetype_detail_label.add_theme_constant_override("line_spacing", 0 if compact_mode else 2)
		archetype_detail_label.max_lines_visible = 4 if compact_mode else -1
		archetype_detail_label.clip_text = compact_mode
	if archetype_actions != null and is_instance_valid(archetype_actions):
		archetype_actions.add_theme_constant_override("separation", 10 if compact_mode else 14)
	for archetype_id in archetype_buttons.keys():
		var button: Button = archetype_buttons[archetype_id]
		if button == null or not is_instance_valid(button):
			continue
		button.custom_minimum_size = Vector2(0, 50 if compact_mode else 72)
		button.add_theme_font_size_override("font_size", 15 if compact_mode else 20)
	for button in [archetype_cancel_button, archetype_confirm_button]:
		if button == null or not is_instance_valid(button):
			continue
		button.custom_minimum_size = Vector2(0, 48 if compact_mode else 50)
		button.add_theme_font_size_override("font_size", 16 if compact_mode else 20)

func update_camp_overlay() -> void:
	safe_set_text(camp_meta_label, "永久精华：%d" % RunState.meta_essence)
	var recommended_blessing_id := RunState.get_recommended_blessing_id(selected_archetype_id, selected_contract_id)
	for blessing_id in blessing_buttons.keys():
		var button: Button = blessing_buttons[blessing_id]
		safe_set_text(button, build_blessing_text(blessing_id, blessing_id == recommended_blessing_id))
		button.tooltip_text = RunState.get_blessing_menu_detail_text(blessing_id, selected_archetype_id, selected_contract_id)
		style_blessing_button(button, blessing_id == recommended_blessing_id)
	apply_camp_compact_layout()
	safe_set_text(camp_hint_label, build_camp_hint_text())
	apply_camp_hint_panel_style()
	var compact_mode := is_compact_home_layout()
	safe_set_text(camp_reset_button, ("确认清空" if compact_mode else "确认清空存档") if is_confirming_reset else ("重置" if compact_mode else "重置存档"))
	style_button(camp_reset_button, "danger" if is_confirming_reset else "ghost")
	safe_set_text(camp_close_button, "返回首页开局" if has_recently_purchased_blessing() else "返回首页")

func apply_camp_compact_layout() -> void:
	var compact_mode := is_compact_home_layout()
	if camp_card != null and is_instance_valid(camp_card):
		var card_size := Vector2(720, 480) if compact_mode else Vector2(760, 520)
		apply_center_card_layout(camp_card, card_size)
		apply_existing_card_margin(camp_card, 20 if compact_mode else 24, 16 if compact_mode else 20, 20 if compact_mode else 24, 16 if compact_mode else 20)
	if camp_title_label != null and is_instance_valid(camp_title_label):
		camp_title_label.add_theme_font_size_override("font_size", 24 if compact_mode else 34)
	if camp_meta_label != null and is_instance_valid(camp_meta_label):
		camp_meta_label.add_theme_font_size_override("font_size", 15 if compact_mode else 20)
	if camp_hint_panel != null and is_instance_valid(camp_hint_panel):
		camp_hint_panel.custom_minimum_size = Vector2(0, 62 if compact_mode else 82)
		apply_existing_card_margin(camp_hint_panel, 14 if compact_mode else 18, 8 if compact_mode else 12, 14 if compact_mode else 18, 8 if compact_mode else 12)
	if camp_hint_label != null and is_instance_valid(camp_hint_label):
		camp_hint_label.add_theme_font_size_override("font_size", 14 if compact_mode else 17)
		camp_hint_label.add_theme_constant_override("line_spacing", 0 if compact_mode else 2)
		camp_hint_label.custom_minimum_size = Vector2(0, 46 if compact_mode else 58)
		camp_hint_label.max_lines_visible = 2
		camp_hint_label.clip_text = compact_mode
	if camp_blessing_grid != null and is_instance_valid(camp_blessing_grid):
		camp_blessing_grid.add_theme_constant_override("h_separation", 10 if compact_mode else 14)
		camp_blessing_grid.add_theme_constant_override("v_separation", 8 if compact_mode else 14)
	if camp_actions != null and is_instance_valid(camp_actions):
		camp_actions.add_theme_constant_override("separation", 10 if compact_mode else 14)
		apply_compact_action_position(camp_actions, compact_mode, 4)
	for blessing_id in blessing_buttons.keys():
		var button: Button = blessing_buttons[blessing_id]
		if button == null or not is_instance_valid(button):
			continue
		button.custom_minimum_size = Vector2(0, 58 if compact_mode else 92)
		button.add_theme_font_size_override("font_size", 15 if compact_mode else 20)
	for button in [camp_reset_button, camp_close_button]:
		if button == null or not is_instance_valid(button):
			continue
		button.custom_minimum_size = Vector2(0, 48 if compact_mode else 48)
		button.add_theme_font_size_override("font_size", 16 if compact_mode else 20)
	if camp_reset_button != null and is_instance_valid(camp_reset_button):
		camp_reset_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER if compact_mode else Control.SIZE_EXPAND_FILL
		camp_reset_button.custom_minimum_size = Vector2(170 if compact_mode else 0, 48)
	if camp_close_button != null and is_instance_valid(camp_close_button):
		camp_close_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL

func update_report_overlay() -> void:
	apply_report_compact_layout()
	safe_set_text(report_summary_label, build_report_summary_text())
	safe_set_text(report_text_label, build_report_text())

func apply_report_compact_layout() -> void:
	var compact_mode := is_compact_home_layout()
	if report_card != null and is_instance_valid(report_card):
		var card_size := Vector2(720, 480) if compact_mode else Vector2(760, 540)
		apply_center_card_layout(report_card, card_size)
		apply_existing_card_margin(report_card, 20 if compact_mode else 24, 16 if compact_mode else 20, 20 if compact_mode else 24, 16 if compact_mode else 20)
		var report_content := report_card.get_child(0).get_child(0) as VBoxContainer
		if report_content != null:
			report_content.add_theme_constant_override("separation", 10 if compact_mode else 14)
	if report_title_label != null and is_instance_valid(report_title_label):
		report_title_label.add_theme_font_size_override("font_size", 24 if compact_mode else 34)
		safe_set_text(report_title_label, "战后复盘" if compact_mode else "试炼战报")
	if report_summary_panel != null and is_instance_valid(report_summary_panel):
		report_summary_panel.visible = compact_mode
		report_summary_panel.custom_minimum_size = Vector2(0, 212 if compact_mode else 0)
		report_summary_panel.add_theme_stylebox_override("panel", make_panel_stylebox(
			Color(0.105882, 0.129412, 0.196078, 0.94),
			Color(0.317647, 0.396078, 0.572549, 0.9),
			12 if compact_mode else 14,
			1
		))
	if report_summary_label != null and is_instance_valid(report_summary_label):
		report_summary_label.add_theme_font_size_override("font_size", 14 if compact_mode else 15)
		report_summary_label.add_theme_constant_override("line_spacing", 0 if compact_mode else 2)
	if report_text_label != null and is_instance_valid(report_text_label):
		report_text_label.visible = not compact_mode
		report_text_label.add_theme_font_size_override("normal_font_size", 14 if compact_mode else 17)
		report_text_label.custom_minimum_size = Vector2(0, 0 if compact_mode else 0)
	if report_close_button != null and is_instance_valid(report_close_button):
		report_close_button.custom_minimum_size = Vector2(0, 44 if compact_mode else 48)
		report_close_button.add_theme_font_size_override("font_size", 16 if compact_mode else 20)

func apply_compact_action_position(actions: Control, compact_mode: bool, target_index: int) -> void:
	if actions == null or not is_instance_valid(actions):
		return
	var parent := actions.get_parent()
	if parent == null:
		return
	var child_count := parent.get_child_count()
	var resolved_index := clampi(target_index if compact_mode else child_count - 1, 0, child_count - 1)
	if parent.get_children().find(actions) != resolved_index:
		parent.move_child(actions, resolved_index)

func build_home_records_text() -> String:
	var lines: Array[String] = []
	var recovery_message := RunState.get_save_recovery_message()
	var compact_mode := is_compact_home_layout()
	if not recovery_message.is_empty():
		lines.append(recovery_message)
	if RunState.total_runs <= 0:
		lines.append_array(build_first_run_guide_lines(compact_mode))
		return "\n".join(lines)
	if compact_mode:
		lines.append_array(build_compact_home_records_lines())
		return "\n".join(lines)
	lines.append("最近一局：" + shorten_summary_line(RunState.get_recent_run_result_summary_text(), 22 if compact_mode else 28))
	var recent_run_badges := RunState.get_recent_run_summary_badge_text()
	if not recent_run_badges.is_empty():
		lines.append("战斗标签：" + shorten_summary_line(recent_run_badges, 26 if compact_mode else 34))
	var relic_note := RunState.get_recent_run_relic_preparation_note_text()
	if not relic_note.is_empty():
		lines.append("遗物：" + shorten_summary_line(relic_note, 30 if compact_mode else 42))
	var relic_validation_note := RunState.get_recent_run_relic_validation_summary_text()
	if not relic_validation_note.is_empty():
		lines.append(shorten_summary_line(relic_validation_note, 32 if compact_mode else 48))
	var camp_action := get_home_camp_action_text()
	if not camp_action.is_empty():
		lines.append(shorten_summary_line(camp_action, 34 if compact_mode else 48))
	for decision_line in build_next_run_decision_chain_lines(compact_mode):
		lines.append(shorten_summary_line(decision_line, 34 if compact_mode else 56))
	lines.append("下局准备：" + shorten_summary_line(RunState.get_preparation_summary_brief_text(selected_archetype_id, selected_contract_id), 30 if compact_mode else 36))
	if not compact_mode:
		lines.append("出击 %d 次  |  最高 W%d" % [RunState.total_runs, RunState.best_wave])
	lines.append("下一目标：" + shorten_summary_line(RunState.get_recent_run_followup_goal_text(), 18 if compact_mode else 20))
	return "\n".join(lines)

func build_compact_home_records_lines() -> Array[String]:
	var lines: Array[String] = []
	var archetype := RunState.get_archetype_data(selected_archetype_id)
	var archetype_name := str(archetype.get("display_name", "当前职业"))
	var contract_name := RunState.get_contract_display_name(selected_contract_id)
	lines.append("下一步：" + get_compact_home_next_step_text())
	lines.append("路线：%s · %s" % [archetype_name, contract_name])
	lines.append(get_compact_home_camp_action_text())
	lines.append("目标：" + get_compact_home_focus_text())
	return lines

func get_compact_home_next_step_text() -> String:
	var recommended_blessing_id := RunState.get_recommended_blessing_id(selected_archetype_id, selected_contract_id)
	var blessing_cost := RunState.get_blessing_cost(recommended_blessing_id)
	if has_recently_purchased_blessing():
		return "点开局验证"
	if blessing_cost >= 0 and RunState.meta_essence >= blessing_cost:
		return "点营地：可购买"
	if blessing_cost < 0:
		return "点开始游戏"
	return "点开始游戏攒精华"

func get_compact_home_focus_text() -> String:
	var recommended_blessing_id := RunState.get_recommended_blessing_id(selected_archetype_id, selected_contract_id)
	var blessing_cost := RunState.get_blessing_cost(recommended_blessing_id)
	if has_recently_purchased_blessing():
		return "直接开局验证新祝福"
	if blessing_cost >= 0 and RunState.meta_essence >= blessing_cost:
		return "先买%s再开局" % get_blessing_display_name(recommended_blessing_id)
	var prep_text := RunState.get_preparation_summary_brief_text(selected_archetype_id, selected_contract_id)
	if not prep_text.is_empty():
		return shorten_summary_line(prep_text, 20)
	return shorten_summary_line(RunState.get_recent_run_followup_goal_text(), 20)

func get_compact_home_camp_action_text() -> String:
	var recommended_blessing_id := RunState.get_recommended_blessing_id(selected_archetype_id, selected_contract_id)
	var recommended_cost := RunState.get_blessing_cost(recommended_blessing_id)
	var blessing_name := get_blessing_display_name(recommended_blessing_id)
	if has_recently_purchased_blessing():
		return "营地：已买%s" % get_blessing_display_name(recently_purchased_blessing_id)
	if recommended_cost < 0:
		return "营地：祝福已满"
	if RunState.meta_essence >= recommended_cost:
		return "营地：可买%s" % blessing_name
	if RunState.meta_essence > 0:
		return "营地：攒到%d精华" % recommended_cost
	return "营地：先开局攒精华"

func update_home_camp_button_text() -> void:
	if open_camp_button == null or not is_instance_valid(open_camp_button):
		return
	if is_transitioning:
		safe_set_text(open_camp_button, "路线已锁定")
		return
	var compact_mode := is_compact_home_layout()
	if has_recently_purchased_blessing():
		safe_set_text(open_camp_button, "营地：已准备" if compact_mode else "营地成长：已准备")
		return
	var recommended_blessing_id := RunState.get_recommended_blessing_id(selected_archetype_id, selected_contract_id)
	var recommended_cost := RunState.get_blessing_cost(recommended_blessing_id)
	if recommended_cost >= 0 and RunState.meta_essence >= recommended_cost:
		safe_set_text(open_camp_button, "营地：可购买" if compact_mode else "营地成长：可买推荐")
		return
	safe_set_text(open_camp_button, "营地" if compact_mode else "营地成长")

func update_start_game_button_text() -> void:
	if start_game_button == null or not is_instance_valid(start_game_button):
		return
	var compact_mode := is_compact_home_layout()
	if is_transitioning:
		safe_set_text(start_game_button, "进入地牢..." if compact_mode else "正在进入地牢...")
		return
	if has_recently_purchased_blessing():
		safe_set_text(start_game_button, "开局验证" if compact_mode else "开始下一局验证")
		return
	if should_prioritize_camp_purchase():
		safe_set_text(start_game_button, "跳过营地开局" if compact_mode else "跳过营地直接开局")
		return
	safe_set_text(start_game_button, "开始游戏")

func update_home_preflight_title_text() -> void:
	if home_brief_title_label == null or not is_instance_valid(home_brief_title_label):
		return
	var compact_mode := is_compact_home_layout()
	if is_transitioning:
		safe_set_text(home_brief_title_label, "路线锁定" if compact_mode else "正在进入关卡")
		return
	if has_recently_purchased_blessing():
		safe_set_text(home_brief_title_label, "开局验证清单" if compact_mode else "已完成营地准备")
		return
	if should_prioritize_camp_purchase():
		safe_set_text(home_brief_title_label, "先买祝福" if compact_mode else "推荐先完成营地成长")
		return
	safe_set_text(home_brief_title_label, "出击前清单" if compact_mode else "收起的战报摘要")

func update_home_settings_hint_text() -> void:
	if home_settings_hint_label == null or not is_instance_valid(home_settings_hint_label):
		return
	var compact_mode := is_compact_home_layout()
	if is_transitioning:
		safe_set_text(home_settings_hint_label, "设置随本局生效" if compact_mode else "触控、提示、音量设置已随本局带入")
		return
	safe_set_text(home_settings_hint_label, "暂停可调触控/音量" if compact_mode else "暂停菜单可调整触控、提示与音量")

func show_transition_status_label() -> void:
	if transition_status_label == null or not is_instance_valid(transition_status_label):
		return
	var compact_mode := is_compact_home_layout()
	safe_set_text(transition_status_label, "进入地牢..." if compact_mode else "正在进入地牢...")
	transition_status_label.add_theme_font_size_override("font_size", 22 if compact_mode else 24)
	transition_status_label.modulate.a = 0.0
	transition_status_label.visible = true

func hide_transition_status_label() -> void:
	if transition_status_label == null or not is_instance_valid(transition_status_label):
		return
	transition_status_label.visible = false
	transition_status_label.modulate.a = 0.0

func apply_home_action_priority_theme() -> void:
	if open_camp_button != null and is_instance_valid(open_camp_button):
		style_button(open_camp_button, "primary" if should_prioritize_camp_purchase() else "secondary")
	if start_game_button != null and is_instance_valid(start_game_button):
		style_button(start_game_button, "primary" if not should_prioritize_camp_purchase() else "ghost")
	var compact_mode := is_compact_home_layout()
	for button in [open_camp_button, start_game_button]:
		if button == null or not is_instance_valid(button):
			continue
		var is_start_button: bool = button == start_game_button
		var button_height: int = 74 if is_start_button and compact_mode else 66 if is_start_button else 44 if compact_mode else 54
		var font_size: int = 24 if is_start_button else 16 if compact_mode else 20
		button.custom_minimum_size = Vector2(0, button_height)
		button.add_theme_font_size_override("font_size", font_size)

func apply_home_transition_state(active: bool) -> void:
	if start_game_button != null and is_instance_valid(start_game_button):
		if active:
			transition_start_button_text = str(start_game_button.text)
		start_game_button.disabled = active
	if quit_game_button != null and is_instance_valid(quit_game_button):
		quit_game_button.disabled = active
	for button in [open_archetype_button, open_camp_button, open_report_button]:
		if button == null or not is_instance_valid(button):
			continue
		button.disabled = active
	if active:
		update_start_game_button_text()
		update_home_camp_button_text()
		update_home_preflight_title_text()
		update_home_settings_hint_text()
		show_transition_status_label()
	elif not transition_start_button_text.is_empty():
		safe_set_text(start_game_button, transition_start_button_text)
		transition_start_button_text = ""
		hide_transition_status_label()

func should_prioritize_camp_purchase() -> bool:
	if has_recently_purchased_blessing():
		return false
	var recommended_blessing_id := RunState.get_recommended_blessing_id(selected_archetype_id, selected_contract_id)
	var recommended_cost := RunState.get_blessing_cost(recommended_blessing_id)
	return recommended_cost >= 0 and RunState.meta_essence >= recommended_cost

func get_home_camp_action_text() -> String:
	if has_recently_purchased_blessing():
		return "营地准备：已购入%s，可以开局验证。" % get_blessing_display_name(recently_purchased_blessing_id)
	var recommended_blessing_id := RunState.get_recommended_blessing_id(selected_archetype_id, selected_contract_id)
	var recommended_cost := RunState.get_blessing_cost(recommended_blessing_id)
	var blessing_name := get_blessing_display_name(recommended_blessing_id)
	if recommended_cost < 0:
		return "营地建议：推荐祝福已满，直接开局验证构筑。"
	if RunState.meta_essence >= recommended_cost:
		return "营地建议：先买%s（%d 精华）再开局。" % [blessing_name, recommended_cost]
	if RunState.meta_essence > 0:
		return "营地建议：攒到 %d 精华优先买%s。" % [recommended_cost, blessing_name]
	return ""

func build_next_run_decision_chain_lines(compact_mode: bool = false) -> Array[String]:
	var archetype := RunState.get_archetype_data(selected_archetype_id)
	var archetype_name := str(archetype.get("display_name", "当前职业"))
	var contract_name := RunState.get_contract_display_name(selected_contract_id)
	var recommended_blessing_id := RunState.get_recommended_blessing_id(selected_archetype_id, selected_contract_id)
	var blessing_name := get_blessing_display_name(recommended_blessing_id)
	var blessing_cost := RunState.get_blessing_cost(recommended_blessing_id)
	var lines: Array[String] = []
	if compact_mode:
		lines.append("执行链：%s走%s，营地看%s。" % [archetype_name, contract_name, blessing_name])
	else:
		lines.append("执行链 1：用%s走%s，验证上一局复盘方向。" % [archetype_name, contract_name])
	var camp_step := ""
	if has_recently_purchased_blessing():
		camp_step = "已买%s，下一步直接开局验证。" % get_blessing_display_name(recently_purchased_blessing_id)
	elif blessing_cost < 0:
		camp_step = "%s已满级，直接开局验证构筑。" % blessing_name
	elif RunState.meta_essence >= blessing_cost:
		camp_step = "先去营地买%s（%d 精华），再开局。" % [blessing_name, blessing_cost]
	else:
		camp_step = "精华不足时先开局攒到 %d，优先补%s。" % [blessing_cost, blessing_name]
	lines.append(("执行链 2：" if not compact_mode else "营地：") + camp_step)
	if not compact_mode:
		var blessing_focus := RunState.get_blessing_recommendation_brief_text(recommended_blessing_id, selected_archetype_id, selected_contract_id)
		if not blessing_focus.is_empty():
			lines.append("执行链 3：开局后%s。" % blessing_focus.replace("重点：", ""))
	return lines

func has_recently_purchased_blessing() -> bool:
	return not recently_purchased_blessing_id.is_empty() and RunState.get_blessing_level(recently_purchased_blessing_id) > 0

func build_first_run_guide_lines(compact_mode: bool = false) -> Array[String]:
	var lines: Array[String] = []
	if compact_mode:
		lines.append("首局目标：活过前几波，先学敌人读法。")
		lines.append("操作：持续移动，按住攻击，技能留给精英或 Boss。")
		lines.append("失败后带回精华，进营地买祝福再重开。")
		return lines
	lines.append("首局目标：活过前几波，观察敌人读法，不必追求通关。")
	lines.append("1. 先确认职业和推荐路线，再点开始游戏。")
	lines.append("2. 战斗中持续移动，自动/按住攻击清怪，把技能留给精英、远程或 Boss。")
	lines.append("3. 升级三选一优先补短板：缺生存拿血量/护佑，清怪慢拿伤害/射速/冷却。")
	lines.append("4. 失败后带回精华，进营地买永久祝福，再重开形成成长循环。")
	return lines

func build_report_text() -> String:
	if is_compact_home_layout():
		return build_compact_report_text()
	var lines := PackedStringArray()
	lines.append("[b]最近一局[/b]")
	lines.append(RunState.get_recent_run_summary_text())
	lines.append("")
	lines.append("[b]长期记录[/b]")
	lines.append("出击：%d 次" % RunState.total_runs)
	lines.append("最高波次：W%d" % RunState.best_wave)
	lines.append("最长存活：%s" % RunState.format_seconds(RunState.best_time_seconds))
	lines.append("常用契约：%s" % RunState.get_primary_contract_text())
	lines.append("下局准备：%s" % RunState.get_preparation_summary_brief_text(selected_archetype_id, selected_contract_id))
	lines.append(get_project_version_text())
	lines.append(RunState.get_save_diagnostics_text())
	lines.append("")
	lines.append("[b]复盘重点[/b]")
	for decision_line in build_next_run_decision_chain_lines(false):
		lines.append(decision_line)
	lines.append(RunState.get_recent_run_followup_goal_text())
	var detail := RunState.get_recent_run_detail_text()
	if not detail.is_empty():
		lines.append("")
		lines.append("[b]完整战报[/b]")
		for detail_line in detail.split("\n", false):
			var cleaned := str(detail_line).strip_edges()
			if cleaned.is_empty():
				continue
			lines.append(cleaned)
	return "\n".join(lines)

func build_compact_report_text() -> String:
	var lines := PackedStringArray()
	lines.append("[i]首屏只保留复盘重点，完整细节回桌面/大屏查看。[/i]")
	lines.append("")
	lines.append("[b]最近一局[/b]")
	lines.append(shorten_summary_line(RunState.get_recent_run_summary_text(), 44))
	var recent_run_badges := RunState.get_recent_run_summary_badge_text()
	if not recent_run_badges.is_empty():
		lines.append(shorten_summary_line("标签：" + recent_run_badges, 44))
	lines.append("")
	lines.append("[b]下局准备[/b]")
	lines.append(shorten_summary_line(RunState.get_preparation_summary_brief_text(selected_archetype_id, selected_contract_id), 54))
	lines.append("")
	lines.append("[b]复盘重点[/b]")
	for decision_line in build_next_run_decision_chain_lines(true):
		lines.append(shorten_summary_line(decision_line, 42))
	lines.append(shorten_summary_line(RunState.get_recent_run_followup_goal_text(), 46))
	return "\n".join(lines)

func build_report_summary_text() -> String:
	var lines: Array[String] = []
	lines.append("复盘：" + shorten_summary_line(RunState.get_recent_run_result_summary_text(), 28))
	var camp_action := get_compact_home_camp_action_text()
	if camp_action.is_empty():
		camp_action = "营地：返回首页确认祝福"
	lines.append(shorten_summary_line(camp_action, 30))
	lines.append("下局：" + shorten_summary_line(get_compact_home_focus_text(), 28))
	lines.append("")
	lines.append("重点：" + shorten_summary_line(RunState.get_recent_run_followup_goal_text(), 34))
	for decision_line in build_next_run_decision_chain_lines(true):
		lines.append(shorten_summary_line(decision_line, 34))
	return "\n".join(lines)

func build_blessing_text(blessing_id: String, is_recommended: bool = false) -> String:
	var name := get_blessing_display_name(blessing_id)
	var level := RunState.get_blessing_level(blessing_id)
	var cost := RunState.get_blessing_cost(blessing_id)
	if cost < 0:
		return "%s Lv.%d/MAX" % [name, level]
	var action_text := "推荐购买" if is_recommended else "可购买"
	if RunState.meta_essence < cost:
		action_text = "还差 %d 精华" % (cost - RunState.meta_essence)
	return "%s Lv.%d\n%s：%d" % [name, level, action_text, cost]

func build_camp_hint_text() -> String:
	var recommended_blessing_id := RunState.get_recommended_blessing_id(selected_archetype_id, selected_contract_id)
	var recommended_cost := RunState.get_blessing_cost(recommended_blessing_id)
	var blessing_name := get_blessing_display_name(recommended_blessing_id)
	var blessing_reason := RunState.get_blessing_recommendation_reason(recommended_blessing_id, selected_archetype_id, selected_contract_id)
	if has_recently_purchased_blessing():
		return "已购入：%s\n下一步：返回首页开局，直接验证这次营地成长。" % get_blessing_display_name(recently_purchased_blessing_id)
	if recommended_cost < 0:
		return "营地已就绪：%s 已满级\n下一步：返回首页，直接开局验证当前构筑。" % blessing_name
	if RunState.meta_essence >= recommended_cost:
		return "下一步：购买 %s（%d 精华）\n%s" % [
			blessing_name,
			recommended_cost,
			shorten_summary_line(blessing_reason, 54)
		]
	return "目标：攒到 %d 精华购买 %s\n%s" % [
		recommended_cost,
		blessing_name,
		shorten_summary_line(blessing_reason, 54)
	]

func build_camp_purchase_failed_text(blessing_id: String) -> String:
	var cost := RunState.get_blessing_cost(blessing_id)
	if cost < 0:
		return "%s 已满级。\n下一步：返回首页，直接开局验证当前构筑。" % get_blessing_display_name(blessing_id)
	return "精华不足：%s 需要 %d 精华\n下一步：先开局攒精华，回来优先补推荐祝福。" % [
		get_blessing_display_name(blessing_id),
		cost
	]

func apply_camp_hint_panel_style() -> void:
	if camp_hint_panel == null or not is_instance_valid(camp_hint_panel):
		return
	var recommended_blessing_id := RunState.get_recommended_blessing_id(selected_archetype_id, selected_contract_id)
	var recommended_cost := RunState.get_blessing_cost(recommended_blessing_id)
	var can_buy_recommendation := recommended_cost >= 0 and RunState.meta_essence >= recommended_cost
	var background := Color(0.105882, 0.129412, 0.196078, 0.94)
	var border := Color(0.239216, 0.301961, 0.447059, 0.9)
	var font := Color(0.854902, 0.901961, 0.972549, 1.0)
	if has_recently_purchased_blessing():
		background = Color(0.109804, 0.14902, 0.094118, 0.94)
		border = Color(0.454902, 0.698039, 0.309804, 0.92)
		font = Color(0.862745, 1.0, 0.690196, 1.0)
	elif can_buy_recommendation:
		background = Color(0.145098, 0.105882, 0.054902, 0.94)
		border = Color(0.72549, 0.482353, 0.231373, 0.94)
		font = Color(1.0, 0.858824, 0.584314, 1.0)
	camp_hint_panel.add_theme_stylebox_override("panel", make_panel_stylebox(background, border, 14, 1))
	if camp_hint_label != null and is_instance_valid(camp_hint_label):
		camp_hint_label.add_theme_color_override("font_color", font)

func style_blessing_button(button: Button, is_recommended: bool) -> void:
	style_button(button, "accent" if is_recommended else "ghost")

func get_blessing_display_name(blessing_id: String) -> String:
	match blessing_id:
		"health":
			return "坚韧祝福"
		"speed":
			return "迅捷祝福"
		"focus":
			return "专注祝福"
		"supply":
			return "行囊祝福"
		_:
			return "营地祝福"

func shorten_summary_line(text: String, max_length: int) -> String:
	var cleaned := text.replace("\n", " ").strip_edges()
	if cleaned.length() <= max_length:
		return cleaned
	return cleaned.substr(0, max(max_length - 1, 1)) + "…"

func is_compact_home_layout() -> bool:
	var viewport_size := get_viewport_rect().size
	return viewport_size.x < 1024.0 or viewport_size.y <= 720.0 or is_touch_or_mobile_environment()

func is_touch_or_mobile_environment() -> bool:
	var platform_name := OS.get_name()
	if ["Android", "iOS", "Web"].has(platform_name):
		return true
	return DisplayServer.is_touchscreen_available()

func set_overlay_open(overlay: Control, card: Control, is_open: bool) -> void:
	if overlay == null or card == null:
		return
	apply_viewport_overlay_layout(overlay)
	if overlay.visible == is_open:
		return
	var tween := create_tween()
	tween.set_parallel(true)
	if is_open:
		overlay.visible = true
		card.modulate.a = 0.0
		card.scale = Vector2(0.96, 0.96)
		tween.tween_property(card, "modulate:a", 1.0, 0.16)
		tween.tween_property(card, "scale", Vector2.ONE, 0.18)
		return
	tween.tween_property(card, "modulate:a", 0.0, 0.14)
	tween.tween_property(card, "scale", Vector2(0.96, 0.96), 0.14)
	tween.chain().tween_callback(func(): overlay.visible = false)

func close_all_overlays() -> void:
	set_overlay_open(archetype_overlay, archetype_card, false)
	set_overlay_open(camp_overlay, camp_card, false)
	set_overlay_open(report_overlay, report_card, false)

func _on_open_archetype_pressed() -> void:
	if is_transitioning:
		return
	pending_archetype_id = selected_archetype_id
	update_archetype_overlay()
	close_all_overlays()
	set_overlay_open(archetype_overlay, archetype_card, true)
	focus_menu_button_deferred(archetype_confirm_button)

func _on_open_camp_pressed() -> void:
	if is_transitioning:
		return
	update_camp_overlay()
	close_all_overlays()
	set_overlay_open(camp_overlay, camp_card, true)
	focus_menu_button_deferred(get_camp_primary_focus_button())

func _on_open_report_pressed() -> void:
	if is_transitioning:
		return
	update_report_overlay()
	close_all_overlays()
	set_overlay_open(report_overlay, report_card, true)
	focus_menu_button_deferred(report_close_button)

func _on_archetype_option_pressed(archetype_id: String) -> void:
	pending_archetype_id = archetype_id
	update_archetype_overlay()

func _on_archetype_confirm_pressed() -> void:
	if not RunState.is_archetype_unlocked(pending_archetype_id):
		return
	if pending_archetype_id != selected_archetype_id:
		recently_purchased_blessing_id = ""
	selected_archetype_id = pending_archetype_id
	selected_contract_id = RunState.get_preparation_contract_id(selected_archetype_id)
	refresh_all()
	set_overlay_open(archetype_overlay, archetype_card, false)
	focus_menu_button_deferred(start_game_button)

func _on_archetype_cancel_pressed() -> void:
	pending_archetype_id = selected_archetype_id
	set_overlay_open(archetype_overlay, archetype_card, false)
	focus_menu_button_deferred(open_archetype_button)

func _on_archetype_backdrop_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_on_archetype_cancel_pressed()

func _on_camp_close_pressed() -> void:
	set_overlay_open(camp_overlay, camp_card, false)
	focus_menu_button_deferred(start_game_button if has_recently_purchased_blessing() else open_camp_button)

func _on_camp_backdrop_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_on_camp_close_pressed()

func _on_report_close_pressed() -> void:
	set_overlay_open(report_overlay, report_card, false)
	focus_menu_button_deferred(start_game_button if has_recently_purchased_blessing() else open_report_button)

func _on_report_backdrop_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_on_report_close_pressed()

func _on_blessing_button_pressed(blessing_id: String) -> void:
	is_confirming_reset = false
	if not RunState.buy_blessing(blessing_id):
		refresh_all()
		safe_set_text(camp_hint_label, build_camp_purchase_failed_text(blessing_id))
		apply_camp_hint_panel_style()
		focus_menu_button_deferred(get_camp_primary_focus_button())
		return
	else:
		recently_purchased_blessing_id = blessing_id
	refresh_all()
	if has_recently_purchased_blessing():
		focus_menu_button_deferred(camp_close_button)

func _on_reset_progress_button_pressed() -> void:
	if not is_confirming_reset:
		is_confirming_reset = true
		update_camp_overlay()
		return
	RunState.reset_progress()
	selected_archetype_id = resolve_selected_archetype_id(RunState.selected_archetype_id)
	selected_contract_id = RunState.get_preparation_contract_id(selected_archetype_id)
	pending_archetype_id = selected_archetype_id
	is_confirming_reset = false
	recently_purchased_blessing_id = ""
	refresh_all()

func _on_start_button_pressed() -> void:
	if is_transitioning:
		return
	is_transitioning = true
	recently_purchased_blessing_id = ""
	RunState.set_selected_archetype(selected_archetype_id)
	close_all_overlays()
	apply_home_transition_state(true)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(fade_overlay, "color:a", 1.0, 0.35)
	if transition_status_label != null and is_instance_valid(transition_status_label):
		tween.tween_property(transition_status_label, "modulate:a", 1.0, 0.18)
	tween.tween_property(panel, "modulate:a", 0.0, 0.25)
	tween.tween_property(glow, "scale", Vector2(1.15, 1.15), 0.35)
	tween.chain().tween_callback(get_tree().change_scene_to_file.bind(GAME_SCENE_PATH))

func _on_quit_button_pressed() -> void:
	get_tree().quit()

func _on_viewport_size_changed() -> void:
	apply_home_responsive_layout()
	apply_overlay_layouts()
	update_archetype_overlay()
	update_camp_overlay()
	update_report_overlay()

func apply_overlay_layouts() -> void:
	for overlay in [archetype_overlay, camp_overlay, report_overlay]:
		if overlay == null or not is_instance_valid(overlay):
			continue
		apply_viewport_overlay_layout(overlay)

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if archetype_overlay.visible:
		_on_archetype_cancel_pressed()
		get_viewport().set_input_as_handled()
		return
	if camp_overlay.visible:
		_on_camp_close_pressed()
		get_viewport().set_input_as_handled()
		return
	if report_overlay.visible:
		_on_report_close_pressed()
		get_viewport().set_input_as_handled()

func prepare_intro_state() -> void:
	panel.modulate.a = 0.0
	panel.scale = Vector2(0.985, 0.985)
	panel.pivot_offset = panel.size / 2.0
	glow.modulate.a = 0.0
	fade_overlay.color.a = 1.0
	hide_transition_status_label()

func play_intro() -> void:
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(fade_overlay, "color:a", 0.0, 0.45)
	tween.tween_property(glow, "modulate:a", 1.0, 0.55)
	tween.tween_property(panel, "modulate:a", 1.0, 0.42)
	tween.tween_property(panel, "scale", Vector2.ONE, 0.55)
	tween.chain().tween_callback(func(): focus_menu_button(start_game_button))
