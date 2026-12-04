class_name StormController
extends Node
## UMA tempestade de areia. Dura (freeze_time x storm_duration_factor) = 150 s por padrão.
## Enquanto dura: céu escuro avermelhado + rajadas de areia na tela, ativa o FRIO
## (parado = congela) e põe um GOLEM em cada Marker2D filho deste nó.
##
## Montagem: Node com este script; filhos = Marker2D (um por golem), no chão.
## Ligue um ZoneTrigger.triggered a start_storm() e outro a end_storm() (opcional).

signal storm_started
signal storm_ended

@export var rules: SurvivalRules
@export var golem_scene: PackedScene

var active: bool = false

var _time_left: float = 0.0
var _golems: Array[Node] = []


func start_storm() -> void:
	if active:
		return
	active = true
	var duration := 150.0
	if rules != null:
		duration = rules.freeze_time * rules.storm_duration_factor
	else:
		push_warning("[Storm] %s sem 'rules' (SurvivalRules): usando %.0f s." % [name, duration])
	_time_left = duration
	_set_hero_storm(true)
	var overlays := get_tree().get_first_node_in_group(&"screen_overlays") as ScreenOverlays
	if overlays != null:
		overlays.set_storm(true)
	call_deferred("_spawn_golems")
	EventBus.toast_requested.emit("TEMPESTADE DE AREIA! Não fique parado.")
	storm_started.emit()


## Um golem por Marker2D filho. Eles nascem DORMINDO (invisíveis) e se formam quando o herói chega perto (veja Golem).
func _spawn_golems() -> void:
	if not active:
		return
	if golem_scene == null:
		push_error("[Storm] %s: 'golem_scene' está vazio: nenhum golem será criado!" % name)
		return
	var where: Array[String] = []
	for child in get_children():
		if not (child is Marker2D):
			continue
		var golem := golem_scene.instantiate() as Node2D
		if golem == null:
			push_error("[Storm] %s: golem_scene não é um Node2D válido." % name)
			continue
		get_tree().current_scene.add_child(golem)
		golem.global_position = (child as Marker2D).global_position
		_golems.append(golem)
		where.append("%s=(%d,%d)" % [child.name, golem.global_position.x, golem.global_position.y])
	print("[Storm] %s iniciada: %d golem(s) -> %s" % [name, _golems.size(), ", ".join(where)])


func end_storm() -> void:
	if not active:
		return
	active = false
	_set_hero_storm(false)
	var overlays := get_tree().get_first_node_in_group(&"screen_overlays") as ScreenOverlays
	if overlays != null:
		overlays.set_storm(false)
	for golem in _golems:
		if is_instance_valid(golem) and golem.has_method(&"retreat"):
			golem.call(&"retreat")
	_golems.clear()
	EventBus.toast_requested.emit("A tempestade passou.")
	storm_ended.emit()


func _process(delta: float) -> void:
	if active:
		_time_left -= delta
		if _time_left <= 0.0:
			end_storm()


func _set_hero_storm(on: bool) -> void:
	var hero := get_tree().get_first_node_in_group(&"hero") as PlayerPlatformer
	if hero != null:
		hero.survival.storm_active = on
