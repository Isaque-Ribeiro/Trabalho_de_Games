class_name PlayerCombatComponent
extends Node
## Combate do astronauta: laser, munição, golpes corpo a corpo e lança arremessada.
## O personagem continua dono do movimento e do estado físico; este componente executa ataques.

const MELEE: Dictionary = {
	&"spear": {"size": Vector2(90, 24), "reach": 85.0, "damage": 2, "time": 0.15},
	&"slash": {"size": Vector2(210, 155), "reach": 132.0, "damage": 3, "time": 0.22},
	&"thrust": {"size": Vector2(310, 33), "reach": 187.0, "damage": 4, "time": 0.25},
	&"down": {"size": Vector2(80, 70), "reach": 85.0, "damage": 2, "time": 0.18},
}

@export var spear_throw_scene: PackedScene
@export var muzzle_reach: float = 60.0
@export var spear_throw_cooldown: float = 0.8

var _actor: CharacterBody2D
var _laser: WeaponComponent
var _muzzle: Marker2D
var _muzzle_base_y: float = 0.0
var _body_size: Vector2 = Vector2.ZERO
var _melee: Area2D
var _melee_shape: CollisionShape2D
var _melee_visual: ShapeVisual
var _grapple: PlatformerGrappleComponent
var _melee_left: float = 0.0
var _melee_kind: StringName = &""
var _melee_hits: Array = []
var _throw_cd: float = 0.0


func _ready() -> void:
	_actor = get_parent() as CharacterBody2D
	_laser = _actor.get_node("LaserGun") as WeaponComponent
	_muzzle = _actor.get_node("Muzzle") as Marker2D
	_muzzle_base_y = _muzzle.position.y
	var body_shape := _actor.get_node("CollisionShape2D") as CollisionShape2D
	_body_size = (body_shape.shape as RectangleShape2D).size
	_melee = _actor.get_node("SpearHitbox") as Area2D
	_melee_shape = _actor.get_node("SpearHitbox/CollisionShape2D") as CollisionShape2D
	_melee_visual = _actor.get_node("SpearHitbox/Visual") as ShapeVisual
	_grapple = _actor.get_node("GrappleComponent") as PlatformerGrappleComponent
	_melee_shape.shape = _melee_shape.shape.duplicate()
	_melee.monitoring = false
	_melee_visual.visible = false


func set_crouch_shift(shift: float) -> void:
	_muzzle.position.y = _muzzle_base_y + shift


func tick_timers(delta: float) -> void:
	_throw_cd = maxf(_throw_cd - delta, 0.0)


func physics_step(delta: float) -> void:
	if float(_actor.get("_stun_left")) > 0.0:
		return
	var facing := float(_actor.get("facing"))
	_muzzle.position.x = muzzle_reach * facing
	if Input.is_action_pressed(&"attack_laser"):
		_laser.try_fire(_muzzle.global_position, Vector2(facing, 0.0))
	if Input.is_action_just_pressed(&"reload"):
		_laser.start_reload()
	if Input.is_action_just_pressed(&"attack_spear"):
		if not _actor.is_on_floor() and Input.is_action_pressed(&"move_down") and not _grapple.is_hooked():
			_start_melee(&"down")
		else:
			_start_melee(&"slash" if bool(_actor.get("has_sword")) else &"spear")
	if bool(_actor.get("has_sword")) and Input.is_action_just_pressed(&"attack_thrust"):
		_start_melee(&"thrust")
	if Input.is_action_just_pressed(&"throw_spear"):
		_throw_spear(Vector2(facing, 0.0))
	if Input.is_action_just_pressed(&"throw_spear_up"):
		_throw_spear(Vector2.UP)
	if _melee_left > 0.0:
		_melee_left -= delta
		_apply_melee_hits()
		if _melee_left <= 0.0:
			_melee.monitoring = false
			_melee_visual.visible = false


func disable() -> void:
	_melee.monitoring = false
	_melee_visual.visible = false
	_melee_left = 0.0


func _start_melee(kind: StringName) -> void:
	if _melee_left > 0.0:
		return
	var data: Dictionary = MELEE[kind]
	var size: Vector2 = data["size"]
	_melee_kind = kind
	_melee_left = data["time"]
	_melee_hits.clear()
	(_melee_shape.shape as RectangleShape2D).size = size
	var half := size / 2.0
	var facing := float(_actor.get("facing"))
	if kind == &"down":
		_melee.position = Vector2(0.0, data["reach"])
		_melee.scale.x = 1.0
		_melee_visual.points = PackedVector2Array([
			Vector2(-half.x * 0.3, -half.y), Vector2(half.x * 0.3, -half.y), Vector2(half.x * 0.3, half.y * 0.75),
			Vector2(0.0, half.y), Vector2(-half.x * 0.3, half.y * 0.75)
		])
	else:
		var melee_y := -5.0
		if bool(_actor.get("crouching")):
			melee_y = _body_size.y * 0.5 - 4.0 - size.y * 0.5
		_melee.position = Vector2(float(data["reach"]) * facing, melee_y)
		_melee.scale.x = facing
		_melee_visual.points = PackedVector2Array([
			Vector2(-half.x, -half.y * 0.3), Vector2(half.x * 0.75, -half.y * 0.3), Vector2(half.x, 0.0),
			Vector2(half.x * 0.75, half.y * 0.3), Vector2(-half.x, half.y * 0.3)
		])
	_melee_visual.fill_color = Color(0.95, 0.85, 0.5) if kind == &"spear" or kind == &"down" else Color(0.6, 0.85, 1.0)
	_melee.monitoring = true
	_melee_visual.visible = true


func _apply_melee_hits() -> void:
	var targets: Array = _melee.get_overlapping_areas()
	targets.append_array(_melee.get_overlapping_bodies())
	var hurtbox := _actor.get_node("Hurtbox")
	for target in targets:
		if target == _actor or target == hurtbox:
			continue
		var receiver := Damage.resolve(target, false)
		var bounce: bool = receiver == null and (target as Node).is_in_group(&"bounce")
		var key: Object = receiver if receiver != null else target
		if (receiver == null and not bounce) or key in _melee_hits:
			continue
		_melee_hits.append(key)
		if receiver != null:
			Damage.deal(receiver, int(MELEE[_melee_kind]["damage"]), _actor.global_position)
		elif target.has_method(&"on_bounced"):
			target.call(&"on_bounced")
		if _melee_kind == &"down":
			var strength = target.get(&"bounce_velocity")
			var planet_physics := _actor.get("physics") as PlanetPhysics
			_actor.velocity.y = float(strength) if strength != null else -planet_physics.jump_velocity_px()
			_actor.set("_air_jumps_left", int(_actor.call("_air_jumps_max")))
			_actor.set("_air_dashed", false)


func _throw_spear(direction: Vector2) -> void:
	if _throw_cd > 0.0 or spear_throw_scene == null:
		return
	_throw_cd = spear_throw_cooldown
	var facing := float(_actor.get("facing"))
	var offset := Vector2(0.0, -60.0) if direction == Vector2.UP else Vector2(facing * 40.0, -8.0)
	Projectile.spawn(spear_throw_scene, _actor.get_tree(), _actor.global_position + offset, direction)
