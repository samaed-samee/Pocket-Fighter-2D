extends Node2D

const ARENA_LEFT: float = 0.0
const ARENA_RIGHT: float = 1280.0
const FLOOR_Y: float = 610.0
const P1_SPAWN: Vector2 = Vector2(310.0, FLOOR_Y)
const P2_SPAWN: Vector2 = Vector2(970.0, FLOOR_Y)
const P1_HOME_POS: Vector2 = Vector2(265.0, FLOOR_Y + 6.0)
const P2_HOME_POS: Vector2 = Vector2(1015.0, FLOOR_Y + 6.0)
const MIN_FIGHTER_SEPARATION: float = 84.0
const ROUND_TIME: float = 99.0
const BASE_CAMERA_POS: Vector2 = Vector2(640.0, 360.0)

const TEX_SPARK: Texture2D = preload("res://assets/vfx/hit_spark.png")
const TEX_RING: Texture2D = preload("res://assets/vfx/ring.png")
const TEX_GLOW: Texture2D = preload("res://assets/vfx/glow_circle.png")
const TEX_WAVE: Texture2D = preload("res://assets/vfx/energy_wave.png")
const TEX_CRATER: Texture2D = preload("res://assets/vfx/ground_crater.png")
const TEX_LIGHTNING: Texture2D = preload("res://assets/vfx/lightning_arc.png")
const TEX_DUST: Texture2D = preload("res://assets/vfx/dust_puff.png")

const FONT_RUSSO: FontFile = preload("res://assets/fonts/RussoOne-Regular.ttf")
const FONT_CHAKRA_B: FontFile = preload("res://assets/fonts/ChakraPetch-Bold.ttf")

const TEX_BANNER_VICTORY: Texture2D = preload("res://assets/ui/pro/banner_victory.png")
const TEX_BANNER_CHAMPION: Texture2D = preload("res://assets/ui/pro/banner_champion.png")

const SFX_BGM: AudioStream = preload("res://assets/sfx/bgm_arena.wav")
const SFX_WHOOSH: AudioStream = preload("res://assets/sfx/whoosh.wav")
const SFX_HIT_LIGHT: AudioStream = preload("res://assets/sfx/hit_light.wav")
const SFX_HIT_HEAVY: AudioStream = preload("res://assets/sfx/hit_heavy.wav")
const SFX_SUPER: AudioStream = preload("res://assets/sfx/super_boom.wav")
const SFX_JUMP: AudioStream = preload("res://assets/sfx/jump.wav")
const SFX_LAND: AudioStream = preload("res://assets/sfx/land.wav")
const SFX_FIGHT: AudioStream = preload("res://assets/sfx/fight_start.wav")
const SFX_KO: AudioStream = preload("res://assets/sfx/ko_bell.wav")
const SFX_POWERUP: AudioStream = preload("res://assets/sfx/powerup.wav")
const SFX_TAP: AudioStream = preload("res://assets/sfx/ui_tap.wav")

var _match_over: bool = false
var _in_menu: bool = true
var _intro_active: bool = false
var _sound_enabled: bool = true
var _round_timer: float = ROUND_TIME
var _shake_amount: float = 0.0
var _hitstop_end_ms: int = 0
var _ko_overlay_end_ms: int = 0
var _pending_player_won: bool = false
var _combo_hide_timer: float = 0.0
var _callout_hide_timer: float = 0.0
var _p1_lag_value: float = 100.0
var _p2_lag_value: float = 100.0
var _anim_t: float = 0.0
var _is_exit_paused: bool = false
var _saved_time_scale: float = 1.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

@onready var camera: Camera2D = $Camera2D
@onready var stage_bg: Sprite2D = $StageBackground
@onready var weather_particles: CPUParticles2D = $WeatherParticles
@onready var player1: Fighter = $Player1
@onready var player2: Fighter = $Player2
@onready var enemy_ai: EnemyAI = $EnemyAI
@onready var vfx_layer: Node2D = $VFXLayer

@onready var bgm_player: AudioStreamPlayer = $SFX/BGM
@onready var sfx_whoosh: AudioStreamPlayer = $SFX/Whoosh
@onready var sfx_hit_light: AudioStreamPlayer = $SFX/HitLight
@onready var sfx_hit_heavy: AudioStreamPlayer = $SFX/HitHeavy
@onready var sfx_super: AudioStreamPlayer = $SFX/SuperBoom
@onready var sfx_jump: AudioStreamPlayer = $SFX/Jump
@onready var sfx_land: AudioStreamPlayer = $SFX/Land
@onready var sfx_fight: AudioStreamPlayer = $SFX/FightStart
@onready var sfx_ko: AudioStreamPlayer = $SFX/KOBell
@onready var sfx_powerup: AudioStreamPlayer = $SFX/PowerUp
@onready var sfx_tap: AudioStreamPlayer = $SFX/UITap

@onready var super_dim: ColorRect = $HUD/SuperDim
@onready var radial_lines: TextureRect = $HUD/RadialLines
@onready var super_cutin: TextureRect = $HUD/SuperCutIn
@onready var screen_flash: ColorRect = $HUD/ScreenFlash
@onready var top_hud: Control = $HUD/TopHUD

@onready var p1_portrait: TextureRect = $HUD/TopHUD/MarginContainer/HBoxContainer/P1Portrait
@onready var p1_name_label: Label = $HUD/TopHUD/MarginContainer/HBoxContainer/P1Container/P1Label
@onready var p1_health_bar: ProgressBar = $HUD/TopHUD/MarginContainer/HBoxContainer/P1Container/P1BarStack/P1HealthBar
@onready var p1_lag_bar: ProgressBar = $HUD/TopHUD/MarginContainer/HBoxContainer/P1Container/P1BarStack/P1LagBar
@onready var p1_power_bar: ProgressBar = $HUD/TopHUD/MarginContainer/HBoxContainer/P1Container/P1PowerBar

@onready var p2_portrait: TextureRect = $HUD/TopHUD/MarginContainer/HBoxContainer/P2Portrait
@onready var p2_name_label: Label = $HUD/TopHUD/MarginContainer/HBoxContainer/P2Container/P2Label
@onready var p2_health_bar: ProgressBar = $HUD/TopHUD/MarginContainer/HBoxContainer/P2Container/P2BarStack/P2HealthBar
@onready var p2_lag_bar: ProgressBar = $HUD/TopHUD/MarginContainer/HBoxContainer/P2Container/P2BarStack/P2LagBar
@onready var p2_power_bar: ProgressBar = $HUD/TopHUD/MarginContainer/HBoxContainer/P2Container/P2PowerBar

@onready var timer_box: PanelContainer = $HUD/TopHUD/MarginContainer/HBoxContainer/CenterHUD/TimerBox
@onready var timer_label: Label = $HUD/TopHUD/MarginContainer/HBoxContainer/CenterHUD/TimerBox/TimerLabel
@onready var level_badge: Label = $HUD/TopHUD/MarginContainer/HBoxContainer/CenterHUD/LevelBadge
@onready var menu_mini_btn: Button = $HUD/TopHUD/MarginContainer/HBoxContainer/CenterHUD/MenuMiniButton

@onready var combo_label: Label = $HUD/ComboLabel
@onready var move_callout: Label = $HUD/MoveCallout
@onready var banner_label: Label = $HUD/BannerLabel
@onready var touch_controls: Control = $HUD/TouchControls
@onready var left_button: TouchScreenButton = $HUD/TouchControls/BottomLeftAnchor/LeftButton
@onready var right_button: TouchScreenButton = $HUD/TouchControls/BottomLeftAnchor/RightButton
@onready var jump_button: TouchScreenButton = $HUD/TouchControls/BottomRightAnchor/JumpButton
@onready var attack_button: TouchScreenButton = $HUD/TouchControls/BottomRightAnchor/AttackButton
@onready var super_button: TouchScreenButton = $HUD/TouchControls/BottomRightAnchor/SuperButton
@onready var super_pct_label: Label = $HUD/TouchControls/BottomRightAnchor/SuperPctLabel

# Screen A — Clean AAA Home Title Screen
@onready var home_overlay: Control = $HUD/HomeOverlay
@onready var fight_btn: TextureButton = $HUD/HomeOverlay/CenterActions/FightBtn
@onready var fighters_btn: TextureButton = $HUD/HomeOverlay/CenterActions/FightersBtn
@onready var stages_btn: TextureButton = $HUD/HomeOverlay/CenterActions/StagesBtn
@onready var status_bar: PanelContainer = $HUD/HomeOverlay/StatusBar
@onready var hero_info_lbl: Label = $HUD/HomeOverlay/StatusBar/Margin/HBox/HeroInfoLabel
@onready var match_info_lbl: Label = $HUD/HomeOverlay/StatusBar/Margin/HBox/MatchInfoLabel
@onready var sound_toggle_btn: Button = $HUD/HomeOverlay/StatusBar/Margin/HBox/RightRow/SoundToggleBtn
@onready var exit_btn: Button = $HUD/HomeOverlay/StatusBar/Margin/HBox/RightRow/ExitBtn

# Screen B — Sleek Tabbed Fighters & Stages Selector
@onready var select_overlay: ColorRect = $HUD/SelectOverlay
@onready var back_btn: Button = $HUD/SelectOverlay/Margin/VBox/TopBar/BackBtn
@onready var tab_fighters_btn: Button = $HUD/SelectOverlay/Margin/VBox/TopBar/TabFightersBtn
@onready var tab_stages_btn: Button = $HUD/SelectOverlay/Margin/VBox/TopBar/TabStagesBtn
@onready var reset_powers_btn: Button = $HUD/SelectOverlay/Margin/VBox/TopBar/ResetPowersButton
@onready var fighters_page: VBoxContainer = $HUD/SelectOverlay/Margin/VBox/FightersPage
@onready var hero_detail_card: PanelContainer = $HUD/SelectOverlay/Margin/VBox/FightersPage/HeroDetailCard
@onready var big_portrait: TextureRect = $HUD/SelectOverlay/Margin/VBox/FightersPage/HeroDetailCard/HBox/BigPortrait
@onready var hero_name_lbl: Label = $HUD/SelectOverlay/Margin/VBox/FightersPage/HeroDetailCard/HBox/Info/HeroName
@onready var hero_meta_lbl: Label = $HUD/SelectOverlay/Margin/VBox/FightersPage/HeroDetailCard/HBox/Info/HeroMeta
@onready var hero_atk_bar: ProgressBar = $HUD/SelectOverlay/Margin/VBox/FightersPage/HeroDetailCard/HBox/Info/AtkBar
@onready var hero_spd_bar: ProgressBar = $HUD/SelectOverlay/Margin/VBox/FightersPage/HeroDetailCard/HBox/Info/SpdBar
@onready var hero_hp_bar: ProgressBar = $HUD/SelectOverlay/Margin/VBox/FightersPage/HeroDetailCard/HBox/Info/HpBar
@onready var upgrades_lbl: Label = $HUD/SelectOverlay/Margin/VBox/FightersPage/HeroDetailCard/HBox/Info/UpgradesLabel
@onready var hero_grid: HBoxContainer = $HUD/SelectOverlay/Margin/VBox/FightersPage/HeroGrid
@onready var stages_page: CenterContainer = $HUD/SelectOverlay/Margin/VBox/StagesPage
@onready var stages_grid: GridContainer = $HUD/SelectOverlay/Margin/VBox/StagesPage/StagesGrid
@onready var start_battle_btn: TextureButton = $HUD/SelectOverlay/Margin/VBox/StartRow/StartBattleBtn

@onready var powerup_overlay: ColorRect = $HUD/PowerUpOverlay
@onready var victory_sparks: CPUParticles2D = $HUD/PowerUpOverlay/VictorySparks
@onready var win_banner: TextureRect = $HUD/PowerUpOverlay/VBox/WinBanner
@onready var status_pill: PanelContainer = $HUD/PowerUpOverlay/VBox/StatusPill
@onready var win_subtitle: Label = $HUD/PowerUpOverlay/VBox/StatusPill/SubTitle
@onready var cards_row: HBoxContainer = $HUD/PowerUpOverlay/VBox/CardsRow

@onready var ko_overlay: ColorRect = $HUD/KOOverlay
@onready var defeat_banner: TextureRect = $HUD/KOOverlay/CenterContainer/VBoxContainer/DefeatBanner
@onready var winner_label: Label = $HUD/KOOverlay/CenterContainer/VBoxContainer/WinnerLabel
@onready var restart_button: TextureButton = $HUD/KOOverlay/CenterContainer/VBoxContainer/BtnRow/RestartButton
@onready var ko_menu_button: TextureButton = $HUD/KOOverlay/CenterContainer/VBoxContainer/BtnRow/MenuButton

@onready var exit_overlay: ColorRect = $HUD/ExitOverlay
@onready var exit_card: PanelContainer = $HUD/ExitOverlay/CenterContainer/ExitCard
@onready var exit_accent: Panel = $HUD/ExitOverlay/CenterContainer/ExitCard/VBox/AccentBar
@onready var exit_title: Label = $HUD/ExitOverlay/CenterContainer/ExitCard/VBox/ExitTitle
@onready var exit_subtitle: Label = $HUD/ExitOverlay/CenterContainer/ExitCard/VBox/ExitSubtitle
@onready var exit_stay_btn: Button = $HUD/ExitOverlay/CenterContainer/ExitCard/VBox/BtnRow/StayBtn
@onready var exit_home_btn: Button = $HUD/ExitOverlay/CenterContainer/ExitCard/VBox/BtnRow/HomeBtn
@onready var exit_confirm_btn: Button = $HUD/ExitOverlay/CenterContainer/ExitCard/VBox/BtnRow/ConfirmExitBtn


func _ready() -> void:
	_rng.randomize()
	process_mode = Node.PROCESS_MODE_ALWAYS

	player1.opponent = player2
	player2.opponent = player1
	player1.floor_y = FLOOR_Y
	player2.floor_y = FLOOR_Y
	enemy_ai.fighter = player2
	enemy_ai.target = player1
	enemy_ai.arena_left_x = ARENA_LEFT
	enemy_ai.arena_right_x = ARENA_RIGHT

	_setup_audio()
	_style_hud()
	_bind_touch_feedback(left_button)
	_bind_touch_feedback(right_button)
	_bind_touch_feedback(jump_button)
	_bind_touch_feedback(attack_button)
	_bind_touch_feedback(super_button)

	player1.health_changed.connect(_on_player1_health_changed)
	player2.health_changed.connect(_on_player2_health_changed)
	player1.power_changed.connect(_on_player1_power_changed)
	player2.power_changed.connect(_on_player2_power_changed)
	player1.fighter_died.connect(_on_fighter_died)
	player2.fighter_died.connect(_on_fighter_died)
	player1.hit_landed.connect(_on_hit_landed)
	player2.hit_landed.connect(_on_hit_landed)
	player1.hit_blocked.connect(_on_hit_blocked)
	player2.hit_blocked.connect(_on_hit_blocked)
	player1.wall_bounced.connect(_on_wall_bounced)
	player2.wall_bounced.connect(_on_wall_bounced)
	player1.ground_slammed.connect(_on_ground_slammed)
	player2.ground_slammed.connect(_on_ground_slammed)
	player1.super_triggered.connect(_on_super_triggered)
	player2.super_triggered.connect(_on_super_triggered)
	player1.step_dust.connect(_on_step_dust)
	player2.step_dust.connect(_on_step_dust)
	player1.attack_started.connect(_on_attack_started)
	player2.attack_started.connect(_on_attack_started)
	player1.jumped.connect(_on_fighter_jumped)
	player2.jumped.connect(_on_fighter_jumped)
	player1.landed.connect(_on_fighter_landed)
	player2.landed.connect(_on_fighter_landed)

	fight_btn.pressed.connect(_on_play_pressed)
	start_battle_btn.pressed.connect(_on_play_pressed)
	fighters_btn.pressed.connect(func() -> void: _open_select("fighters"))
	stages_btn.pressed.connect(func() -> void: _open_select("stages"))
	back_btn.pressed.connect(_open_home)
	tab_fighters_btn.pressed.connect(func() -> void: _switch_select_tab("fighters"))
	tab_stages_btn.pressed.connect(func() -> void: _switch_select_tab("stages"))
	reset_powers_btn.pressed.connect(_on_reset_powers_pressed)
	sound_toggle_btn.pressed.connect(_on_sound_toggle)
	exit_btn.pressed.connect(func() -> void: sfx_tap.play(); _open_exit_dialog(false))
	exit_stay_btn.pressed.connect(_close_exit_dialog)
	exit_home_btn.pressed.connect(_exit_to_home_from_dialog)
	exit_confirm_btn.pressed.connect(_confirm_exit_app)
	restart_button.pressed.connect(_on_restart_pressed)
	ko_menu_button.pressed.connect(_open_home)
	menu_mini_btn.pressed.connect(_open_home)

	get_tree().set_quit_on_go_back(false)
	get_tree().set_auto_accept_quit(false)

	_apply_level_visuals(GameData.current_level)
	_open_home()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST or what == NOTIFICATION_WM_CLOSE_REQUEST:
		_handle_back_pressed()


func _setup_audio() -> void:
	bgm_player.stream = SFX_BGM
	bgm_player.volume_db = -12.0
	bgm_player.finished.connect(func() -> void:
		if _sound_enabled and not bgm_player.playing:
			bgm_player.play()
	)
	sfx_whoosh.stream = SFX_WHOOSH
	sfx_hit_light.stream = SFX_HIT_LIGHT
	sfx_hit_heavy.stream = SFX_HIT_HEAVY
	sfx_super.stream = SFX_SUPER
	sfx_jump.stream = SFX_JUMP
	sfx_land.stream = SFX_LAND
	sfx_fight.stream = SFX_FIGHT
	sfx_ko.stream = SFX_KO
	sfx_powerup.stream = SFX_POWERUP
	sfx_tap.stream = SFX_TAP
	sfx_whoosh.volume_db = -5.0
	sfx_jump.volume_db = -7.0
	sfx_land.volume_db = -8.0
	bgm_player.play()


func _on_sound_toggle() -> void:
	_sound_enabled = not _sound_enabled
	AudioServer.set_bus_mute(0, not _sound_enabled)
	sound_toggle_btn.text = "SOUND ON" if _sound_enabled else "SOUND OFF"
	if _sound_enabled:
		sfx_tap.play()


func _process(delta: float) -> void:
	_anim_t += delta

	if _is_exit_paused:
		return

	if _hitstop_end_ms > 0 and Time.get_ticks_msec() >= _hitstop_end_ms:
		_hitstop_end_ms = 0
		if not _match_over:
			Engine.time_scale = 1.0

	if _ko_overlay_end_ms > 0 and Time.get_ticks_msec() >= _ko_overlay_end_ms:
		_ko_overlay_end_ms = 0
		Engine.time_scale = 1.0
		if _pending_player_won:
			_show_powerup_reward()
		else:
			ko_overlay.visible = true
			defeat_banner.pivot_offset = defeat_banner.size * 0.5
			defeat_banner.scale = Vector2(1.35, 1.35)
			var ltw: Tween = create_tween()
			ltw.tween_property(defeat_banner, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	if _shake_amount > 0.1:
		camera.position = BASE_CAMERA_POS + Vector2(_rng.randf_range(-_shake_amount, _shake_amount), _rng.randf_range(-_shake_amount, _shake_amount))
		_shake_amount = maxf(_shake_amount - delta * 62.0, 0.0)
	elif _in_menu:
		camera.position = BASE_CAMERA_POS + Vector2(sin(_anim_t * 0.42) * 10.0, cos(_anim_t * 0.30) * 3.0)
	else:
		camera.position = BASE_CAMERA_POS

	_p1_lag_value = move_toward(_p1_lag_value, p1_health_bar.value, delta * 34.0)
	p1_lag_bar.value = _p1_lag_value
	_p2_lag_value = move_toward(_p2_lag_value, p2_health_bar.value, delta * 34.0)
	p2_lag_bar.value = _p2_lag_value

	# Super button pulse
	var sup_icon: Sprite2D = super_button.get_node_or_null("Icon") as Sprite2D
	if sup_icon != null:
		if player1.power >= player1.max_power and not _match_over and not _in_menu:
			var pulse_s: float = 0.50 + 0.07 * sin(_anim_t * 15.0)
			sup_icon.scale = Vector2(pulse_s, pulse_s)
			sup_icon.modulate = Color(1.3, 1.2, 0.72, 1.0)
			super_pct_label.text = "SUPER!"
			super_pct_label.add_theme_color_override("font_color", Color(1.0, 0.94, 0.28, 1.0))
		else:
			sup_icon.scale = Vector2(0.45, 0.45)
			sup_icon.modulate = Color(0.75, 0.75, 0.80, 0.42)
			super_pct_label.text = "%d%%" % int(round(player1.power))
			super_pct_label.add_theme_color_override("font_color", Color(0.85, 0.88, 0.95, 0.85))

	if _combo_hide_timer > 0.0:
		_combo_hide_timer = maxf(_combo_hide_timer - delta, 0.0)
		if _combo_hide_timer == 0.0:
			combo_label.visible = false
	if _callout_hide_timer > 0.0:
		_callout_hide_timer = maxf(_callout_hide_timer - delta, 0.0)
		if _callout_hide_timer == 0.0:
			move_callout.visible = false

	if not _match_over and not _intro_active and not _in_menu:
		_round_timer = maxf(_round_timer - delta * Engine.time_scale, 0.0)
		timer_label.text = str(int(ceilf(_round_timer)))
		if _round_timer <= 0.0:
			_on_timeout()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_handle_back_pressed()
		get_viewport().set_input_as_handled()
		return
	if _is_exit_paused or _match_over or _intro_active or _in_menu:
		return
	if event.is_action_pressed("jump"):
		player1.jump()
	elif event.is_action_pressed("attack"):
		player1.attack()
	elif event.is_action_pressed("super_power"):
		player1.use_super()


func _physics_process(delta: float) -> void:
	if _is_exit_paused:
		return
	if not _match_over and not _intro_active and not _in_menu:
		player1.move_input = Input.get_axis("move_left", "move_right")
	else:
		player1.move_input = 0.0
	_separate_fighters(delta)


func _open_home() -> void:
	_set_world_paused(false)
	_is_exit_paused = false
	exit_overlay.visible = false
	Engine.time_scale = 1.0
	_in_menu = true
	_match_over = false
	_intro_active = false
	_hitstop_end_ms = 0
	_ko_overlay_end_ms = 0
	enemy_ai.enabled = false
	player1.power_charging_enabled = false
	player2.power_charging_enabled = false
	ko_overlay.visible = false
	powerup_overlay.visible = false
	victory_sparks.emitting = false
	select_overlay.visible = false
	touch_controls.visible = false
	top_hud.visible = false
	banner_label.visible = false
	combo_label.visible = false
	move_callout.visible = false
	super_dim.visible = false
	radial_lines.visible = false
	super_cutin.visible = false
	home_overlay.visible = true
	bgm_player.volume_db = -14.0
	_clear_vfx()
	_apply_level_visuals(GameData.current_level)
	# Frame heroes slightly larger for dramatic title clash!
	player1.scale = Vector2(1.26, 1.26)
	player2.scale = Vector2(1.26, 1.26)
	player1.reset_fighter(P1_HOME_POS)
	player2.reset_fighter(P2_HOME_POS)
	_refresh_status_bar()


func _open_select(tab_name: String) -> void:
	sfx_tap.play()
	home_overlay.visible = false
	select_overlay.visible = true
	_refresh_select_ui()
	_switch_select_tab(tab_name)


func _switch_select_tab(tab_name: String) -> void:
	var is_fighters: bool = (tab_name == "fighters")
	fighters_page.visible = is_fighters
	stages_page.visible = not is_fighters
	var act: StyleBoxFlat = _make_btn_style(Color(0.18, 0.42, 0.68, 0.96), Color(0.42, 0.92, 1.0, 1.0))
	var dim: StyleBoxFlat = _make_btn_style(Color(0.08, 0.12, 0.22, 0.88), Color(0.35, 0.44, 0.62, 0.72))
	tab_fighters_btn.add_theme_stylebox_override("normal", act if is_fighters else dim)
	tab_stages_btn.add_theme_stylebox_override("normal", dim if is_fighters else act)


func _refresh_status_bar() -> void:
	var h_cfg: Dictionary = GameData.get_fighter(GameData.selected_hero_id)
	var l_cfg: Dictionary = GameData.get_level(GameData.current_level)
	var e_cfg: Dictionary = GameData.get_fighter(str(l_cfg["enemy_id"]))
	var pwr_tag: String = "BASE" if GameData.power_count == 0 else "%d UPGRADES" % GameData.power_count
	hero_info_lbl.text = "HERO: %s  •  %s" % [str(h_cfg["name"]), pwr_tag]
	var boss_s: String = " [BOSS]" if GameData.current_level == 8 else ""
	match_info_lbl.text = "LVL %d  •  %s%s  •  %s" % [GameData.current_level, str(e_cfg["name"]), boss_s, str(l_cfg["stage_name"])]


func _refresh_select_ui() -> void:
	var h_cfg: Dictionary = GameData.get_fighter(GameData.selected_hero_id)
	big_portrait.texture = FighterTextures.PORTRAITS[str(h_cfg["id"])] as Texture2D
	hero_name_lbl.text = str(h_cfg["name"])
	hero_name_lbl.add_theme_color_override("font_color", h_cfg["accent"] as Color)
	hero_meta_lbl.text = "%s  •  SUPER: %s" % [str(h_cfg["title"]), str(h_cfg["super_name"])]
	hero_atk_bar.value = clampf(float(h_cfg["atk_stat"]) * GameData.hero_atk_mult, 10.0, 100.0)
	hero_spd_bar.value = clampf(float(h_cfg["spd_stat"]) * GameData.hero_speed_mult, 10.0, 100.0)
	hero_hp_bar.value = clampf(float(h_cfg["hp_stat"]) + float(GameData.hero_bonus_hp) * 0.25, 10.0, 100.0)
	upgrades_lbl.text = "UPGRADES: " + GameData.get_power_summary()

	var h_sb: StyleBoxFlat = _make_glass_panel(h_cfg["accent"] as Color, 0.90)
	hero_detail_card.add_theme_stylebox_override("panel", h_sb)

	for c in hero_grid.get_children():
		c.queue_free()
	for f_cfg in GameData.FIGHTERS:
		var cid: String = str(f_cfg["id"])
		var btn: Button = Button.new()
		btn.custom_minimum_size = Vector2(118, 128)
		btn.icon = FighterTextures.PORTRAITS[cid] as Texture2D
		btn.expand_icon = true
		btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		btn.text = str(f_cfg["name"])
		btn.add_theme_font_override("font", FONT_CHAKRA_B)
		btn.add_theme_font_size_override("font_size", 13)
		var sel: bool = (cid == GameData.selected_hero_id)
		var sb: StyleBoxFlat = StyleBoxFlat.new()
		sb.bg_color = Color(0.16, 0.24, 0.42, 0.96) if sel else Color(0.06, 0.08, 0.16, 0.90)
		sb.set_border_width_all(4 if sel else 2)
		sb.border_color = (f_cfg["accent"] as Color) if sel else Color(0.32, 0.38, 0.52, 0.72)
		sb.set_corner_radius_all(12)
		sb.content_margin_top = 6; sb.content_margin_bottom = 4
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_stylebox_override("hover", sb)
		btn.add_theme_stylebox_override("pressed", sb)
		btn.pressed.connect(func() -> void:
			sfx_tap.play()
			GameData.selected_hero_id = cid
			GameData.save_progress()
			_apply_level_visuals(GameData.current_level)
			_refresh_select_ui()
			_refresh_status_bar()
		)
		hero_grid.add_child(btn)

	for c in stages_grid.get_children():
		c.queue_free()
	for lvl_d in GameData.LEVELS:
		var lvl: int = int(lvl_d["level"])
		var en: Dictionary = GameData.get_fighter(str(lvl_d["enemy_id"]))
		var unlocked: bool = lvl <= GameData.unlocked_level
		var sel: bool = lvl == GameData.current_level
		var card_btn: Button = Button.new()
		card_btn.custom_minimum_size = Vector2(276, 178)
		var stars_n: int = int(lvl_d["stars"])
		var stars_str: String = "★".repeat(stars_n) + "☆".repeat(5 - stars_n)
		var skey: String = str(lvl_d["stage_key"])
		if unlocked:
			card_btn.icon = FighterTextures.STAGES[skey] as Texture2D
			card_btn.expand_icon = true
			card_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			card_btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
			var boss_tag: String = " [BOSS]" if lvl == 8 else ""
			card_btn.text = "LVL %d • %s%s\n%s  %s" % [lvl, str(en["name"]), boss_tag, str(lvl_d["stage_name"]), stars_str]
		else:
			card_btn.text = "LVL %d • LOCKED\nClear Level %d to Unlock" % [lvl, lvl - 1]
			card_btn.disabled = true
		card_btn.add_theme_font_override("font", FONT_CHAKRA_B)
		card_btn.add_theme_font_size_override("font_size", 14)
		var sb: StyleBoxFlat = StyleBoxFlat.new()
		sb.bg_color = Color(0.20, 0.22, 0.38, 0.96) if sel else (Color(0.08, 0.10, 0.18, 0.92) if unlocked else Color(0.04, 0.05, 0.09, 0.72))
		sb.set_border_width_all(4 if sel else 2)
		sb.border_color = Color(1.0, 0.88, 0.26, 1.0) if sel else (en["accent"] as Color if unlocked else Color(0.25, 0.26, 0.34, 0.5))
		sb.set_corner_radius_all(12)
		sb.content_margin_left = 8; sb.content_margin_right = 8; sb.content_margin_top = 8; sb.content_margin_bottom = 8
		card_btn.add_theme_stylebox_override("normal", sb)
		card_btn.add_theme_stylebox_override("hover", sb)
		card_btn.add_theme_stylebox_override("pressed", sb)
		card_btn.pressed.connect(func() -> void:
			sfx_tap.play()
			GameData.current_level = lvl
			_apply_level_visuals(lvl)
			_refresh_select_ui()
			_refresh_status_bar()
		)
		stages_grid.add_child(card_btn)


func _apply_level_visuals(lvl: int) -> void:
	var h_cfg: Dictionary = GameData.get_fighter(GameData.selected_hero_id)
	var l_cfg: Dictionary = GameData.get_level(lvl)
	var e_cfg: Dictionary = GameData.get_fighter(str(l_cfg["enemy_id"]))

	var skey: String = str(l_cfg["stage_key"])
	if FighterTextures.STAGES.has(skey):
		stage_bg.texture = FighterTextures.STAGES[skey] as Texture2D
	stage_bg.modulate = Color.WHITE

	_configure_weather(str(l_cfg["weather"]), l_cfg["ember_color"] as Color)
	level_badge.text = "BOSS 8/8" if lvl == 8 else "LVL %d/8" % lvl

	player1.set_character(str(h_cfg["id"]), int(h_cfg["rig_base"]), str(h_cfg["name"]), h_cfg["accent"] as Color, str(h_cfg["super_name"]))
	player2.set_character(str(e_cfg["id"]), int(e_cfg["rig_base"]), str(e_cfg["name"]), e_cfg["accent"] as Color, str(e_cfg["super_name"]))

	p1_portrait.texture = FighterTextures.PORTRAITS[str(h_cfg["id"])] as Texture2D
	p2_portrait.texture = FighterTextures.PORTRAITS[str(e_cfg["id"])] as Texture2D
	p1_name_label.text = str(h_cfg["name"])
	p2_name_label.text = str(e_cfg["name"]) + (" [BOSS]" if lvl == 8 else "")


func _configure_weather(kind: String, col: Color) -> void:
	weather_particles.color = col
	weather_particles.emitting = true
	match kind:
		"rain":
			weather_particles.position = Vector2(640.0, -30.0); weather_particles.direction = Vector2(-0.22, 1.0); weather_particles.spread = 8.0
			weather_particles.gravity = Vector2(-60.0, 520.0); weather_particles.initial_velocity_min = 320.0; weather_particles.initial_velocity_max = 520.0
			weather_particles.scale_amount_min = 0.04; weather_particles.scale_amount_max = 0.11; weather_particles.amount = 64; weather_particles.lifetime = 1.6
		"snow":
			weather_particles.position = Vector2(640.0, -20.0); weather_particles.direction = Vector2(-0.18, 1.0); weather_particles.spread = 28.0
			weather_particles.gravity = Vector2(-18.0, 46.0); weather_particles.initial_velocity_min = 50.0; weather_particles.initial_velocity_max = 110.0
			weather_particles.scale_amount_min = 0.05; weather_particles.scale_amount_max = 0.16; weather_particles.amount = 54; weather_particles.lifetime = 4.6
		"leaves":
			weather_particles.position = Vector2(1320.0, 260.0); weather_particles.direction = Vector2(-1.0, 0.25); weather_particles.spread = 35.0
			weather_particles.gravity = Vector2(-35.0, 26.0); weather_particles.initial_velocity_min = 120.0; weather_particles.initial_velocity_max = 220.0
			weather_particles.scale_amount_min = 0.07; weather_particles.scale_amount_max = 0.18; weather_particles.amount = 40; weather_particles.lifetime = 4.8
		"ash", "void":
			weather_particles.position = Vector2(640.0, 650.0); weather_particles.direction = Vector2(0.0, -1.0); weather_particles.spread = 35.0
			weather_particles.gravity = Vector2(0.0, -78.0); weather_particles.initial_velocity_min = 75.0; weather_particles.initial_velocity_max = 180.0
			weather_particles.scale_amount_min = 0.05; weather_particles.scale_amount_max = 0.20; weather_particles.amount = 56; weather_particles.lifetime = 3.2
		_:
			weather_particles.position = Vector2(640.0, 630.0); weather_particles.direction = Vector2(0.0, -1.0); weather_particles.spread = 28.0
			weather_particles.gravity = Vector2(0.0, -34.0); weather_particles.initial_velocity_min = 42.0; weather_particles.initial_velocity_max = 115.0
			weather_particles.scale_amount_min = 0.05; weather_particles.scale_amount_max = 0.16; weather_particles.amount = 44; weather_particles.lifetime = 3.8


func _on_play_pressed() -> void:
	sfx_tap.play()
	_start_match()


func _on_reset_powers_pressed() -> void:
	sfx_tap.play()
	GameData.reset_hero_powers()
	_refresh_select_ui()
	_refresh_status_bar()


func _start_match() -> void:
	_set_world_paused(false)
	_is_exit_paused = false
	exit_overlay.visible = false
	Engine.time_scale = 1.0
	_clear_vfx()
	_in_menu = false
	_match_over = false
	_intro_active = true
	_hitstop_end_ms = 0
	_ko_overlay_end_ms = 0
	_shake_amount = 0.0
	_round_timer = ROUND_TIME
	timer_label.text = "99"

	home_overlay.visible = false
	select_overlay.visible = false
	top_hud.visible = true
	ko_overlay.visible = false
	powerup_overlay.visible = false
	victory_sparks.emitting = false
	screen_flash.visible = false
	super_dim.visible = false
	radial_lines.visible = false
	super_cutin.visible = false
	combo_label.visible = false
	move_callout.visible = false
	touch_controls.visible = true
	bgm_player.volume_db = -10.0

	var lvl_cfg: Dictionary = GameData.get_level(GameData.current_level)
	_apply_level_visuals(GameData.current_level)

	# Normal gameplay fighter scale
	player1.scale = Vector2.ONE
	player2.scale = Vector2.ONE

	# Hero stats (full uncapped Super!)
	var hero_hp: int = 100 + GameData.hero_bonus_hp
	player1.fixed_super_damage = 0
	player1.apply_combat_stats(hero_hp, GameData.hero_atk_mult, GameData.hero_speed_mult, GameData.hero_super_mult, GameData.hero_charge_mult, GameData.hero_lifesteal, GameData.hero_crit_chance)

	# Enemy stats (fair capped Super damage — NO instant one-shots!)
	var enemy_spd_mult: float = float(lvl_cfg["enemy_speed"]) / 400.0
	player2.fixed_super_damage = int(lvl_cfg.get("enemy_super_dmg", 28))
	player2.apply_combat_stats(int(lvl_cfg["enemy_hp"]), float(lvl_cfg["enemy_dmg_mult"]), enemy_spd_mult, 1.0, float(lvl_cfg["charge_mult"]), 0.0, 0.0)
	enemy_ai.apply_level_difficulty(lvl_cfg)

	player1.reset_fighter(P1_SPAWN)
	player2.reset_fighter(P2_SPAWN)
	player1.power_charging_enabled = true
	player2.power_charging_enabled = bool(lvl_cfg["can_super"])
	_p1_lag_value = float(player1.max_health)
	_p2_lag_value = float(player2.max_health)
	p1_lag_bar.max_value = float(player1.max_health)
	p1_lag_bar.value = float(player1.max_health)
	p2_lag_bar.max_value = float(player2.max_health)
	p2_lag_bar.value = float(player2.max_health)

	enemy_ai.reset_ai()
	enemy_ai.enabled = false
	_play_round_intro(GameData.current_level, str(lvl_cfg["stage_name"]))


func _play_round_intro(lvl: int, stage_name: String) -> void:
	banner_label.visible = true
	banner_label.text = ("BOSS BATTLE" if lvl == 8 else "LEVEL %d" % lvl) + "\n" + stage_name.to_upper()
	banner_label.scale = Vector2(1.3, 1.3)
	banner_label.modulate = Color(1.0, 0.92, 0.4, 1.0)
	var tw: Tween = create_tween()
	tw.tween_property(banner_label, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.55)
	tw.tween_callback(func() -> void:
		if _match_over or _in_menu:
			return
		banner_label.text = "FIGHT!"
		banner_label.scale = Vector2(1.65, 1.65)
		banner_label.modulate = Color(1.0, 0.45, 0.18, 1.0)
		sfx_fight.play()
		_intro_active = false
		enemy_ai.enabled = true
	)
	tw.tween_property(banner_label, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.42)
	tw.tween_property(banner_label, "modulate:a", 0.0, 0.22)
	tw.tween_callback(func() -> void: banner_label.visible = false)


func _clear_vfx() -> void:
	for c in vfx_layer.get_children():
		c.queue_free()


func _separate_fighters(delta: float) -> void:
	if player1.is_dead or player2.is_dead:
		return
	if absf(player1.global_position.y - player2.global_position.y) >= 130.0:
		return
	var dx: float = player2.global_position.x - player1.global_position.x
	if absf(dx) >= MIN_FIGHTER_SEPARATION:
		return
	var push_dir: float = signf(dx)
	if push_dir == 0.0:
		push_dir = 1.0
	var overlap: float = MIN_FIGHTER_SEPARATION - absf(dx)
	var push: float = minf(overlap * 0.5, 280.0 * delta)
	player1.global_position.x = clampf(player1.global_position.x - push_dir * push, ARENA_LEFT + 38.0, ARENA_RIGHT - 38.0)
	player2.global_position.x = clampf(player2.global_position.x + push_dir * push, ARENA_LEFT + 38.0, ARENA_RIGHT - 38.0)


func _bind_touch_feedback(btn: TouchScreenButton) -> void:
	var icon: Sprite2D = btn.get_node_or_null("Icon") as Sprite2D
	if icon == null:
		return
	var base_scale: Vector2 = icon.scale
	btn.pressed.connect(func() -> void:
		icon.scale = base_scale * 0.90
		icon.modulate = Color(1.25, 1.25, 1.25, 1.0)
	)
	btn.released.connect(func() -> void:
		icon.scale = base_scale
		icon.modulate = Color(1.0, 1.0, 1.0, 0.90)
	)


func _make_glass_panel(border: Color, bg_alpha: float = 0.88) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.07, 0.14, bg_alpha)
	sb.set_border_width_all(3)
	sb.border_color = border
	sb.set_corner_radius_all(14)
	sb.content_margin_left = 18; sb.content_margin_right = 18
	sb.content_margin_top = 14; sb.content_margin_bottom = 14
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.45); sb.shadow_size = 10
	return sb


func _make_btn_style(bg: Color, border: Color) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_border_width_all(2)
	sb.border_color = border
	sb.set_corner_radius_all(10)
	return sb


func _style_hud() -> void:
	var sb_status: StyleBoxFlat = StyleBoxFlat.new()
	sb_status.bg_color = Color(0.03, 0.05, 0.11, 0.84)
	sb_status.border_width_top = 2
	sb_status.border_color = Color(1.0, 0.82, 0.28, 0.82)
	status_bar.add_theme_stylebox_override("panel", sb_status)

	hero_detail_card.add_theme_stylebox_override("panel", _make_glass_panel(Color(0.22, 0.86, 1.0, 0.95), 0.90))

	var bar_bg: StyleBoxFlat = StyleBoxFlat.new()
	bar_bg.bg_color = Color(0.06, 0.06, 0.12, 0.9)
	bar_bg.set_corner_radius_all(6)
	for pair in [[hero_atk_bar, Color(1.0, 0.42, 0.20)], [hero_spd_bar, Color(0.24, 0.90, 1.0)], [hero_hp_bar, Color(0.26, 0.95, 0.56)]]:
		var bar: ProgressBar = pair[0] as ProgressBar
		var fl: StyleBoxFlat = StyleBoxFlat.new()
		fl.bg_color = pair[1] as Color; fl.set_corner_radius_all(6)
		bar.add_theme_stylebox_override("background", bar_bg); bar.add_theme_stylebox_override("fill", fl)

	var clear_bg: StyleBoxFlat = StyleBoxFlat.new()
	clear_bg.bg_color = Color(0.06, 0.06, 0.1, 0.88)
	clear_bg.set_border_width_all(3); clear_bg.border_color = Color(0.95, 0.82, 0.42, 0.95); clear_bg.set_corner_radius_all(6)
	var lag_fill: StyleBoxFlat = StyleBoxFlat.new(); lag_fill.bg_color = Color(1.0, 0.82, 0.24, 0.95); lag_fill.set_corner_radius_all(4)
	var p1_fill: StyleBoxFlat = StyleBoxFlat.new(); p1_fill.bg_color = Color(0.16, 0.78, 1.0, 1.0); p1_fill.set_corner_radius_all(4)
	var p2_fill: StyleBoxFlat = StyleBoxFlat.new(); p2_fill.bg_color = Color(1.0, 0.3, 0.22, 1.0); p2_fill.set_corner_radius_all(4)
	var pwr_bg: StyleBoxFlat = StyleBoxFlat.new(); pwr_bg.bg_color = Color(0.05, 0.06, 0.12, 0.88); pwr_bg.set_border_width_all(2); pwr_bg.border_color = Color(0.68, 0.76, 0.92, 0.85); pwr_bg.set_corner_radius_all(4)
	var pwr_fill: StyleBoxFlat = StyleBoxFlat.new(); pwr_fill.bg_color = Color(1.0, 0.82, 0.18, 1.0); pwr_fill.set_corner_radius_all(3)

	p1_lag_bar.add_theme_stylebox_override("background", clear_bg); p1_lag_bar.add_theme_stylebox_override("fill", lag_fill)
	p1_health_bar.add_theme_stylebox_override("background", StyleBoxEmpty.new()); p1_health_bar.add_theme_stylebox_override("fill", p1_fill)
	p1_power_bar.add_theme_stylebox_override("background", pwr_bg); p1_power_bar.add_theme_stylebox_override("fill", pwr_fill)
	p2_lag_bar.add_theme_stylebox_override("background", clear_bg); p2_lag_bar.add_theme_stylebox_override("fill", lag_fill)
	p2_health_bar.add_theme_stylebox_override("background", StyleBoxEmpty.new()); p2_health_bar.add_theme_stylebox_override("fill", p2_fill)
	p2_power_bar.add_theme_stylebox_override("background", pwr_bg); p2_power_bar.add_theme_stylebox_override("fill", pwr_fill)
	p1_health_bar.fill_mode = ProgressBar.FILL_BEGIN_TO_END; p1_lag_bar.fill_mode = ProgressBar.FILL_BEGIN_TO_END; p1_power_bar.fill_mode = ProgressBar.FILL_BEGIN_TO_END
	p2_health_bar.fill_mode = ProgressBar.FILL_END_TO_BEGIN; p2_lag_bar.fill_mode = ProgressBar.FILL_END_TO_BEGIN; p2_power_bar.fill_mode = ProgressBar.FILL_END_TO_BEGIN

	var timer_style: StyleBoxFlat = _make_glass_panel(Color(1.0, 0.82, 0.35, 1.0), 0.90)
	timer_style.content_margin_top = 4; timer_style.content_margin_bottom = 4
	timer_box.add_theme_stylebox_override("panel", timer_style)

	var pill_sb: StyleBoxFlat = StyleBoxFlat.new()
	pill_sb.bg_color = Color(0.05, 0.08, 0.16, 0.90)
	pill_sb.set_border_width_all(2)
	pill_sb.border_color = Color(1.0, 0.84, 0.28, 0.92)
	pill_sb.set_corner_radius_all(20)
	pill_sb.content_margin_left = 26; pill_sb.content_margin_right = 26
	pill_sb.content_margin_top = 8; pill_sb.content_margin_bottom = 8
	pill_sb.shadow_color = Color(0.0, 0.0, 0.0, 0.45); pill_sb.shadow_size = 8
	status_pill.add_theme_stylebox_override("panel", pill_sb)

	for b in [back_btn, reset_powers_btn, sound_toggle_btn, menu_mini_btn]:
		var bs: StyleBoxFlat = _make_btn_style(
			Color(0.10, 0.15, 0.28, 0.92),
			Color(0.42, 0.78, 0.96, 0.85)
		)
		b.add_theme_stylebox_override("normal", bs)
		var bh: StyleBoxFlat = bs.duplicate() as StyleBoxFlat
		bh.bg_color = bs.bg_color.lightened(0.18)
		b.add_theme_stylebox_override("hover", bh); b.add_theme_stylebox_override("pressed", bh)

	var ex_mini: StyleBoxFlat = _make_btn_style(Color(0.32, 0.08, 0.12, 0.94), Color(1.0, 0.42, 0.44, 0.90))
	var ex_mini_h: StyleBoxFlat = ex_mini.duplicate() as StyleBoxFlat
	ex_mini_h.bg_color = ex_mini.bg_color.lightened(0.18)
	exit_btn.add_theme_stylebox_override("normal", ex_mini)
	exit_btn.add_theme_stylebox_override("hover", ex_mini_h)
	exit_btn.add_theme_stylebox_override("pressed", ex_mini_h)

	var ec_sb: StyleBoxFlat = StyleBoxFlat.new()
	ec_sb.bg_color = Color(0.05, 0.08, 0.16, 0.96)
	ec_sb.set_border_width_all(3)
	ec_sb.border_color = Color(1.0, 0.82, 0.28, 0.95)
	ec_sb.set_corner_radius_all(18)
	ec_sb.content_margin_left = 28; ec_sb.content_margin_right = 28
	ec_sb.content_margin_top = 18; ec_sb.content_margin_bottom = 24
	ec_sb.shadow_color = Color(0.0, 0.0, 0.0, 0.65); ec_sb.shadow_size = 18
	exit_card.add_theme_stylebox_override("panel", ec_sb)

	var ea_sb: StyleBoxFlat = StyleBoxFlat.new()
	ea_sb.bg_color = Color(1.0, 0.78, 0.22, 1.0)
	ea_sb.set_corner_radius_all(3)
	exit_accent.add_theme_stylebox_override("panel", ea_sb)

	var stay_sb: StyleBoxFlat = _make_btn_style(Color(0.12, 0.42, 0.68, 0.98), Color(0.45, 0.92, 1.0, 1.0))
	stay_sb.set_corner_radius_all(12)
	var stay_h: StyleBoxFlat = stay_sb.duplicate() as StyleBoxFlat; stay_h.bg_color = stay_sb.bg_color.lightened(0.16)
	exit_stay_btn.add_theme_stylebox_override("normal", stay_sb)
	exit_stay_btn.add_theme_stylebox_override("hover", stay_h)
	exit_stay_btn.add_theme_stylebox_override("pressed", stay_h)

	var home_sb: StyleBoxFlat = _make_btn_style(Color(0.50, 0.36, 0.08, 0.96), Color(1.0, 0.86, 0.35, 1.0))
	home_sb.set_corner_radius_all(12)
	var home_h: StyleBoxFlat = home_sb.duplicate() as StyleBoxFlat; home_h.bg_color = home_sb.bg_color.lightened(0.16)
	exit_home_btn.add_theme_stylebox_override("normal", home_sb)
	exit_home_btn.add_theme_stylebox_override("hover", home_h)
	exit_home_btn.add_theme_stylebox_override("pressed", home_h)

	var conf_sb: StyleBoxFlat = _make_btn_style(Color(0.76, 0.16, 0.16, 0.98), Color(1.0, 0.56, 0.36, 1.0))
	conf_sb.set_corner_radius_all(12)
	var conf_h: StyleBoxFlat = conf_sb.duplicate() as StyleBoxFlat; conf_h.bg_color = conf_sb.bg_color.lightened(0.16)
	exit_confirm_btn.add_theme_stylebox_override("normal", conf_sb)
	exit_confirm_btn.add_theme_stylebox_override("hover", conf_h)
	exit_confirm_btn.add_theme_stylebox_override("pressed", conf_h)


func _spawn_ground_crater(world_pos: Vector2, accent: Color, big: bool = false) -> void:
	var add_mat: CanvasItemMaterial = CanvasItemMaterial.new(); add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var cr: Sprite2D = Sprite2D.new()
	cr.texture = TEX_CRATER; cr.material = add_mat; cr.global_position = Vector2(world_pos.x, FLOOR_Y)
	cr.scale = Vector2(0.5, 0.4); cr.modulate = Color(accent.r, accent.g, accent.b, 0.95)
	vfx_layer.add_child(cr)
	var tw: Tween = cr.create_tween(); tw.set_parallel(true)
	tw.tween_property(cr, "scale", Vector2(2.2 if big else 1.35, 1.3 if big else 0.9), 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(cr, "modulate:a", 0.0, 0.36); tw.chain().tween_callback(cr.queue_free)


func _spawn_hit_vfx(world_pos: Vector2, is_heavy: bool, is_crit: bool, accent: Color, label_text: String) -> void:
	var add_mat: CanvasItemMaterial = CanvasItemMaterial.new(); add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var spark: Sprite2D = Sprite2D.new()
	spark.texture = TEX_SPARK; spark.material = add_mat; spark.global_position = world_pos
	spark.rotation_degrees = _rng.randf_range(0.0, 360.0)
	var bs: float = 1.75 if is_crit else (1.42 if is_heavy else 0.85)
	spark.scale = Vector2(bs * 0.4, bs * 0.4); spark.modulate = Color(1.0, 0.96, 0.78, 1.0)
	vfx_layer.add_child(spark)
	var tw: Tween = spark.create_tween(); tw.set_parallel(true)
	tw.tween_property(spark, "scale", Vector2(bs * 1.5, bs * 1.5), 0.17).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(spark, "modulate:a", 0.0, 0.19); tw.chain().tween_callback(spark.queue_free)

	var ring: Sprite2D = Sprite2D.new()
	ring.texture = TEX_RING; ring.material = add_mat; ring.global_position = world_pos
	ring.scale = Vector2(0.25, 0.25); ring.modulate = Color(accent.r, accent.g, accent.b, 0.95)
	vfx_layer.add_child(ring)
	var rtw: Tween = ring.create_tween(); rtw.set_parallel(true)
	rtw.tween_property(ring, "scale", Vector2(2.25 if is_heavy else 1.15, 2.25 if is_heavy else 1.15), 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	rtw.tween_property(ring, "modulate:a", 0.0, 0.25); rtw.chain().tween_callback(ring.queue_free)

	var pts: CPUParticles2D = CPUParticles2D.new()
	pts.global_position = world_pos; pts.material = add_mat; pts.texture = TEX_GLOW
	pts.one_shot = true; pts.explosiveness = 1.0; pts.amount = 32 if is_heavy else 16; pts.lifetime = 0.45 if is_heavy else 0.30
	pts.spread = 180.0; pts.initial_velocity_min = 180.0; pts.initial_velocity_max = 520.0 if is_heavy else 340.0
	pts.gravity = Vector2(0.0, 340.0); pts.scale_amount_min = 0.06; pts.scale_amount_max = 0.22 if is_heavy else 0.14
	pts.color = Color(1.0, 0.92, 0.42, 1.0) if (is_heavy or is_crit) else accent
	vfx_layer.add_child(pts); pts.emitting = true
	get_tree().create_timer(0.65).timeout.connect(pts.queue_free)

	var dmg_lbl: Label = Label.new()
	dmg_lbl.text = label_text; dmg_lbl.global_position = world_pos + Vector2(_rng.randf_range(-24.0, 24.0), -36.0)
	dmg_lbl.add_theme_font_override("font", FONT_RUSSO)
	dmg_lbl.add_theme_font_size_override("font_size", 46 if is_crit else (38 if is_heavy else 28))
	dmg_lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.2, 1.0) if (is_heavy or is_crit) else Color(1.0, 1.0, 1.0, 1.0))
	dmg_lbl.add_theme_color_override("font_outline_color", Color(0.14, 0.02, 0.02, 1.0))
	dmg_lbl.add_theme_constant_override("outline_size", 8)
	vfx_layer.add_child(dmg_lbl)
	var ltw: Tween = dmg_lbl.create_tween(); ltw.set_parallel(true)
	ltw.tween_property(dmg_lbl, "position:y", dmg_lbl.position.y - 82.0, 0.52).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	ltw.tween_property(dmg_lbl, "modulate:a", 0.0, 0.52).set_delay(0.14); ltw.chain().tween_callback(dmg_lbl.queue_free)


func _trigger_screen_flash(alpha: float, dur: float) -> void:
	screen_flash.visible = true; screen_flash.modulate = Color(1.0, 1.0, 1.0, alpha)
	var tw: Tween = create_tween(); tw.tween_property(screen_flash, "modulate:a", 0.0, dur)
	tw.tween_callback(func() -> void: screen_flash.visible = false)


func _show_move_callout(text: String, col: Color) -> void:
	move_callout.visible = true; move_callout.text = text
	move_callout.add_theme_color_override("font_color", col); _callout_hide_timer = 1.2


func _on_super_triggered(attacker: Fighter, s_name: String, accent: Color) -> void:
	sfx_super.play(); _shake_amount = 28.0; _trigger_screen_flash(0.65, 0.34)
	super_dim.visible = true; super_dim.modulate = Color(1.0, 1.0, 1.0, 0.78)
	radial_lines.visible = true; radial_lines.modulate = Color(accent.r, accent.g, accent.b, 0.85)
	super_cutin.visible = true; super_cutin.texture = FighterTextures.PORTRAITS[attacker.character_id] as Texture2D
	super_cutin.scale = Vector2(1.45, 1.45); super_cutin.modulate = Color(1.0, 1.0, 1.0, 0.95)
	var ctw: Tween = create_tween(); ctw.set_parallel(true)
	ctw.tween_property(super_cutin, "scale", Vector2(1.0, 1.0), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	ctw.tween_property(super_cutin, "modulate:a", 0.0, 0.35).set_delay(0.28)
	ctw.tween_property(radial_lines, "modulate:a", 0.0, 0.45).set_delay(0.22)
	ctw.tween_property(super_dim, "modulate:a", 0.0, 0.52).set_delay(0.18)
	ctw.chain().tween_callback(func() -> void:
		super_cutin.visible = false; radial_lines.visible = false; super_dim.visible = false
	)

	banner_label.visible = true; banner_label.text = s_name + "!"
	banner_label.modulate = Color(accent.r, accent.g, accent.b, 1.0); banner_label.scale = Vector2(1.6, 1.6)
	var btw: Tween = create_tween()
	btw.tween_property(banner_label, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	btw.tween_interval(0.36); btw.tween_property(banner_label, "modulate:a", 0.0, 0.18)
	btw.tween_callback(func() -> void: banner_label.visible = false)

	var defender: Fighter = player2 if attacker == player1 else player1
	var dir: float = float(attacker.facing)
	var start_pos: Vector2 = attacker.global_position + Vector2(dir * 95.0, -142.0)
	_spawn_ground_crater(attacker.global_position, accent, true)

	var add_mat: CanvasItemMaterial = CanvasItemMaterial.new(); add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var wave: Sprite2D = Sprite2D.new(); wave.texture = TEX_WAVE; wave.material = add_mat; wave.global_position = start_pos
	wave.scale = Vector2(dir * 2.25, 2.55); wave.modulate = Color(accent.r, accent.g, accent.b, 1.0); vfx_layer.add_child(wave)
	var core: Sprite2D = Sprite2D.new(); core.texture = TEX_WAVE; core.material = add_mat; core.global_position = start_pos
	core.scale = Vector2(dir * 1.95, 1.15); core.modulate = Color(1.0, 1.0, 1.0, 1.0); vfx_layer.add_child(core)
	var bolt: Sprite2D = Sprite2D.new(); bolt.texture = TEX_LIGHTNING; bolt.material = add_mat; bolt.global_position = start_pos + Vector2(dir * 120.0, 0.0)
	bolt.scale = Vector2(dir * 2.2, 1.7); bolt.modulate = Color(1.0, 0.96, 0.55, 0.98); vfx_layer.add_child(bolt)

	var travel_x: float = clampf(start_pos.x + dir * 1120.0, -160.0, 1440.0)
	for sp in [wave, core, bolt]:
		var wtw: Tween = sp.create_tween()
		wtw.tween_property(sp, "global_position:x", travel_x, 0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		wtw.tween_property(sp, "modulate:a", 0.0, 0.22); wtw.chain().tween_callback(sp.queue_free)

	var in_front: bool = (defender.global_position.x - attacker.global_position.x) * dir >= -45.0
	if in_front and not defender.is_dead:
		var dmg: int = attacker.get_super_damage()
		# Extra ironclad anti-one-shot cap for enemy/boss Supers (at most 36% of Hero Max HP!)
		if attacker == player2:
			var max_allowed: int = maxi(int(round(float(defender.max_health) * 0.36)), 18)
			dmg = mini(dmg, max_allowed)
		_spawn_hit_vfx(defender.global_position + Vector2(0.0, -142.0), true, true, accent, "SUPER %d!" % dmg)
		_spawn_ground_crater(defender.global_position, accent, true)
		defender.take_hit(dmg, Vector2(dir * 640.0, -300.0), 0.55, true)
		if attacker.lifesteal_pct > 0.0 and attacker.health < attacker.max_health:
			attacker.health = mini(attacker.health + maxi(int(round(float(dmg) * attacker.lifesteal_pct)), 1), attacker.max_health)
			attacker.health_changed.emit(attacker.health, attacker.max_health)


func _on_hit_landed(world_pos: Vector2, damage: int, combo_count: int, move_name: String, is_heavy: bool, is_crit: bool, is_slam: bool, accent: Color, attacker: Fighter) -> void:
	var txt: String = ("CRIT %d!" % damage) if is_crit else (str(damage) + ("!" if is_heavy else ""))
	_spawn_hit_vfx(world_pos, is_heavy, is_crit, accent, txt)
	if is_slam:
		_spawn_ground_crater(Vector2(world_pos.x, FLOOR_Y), accent, true)
	if is_heavy:
		sfx_hit_heavy.play(); _shake_amount = 20.0 if is_slam else 16.0
		_hitstop_end_ms = Time.get_ticks_msec() + (95 if is_slam else 75)
		Engine.time_scale = 0.08; _trigger_screen_flash(0.42 if is_slam else 0.30, 0.16)
	else:
		sfx_hit_light.play(); _shake_amount = 7.5
		_hitstop_end_ms = Time.get_ticks_msec() + 38; Engine.time_scale = 0.15

	if attacker == player1:
		_show_move_callout(move_name, Color(1.0, 0.88, 0.25, 1.0) if is_slam else accent)
		if combo_count >= 2:
			combo_label.visible = true; combo_label.text = "%d HIT!" % combo_count
			combo_label.scale = Vector2(1.38, 1.38); _combo_hide_timer = 1.6
			var ctw: Tween = create_tween(); ctw.tween_property(combo_label, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _on_hit_blocked(world_pos: Vector2, _accent: Color) -> void:
	sfx_tap.pitch_scale = 0.72; sfx_tap.play()
	_spawn_hit_vfx(world_pos, false, false, Color(0.65, 0.88, 1.0, 1.0), "BLOCK!")
	_show_move_callout("BLOCKED!", Color(0.65, 0.88, 1.0, 1.0)); _shake_amount = 5.0


func _on_wall_bounced(world_pos: Vector2) -> void:
	sfx_hit_heavy.play()
	_spawn_hit_vfx(world_pos, true, false, Color(1.0, 0.72, 0.22, 1.0), "WALL!")
	_show_move_callout("WALL BOUNCE!", Color(1.0, 0.75, 0.25, 1.0)); _shake_amount = 16.0


func _on_ground_slammed(world_pos: Vector2, accent: Color) -> void:
	_spawn_ground_crater(world_pos, accent, true); _shake_amount = maxf(_shake_amount, 18.0)


func _on_step_dust(world_pos: Vector2, dir: float) -> void:
	var dp: Sprite2D = Sprite2D.new()
	dp.texture = TEX_DUST; dp.global_position = Vector2(world_pos.x, FLOOR_Y - 8.0)
	dp.scale = Vector2(0.32, 0.24); dp.modulate = Color(1.0, 0.96, 0.88, 0.52)
	vfx_layer.add_child(dp)
	var tw: Tween = dp.create_tween(); tw.set_parallel(true)
	tw.tween_property(dp, "position", dp.position + Vector2(dir * 42.0, -22.0), 0.28)
	tw.tween_property(dp, "scale", Vector2(0.75, 0.55), 0.28)
	tw.tween_property(dp, "modulate:a", 0.0, 0.28); tw.chain().tween_callback(dp.queue_free)


func _on_attack_started(_step_index: int) -> void:
	sfx_whoosh.pitch_scale = _rng.randf_range(0.92, 1.16); sfx_whoosh.play()


func _on_fighter_jumped() -> void:
	sfx_jump.pitch_scale = _rng.randf_range(0.95, 1.10); sfx_jump.play()


func _on_fighter_landed() -> void:
	sfx_land.pitch_scale = _rng.randf_range(0.92, 1.08); sfx_land.play()


func _on_player1_health_changed(current_health: int, max_hp: int) -> void:
	p1_health_bar.max_value = float(max_hp); p1_lag_bar.max_value = float(max_hp); p1_health_bar.value = float(current_health)


func _on_player2_health_changed(current_health: int, max_hp: int) -> void:
	p2_health_bar.max_value = float(max_hp); p2_lag_bar.max_value = float(max_hp); p2_health_bar.value = float(current_health)


func _on_player1_power_changed(current_power: float, max_pwr: float) -> void:
	p1_power_bar.max_value = max_pwr; p1_power_bar.value = current_power


func _on_player2_power_changed(current_power: float, max_pwr: float) -> void:
	p2_power_bar.max_value = max_pwr; p2_power_bar.value = current_power


func _on_timeout() -> void:
	if _match_over:
		return
	if player1.health >= player2.health:
		_finish_match(true, "TIME OVER!", player1.fighter_name + " WINS!")
	else:
		_finish_match(false, "TIME OVER!", player2.fighter_name + " WINS!")


func _on_fighter_died(fighter: Fighter) -> void:
	if player1.is_dead and player2.is_dead:
		_finish_match(false, "DOUBLE K.O.!", "DRAW")
	elif _match_over:
		return
	elif fighter == player1:
		_finish_match(false, "K.O.!", player2.fighter_name + " WINS!")
	else:
		_finish_match(true, "K.O.!", player1.fighter_name + " WINS!")


func _finish_match(player_won: bool, _title: String, winner_text: String) -> void:
	_match_over = true; _pending_player_won = player_won; _hitstop_end_ms = 0
	enemy_ai.enabled = false
	player1.move_input = 0.0; player2.move_input = 0.0
	player1.power_charging_enabled = false; player2.power_charging_enabled = false
	touch_controls.visible = false; banner_label.visible = false
	sfx_ko.play(); _shake_amount = 26.0; _trigger_screen_flash(0.68, 0.35)
	bgm_player.volume_db = -18.0
	if player_won:
		GameData.unlock_next_level(GameData.current_level)
	winner_label.text = winner_text
	Engine.time_scale = 0.25; _ko_overlay_end_ms = Time.get_ticks_msec() + 750


func _show_powerup_reward() -> void:
	powerup_overlay.visible = true
	victory_sparks.emitting = true
	var cleared_boss: bool = GameData.current_level >= GameData.LEVELS.size()
	win_banner.texture = TEX_BANNER_CHAMPION if cleared_boss else TEX_BANNER_VICTORY
	win_banner.pivot_offset = win_banner.size * 0.5
	win_banner.scale = Vector2(1.35, 1.35)
	var btw: Tween = create_tween()
	btw.tween_property(win_banner, "scale", Vector2.ONE, 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	var hp_pct: int = int(round(clampf(float(player1.health) / maxf(float(player1.max_health), 1.0) * 100.0, 0.0, 100.0)))
	if cleared_boss:
		win_subtitle.text = "ALL 8 ARENAS CONQUERED  •  HP LEFT: %d%%  •  PICK BONUS POWER" % hp_pct
	else:
		var next_lvl: int = GameData.current_level + 1
		var next_cfg: Dictionary = GameData.get_level(next_lvl)
		var next_enemy: Dictionary = GameData.get_fighter(str(next_cfg["enemy_id"]))
		var boss_tag: String = " [BOSS]" if next_lvl == GameData.LEVELS.size() else ""
		win_subtitle.text = "HP LEFT: %d%%  •  NEXT: L%d %s%s" % [hp_pct, next_lvl, str(next_enemy["name"]), boss_tag]

	for c in cards_row.get_children():
		c.queue_free()

	var idx: int = 0
	for p_cfg in GameData.pick_three_power_ups():
		var pid: String = str(p_cfg["id"])
		var col: Color = p_cfg["color"] as Color

		var card: PanelContainer = PanelContainer.new()
		card.custom_minimum_size = Vector2(296, 368)
		var card_sb: StyleBoxFlat = StyleBoxFlat.new()
		card_sb.bg_color = Color(0.05, 0.08, 0.16, 0.94)
		card_sb.set_border_width_all(3)
		card_sb.border_color = col
		card_sb.set_corner_radius_all(18)
		card_sb.content_margin_left = 18; card_sb.content_margin_right = 18
		card_sb.content_margin_top = 14; card_sb.content_margin_bottom = 16
		card_sb.shadow_color = Color(col.r, col.g, col.b, 0.28)
		card_sb.shadow_size = 14
		card.add_theme_stylebox_override("panel", card_sb)

		var vbox: VBoxContainer = VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 10)
		vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		card.add_child(vbox)

		var accent_bar: Panel = Panel.new()
		accent_bar.custom_minimum_size = Vector2(0, 6)
		var bar_sb: StyleBoxFlat = StyleBoxFlat.new()
		bar_sb.bg_color = col
		bar_sb.set_corner_radius_all(3)
		accent_bar.add_theme_stylebox_override("panel", bar_sb)
		vbox.add_child(accent_bar)

		var icon_rect: TextureRect = TextureRect.new()
		icon_rect.custom_minimum_size = Vector2(112, 112)
		icon_rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if FighterTextures.POWER_ICONS.has(pid):
			icon_rect.texture = FighterTextures.POWER_ICONS[pid] as Texture2D
		vbox.add_child(icon_rect)

		var title_lbl: Label = Label.new()
		title_lbl.text = str(p_cfg["name"])
		title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title_lbl.add_theme_font_override("font", FONT_RUSSO)
		title_lbl.add_theme_font_size_override("font_size", 23)
		title_lbl.add_theme_color_override("font_color", Color(0.98, 0.99, 1.0, 1.0))
		title_lbl.add_theme_color_override("font_outline_color", Color(0.03, 0.05, 0.12, 1.0))
		title_lbl.add_theme_constant_override("outline_size", 5)
		vbox.add_child(title_lbl)

		var badge_pill: PanelContainer = PanelContainer.new()
		badge_pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		var badge_sb: StyleBoxFlat = StyleBoxFlat.new()
		badge_sb.bg_color = Color(col.r, col.g, col.b, 0.18)
		badge_sb.set_border_width_all(2)
		badge_sb.border_color = col
		badge_sb.set_corner_radius_all(12)
		badge_sb.content_margin_left = 16; badge_sb.content_margin_right = 16
		badge_sb.content_margin_top = 4; badge_sb.content_margin_bottom = 4
		badge_pill.add_theme_stylebox_override("panel", badge_sb)
		var badge_lbl: Label = Label.new()
		badge_lbl.text = str(p_cfg.get("badge", "BOOST"))
		badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		badge_lbl.add_theme_font_override("font", FONT_CHAKRA_B)
		badge_lbl.add_theme_font_size_override("font_size", 16)
		badge_lbl.add_theme_color_override("font_color", col.lightened(0.35))
		badge_pill.add_child(badge_lbl)
		vbox.add_child(badge_pill)

		var desc_lbl: Label = Label.new()
		desc_lbl.text = str(p_cfg["desc"])
		desc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		desc_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		desc_lbl.add_theme_font_override("font", FONT_CHAKRA_B)
		desc_lbl.add_theme_font_size_override("font_size", 16)
		desc_lbl.add_theme_color_override("font_color", Color(0.84, 0.89, 0.96, 0.95))
		vbox.add_child(desc_lbl)

		var equip_btn: Button = Button.new()
		equip_btn.custom_minimum_size = Vector2(0, 48)
		equip_btn.text = "EQUIP POWER"
		equip_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		equip_btn.add_theme_font_override("font", FONT_RUSSO)
		equip_btn.add_theme_font_size_override("font_size", 19)
		equip_btn.add_theme_color_override("font_color", Color(1.0, 0.99, 0.96, 1.0))
		equip_btn.add_theme_color_override("font_outline_color", Color(0.06, 0.04, 0.02, 0.95))
		equip_btn.add_theme_constant_override("outline_size", 5)
		var btn_n: StyleBoxFlat = StyleBoxFlat.new()
		btn_n.bg_color = col.darkened(0.28)
		btn_n.set_border_width_all(2)
		btn_n.border_color = col.lightened(0.38)
		btn_n.set_corner_radius_all(12)
		var btn_h: StyleBoxFlat = btn_n.duplicate() as StyleBoxFlat
		btn_h.bg_color = col.darkened(0.08)
		equip_btn.add_theme_stylebox_override("normal", btn_n)
		equip_btn.add_theme_stylebox_override("hover", btn_h)
		equip_btn.add_theme_stylebox_override("pressed", btn_h)
		equip_btn.pressed.connect(func() -> void:
			sfx_powerup.play()
			GameData.apply_power_up(pid)
			powerup_overlay.visible = false
			victory_sparks.emitting = false
			if cleared_boss:
				_open_home()
			else:
				GameData.current_level += 1
				_start_match()
		)
		vbox.add_child(equip_btn)

		cards_row.add_child(card)
		card.pivot_offset = Vector2(148.0, 184.0)
		card.scale = Vector2(0.80, 0.80)
		card.modulate = Color(1.0, 1.0, 1.0, 0.0)
		var ctw: Tween = create_tween().set_parallel(true)
		var delay_s: float = 0.08 * float(idx)
		ctw.tween_property(card, "scale", Vector2.ONE, 0.28).set_delay(delay_s).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		ctw.tween_property(card, "modulate:a", 1.0, 0.22).set_delay(delay_s)
		idx += 1


func _on_restart_pressed() -> void:
	sfx_tap.play(); _start_match()


func _set_world_paused(paused: bool) -> void:
	var mode: Node.ProcessMode = Node.PROCESS_MODE_DISABLED if paused else Node.PROCESS_MODE_INHERIT
	player1.process_mode = mode
	player2.process_mode = mode
	enemy_ai.process_mode = mode
	vfx_layer.process_mode = mode


func _handle_back_pressed() -> void:
	if exit_overlay.visible:
		_close_exit_dialog()
		return
	if select_overlay.visible:
		sfx_tap.play()
		_open_home()
		return
	sfx_tap.play()
	var in_active_match: bool = (not _in_menu) and (not ko_overlay.visible) and (not powerup_overlay.visible)
	_open_exit_dialog(in_active_match)


func _open_exit_dialog(in_match: bool) -> void:
	if not _is_exit_paused:
		_saved_time_scale = Engine.time_scale
	_is_exit_paused = true
	Engine.time_scale = 1.0
	_set_world_paused(true)
	if in_match:
		exit_title.text = "QUIT MATCH?"
		exit_subtitle.text = "Battle is paused. Resume, return Home, or exit app?"
		exit_stay_btn.text = "RESUME"
		exit_home_btn.visible = true
	else:
		exit_title.text = "EXIT GAME?"
		exit_subtitle.text = "Progress is saved. Are you sure you want to exit?"
		exit_stay_btn.text = "STAY"
		exit_home_btn.visible = false
	exit_overlay.visible = true
	exit_card.pivot_offset = exit_card.size * 0.5
	exit_card.scale = Vector2(0.84, 0.84)
	var etw: Tween = create_tween()
	etw.tween_property(exit_card, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _close_exit_dialog() -> void:
	sfx_tap.play()
	exit_overlay.visible = false
	_is_exit_paused = false
	Engine.time_scale = _saved_time_scale
	_set_world_paused(false)


func _exit_to_home_from_dialog() -> void:
	sfx_tap.play()
	_open_home()


func _confirm_exit_app() -> void:
	GameData.save_progress()
	get_tree().quit()

