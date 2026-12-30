class_name EnemyAI
extends Node

enum AIState { CHASE, ATTACK, RETREAT, IDLE_PAUSE }

@export var fighter: Fighter = null
@export var target: Fighter = null
@export var enabled: bool = true

@export_group("Behavior")
@export var attack_range: float = 152.0
@export var attack_cooldown_min: float = 0.55
@export var attack_cooldown_max: float = 0.95
@export var max_combo_hits: int = 4
@export var chase_jump_chance: float = 0.34
@export var retreat_chance: float = 0.28
@export var retreat_jump_chance: float = 0.26
@export var block_chance: float = 0.25
@export var can_use_super: bool = true
@export var super_use_chance: float = 0.65

@export_group("Arena Bounds")
@export var arena_left_x: float = 0.0
@export var arena_right_x: float = 1280.0

var _state: AIState = AIState.CHASE
var _state_timer: float = 0.0
var _attack_cooldown_timer: float = 0.35
var _combo_tap_timer: float = 0.0
var _jump_decision_timer: float = 0.8
var _super_check_timer: float = 0.7
var _block_check_timer: float = 0.25
var _attacks_remaining: int = 0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()


func apply_level_difficulty(lvl_cfg: Dictionary) -> void:
	attack_cooldown_min = float(lvl_cfg["cd_min"])
	attack_cooldown_max = float(lvl_cfg["cd_max"])
	max_combo_hits = int(lvl_cfg["max_combo"])
	retreat_chance = float(lvl_cfg["retreat"])
	chase_jump_chance = float(lvl_cfg["jump_ch"])
	block_chance = float(lvl_cfg.get("block_ch", 0.25))
	can_use_super = bool(lvl_cfg["can_super"])
	super_use_chance = float(lvl_cfg["super_chance"])


func reset_ai() -> void:
	_state = AIState.CHASE
	_state_timer = 0.0
	_attack_cooldown_timer = 0.35
	_combo_tap_timer = 0.0
	_jump_decision_timer = _rng.randf_range(0.6, 1.2)
	_super_check_timer = 0.8
	_block_check_timer = 0.2
	_attacks_remaining = 0
	enabled = true


func _physics_process(delta: float) -> void:
	if not enabled or fighter == null or target == null:
		return
	if fighter.is_dead or target.is_dead:
		fighter.move_input = 0.0
		return

	_attack_cooldown_timer = maxf(_attack_cooldown_timer - delta, 0.0)
	_jump_decision_timer = maxf(_jump_decision_timer - delta, 0.0)
	_super_check_timer = maxf(_super_check_timer - delta, 0.0)
	_block_check_timer = maxf(_block_check_timer - delta, 0.0)

	if fighter.is_in_hitstun():
		fighter.move_input = 0.0
		_attacks_remaining = 0
		_state = AIState.CHASE
		return

	var dx: float = target.global_position.x - fighter.global_position.x
	var dist: float = absf(dx)

	# Smart defensive Block/Guard against incoming player attacks!
	if target.is_attacking() and dist < 210.0 and not fighter.is_attacking() and _block_check_timer <= 0.0:
		_block_check_timer = 0.38
		if _rng.randf() < block_chance:
			fighter.start_block(0.38)
			return

	# Aggressive Super unleash!
	if can_use_super and fighter.power >= fighter.max_power and _super_check_timer <= 0.0:
		_super_check_timer = _rng.randf_range(0.45, 0.95)
		if dist < 680.0 and _rng.randf() < super_use_chance:
			fighter.move_input = 0.0
			if fighter.use_super():
				return

	match _state:
		AIState.CHASE:
			_process_chase(dx, dist)
		AIState.ATTACK:
			_process_attack(delta, dx, dist)
		AIState.RETREAT:
			_process_retreat(delta, dx)
		AIState.IDLE_PAUSE:
			_process_idle_pause(delta, dist)


func _process_chase(dx: float, dist: float) -> void:
	fighter.move_input = signf(dx) if dist > 16.0 else 0.0
	if _jump_decision_timer <= 0.0:
		_jump_decision_timer = _rng.randf_range(0.75, 1.45)
		if dist > 130.0 and dist < 490.0 and _rng.randf() < chase_jump_chance:
			fighter.jump()
			if dist < 300.0 and _rng.randf() < 0.55:
				fighter.attack() # Diving Dropkick!

	if dist <= attack_range:
		if _attack_cooldown_timer <= 0.0:
			_enter_attack_state()
		elif _rng.randf() < 0.45:
			_enter_retreat_state(false)
		else:
			_state = AIState.IDLE_PAUSE
			_state_timer = _rng.randf_range(0.14, 0.28)


func _process_attack(delta: float, dx: float, dist: float) -> void:
	fighter.move_input = 0.0
	_state_timer -= delta
	_combo_tap_timer = maxf(_combo_tap_timer - delta, 0.0)

	if dist > attack_range + 75.0 and not fighter.is_attacking():
		_state = AIState.CHASE
		return

	if _attacks_remaining > 0 and _combo_tap_timer <= 0.0:
		if fighter.attack():
			_attacks_remaining -= 1
			_combo_tap_timer = _rng.randf_range(0.12, 0.19)

	if (_attacks_remaining <= 0 and not fighter.is_attacking()) or _state_timer <= 0.0:
		_attack_cooldown_timer = _rng.randf_range(attack_cooldown_min, attack_cooldown_max)
		_choose_post_attack_state(dx)


func _process_retreat(delta: float, dx: float) -> void:
	_state_timer -= delta
	var away_dir: float = -signf(dx)
	if away_dir == 0.0:
		away_dir = -float(fighter.facing)
	var near_left: bool = away_dir < 0.0 and fighter.global_position.x < arena_left_x + 90.0
	var near_right: bool = away_dir > 0.0 and fighter.global_position.x > arena_right_x - 90.0
	if near_left or near_right:
		_state = AIState.CHASE
		return
	fighter.move_input = away_dir
	if _state_timer <= 0.0:
		_state = AIState.CHASE


func _process_idle_pause(delta: float, dist: float) -> void:
	fighter.move_input = 0.0
	_state_timer -= delta
	if dist <= attack_range and _attack_cooldown_timer <= 0.0:
		_enter_attack_state()
	elif _state_timer <= 0.0:
		_state = AIState.CHASE


func _enter_attack_state() -> void:
	fighter.move_input = 0.0
	_state = AIState.ATTACK
	_attacks_remaining = _rng.randi_range(maxi(max_combo_hits - 1, 2), maxi(max_combo_hits, 2))
	_combo_tap_timer = 0.0
	_state_timer = 1.65


func _enter_retreat_state(allow_jump: bool) -> void:
	_state = AIState.RETREAT
	_state_timer = _rng.randf_range(0.24, 0.45)
	if allow_jump and _rng.randf() < retreat_jump_chance:
		fighter.jump()


func _choose_post_attack_state(_dx: float) -> void:
	var roll: float = _rng.randf()
	if roll < retreat_chance:
		_enter_retreat_state(true)
	elif roll < retreat_chance + 0.14:
		_state = AIState.IDLE_PAUSE
		_state_timer = _rng.randf_range(0.14, 0.28)
	else:
		_state = AIState.CHASE
