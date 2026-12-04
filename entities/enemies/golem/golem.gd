class_name Golem
extends CharacterBody2D
## Golem de areia. Só existe durante a tempestade; NÃO morre, NÃO anda: só atira mirando o herói.
##
## CICLO DE VIDA (máquina de estados):
##   DORMANT  nasce INVISÍVEL no marcador da tempestade e espera o herói chegar a `wake_distance`.
##   FORMING  surge da tempestade (fade-in + areia subindo) por `form_time` s. Ainda não atira.
##   READY    parado (anim "idle"); a cada `punch_interval` s começa a avisar.
##   WINDUP   abre a boca por `windup_time` s (anim "windup" = o aviso). Pode ser esquivado.
##   FIRING   boca escancarada (anim "fire") enquanto cospe a RAJADA (SandBeam) da boca, depois volta a READY.
## DEFESA: estar PENDURADO numa pedra pelo gancho (tecla Q), acima/fora da rajada.
## Some (retreat) SÓ quando a tempestade acaba, nunca depois de atirar.
##
## Visual: MonsterSprite (preset GOLEM) chamado "Visual". A rajada nasce na BOCA: veja mouth_x/mouth_top/mouth_bottom.
## LOG: ao nascer/acordar/formar ele escreve no Output "[Golem] ..." (diagnóstico rápido se algum não aparecer).

enum State { DORMANT, FORMING, READY, WINDUP, FIRING }

@export var punch_interval: float = 7.0         ## segundos entre rajadas
@export var windup_time: float = 1.2            ## duração do aviso (boca abrindo)
@export var form_time: float = 1.8              ## tempo que ele leva para se formar da tempestade
@export var wake_distance: float = 1500.0       ## o herói precisa chegar a esta distância para ele se formar
@export var sight_range: float = 1900.0         ## alcance horizontal do tiro
@export var sight_height: float = 900.0         ## não atira em quem está em OUTRO piso (diferença vertical maior que isso)
@export var beam_scene: PackedScene
@export var gravity: float = 1800.0
## Boca (relativo aos PÉS; +x = frente). Medidos nos quadros de disparo do sprite. Mexa aqui para ajustar de onde sai a rajada.
@export var mouth_x: float = 70.0               ## o quanto à frente dos pés fica a boca
@export var mouth_top: float = 172.0            ## altura da borda de cima da boca
@export var mouth_bottom: float = 100.0         ## altura da borda de baixo da boca

@onready var _visual = $Visual                  # sem tipo: é um MonsterSprite (ou o antigo ShapeVisual)

var state: State = State.DORMANT
var _cooldown: float = 3.0
var _timer: float = 0.0
var _dir: float = 1.0
var _snapped: bool = false
var _form_tween: Tween


func _ready() -> void:
	# BLINDAGEM: nunca nasce escondido atrás de camadas de fundo.
	visible = true
	z_index = 5
	add_to_group(&"golems")
	modulate = Color(1.0, 1.0, 1.0, 0.0)        # invisível até se formar
	_play(&"idle")
	print("[Golem] criado (dormindo) em ", global_position, " | espera o herói a ", wake_distance, " px")


func _physics_process(delta: float) -> void:
	if not _snapped:
		_snapped = true
		_snap_to_ground()                        # garante os pés no chão mesmo se o marcador estiver torto
	if not is_on_floor():
		velocity.y += gravity * delta
	velocity.x = 0.0
	move_and_slide()

	var hero := get_tree().get_first_node_in_group(&"hero") as PlayerPlatformer
	if hero == null or not hero.is_alive():
		return
	var to_hero := hero.global_position - global_position
	match state:
		State.DORMANT:
			if to_hero.length() <= wake_distance:
				_begin_form()
		State.FORMING:
			_face(to_hero.x)
		State.READY:
			_face(to_hero.x)
			if absf(to_hero.x) > sight_range or absf(to_hero.y) > sight_height:
				return                           # fora de alcance (ou em outro piso): não avisa nem atira
			_cooldown -= delta
			if _cooldown <= 0.0:
				_begin_windup()
		State.WINDUP:
			_face(to_hero.x)
			_timer -= delta
			if _timer <= 0.0:
				_fire()
		State.FIRING:
			_timer -= delta
			if _timer <= 0.0:
				state = State.READY
				_cooldown = punch_interval
				_play(&"idle")


func _face(dx: float) -> void:
	_dir = signf(dx) if dx != 0.0 else _dir
	_visual.scale.x = _dir                       # o sprite olha para a DIREITA por padrão


func _play(anim: StringName, speed: float = 1.0) -> void:
	if _visual != null and _visual.has_method(&"play_anim"):
		_visual.call(&"play_anim", anim, speed)


## DORMANT -> FORMING: surge da tempestade.
func _begin_form() -> void:
	state = State.FORMING
	print("[Golem] acordou: formando em ", global_position)
	_form_tween = create_tween()
	_form_tween.tween_property(self, "modulate:a", 1.0, form_time)
	_form_tween.tween_callback(func() -> void:
		state = State.READY
		_cooldown = 2.0                          # pequeno respiro antes do primeiro aviso
	)
	_form_dust()


## Areia subindo ao redor enquanto ele se forma.
func _form_dust() -> void:
	for i in 5:
		if not is_inside_tree() or state != State.FORMING:
			return
		var spot := global_position + Vector2(randf_range(-80.0, 80.0), -randf_range(10.0, 220.0))
		SandBurst.spawn(get_parent(), spot, 26, 160.0, 170.0, 0.9, Vector2.UP)
		await get_tree().create_timer(form_time / 5.0).timeout


## READY -> WINDUP: abre a boca (a animação dura exatamente windup_time).
func _begin_windup() -> void:
	state = State.WINDUP
	_timer = windup_time
	_play(&"windup", 1.0 / maxf(windup_time, 0.1))


## WINDUP -> FIRING: cospe a rajada pela boca.
func _fire() -> void:
	state = State.FIRING
	_play(&"fire")
	var shake_time := 1.3
	if beam_scene != null:
		var beam := beam_scene.instantiate() as SandBeam
		beam.mouth_top = mouth_top               # a rajada nasce na ALTURA DA BOCA do sprite
		beam.mouth_bottom = mouth_bottom
		get_tree().current_scene.add_child(beam)
		beam.start(global_position + Vector2(_dir * mouth_x, 0.0), _dir)   # ...e à frente dos pés
		shake_time = beam.jet_time
	_timer = shake_time
	var lock := get_tree().get_first_node_in_group(&"screen_lock") as ScreenLock
	if lock != null:
		lock.shake(8.0, shake_time)


## Raio para baixo: coloca os pés exatamente na superfície do chão (roda 1 vez, no 1º quadro de física).
func _snap_to_ground() -> void:
	var query := PhysicsRayQueryParameters2D.create(global_position + Vector2(0.0, -250.0), global_position + Vector2(0.0, 700.0), 1)
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		push_warning("[Golem] sem chão sob o marcador em %s: ele vai cair." % [global_position])
		return
	global_position.y = (hit["position"] as Vector2).y


## Chamado pela StormController quando a tempestade acaba.
func retreat() -> void:
	if _form_tween != null and _form_tween.is_valid():
		_form_tween.kill()
	if state == State.DORMANT:
		queue_free()                             # nunca chegou a se formar: some sem alarde
		return
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 1.5)
	tween.tween_callback(queue_free)
