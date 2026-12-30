class_name Fighter
extends CharacterBody2D

signal health_changed(current_health: int, max_health: int)
signal power_changed(current_power: float, max_power: float)
signal fighter_died(fighter: Fighter)
signal hit_landed(world_pos: Vector2, damage: int, combo_count: int, move_name: String, is_heavy: bool, is_crit: bool, is_slam: bool, accent: Color, attacker: Fighter)
signal hit_blocked(world_pos: Vector2, accent: Color)
signal wall_bounced(world_pos: Vector2)
signal ground_slammed(world_pos: Vector2, accent: Color)
signal super_triggered(fighter: Fighter, super_name: String, accent: Color)
signal attack_started(step_index: int)
signal step_dust(world_pos: Vector2, dir: float)
signal jumped()
signal landed()

enum State { IDLE, MOVE, JUMP, ATTACK, SUPER, BLOCK, HITSTUN, DEAD }
enum AttackPhase { NONE, STARTUP, ACTIVE, RECOVERY }

const RIG_DATA: Dictionary = {
	1: {
		"foot": Vector2(194.0, 540.0),
		"far_sole": Vector2(22.0, 133.0),
		"near_sole": Vector2(-34.0, 136.0),
		"pivots": {
			"hip": Vector2(196.0, 266.0),
			"head": Vector2(216.0, 134.0),
			"sash": Vector2(158.0, 248.0),
			"far_shoulder": Vector2(248.0, 152.0),
			"far_elbow": Vector2(306.0, 200.0),
			"near_shoulder": Vector2(138.0, 148.0),
			"near_elbow": Vector2(118.0, 210.0),
			"far_hip": Vector2(234.0, 302.0),
			"far_knee": Vector2(304.0, 386.0),
			"near_hip": Vector2(168.0, 304.0),
			"near_knee": Vector2(114.0, 404.0),
		},
		"offsets": {
			"sash": Vector2(-142.0, -29.0),
			"head": Vector2(-61.0, -127.0),
			"far_upper_arm": Vector2(-20.0, -39.0),
			"far_forearm": Vector2(-21.0, -82.0),
			"near_upper_arm": Vector2(-45.0, -27.0),
			"near_forearm": Vector2(-19.0, -63.0),
			"far_thigh": Vector2(-35.0, -26.0),
			"far_shin": Vector2(-45.0, -23.0),
			"near_thigh": Vector2(-152.0, -26.0),
			"near_shin": Vector2(-71.0, -23.0),
			"torso": Vector2(-74.0, -154.0),
		},
	},
	2: {
		"foot": Vector2(222.0, 540.0),
		"far_sole": Vector2(22.0, 142.0),
		"near_sole": Vector2(-44.0, 137.0),
		"pivots": {
			"hip": Vector2(232.0, 268.0),
			"head": Vector2(256.0, 128.0),
			"sash": Vector2(206.0, 118.0),
			"far_shoulder": Vector2(296.0, 152.0),
			"far_elbow": Vector2(344.0, 212.0),
			"near_shoulder": Vector2(182.0, 148.0),
			"near_elbow": Vector2(140.0, 216.0),
			"far_hip": Vector2(278.0, 300.0),
			"far_knee": Vector2(362.0, 372.0),
			"near_hip": Vector2(204.0, 304.0),
			"near_knee": Vector2(148.0, 404.0),
		},
		"offsets": {
			"sash": Vector2(-189.0, -43.0),
			"head": Vector2(-61.0, -121.0),
			"far_upper_arm": Vector2(-20.0, -53.0),
			"far_forearm": Vector2(-30.0, -113.0),
			"near_upper_arm": Vector2(-85.0, -21.0),
			"near_forearm": Vector2(-32.0, -29.0),
			"far_thigh": Vector2(-35.0, -26.0),
			"far_shin": Vector2(-41.0, -23.0),
			"near_thigh": Vector2(-106.0, -26.0),
			"near_shin": Vector2(-97.0, -23.0),
			"torso": Vector2(-68.0, -159.0),
		},
	},
}

const ZERO_POSE: Dictionary = {
	"hip_dx": 0.0, "hip_dy": 0.0, "hip_rot": 0.0,
	"torso": 0.0, "head": 0.0, "sash": 0.0,
	"far_arm": 0.0, "far_fore": 0.0,
	"near_arm": 0.0, "near_fore": 0.0,
	"far_thigh": 0.0, "far_shin": 0.0,
	"near_thigh": 0.0, "near_shin": 0.0,
}

@export_range(1, 2) var player_id: int = 1
@export var character_id: String = "p1"
@export var rig_base: int = 1
@export var fighter_name: String = "AZURE"
@export var super_name: String = "STORM BREAKER"
@export var max_health: int = 100
@export var max_power: float = 100.0
@export var accent_color: Color = Color(0.22, 0.86, 1.0, 1.0)
@export var floor_y: float = 610.0
@export var opponent: Fighter = null

@export_group("Movement")
@export var move_speed: float = 400.0
@export var acceleration: float = 3000.0
@export var ground_friction: float = 2500.0
@export var air_friction: float = 150.0
@export var hitstun_friction: float = 420.0
@export var jump_velocity: float = -820.0
@export var gravity: float = 1780.0

var damage_mult: float = 1.0
var super_mult: float = 1.0
var charge_rate_mult: float = 1.0
var lifesteal_pct: float = 0.0
var crit_chance: float = 0.0
var base_move_speed: float = 400.0
var power_charging_enabled: bool = true
var fixed_super_damage: int = 0

var move_input: float = 0.0
var health: int = 100
var power: float = 0.0
var facing: int = 1
var is_dead: bool = false
var is_blocking: bool = false
var state: State = State.IDLE
var attack_phase: AttackPhase = AttackPhase.NONE
var combo_count: int = 0

# Real spring-damper physics for HAIR & SASH so they whip naturally with wind & impact!
var _hair_angle: float = 0.0
var _hair_vel: float = 0.0
var _sash_angle: float = 0.0
var _sash_vel: float = 0.0
var _prev_vx: float = 0.0
var _prev_vy: float = 0.0

var _combo_step: int = 0
var _combo_queued: bool = false
var _is_air_dropkick: bool = false
var _phase_timer: float = 0.0
var _super_timer: float = 0.0
var _block_timer: float = 0.0
var _hitstun_timer: float = 0.0
var _hit_flash_timer: float = 0.0
var _land_timer: float = 0.0
var _dust_timer: float = 0.0
var _anim_time: float = 0.0
var _base_hitbox_x: float = 98.0
var _base_hip_pos: Vector2 = Vector2(0.0, -274.0)
var _was_on_floor: bool = true
var _afterimage_timer: float = 0.0
var _combo_reset_timer: float = 0.0
var _wall_bounce_armed: bool = false
var _pose: Dictionary = ZERO_POSE.duplicate()
var _hit_targets_this_swing: Array[Fighter] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

# 4-HIT WWE PRO-WRESTLING COMBO CHAIN:
# 0: CLOTHESLINE (fast lunging stiff arm)
# 1: BIG BOOT (high sweeping launch kick)
# 2: SPEAR TACKLE (full-speed bull-rush shoulder tackle!)
# 3: POWERBOMB SLAM (massive jumping slam crushing opponent into the floor!)
var _combo_steps: Array[Dictionary] = [
	{"name": "CLOTHESLINE", "startup": 0.055, "active": 0.12,  "recovery": 0.15, "damage": 9,  "knockback": Vector2(145.0, -80.0),  "hitstun": 0.34, "lunge": 210.0, "heavy": false, "slam": false, "vfx": "clothesline"},
	{"name": "BIG BOOT",    "startup": 0.070, "active": 0.135, "recovery": 0.17, "damage": 12, "knockback": Vector2(180.0, -165.0), "hitstun": 0.42, "lunge": 270.0, "heavy": false, "slam": false, "vfx": "boot"},
	{"name": "SPEAR!",      "startup": 0.085, "active": 0.16,  "recovery": 0.18, "damage": 15, "knockback": Vector2(360.0, -190.0), "hitstun": 0.48, "lunge": 540.0, "heavy": true,  "slam": false, "vfx": "spear"},
	{"name": "POWERBOMB!",  "startup": 0.125, "active": 0.18,  "recovery": 0.32, "damage": 24, "knockback": Vector2(640.0, -340.0), "hitstun": 0.62, "lunge": 380.0, "heavy": true,  "slam": true,  "vfx": "powerbomb"},
]

@onready var ground_shadow: Sprite2D = $GroundShadow
@onready var visual_root: Node2D = $VisualRoot
@onready var aura_glow: Sprite2D = $VisualRoot/AuraGlow
@onready var aura_particles: CPUParticles2D = $VisualRoot/AuraParticles
@onready var rig_skeleton: Skeleton2D = $VisualRoot/RigSkeleton
@onready var slash_vfx: Sprite2D = $VisualRoot/SlashVFX
@onready var wave_vfx: Sprite2D = $VisualRoot/WaveVFX
@onready var hurt_box: Area2D = $HurtBox
@onready var hurt_box_shape: CollisionShape2D = $HurtBox/HurtBoxShape
@onready var hit_box: Area2D = $HitBox
@onready var hit_box_shape: CollisionShape2D = $HitBox/HitBoxShape

@onready var hip_bone: Bone2D = $VisualRoot/RigSkeleton/HipBone
@onready var torso_bone: Bone2D = $VisualRoot/RigSkeleton/HipBone/TorsoBone
@onready var head_bone: Bone2D = $VisualRoot/RigSkeleton/HipBone/TorsoBone/HeadBone
@onready var hair_bone: Bone2D = $VisualRoot/RigSkeleton/HipBone/TorsoBone/HeadBone/HairBone
@onready var hair_crown_sprite: Sprite2D = $VisualRoot/RigSkeleton/HipBone/TorsoBone/HeadBone/HairBone/HairCrownSprite
@onready var sash_bone: Bone2D = $VisualRoot/RigSkeleton/HipBone/TorsoBone/SashBone
@onready var far_arm_bone: Bone2D = $VisualRoot/RigSkeleton/HipBone/TorsoBone/FarArmBone
@onready var far_forearm_bone: Bone2D = $VisualRoot/RigSkeleton/HipBone/TorsoBone/FarArmBone/FarForearmBone
@onready var near_arm_bone: Bone2D = $VisualRoot/RigSkeleton/HipBone/TorsoBone/NearArmBone
@onready var near_forearm_bone: Bone2D = $VisualRoot/RigSkeleton/HipBone/TorsoBone/NearArmBone/NearForearmBone
@onready var far_thigh_bone: Bone2D = $VisualRoot/RigSkeleton/HipBone/FarThighBone
@onready var far_shin_bone: Bone2D = $VisualRoot/RigSkeleton/HipBone/FarThighBone/FarShinBone
@onready var near_thigh_bone: Bone2D = $VisualRoot/RigSkeleton/HipBone/NearThighBone
@onready var near_shin_bone: Bone2D = $VisualRoot/RigSkeleton/HipBone/NearThighBone/NearShinBone
@onready var far_sole: Marker2D = $VisualRoot/RigSkeleton/HipBone/FarThighBone/FarShinBone/FarSole
@onready var near_sole: Marker2D = $VisualRoot/RigSkeleton/HipBone/NearThighBone/NearShinBone/NearSole

@onready var part_sprites: Dictionary = {
	"sash": $VisualRoot/RigSkeleton/HipBone/TorsoBone/SashBone/SashSprite,
	"head": $VisualRoot/RigSkeleton/HipBone/TorsoBone/HeadBone/HeadSprite,
	"torso": $VisualRoot/RigSkeleton/HipBone/TorsoBone/TorsoSprite,
	"far_upper_arm": $VisualRoot/RigSkeleton/HipBone/TorsoBone/FarArmBone/FarUpperArmSprite,
	"far_forearm": $VisualRoot/RigSkeleton/HipBone/TorsoBone/FarArmBone/FarForearmBone/FarForearmSprite,
	"near_upper_arm": $VisualRoot/RigSkeleton/HipBone/TorsoBone/NearArmBone/NearUpperArmSprite,
	"near_forearm": $VisualRoot/RigSkeleton/HipBone/TorsoBone/NearArmBone/NearForearmBone/NearForearmSprite,
	"far_thigh": $VisualRoot/RigSkeleton/HipBone/FarThighBone/FarThighSprite,
	"far_shin": $VisualRoot/RigSkeleton/HipBone/FarThighBone/FarShinBone/FarShinSprite,
	"near_thigh": $VisualRoot/RigSkeleton/HipBone/NearThighBone/NearThighSprite,
	"near_shin": $VisualRoot/RigSkeleton/HipBone/NearThighBone/NearShinBone/NearShinSprite,
}


func _ready() -> void:
	_rng.randomize()
	base_move_speed = move_speed
	health = max_health
	power = 0.0
	_base_hitbox_x = absf(hit_box.position.x)
	_setup_skeleton_rig()
	_apply_accent_colors()
	_configure_combat_layers()

	hit_box.monitoring = true
	hit_box.monitorable = false
	hurt_box.monitoring = false
	hurt_box.monitorable = true
	hit_box_shape.disabled = true
	slash_vfx.visible = false
	wave_vfx.visible = false
	if not hit_box.area_entered.is_connected(_on_hit_box_area_entered):
		hit_box.area_entered.connect(_on_hit_box_area_entered)

	_pose = ZERO_POSE.duplicate()
	_apply_pose_to_bones()
	_update_facing()
	health_changed.emit(health, max_health)
	power_changed.emit(power, max_power)


func set_character(char_id: String, base_rig_id: int, f_name: String, accent: Color, s_name: String) -> void:
	character_id = char_id
	rig_base = base_rig_id
	fighter_name = f_name
	accent_color = accent
	super_name = s_name
	if is_node_ready():
		_setup_skeleton_rig()
		_apply_accent_colors()
		_apply_pose_to_bones()


func apply_combat_stats(new_max_hp: int, dmg_m: float, spd_m: float, sup_m: float, chg_m: float, ls_pct: float, cr_pct: float) -> void:
	max_health = maxi(new_max_hp, 20)
	health = max_health
	damage_mult = dmg_m
	move_speed = base_move_speed * spd_m
	super_mult = sup_m
	charge_rate_mult = chg_m
	lifesteal_pct = ls_pct
	crit_chance = cr_pct
	health_changed.emit(health, max_health)


func add_power(amount: float) -> void:
	if is_dead or not power_charging_enabled:
		return
	var next_p: float = clampf(power + amount * charge_rate_mult, 0.0, max_power)
	if absf(next_p - power) > 0.01:
		power = next_p
		power_changed.emit(power, max_power)


func start_block(duration: float = 0.36) -> void:
	if is_dead or state in [State.HITSTUN, State.SUPER, State.ATTACK]:
		return
	is_blocking = true
	state = State.BLOCK
	_block_timer = duration
	velocity.x *= 0.25


func use_super() -> bool:
	if is_dead or state == State.HITSTUN or state == State.SUPER:
		return false
	if power < max_power:
		return false
	power = 0.0
	power_changed.emit(power, max_power)
	_cancel_attack()
	is_blocking = false
	state = State.SUPER
	_super_timer = 0.72
	_afterimage_timer = 0.0
	velocity.x = 0.0
	_update_facing()
	super_triggered.emit(self, super_name, accent_color)
	return true


func get_super_damage() -> int:
	if fixed_super_damage > 0:
		return fixed_super_damage
	return int(round(46.0 * super_mult * maxf(damage_mult * 0.80, 1.0)))


func _setup_skeleton_rig() -> void:
	var r_id: int = 1 if rig_base == 1 else 2
	var tex_key: String = character_id if FighterTextures.RIGS.has(character_id) else ("p1" if r_id == 1 else "p2")
	var tex_map: Dictionary = FighterTextures.RIGS[tex_key] as Dictionary
	var data: Dictionary = RIG_DATA[r_id] as Dictionary
	var foot: Vector2 = data["foot"] as Vector2
	var piv: Dictionary = data["pivots"] as Dictionary
	var offs: Dictionary = data["offsets"] as Dictionary

	var hip_p: Vector2 = piv["hip"] as Vector2
	_base_hip_pos = Vector2(0.0, hip_p.y - foot.y)
	hip_bone.position = _base_hip_pos
	torso_bone.position = Vector2.ZERO
	head_bone.position = (piv["head"] as Vector2) - hip_p
	sash_bone.position = (piv["sash"] as Vector2) - hip_p
	far_arm_bone.position = (piv["far_shoulder"] as Vector2) - hip_p
	far_forearm_bone.position = (piv["far_elbow"] as Vector2) - (piv["far_shoulder"] as Vector2)
	near_arm_bone.position = (piv["near_shoulder"] as Vector2) - hip_p
	near_forearm_bone.position = (piv["near_elbow"] as Vector2) - (piv["near_shoulder"] as Vector2)
	far_thigh_bone.position = (piv["far_hip"] as Vector2) - hip_p
	far_shin_bone.position = (piv["far_knee"] as Vector2) - (piv["far_hip"] as Vector2)
	near_thigh_bone.position = (piv["near_hip"] as Vector2) - hip_p
	near_shin_bone.position = (piv["near_knee"] as Vector2) - (piv["near_hip"] as Vector2)

	far_sole.position = data["far_sole"] as Vector2
	near_sole.position = data["near_sole"] as Vector2

	for part_name in part_sprites.keys():
		var sp: Sprite2D = part_sprites[part_name] as Sprite2D
		sp.texture = tex_map[part_name] as Texture2D
		sp.centered = false
		sp.offset = offs[part_name] as Vector2

	# Position HairBone right at the upper scalp of HeadBone so spikes whip realistically without covering eyes!
	var head_off: Vector2 = offs["head"] as Vector2
	hair_bone.position = Vector2(0.0, -68.0)
	if FighterTextures.HAIR_CROWNS.has(tex_key):
		hair_crown_sprite.texture = FighterTextures.HAIR_CROWNS[tex_key] as Texture2D
		hair_crown_sprite.centered = false
		hair_crown_sprite.offset = head_off - hair_bone.position


func _physics_process(delta: float) -> void:
	_anim_time += delta
	if _combo_reset_timer > 0.0:
		_combo_reset_timer = maxf(_combo_reset_timer - delta, 0.0)
		if _combo_reset_timer == 0.0:
			combo_count = 0
	if _land_timer > 0.0:
		_land_timer = maxf(_land_timer - delta, 0.0)
	if power_charging_enabled and not is_dead and state != State.SUPER:
		add_power(7.0 * delta)
	if not is_on_floor():
		velocity.y += gravity * delta
	if _hit_flash_timer > 0.0:
		_hit_flash_timer = maxf(_hit_flash_timer - delta, 0.0)
		if _hit_flash_timer == 0.0 and not is_dead:
			rig_skeleton.modulate = Color.WHITE

	match state:
		State.DEAD:
			var dead_decel: float = ground_friction if is_on_floor() else air_friction
			velocity.x = move_toward(velocity.x, 0.0, dead_decel * delta)

		State.BLOCK:
			_block_timer -= delta
			velocity.x = move_toward(velocity.x, 0.0, ground_friction * delta)
			if _block_timer <= 0.0:
				is_blocking = false
				state = State.IDLE

		State.HITSTUN:
			_hitstun_timer -= delta
			var stun_decel: float = hitstun_friction if is_on_floor() else air_friction
			velocity.x = move_toward(velocity.x, 0.0, stun_decel * delta)
			# WWE Cage/Rope-style WALL BOUNCE!
			if _wall_bounce_armed and is_on_wall():
				_wall_bounce_armed = false
				var bounce_dir: float = -signf(_prev_vx) if absf(_prev_vx) > 20.0 else float(facing)
				velocity = Vector2(bounce_dir * 420.0, -340.0)
				_hitstun_timer = maxf(_hitstun_timer, 0.45)
				wall_bounced.emit(global_position + Vector2(0.0, -135.0))
			if _hitstun_timer <= 0.0:
				_wall_bounce_armed = false
				rig_skeleton.modulate = Color.WHITE
				state = State.IDLE if is_on_floor() else State.JUMP

		State.SUPER:
			_super_timer -= delta
			velocity.x = move_toward(velocity.x, 0.0, ground_friction * delta)
			if _super_timer <= 0.0:
				state = State.IDLE if is_on_floor() else State.JUMP

		State.ATTACK:
			_process_attack(delta)

		State.IDLE, State.MOVE, State.JUMP:
			_update_facing()
			var input_dir: float = clampf(move_input, -1.0, 1.0)
			if absf(input_dir) > 0.05:
				velocity.x = move_toward(velocity.x, input_dir * move_speed, acceleration * delta)
				if is_on_floor():
					_dust_timer -= delta
					if _dust_timer <= 0.0:
						_dust_timer = 0.14
						step_dust.emit(global_position, -signf(velocity.x))
			else:
				var decel: float = ground_friction if is_on_floor() else air_friction
				velocity.x = move_toward(velocity.x, 0.0, decel * delta)

			if not is_on_floor():
				state = State.JUMP
			elif absf(velocity.x) > 12.0:
				state = State.MOVE
			else:
				state = State.IDLE

	var pre_vx: float = velocity.x
	var pre_vy: float = velocity.y
	move_and_slide()

	# Real spring-damper physics impulse for dynamic hair & sash!
	var accel_x: float = (velocity.x - pre_vx) + (velocity.x - _prev_vx) * 0.45
	var wind_x: float = sin(_anim_time * 3.1 + float(player_id) * 1.9) * 18.0 + sin(_anim_time * 7.4) * 6.0
	var aura_gust: float = 28.0 if (state == State.SUPER or power >= max_power) else 0.0
	var target_hair: float = clampf(-velocity.x * float(facing) * 0.032 - velocity.y * 0.010 + wind_x * 0.24 + aura_gust * sin(_anim_time * 24.0) * 0.16, -14.0, 14.0)
	_hair_vel += ((target_hair - _hair_angle) * 155.0 - accel_x * 0.02 - _hair_vel * 12.5) * delta
	_hair_angle = clampf(_hair_angle + _hair_vel * delta, -16.0, 16.0)

	var target_sash: float = clampf(-velocity.x * float(facing) * 0.075 - velocity.y * 0.02 + wind_x * 0.75 + aura_gust * sin(_anim_time * 20.0) * 0.4, -40.0, 40.0)
	_sash_vel += ((target_sash - _sash_angle) * 110.0 - _sash_vel * 8.5) * delta
	_sash_angle = clampf(_sash_angle + _sash_vel * delta, -44.0, 44.0)

	_prev_vx = velocity.x
	_prev_vy = pre_vy

	var on_floor_now: bool = is_on_floor()
	if on_floor_now and not _was_on_floor and not is_dead:
		_land_timer = 0.14
		step_dust.emit(global_position, 0.0)
		landed.emit()
		if _is_air_dropkick:
			_is_air_dropkick = false
			ground_slammed.emit(global_position, accent_color)
	_was_on_floor = on_floor_now

	_update_skeletal_animation(delta)
	_update_shadow()


func jump() -> bool:
	if is_dead or state in [State.HITSTUN, State.ATTACK, State.SUPER]:
		return false
	if not is_on_floor():
		return false
	is_blocking = false
	velocity.y = jump_velocity
	state = State.JUMP
	_land_timer = 0.0
	step_dust.emit(global_position, 0.0)
	jumped.emit()
	return true


func attack() -> bool:
	if is_dead or state in [State.HITSTUN, State.SUPER]:
		return false
	is_blocking = false
	if state == State.ATTACK:
		if _combo_step < _combo_steps.size() - 1:
			_combo_queued = true
			return true
		return false
	if not is_on_floor():
		# WWE Diving Dropkick in mid-air!
		_is_air_dropkick = true
		_start_attack(1)
		velocity = Vector2(float(facing) * 380.0, 260.0)
		return true
	_is_air_dropkick = false
	_start_attack(0)
	return true


func take_hit(damage: int, knockback: Vector2, hitstun_duration: float, is_slam: bool = false) -> void:
	if is_dead:
		return
	# Smart Block/Guard reduces damage by 78% and sparks metallic pushback!
	if is_blocking and state == State.BLOCK and not is_slam:
		var chip: int = maxi(int(round(float(damage) * 0.22)), 1)
		health = maxi(health - chip, 1)
		health_changed.emit(health, max_health)
		add_power(11.0)
		velocity.x = signf(knockback.x) * 165.0
		_hair_vel -= signf(knockback.x) * 140.0
		hit_blocked.emit(global_position + Vector2(float(facing) * 38.0, -142.0), accent_color)
		return

	_cancel_attack()
	health = maxi(health - damage, 0)
	health_changed.emit(health, max_health)
	add_power(10.0)
	velocity = knockback
	_wall_bounce_armed = absf(knockback.x) >= 340.0
	_hair_vel -= signf(knockback.x) * float(facing) * 380.0
	rig_skeleton.modulate = Color(2.4, 2.4, 2.4, 1.0)
	_hit_flash_timer = 0.12

	if is_slam:
		ground_slammed.emit(global_position, accent_color)

	if health <= 0:
		_die(signf(knockback.x))
		return

	state = State.HITSTUN
	_hitstun_timer = hitstun_duration


func reset_fighter(spawn_position: Vector2) -> void:
	global_position = spawn_position
	velocity = Vector2.ZERO
	move_input = 0.0
	health = max_health
	power = 0.0
	is_dead = false
	is_blocking = false
	_is_air_dropkick = false
	_wall_bounce_armed = false
	state = State.IDLE
	combo_count = 0
	_combo_reset_timer = 0.0
	_hitstun_timer = 0.0
	_hit_flash_timer = 0.0
	_super_timer = 0.0
	_land_timer = 0.0
	_hair_angle = 0.0
	_hair_vel = 0.0
	_sash_angle = 0.0
	_sash_vel = 0.0
	_cancel_attack()
	_pose = ZERO_POSE.duplicate()
	_apply_pose_to_bones()
	rig_skeleton.modulate = Color.WHITE
	visual_root.rotation_degrees = 0.0
	visual_root.position = Vector2.ZERO
	hurt_box_shape.set_deferred("disabled", false)
	aura_particles.emitting = true
	_update_facing()
	_update_shadow()
	health_changed.emit(health, max_health)
	power_changed.emit(power, max_power)


func is_attacking() -> bool:
	return state == State.ATTACK or state == State.SUPER


func is_in_hitstun() -> bool:
	return state == State.HITSTUN


func _apply_accent_colors() -> void:
	aura_glow.modulate = Color(accent_color.r, accent_color.g, accent_color.b, 0.30)
	aura_particles.color = Color(accent_color.r, accent_color.g, accent_color.b, 0.78)
	slash_vfx.modulate = Color(accent_color.r, accent_color.g, accent_color.b, 0.96)
	wave_vfx.modulate = Color(accent_color.r, accent_color.g, accent_color.b, 0.98)


func _configure_combat_layers() -> void:
	collision_layer = 0
	collision_mask = 0
	set_collision_layer_value(2, true)
	set_collision_mask_value(1, true)
	hurt_box.collision_layer = 0
	hurt_box.collision_mask = 0
	hit_box.collision_layer = 0
	hit_box.collision_mask = 0
	if player_id == 1:
		hurt_box.set_collision_layer_value(3, true)
		hit_box.set_collision_layer_value(5, true)
		hit_box.set_collision_mask_value(4, true)
	else:
		hurt_box.set_collision_layer_value(4, true)
		hit_box.set_collision_layer_value(6, true)
		hit_box.set_collision_mask_value(3, true)


func _update_facing() -> void:
	if opponent == null or not is_instance_valid(opponent):
		return
	var dx: float = opponent.global_position.x - global_position.x
	if absf(dx) > 4.0:
		facing = 1 if dx > 0.0 else -1
	visual_root.scale.x = float(facing)
	hit_box.position.x = _base_hitbox_x * float(facing)


func _compute_target_pose() -> Dictionary:
	var p: Dictionary = ZERO_POSE.duplicate()
	var t: float = _anim_time

	match state:
		State.IDLE:
			var b: float = sin(t * 4.6)
			var b2: float = sin(t * 4.6 - 0.65)
			p["hip_dy"] = b * 7.0
			p["torso"] = b * 2.4
			p["head"] = -b * 2.0
			p["far_arm"] = b2 * 5.5 - 4.0
			p["far_fore"] = b2 * -4.0
			p["near_arm"] = -b2 * 5.0 + 3.0
			p["near_fore"] = b2 * 4.0
			p["far_thigh"] = -b * 4.0
			p["far_shin"] = b * 5.5
			p["near_thigh"] = b * 4.0
			p["near_shin"] = -b * 5.5
			if _land_timer > 0.0:
				p["hip_dy"] = 24.0
				p["torso"] = 12.0
				p["far_thigh"] = -20.0
				p["far_shin"] = 26.0
				p["near_thigh"] = 18.0
				p["near_shin"] = -22.0

		State.BLOCK:
			p["hip_dy"] = 12.0
			p["torso"] = -8.0
			p["head"] = 10.0
			p["far_arm"] = -30.0
			p["far_fore"] = 28.0
			p["near_arm"] = -22.0
			p["near_fore"] = 14.0
			p["far_thigh"] = -10.0
			p["far_shin"] = 14.0
			p["near_thigh"] = 14.0

		State.MOVE:
			var fwd: float = signf(velocity.x) * float(facing)
			var sr: float = clampf(absf(velocity.x) / maxf(move_speed, 1.0), 0.2, 1.0)
			var stride: float = sin(t * 13.5) * sr
			var stride_c: float = cos(t * 13.5) * sr
			p["hip_dy"] = -absf(stride_c) * 11.0 + 6.0
			p["torso"] = fwd * 14.0 + stride_c * 3.0
			p["head"] = -fwd * 9.0
			p["far_thigh"] = -stride * 28.0 - 4.0
			p["far_shin"] = maxf(0.0, stride * 34.0) + 10.0
			p["near_thigh"] = stride * 28.0 + 4.0
			p["near_shin"] = minf(0.0, -stride * 28.0) - 8.0
			p["far_arm"] = stride * 22.0 - 10.0
			p["far_fore"] = 12.0 - stride * 8.0
			p["near_arm"] = -stride * 24.0 + 8.0
			p["near_fore"] = stride * 10.0

		State.JUMP:
			if velocity.y < -60.0:
				p["hip_dy"] = -6.0; p["torso"] = 9.0; p["head"] = -7.0
				p["far_arm"] = -36.0; p["far_fore"] = 26.0; p["near_arm"] = 28.0; p["near_fore"] = -14.0
				p["far_thigh"] = -46.0; p["far_shin"] = 60.0; p["near_thigh"] = 18.0; p["near_shin"] = -10.0
			else:
				p["hip_dy"] = 0.0; p["torso"] = -6.0; p["head"] = 4.0
				p["far_arm"] = -20.0; p["far_fore"] = 10.0; p["near_arm"] = -28.0; p["near_fore"] = -12.0
				p["far_thigh"] = -18.0; p["far_shin"] = 18.0; p["near_thigh"] = 16.0; p["near_shin"] = -18.0

		State.SUPER:
			p["hip_dx"] = 20.0; p["hip_dy"] = 8.0; p["torso"] = 18.0; p["head"] = -14.0
			p["far_arm"] = -60.0; p["far_fore"] = 90.0; p["near_arm"] = 38.0; p["near_fore"] = -22.0
			p["far_thigh"] = -26.0; p["far_shin"] = 26.0; p["near_thigh"] = 26.0; p["near_shin"] = -14.0

		State.ATTACK:
			match _combo_step:
				0: # WWE STIFF CLOTHESLINE
					if attack_phase == AttackPhase.STARTUP:
						p["hip_dy"] = 10.0; p["torso"] = -12.0; p["head"] = 8.0; p["far_arm"] = 22.0; p["far_fore"] = -14.0
					elif attack_phase == AttackPhase.ACTIVE:
						p["hip_dx"] = 18.0; p["hip_dy"] = 8.0; p["torso"] = 15.0; p["head"] = -10.0
						p["far_arm"] = -46.0; p["far_fore"] = 94.0; p["near_arm"] = 24.0; p["near_fore"] = -16.0
						p["far_thigh"] = -18.0; p["far_shin"] = 18.0; p["near_thigh"] = 18.0; p["near_shin"] = -12.0
					else:
						p["torso"] = 5.0; p["far_arm"] = -18.0; p["far_fore"] = 38.0

				1: # WWE BIG BOOT / DIVING DROPKICK
					if attack_phase == AttackPhase.STARTUP:
						p["hip_dy"] = 8.0; p["torso"] = -12.0; p["head"] = 9.0
						p["far_thigh"] = -44.0; p["far_shin"] = 70.0; p["far_arm"] = 16.0; p["near_arm"] = -18.0
					elif attack_phase == AttackPhase.ACTIVE:
						p["hip_dx"] = 16.0; p["hip_dy"] = -6.0; p["torso"] = -20.0; p["head"] = 16.0
						p["far_arm"] = 28.0; p["near_arm"] = -24.0
						p["far_thigh"] = -90.0; p["far_shin"] = 10.0; p["near_thigh"] = 10.0
					else:
						p["torso"] = -6.0; p["far_thigh"] = -28.0; p["far_shin"] = 32.0

				2: # WWE SPEAR TACKLE (full horizontal bull-rush!)
					if attack_phase == AttackPhase.STARTUP:
						p["hip_dx"] = -14.0; p["hip_dy"] = 26.0; p["torso"] = 16.0; p["head"] = -12.0
						p["far_thigh"] = -24.0; p["far_shin"] = 34.0; p["near_thigh"] = 24.0; p["near_shin"] = -22.0
					elif attack_phase == AttackPhase.ACTIVE:
						p["hip_dx"] = 30.0; p["hip_dy"] = 20.0; p["torso"] = 28.0; p["head"] = -18.0
						p["far_arm"] = -40.0; p["far_fore"] = 76.0; p["near_arm"] = 30.0
						p["far_thigh"] = -34.0; p["far_shin"] = 32.0; p["near_thigh"] = 30.0; p["near_shin"] = -18.0
					else:
						p["hip_dx"] = 12.0; p["torso"] = 12.0

				3: # WWE POWERBOMB SLAM FINISHER!
					if attack_phase == AttackPhase.STARTUP:
						p["hip_dy"] = -28.0; p["torso"] = -22.0; p["head"] = 14.0
						p["far_arm"] = -72.0; p["far_fore"] = 18.0; p["near_arm"] = -20.0; p["near_fore"] = -24.0
						p["far_thigh"] = -36.0; p["far_shin"] = 48.0; p["near_thigh"] = 20.0; p["near_shin"] = -16.0
					elif attack_phase == AttackPhase.ACTIVE:
						p["hip_dx"] = 28.0; p["hip_dy"] = 20.0; p["torso"] = 28.0; p["head"] = -18.0
						p["far_arm"] = -58.0; p["far_fore"] = 88.0; p["near_arm"] = 40.0; p["near_fore"] = -22.0
						p["far_thigh"] = -28.0; p["far_shin"] = 28.0; p["near_thigh"] = 28.0; p["near_shin"] = -16.0
					else:
						p["hip_dx"] = 14.0; p["hip_dy"] = 14.0; p["torso"] = 14.0; p["far_arm"] = -20.0

		State.HITSTUN:
			var jitter: float = sin(t * 70.0) * 5.0
			p["hip_dx"] = -12.0 + jitter; p["hip_dy"] = 6.0; p["torso"] = -24.0; p["head"] = -24.0
			p["far_arm"] = -30.0; p["far_fore"] = -18.0; p["near_arm"] = 34.0; p["near_fore"] = 14.0
			p["far_thigh"] = -22.0; p["far_shin"] = 28.0; p["near_thigh"] = 10.0

		State.DEAD:
			p["hip_dy"] = 18.0; p["torso"] = -26.0; p["head"] = -22.0
			p["far_arm"] = -45.0; p["near_arm"] = 38.0; p["far_thigh"] = -16.0; p["far_shin"] = 22.0

	p["sash"] = _sash_angle
	return p


func _update_skeletal_animation(delta: float) -> void:
	var target: Dictionary = _compute_target_pose()
	var blend_speed: float = 30.0 if state in [State.ATTACK, State.HITSTUN, State.SUPER, State.BLOCK] else 16.0
	var weight: float = minf(delta * blend_speed, 1.0)
	for key in _pose.keys():
		_pose[key] = lerpf(float(_pose[key]), float(target[key]), weight)

	_apply_pose_to_bones()
	hair_bone.rotation_degrees = _hair_angle

	if is_on_floor() and state != State.DEAD:
		_ground_feet_exact()

	var pulse: float = 0.24 + 0.14 * sin(_anim_time * 5.5)
	if state == State.SUPER:
		aura_glow.modulate.a = 0.98
		_spawn_afterimage_tick(delta)
	elif state == State.ATTACK and attack_phase == AttackPhase.STARTUP:
		aura_glow.modulate.a = 0.62
	elif state == State.ATTACK and attack_phase == AttackPhase.ACTIVE:
		aura_glow.modulate.a = 0.85
		_spawn_afterimage_tick(delta)
	elif power >= max_power and not is_dead:
		aura_glow.modulate.a = 0.56 + 0.25 * sin(_anim_time * 14.0)
	elif state == State.HITSTUN:
		aura_glow.modulate.a = 0.14
	elif state == State.DEAD:
		aura_glow.modulate.a = 0.0
	else:
		aura_glow.modulate.a = pulse + (0.12 if state in [State.MOVE, State.JUMP] else 0.0)


func _ground_feet_exact() -> void:
	var far_y: float = far_sole.global_position.y
	var near_y: float = near_sole.global_position.y
	var lowest_sole_y: float = maxf(far_y, near_y)
	var diff_y: float = floor_y - lowest_sole_y
	if absf(diff_y) > 0.15:
		hip_bone.position.y += diff_y / maxf(rig_skeleton.scale.y * absf(scale.y), 0.01)


func _apply_pose_to_bones() -> void:
	hip_bone.position = _base_hip_pos + Vector2(float(_pose["hip_dx"]), float(_pose["hip_dy"]))
	hip_bone.rotation_degrees = float(_pose["hip_rot"])
	torso_bone.rotation_degrees = float(_pose["torso"])
	head_bone.rotation_degrees = float(_pose["head"])
	sash_bone.rotation_degrees = float(_pose["sash"])
	far_arm_bone.rotation_degrees = float(_pose["far_arm"])
	far_forearm_bone.rotation_degrees = float(_pose["far_fore"])
	near_arm_bone.rotation_degrees = float(_pose["near_arm"])
	near_forearm_bone.rotation_degrees = float(_pose["near_fore"])
	far_thigh_bone.rotation_degrees = float(_pose["far_thigh"])
	far_shin_bone.rotation_degrees = float(_pose["far_shin"])
	near_thigh_bone.rotation_degrees = float(_pose["near_thigh"])
	near_shin_bone.rotation_degrees = float(_pose["near_shin"])


func _update_shadow() -> void:
	var height: float = maxf(floor_y - global_position.y, 0.0)
	ground_shadow.position = Vector2(0.0, height + 2.0)
	var factor: float = clampf(1.0 - height / 420.0, 0.30, 1.0)
	ground_shadow.scale = Vector2(0.95 * factor, 0.44 * factor)
	ground_shadow.modulate.a = 0.78 * factor


func _spawn_afterimage_tick(delta: float) -> void:
	_afterimage_timer -= delta
	if _afterimage_timer > 0.0 or get_parent() == null:
		return
	_afterimage_timer = 0.04
	var ghost_root: Node2D = Node2D.new()
	ghost_root.z_index = z_index - 1
	ghost_root.modulate = Color(accent_color.r, accent_color.g, accent_color.b, 0.48)
	get_parent().add_child(ghost_root)
	for sp_val in part_sprites.values():
		var src: Sprite2D = sp_val as Sprite2D
		if src == null or src.texture == null:
			continue
		var copy: Sprite2D = Sprite2D.new()
		copy.texture = src.texture
		copy.centered = false
		copy.offset = src.offset
		copy.global_transform = src.global_transform
		copy.z_index = src.z_index
		ghost_root.add_child(copy)
	var tw: Tween = ghost_root.create_tween()
	tw.tween_property(ghost_root, "modulate:a", 0.0, 0.16)
	tw.tween_callback(ghost_root.queue_free)


func _start_attack(step_index: int) -> void:
	state = State.ATTACK
	_combo_step = clampi(step_index, 0, _combo_steps.size() - 1)
	_combo_queued = false
	_hit_targets_this_swing.clear()
	_afterimage_timer = 0.0
	attack_phase = AttackPhase.STARTUP
	var step: Dictionary = _combo_steps[_combo_step]
	_phase_timer = float(step["startup"])
	_set_hitbox_enabled(false)
	slash_vfx.visible = false
	wave_vfx.visible = false
	attack_started.emit(_combo_step)


func _process_attack(delta: float) -> void:
	var decel: float = ground_friction if is_on_floor() else air_friction
	velocity.x = move_toward(velocity.x, 0.0, decel * delta)
	_phase_timer -= delta
	var step: Dictionary = _combo_steps[_combo_step]

	match attack_phase:
		AttackPhase.STARTUP:
			if _phase_timer <= 0.0:
				attack_phase = AttackPhase.ACTIVE
				_phase_timer = float(step["active"])
				_set_hitbox_enabled(true)
				_show_attack_vfx(step["vfx"] as String)
				_hair_vel -= 220.0
				if is_on_floor():
					velocity.x = float(facing) * float(step["lunge"])
					step_dust.emit(global_position, -float(facing))

		AttackPhase.ACTIVE:
			if slash_vfx.visible:
				slash_vfx.modulate.a = maxf(slash_vfx.modulate.a - delta * 4.5, 0.0)
				slash_vfx.scale += Vector2(1.6, 1.6) * delta
			if wave_vfx.visible:
				wave_vfx.position.x += 340.0 * delta
				wave_vfx.modulate.a = maxf(wave_vfx.modulate.a - delta * 3.0, 0.0)
			if _phase_timer <= 0.0:
				_set_hitbox_enabled(false)
				attack_phase = AttackPhase.RECOVERY
				_phase_timer = float(step["recovery"])
				slash_vfx.visible = false
				wave_vfx.visible = false

		AttackPhase.RECOVERY:
			if _combo_queued and _combo_step < _combo_steps.size() - 1:
				_start_attack(_combo_step + 1)
				return
			if _phase_timer <= 0.0:
				_finish_attack()

		AttackPhase.NONE:
			_finish_attack()


func _show_attack_vfx(vfx_kind: String) -> void:
	if vfx_kind == "clothesline":
		slash_vfx.visible = true; slash_vfx.position = Vector2(108.0, -158.0); slash_vfx.rotation_degrees = -6.0; slash_vfx.scale = Vector2(0.82, 0.65); slash_vfx.modulate = Color(accent_color.r, accent_color.g, accent_color.b, 0.98)
	elif vfx_kind == "boot":
		slash_vfx.visible = true; slash_vfx.position = Vector2(106.0, -168.0); slash_vfx.rotation_degrees = -26.0; slash_vfx.scale = Vector2(1.08, 0.98); slash_vfx.modulate = Color(1.0, 0.95, 0.65, 1.0)
	elif vfx_kind == "spear":
		wave_vfx.visible = true; wave_vfx.position = Vector2(118.0, -135.0); wave_vfx.scale = Vector2(1.15, 1.05); wave_vfx.modulate = Color(accent_color.r, accent_color.g, accent_color.b, 0.96)
	elif vfx_kind == "powerbomb":
		wave_vfx.visible = true; wave_vfx.position = Vector2(138.0, -148.0); wave_vfx.scale = Vector2(1.42, 1.48); wave_vfx.modulate = Color(1.0, 0.92, 0.55, 1.0)
		slash_vfx.visible = true; slash_vfx.position = Vector2(124.0, -148.0); slash_vfx.rotation_degrees = 0.0; slash_vfx.scale = Vector2(1.32, 1.25); slash_vfx.modulate = Color(accent_color.r, accent_color.g, accent_color.b, 1.0)


func _finish_attack() -> void:
	_cancel_attack()
	if not is_dead:
		state = State.IDLE if is_on_floor() else State.JUMP


func _cancel_attack() -> void:
	_set_hitbox_enabled(false)
	_hit_targets_this_swing.clear()
	_combo_step = 0
	_combo_queued = false
	attack_phase = AttackPhase.NONE
	_phase_timer = 0.0
	slash_vfx.visible = false
	wave_vfx.visible = false


func _set_hitbox_enabled(enabled: bool) -> void:
	hit_box_shape.set_deferred("disabled", not enabled)


func _die(knockback_dir: float) -> void:
	is_dead = true
	state = State.DEAD
	_cancel_attack()
	hurt_box_shape.set_deferred("disabled", true)
	aura_particles.emitting = false
	aura_glow.modulate.a = 0.0
	rig_skeleton.modulate = Color(0.74, 0.74, 0.80, 1.0)
	var fall_dir: float = -1.0 if knockback_dir < 0.0 else (1.0 if knockback_dir > 0.0 else -float(facing))
	var tw: Tween = create_tween()
	tw.set_parallel(true)
	tw.tween_property(visual_root, "rotation_degrees", 82.0 * fall_dir, 0.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(visual_root, "position", Vector2(0.0, -34.0), 0.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	fighter_died.emit(self)


func _on_hit_box_area_entered(area: Area2D) -> void:
	if is_dead or attack_phase != AttackPhase.ACTIVE:
		return
	var target: Node = area.get_parent()
	if target == self or not target is Fighter:
		return
	var defender: Fighter = target as Fighter
	if defender.is_dead or defender in _hit_targets_this_swing:
		return

	_hit_targets_this_swing.append(defender)
	var step: Dictionary = _combo_steps[_combo_step]
	var move_name: String = "DROPKICK!" if _is_air_dropkick else str(step["name"])
	var raw_damage: float = float(step["damage"]) * damage_mult * (1.2 if _is_air_dropkick else 1.0)
	var is_crit: bool = crit_chance > 0.0 and _rng.randf() < crit_chance
	if is_crit:
		raw_damage *= 1.9
	var damage: int = maxi(int(round(raw_damage)), 1)
	var knockback: Vector2 = step["knockback"] as Vector2
	var hitstun: float = float(step["hitstun"])
	var is_slam: bool = bool(step["slam"]) or _is_air_dropkick
	var is_heavy: bool = bool(step["heavy"]) or is_crit or is_slam
	var dir: float = signf(defender.global_position.x - global_position.x)
	if dir == 0.0:
		dir = float(facing)

	combo_count += 1
	_combo_reset_timer = 1.8
	add_power(15.0 if not is_heavy else 20.0)

	if lifesteal_pct > 0.0 and health < max_health:
		var heal: int = maxi(int(round(float(damage) * lifesteal_pct)), 1)
		health = mini(health + heal, max_health)
		health_changed.emit(health, max_health)

	var hit_pos: Vector2 = (global_position + defender.global_position) * 0.5 + Vector2(0.0, -148.0)
	hit_landed.emit(hit_pos, damage, combo_count, move_name, is_heavy, is_crit, is_slam, accent_color, self)
	defender.take_hit(damage, Vector2(dir * knockback.x, knockback.y), hitstun, is_slam)
