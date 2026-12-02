class_name PlayerPlatformer
extends CharacterBody2D
## Astronauta das fases de plataforma, com a "pegada" de Hollow Knight:
## resposta rápida, pulo de altura variável (solte o botão para pular baixo), coyote time,
## buffer de pulo, dash no ar/chão, queda mais pesada que a subida e animação completa.
##
## Gancho: E = prende no bloco de ancoragem mais próximo (acima e à frente), balance com A/D, pule ou aperte E para soltar.
## Controles: A/D ou setas = andar | ESPAÇO/W/↑ = pular (2x no ar = pulo duplo; na parede = pulo de parede) | L ou SHIFT = dash | J = laser | K = lança
##            ↓ + pular = desce de plataforma fina | segurar ↑/↓ parado = olhar para cima/baixo
## Usa os mesmos componentes da nave (HealthComponent, Hurtbox, WeaponComponent).

signal died
signal landed(impact: float)

const WORLD_LAYER := 1
const ONEWAY_LAYER := 32

@export_group("Movimento")
@export var speed: float = 540.0
@export var ground_accel: float = 7000.0
@export var ground_decel: float = 9000.0
@export var air_accel: float = 4800.0
@export var air_decel: float = 3200.0

@export_group("Pulo")
@export var jump_velocity: float = -1010.0
@export var gravity_up: float = 2600.0
@export var gravity_down: float = 3900.0
@export var jump_cut_gravity: float = 2.8      ## multiplica a gravidade se soltar o pulo na subida
@export var max_fall_speed: float = 1400.0
@export var coyote_time: float = 0.10
@export var jump_buffer: float = 0.12
@export var air_jumps: int = 1                 ## quantos pulos EXTRA no ar (1 = pulo duplo, 0 = desliga)
@export var air_jump_velocity: float = -930.0  ## o segundo pulo é um pouco mais fraco que o primeiro

@export_group("Parede")
@export var wall_slide_speed: float = 170.0    ## velocidade máxima de queda agarrado na parede
@export var wall_jump_velocity: float = -980.0
@export var wall_jump_push: float = 620.0      ## empurrão horizontal para longe da parede
@export var wall_jump_lock: float = 0.16       ## tempo sem controle horizontal após o pulo (evita grudar de volta)
@export var wall_coyote_time: float = 0.12     ## ainda dá pulo de parede um instante depois de soltar

@export_group("Dash")
@export var dash_speed: float = 1300.0
@export var dash_time: float = 0.16
@export var dash_cooldown: float = 0.35

@export_group("Gancho")
@export var grapple_range: float = 760.0
@export var swing_accel: float = 2400.0        ## força do balanço com A/D
@export var swing_gravity: float = 2600.0
@export var release_boost: float = 320.0       ## impulso para cima ao soltar com pulo
@export var grapple_cooldown: float = 0.3

@export_group("Dano")
@export var invulnerable_time: float = 1.2
@export var stun_time: float = 0.28
@export var knockback: Vector2 = Vector2(420.0, 520.0)

@export_group("Combate")
@export var spear_damage: int = 2
@export var spear_duration: float = 0.15
@export var spear_reach: float = 85.0
@export var muzzle_reach: float = 60.0

@export_group("Animação")
@export var wait_after: float = 6.0            ## segundos parado até olhar para a câmera

## A fase define isso para impedir "pontos seguros" ao lado de espinhos. Recebe a posição global.
var safe_spot_validator: Callable = Callable()
var facing: float = 1.0
## Preenchido pelas WindZone (px/s). Só empurra no ar.
var wind_x: float = 0.0
## Empurrão de rajadas de monstros (px/s), vale também no chão. Zera a cada quadro.
var push_x: float = 0.0

@onready var laser: WeaponComponent = $LaserGun
@onready var health: HealthComponent = $HealthComponent
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var camera: PlatformerCamera = $Camera2D
@onready var _muzzle: Marker2D = $Muzzle
@onready var _spear: Area2D = $SpearHitbox
@onready var _spear_visual: CanvasItem = $SpearHitbox/Visual
@onready var _visual: Node2D = $Visual
@onready var _sprite: AnimatedSprite2D = $Visual/Sprite

var _alive: bool = true
var _spear_left: float = 0.0
var _coyote: float = 0.0
var _buffer: float = 0.0
var _air_jumps_left: int = 0
var _dash_left: float = 0.0
var _dash_cd: float = 0.0
var _air_dashed: bool = false
var _stun_left: float = 0.0
var _invuln_left: float = 0.0
var _respawn_pending: bool = false
var _hit_from_x: float = 0.0
var _hit_respawn: bool = false
var _drop_left: float = 0.0
var _jump_start_left: float = 0.0
var _land_left: float = 0.0
var _idle_time: float = 0.0
var _was_on_floor: bool = true
var _prev_vy: float = 0.0
var _safe_timer: float = 0.0
var _last_safe: Vector2
var _time: float = 0.0
var _tween: Tween
var _touching_wall: bool = false
var _wall_normal_x: float = 0.0
var _wall_coyote: float = 0.0
var _wall_lock: float = 0.0
var _wall_sliding: bool = false
var _hooked: bool = false
var _anchor_node: GrappleAnchor
var _anchor_pos: Vector2
var _rope_len: float = 0.0
var _grapple_cd: float = 0.0
var _miss_left: float = 0.0
var _rope: Line2D
var specials: HeroSpecials
var _shock_left: float = 0.0


func _ready() -> void:
	add_to_group(&"player")
	_spear.area_entered.connect(_on_spear_area_entered)
	_spear_visual.visible = false
	health.died.connect(_on_died)
	health.reset(Settings.hero_max_health())          # dificuldade escolhida nas configurações
	hurtbox.hit.connect(_on_hurtbox_hit)
	_last_safe = global_position
	_air_jumps_left = air_jumps
	specials = HeroSpecials.new()
	add_child(specials)
	_rope = Line2D.new()
	_rope.top_level = true                       # pontos em coordenadas do mundo
	_rope.width = 5.0
	_rope.default_color = Color(0.95, 0.78, 0.32)
	_rope.z_index = 3
	_rope.visible = false
	add_child(_rope)


func _physics_process(delta: float) -> void:
	if not _alive:
		return
	_time += delta
	_tick_timers(delta)
	var on_floor := is_on_floor()

	if _stun_left > 0.0:
		_process_stun(delta)
		_update_animation(0.0, on_floor)
		return

	var axis := Input.get_axis(&"move_left", &"move_right")
	_grapple_cd -= delta
	if _miss_left > 0.0:
		_miss_left -= delta
		_rope.visible = _miss_left > 0.0
		if _rope.visible:
			_rope.points = PackedVector2Array([_hand(), _hand() + Vector2(facing * 0.7, -0.7).normalized() * grapple_range * 0.4 * (1.0 - _miss_left / 0.15)])
	if _hooked:
		_process_grapple(delta, axis)
		_handle_attacks(delta)
		_update_animation(axis, false)
		_prev_vy = velocity.y
		return
	if Input.is_action_just_pressed(&"grapple") and _grapple_cd <= 0.0:
		_try_grapple()
		if _hooked:
			return
	if on_floor:
		_coyote = coyote_time
		_air_dashed = false
		_air_jumps_left = air_jumps
	if Input.is_action_just_pressed(&"jump"):
		_buffer = jump_buffer

	if axis != 0.0 and _dash_left <= 0.0 and _wall_lock <= 0.0:
		facing = signf(axis)

	# agarrado na parede: no ar, encostado, apertando para o lado dela e caindo
	_wall_sliding = not on_floor and _touching_wall and axis != 0.0 \
			and signf(axis) == -_wall_normal_x and velocity.y > 0.0 and _dash_left <= 0.0
	if _touching_wall and not on_floor:
		_wall_coyote = wall_coyote_time
	if _wall_sliding:
		facing = -_wall_normal_x           # olha para a parede
		_air_dashed = false                # tocar a parede devolve o dash (como em Hollow Knight)

	# --- dash -----------------------------------------------------------
	if Input.is_action_just_pressed(&"dash") and _dash_cd <= 0.0 and _dash_left <= 0.0 and (on_floor or not _air_dashed):
		_dash_left = dash_time
		_dash_cd = dash_cooldown
		_air_dashed = not on_floor
		_buffer = 0.0
		_squash(Vector2(1.3, 0.8), 0.2)

	if _dash_left > 0.0:
		velocity = Vector2(facing * dash_speed, 0.0)
		_dash_left -= delta
		if _dash_left <= 0.0:
			velocity.x = facing * speed * 0.7
	else:
		if _wall_lock <= 0.0:
			_move_horizontal(axis, on_floor, delta)
		_apply_gravity(on_floor, delta)
		_try_jump(on_floor)

	var wind := (wind_x if (not on_floor and _dash_left <= 0.0) else 0.0) + push_x
	velocity.x += wind
	move_and_slide()
	velocity.x -= wind
	wind_x = 0.0
	push_x = 0.0
	_touching_wall = is_on_wall_only()
	if _touching_wall:
		_wall_normal_x = get_wall_normal().x
	_check_landing()
	_track_safe_spot(delta)
	_handle_attacks(delta)
	_update_animation(axis, is_on_floor())
	_prev_vy = velocity.y


# ----------------------------------------------------------------- movimento
func _tick_timers(delta: float) -> void:
	_coyote -= delta
	_buffer -= delta
	_dash_cd -= delta
	_jump_start_left -= delta
	_land_left -= delta
	_wall_coyote -= delta
	if _shock_left > 0.0:
		_shock_left -= delta
		var alpha := _visual.modulate.a
		_visual.modulate = Color(1.7, 1.7, 0.5, alpha) if int(_shock_left * 30.0) % 2 == 0 else Color(1, 1, 1, alpha)
		if _shock_left <= 0.0:
			_visual.modulate = Color(1, 1, 1, alpha)
	_wall_lock -= delta
	if _drop_left > 0.0:
		_drop_left -= delta
		if _drop_left <= 0.0:
			collision_mask = collision_mask | ONEWAY_LAYER
	if _invuln_left > 0.0:
		_invuln_left -= delta
		_visual.modulate.a = 0.35 if int(_invuln_left * 14.0) % 2 == 0 else 1.0
		if _invuln_left <= 0.0:
			_visual.modulate.a = 1.0
			hurtbox.enabled = true


func _move_horizontal(axis: float, on_floor: bool, delta: float) -> void:
	var rate: float
	if axis != 0.0:
		rate = ground_accel if on_floor else air_accel
	else:
		rate = ground_decel if on_floor else air_decel
	velocity.x = move_toward(velocity.x, axis * speed, rate * delta)


func _apply_gravity(on_floor: bool, delta: float) -> void:
	if on_floor:
		return
	var g := gravity_up if velocity.y < 0.0 else gravity_down
	if velocity.y < 0.0 and not Input.is_action_pressed(&"jump"):
		g *= jump_cut_gravity                 # soltou o botão: corta a subida (pulo baixo)
	velocity.y = minf(velocity.y + g * delta, max_fall_speed)
	if _wall_sliding:
		velocity.y = minf(velocity.y, wall_slide_speed)


func _try_jump(on_floor: bool) -> void:
	if _buffer <= 0.0:
		return
	if on_floor and Input.is_action_pressed(&"move_down") and not _solid_below():
		_drop_through()                       # ↓ + pular numa plataforma fina
		_buffer = 0.0
		return
	if _coyote > 0.0:                          # pulo normal (ou logo depois de sair da borda)
		velocity.y = jump_velocity
		_buffer = 0.0
		_coyote = 0.0
		_jump_start_left = 0.07
		_squash(Vector2(0.86, 1.16), 0.2)
		return
	if not on_floor and _wall_coyote > 0.0:    # pulo de parede: empurra para longe e devolve o pulo duplo
		velocity = Vector2(_wall_normal_x * wall_jump_push, wall_jump_velocity)
		facing = signf(_wall_normal_x)
		_wall_lock = wall_jump_lock
		_wall_coyote = 0.0
		_wall_sliding = false
		_buffer = 0.0
		_air_jumps_left = air_jumps
		_jump_start_left = 0.07
		_squash(Vector2(0.86, 1.16), 0.2)
		return
	if not on_floor and _air_jumps_left > 0:   # pulo duplo
		_air_jumps_left -= 1
		velocity.y = air_jump_velocity
		_buffer = 0.0
		_jump_start_left = 0.07
		_squash(Vector2(0.86, 1.16), 0.2)


func _solid_below() -> bool:
	var space := get_world_2d().direct_space_state
	var from := global_position + Vector2(0.0, 44.0)
	var query := PhysicsRayQueryParameters2D.create(from, from + Vector2(0.0, 16.0), WORLD_LAYER)
	return not space.intersect_ray(query).is_empty()


func _drop_through() -> void:
	collision_mask = collision_mask & ~ONEWAY_LAYER
	_drop_left = 0.22
	position.y += 2.0


func _check_landing() -> void:
	var on_floor := is_on_floor()
	if on_floor and not _was_on_floor:
		if _prev_vy > 700.0:
			_land_left = 0.14
			_squash(Vector2(1.2, 0.8), 0.22)
			landed.emit(_prev_vy)
			if _prev_vy > 1100.0:
				camera.shake(8.0, 0.18)
	_was_on_floor = on_floor


func _track_safe_spot(delta: float) -> void:
	_safe_timer -= delta
	if _safe_timer > 0.0 or not is_on_floor():
		return
	_safe_timer = 0.15
	if not safe_spot_validator.is_valid() or safe_spot_validator.call(global_position):
		_last_safe = global_position


# ----------------------------------------------------------------- gancho
func _hand() -> Vector2:
	return global_position + Vector2(facing * 10.0, -30.0)


func _try_grapple() -> void:
	_grapple_cd = grapple_cooldown
	var target := _find_anchor()
	if target == null:
		_miss_left = 0.15                       # errou: a corda sai e volta
		return
	_anchor_node = target
	_anchor_pos = target.global_position
	_rope_len = maxf(global_position.distance_to(_anchor_pos), 140.0)
	_hooked = true
	_anchor_node.active = true
	_dash_left = 0.0
	_rope.visible = true


func _find_anchor() -> GrappleAnchor:
	var best: GrappleAnchor = null
	var best_score := INF
	var space := get_world_2d().direct_space_state
	for node in get_tree().get_nodes_in_group(&"grapple_anchor"):
		var a := node as GrappleAnchor
		var d := a.global_position - global_position
		if d.length() > grapple_range or d.y > -40.0:
			continue                              # só mira para cima
		var behind := d.x * facing < -60.0
		var query := PhysicsRayQueryParameters2D.create(global_position, a.global_position, WORLD_LAYER)
		if not space.intersect_ray(query).is_empty():
			continue                              # parede no caminho
		var score := d.length() + (400.0 if behind else 0.0)
		if score < best_score:
			best_score = score
			best = a
	return best


func _process_grapple(delta: float, axis: float) -> void:
	velocity.x += axis * swing_accel * delta
	velocity.y += swing_gravity * delta
	velocity *= pow(0.55, delta)                 # um pouco de atrito do ar para não balançar para sempre
	var to := global_position - _anchor_pos
	if to.length() >= _rope_len:
		var dir := to.normalized()
		var radial := velocity.dot(dir)
		if radial > 0.0:
			velocity -= dir * radial              # corda esticada: só gira em volta do ponto
	move_and_slide()
	to = global_position - _anchor_pos
	if to.length() > _rope_len:                   # corrige o "esticão"
		move_and_collide(-to.normalized() * (to.length() - _rope_len))
	_rope.points = PackedVector2Array([_hand(), _anchor_pos])
	_visual.rotation = clampf((global_position.x - _anchor_pos.x) / _rope_len * 0.7, -0.5, 0.5)
	facing = signf(velocity.x) if absf(velocity.x) > 60.0 else facing
	if Input.is_action_just_pressed(&"jump"):
		_release_grapple(true)
	elif Input.is_action_just_pressed(&"grapple") or Input.is_action_just_pressed(&"dash") or _stun_left > 0.0:
		_release_grapple(false)
	elif is_on_floor() and velocity.length() < 120.0:
		_release_grapple(false)


func _release_grapple(boost: bool) -> void:
	_hooked = false
	_rope.visible = false
	_visual.rotation = 0.0
	if _anchor_node != null:
		_anchor_node.active = false
	_grapple_cd = grapple_cooldown
	_air_jumps_left = air_jumps
	_air_dashed = false
	if boost and velocity.y > -release_boost:
		velocity.y = -release_boost


# ----------------------------------------------------------------- dano
## Define para onde o herói volta após um espinho (a fase chama isso no início).
func set_checkpoint(pos: Vector2) -> void:
	_last_safe = pos


## Chamado por espinhos etc. 'respawn' = volta ao último ponto seguro (como em Hollow Knight).
## Devolve true se o golpe realmente causou dano (false = escudo bloqueou ou está invulnerável).
func take_hit(amount: int, from_x: float, respawn: bool = false) -> bool:
	if not respawn and specials != null and specials.absorb(amount, from_x):
		return false                            # o escudo de plasma bloqueou
	_hit_from_x = from_x
	_hit_respawn = respawn
	return hurtbox.receive_hit(amount)


## Choque elétrico (raio): fica sem se mexer, sem atacar e piscando em amarelo.
func paralyze(seconds: float) -> void:
	_stun_left = maxf(_stun_left, seconds)
	_shock_left = seconds
	velocity.x = 0.0
	camera.shake(8.0, 0.3)


func is_stunned() -> bool:
	return _stun_left > 0.0


func _on_hurtbox_hit(_damage: int) -> void:
	if _hooked:
		_release_grapple(false)
	hurtbox.enabled = false
	_invuln_left = invulnerable_time
	_stun_left = stun_time
	_dash_left = 0.0
	_respawn_pending = _hit_respawn
	if _hit_respawn:
		velocity = Vector2.ZERO
	else:
		var dir := signf(global_position.x - _hit_from_x)
		if dir == 0.0:
			dir = -facing
		velocity = Vector2(dir * knockback.x, -knockback.y)
	camera.shake(10.0, 0.25)
	_hit_respawn = false


func _process_stun(delta: float) -> void:
	_stun_left -= delta
	if not _respawn_pending:
		velocity.y = minf(velocity.y + gravity_down * delta, max_fall_speed)
		velocity.x = move_toward(velocity.x, 0.0, 1500.0 * delta)
		move_and_slide()
	if _stun_left <= 0.0:
		if _respawn_pending:
			_respawn_pending = false
			global_position = _last_safe
			velocity = Vector2.ZERO
			camera.reset_smoothing()


func _on_died() -> void:
	_alive = false
	velocity = Vector2.ZERO
	hurtbox.enabled = false
	_sprite.play(&"hurt")
	var t := create_tween()
	t.tween_property(_visual, "modulate:a", 0.0, 0.7)
	died.emit()


# ----------------------------------------------------------------- ataques
func _handle_attacks(delta: float) -> void:
	_muzzle.position.x = muzzle_reach * facing
	if Input.is_action_pressed(&"attack_laser"):
		laser.try_fire(_muzzle.global_position, Vector2(facing, 0.0))
	if Input.is_action_just_pressed(&"reload"):
		laser.start_reload()
	if Input.is_action_just_pressed(&"attack_spear") and _spear_left <= 0.0:
		_spear_left = spear_duration
		_spear.position.x = spear_reach * facing
		_spear.scale.x = facing
		_spear.monitoring = true
		_spear_visual.visible = true
	if _spear_left > 0.0:
		_spear_left -= delta
		if _spear_left <= 0.0:
			_spear.monitoring = false
			_spear_visual.visible = false


func _on_spear_area_entered(area: Area2D) -> void:
	var target := area as Hurtbox
	if target != null:
		target.receive_hit(spear_damage)


# ----------------------------------------------------------------- animação
func _update_animation(axis: float, on_floor: bool) -> void:
	_sprite.flip_h = facing < 0.0
	var anim: StringName
	if _stun_left > 0.0:
		anim = &"hurt"
	elif _hooked:
		anim = &"hang"
	elif _dash_left > 0.0:
		anim = &"dash"
	elif not on_floor:
		_idle_time = 0.0
		if _wall_sliding:
			anim = &"wall"
		elif _jump_start_left > 0.0:
			anim = &"jump_start"
		elif velocity.y > 120.0:
			anim = &"fall"
		else:
			anim = &"rise"
	elif _land_left > 0.0:
		anim = &"land"
	elif absf(velocity.x) > 40.0 and axis != 0.0:
		_idle_time = 0.0
		anim = &"run"
	elif Input.is_action_pressed(&"move_down"):
		_idle_time = 0.0
		anim = &"crouch"
	else:
		_idle_time += get_physics_process_delta_time()
		anim = &"wait" if _idle_time > wait_after else &"idle"
	if _sprite.animation != anim:
		_sprite.play(anim)
	_sprite.speed_scale = clampf(absf(velocity.x) / speed, 0.7, 1.15) if anim == &"run" else 1.0
	# respiração leve parado (só quando nenhum "squash" está rodando)
	if anim == &"idle" and (_tween == null or not _tween.is_running()):
		_visual.scale = Vector2(1.0, 1.0 + 0.012 * sin(_time * 2.4))
	elif _tween == null or not _tween.is_running():
		_visual.scale = Vector2.ONE


func _squash(to: Vector2, duration: float) -> void:
	if _tween != null:
		_tween.kill()
	_visual.scale = to
	_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_visual, "scale", Vector2.ONE, duration)
