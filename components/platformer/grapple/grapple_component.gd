class_name PlatformerGrappleComponent
extends Node
## Responsável exclusivamente pelo gancho do PlayerPlatformer.
## O CharacterBody2D continua sendo dono da velocidade e da colisão física.

const WORLD_LAYER := 1
const ANCHOR_GROUPS: Array[StringName] = [&"grapple_anchor", &"grapple_point", &"hook_anchors"]

@export_group("Gancho")
@export var grapple_range: float = 900.0
@export var grapple_min_height: float = 32.0
@export var swing_gravity_min: float = 980.0
@export var swing_force_ratio: float = 3.0
@export var max_swing_ratio: float = 2.4
@export var swing_damping: float = 0.2
@export var release_keep: float = 1.1
@export var release_jump_ratio: float = 0.33
@export var grapple_cooldown: float = 0.3

var _actor: CharacterBody2D
var _hooked: bool = false
var _anchor: Node2D
var _rope_len: float = 0.0
var _cooldown: float = 0.0
var _miss_left: float = 0.0
var _rope: Line2D
var _highlighted: Node2D
var _visual: Node2D


func _ready() -> void:
	_actor = get_parent() as CharacterBody2D
	_visual = _actor.get_node("Visual") as Node2D
	_rope = Line2D.new()
	_rope.name = "GrappleRope"
	_rope.top_level = true
	_rope.width = 5.0
	_rope.default_color = Color(0.95, 0.78, 0.32)
	_rope.z_index = 3
	_rope.visible = false
	add_child(_rope)


func is_hooked() -> bool:
	return _hooked


func can_attach() -> bool:
	return _cooldown <= 0.0 and not _hooked


## Atualiza recarga, animação de tentativa e destaque de âncoras.
func tick_timers(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)


func physics_tick(delta: float) -> void:
	if _miss_left > 0.0:
		_miss_left -= delta
		_rope.visible = _miss_left > 0.0
		if _rope.visible:
			var facing := float(_actor.get("facing"))
			var hand := _hand()
			_rope.points = PackedVector2Array([
				hand,
				hand + Vector2(facing * 0.7, -0.7).normalized() * grapple_range * 0.4 * (1.0 - _miss_left / 0.15)
			])
	elif not _hooked:
		_set_highlight(_find_anchor() if _highlight_wanted() else null)


func try_attach() -> bool:
	if not can_attach():
		return false
	_cooldown = grapple_cooldown
	var target := _find_anchor()
	if target == null:
		_miss_left = 0.15
		return false
	_anchor = target
	_rope_len = maxf(_actor.global_position.distance_to(_anchor.global_position), 120.0)
	_hooked = true
	_set_anchor_active(true)
	_set_highlight(null)
	_actor.set("_dash_left", 0.0)
	_actor.call("_set_crouch", false)
	_rope.visible = true
	return true


func process_swing(delta: float, axis: float) -> void:
	if not _hooked:
		return
	if not is_instance_valid(_anchor):
		release(false)
		return
	var planet_physics := _actor.get("physics") as PlanetPhysics
	var anchor_pos := _anchor.global_position
	var v: Vector2 = _actor.velocity
	v.y += maxf(planet_physics.gravity_px(), swing_gravity_min) * delta
	var offset := _actor.global_position - anchor_pos
	var dist := maxf(offset.length(), 0.001)
	var radial := offset / dist
	if axis != 0.0:
		var tangent := Vector2(-radial.y, radial.x)
		if tangent.x < 0.0:
			tangent = -tangent
		v += tangent * axis * float(_actor.call("_run")) * swing_force_ratio * delta
	if dist >= _rope_len:
		var outward := v.dot(radial)
		if outward > 0.0:
			v -= radial * outward
	v *= maxf(1.0 - swing_damping * delta, 0.0)
	_actor.velocity = v.limit_length(float(_actor.call("_run")) * max_swing_ratio)
	_actor.move_and_slide()
	offset = _actor.global_position - anchor_pos
	if offset.length() > _rope_len:
		_actor.move_and_collide(-offset.normalized() * (offset.length() - _rope_len))
	_rope.points = PackedVector2Array([_hand(), anchor_pos])
	_visual.rotation = clampf((_actor.global_position.x - anchor_pos.x) / _rope_len * 0.7, -0.5, 0.5)
	if absf(_actor.velocity.x) > 60.0:
		_actor.set("facing", signf(_actor.velocity.x))
	if Input.is_action_just_pressed(&"jump"):
		release(true)
	elif Input.is_action_just_pressed(&"grapple") or Input.is_action_just_pressed(&"dash") or float(_actor.get("_stun_left")) > 0.0:
		release(false)
	elif _actor.is_on_floor() and _actor.velocity.length() < 120.0:
		release(false)


func release(boost: bool) -> void:
	if not _hooked:
		return
	_hooked = false
	_rope.visible = false
	_visual.rotation = 0.0
	_set_anchor_active(false)
	_anchor = null
	_cooldown = grapple_cooldown
	_actor.set("_air_jumps_left", int(_actor.call("_air_jumps_max")))
	_actor.set("_air_dashed", false)
	_actor.velocity *= release_keep
	var planet_physics := _actor.get("physics") as PlanetPhysics
	var up := planet_physics.jump_velocity_px() * release_jump_ratio
	if boost and _actor.velocity.y > -up:
		_actor.velocity.y = -up


func clear_highlight() -> void:
	_set_highlight(null)


func _hand() -> Vector2:
	return _actor.global_position + Vector2(float(_actor.get("facing")) * 10.0, -30.0)


func _find_anchor() -> Node2D:
	var best: Node2D = null
	var best_score := INF
	var space := _actor.get_world_2d().direct_space_state
	for group in ANCHOR_GROUPS:
		for node in _actor.get_tree().get_nodes_in_group(group):
			var anchor := node as Node2D
			if anchor == null or not anchor.is_visible_in_tree():
				continue
			var offset := anchor.global_position - _actor.global_position
			if offset.length() > grapple_range or offset.y > -grapple_min_height:
				continue
			var query := PhysicsRayQueryParameters2D.create(_actor.global_position, anchor.global_position, WORLD_LAYER)
			query.exclude = [_actor.get_rid()]
			var hit := space.intersect_ray(query)
			if not hit.is_empty() and hit.get("collider") != anchor and not anchor.is_ancestor_of(hit.get("collider")):
				continue
			var behind := offset.x * float(_actor.get("facing")) < -60.0
			var score := offset.length() + (400.0 if behind else 0.0)
			if score < best_score:
				best_score = score
				best = anchor
	return best


func _highlight_wanted() -> bool:
	return Engine.get_physics_frames() % 4 == 0 and not _actor.get_tree().get_nodes_in_group(&"grapple_point").is_empty()


func _set_highlight(target: Node2D) -> void:
	if target == _highlighted:
		return
	if is_instance_valid(_highlighted) and _highlighted.has_method(&"set_highlight"):
		_highlighted.call(&"set_highlight", false)
	_highlighted = target
	if is_instance_valid(_highlighted) and _highlighted.has_method(&"set_highlight"):
		_highlighted.call(&"set_highlight", true)


func _set_anchor_active(active: bool) -> void:
	if is_instance_valid(_anchor) and &"active" in _anchor:
		_anchor.set(&"active", active)
