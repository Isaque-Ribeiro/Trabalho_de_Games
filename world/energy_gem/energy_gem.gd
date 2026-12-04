class_name EnergyGem
extends Area2D
## Energia Matriz de Vênus, dropada pelo boss. Sequência de animação:
##  1) APARIÇÃO: pequenas brasas surgem no ar.   2) MATERIALIZAÇÃO: fumaça quente e a gema aparece aos poucos.
##  3) INCANDESCÊNCIA: as rachaduras ficam amarelo-brancas.   4) FLUTUAÇÃO: fica suspensa soltando fumaça e partículas.
##  5) DESVANECIMENTO (ao ser pega): a luz diminui, a gema some e restam fumaça e brasas.
## Quando o desvanecimento termina, emite "collected" (a fase usa isso para terminar).

signal collected

enum Stage { APPEAR, MATERIALIZE, GLOW, FLOAT, FADE }

const SFX_COLLECT: AudioStream = preload("res://assets/audio/sfx/gem_collect.wav")
const FPS := 9.0
const APPEAR_FRAMES := [0, 1, 2]
const MATERIALIZE_FRAMES := [3, 4, 5, 6]
const GLOW_FRAMES := [14, 15, 16, 17, 18, 19, 20]
const FLOAT_FRAMES := [7, 8, 9, 10, 11, 12, 13]
const FADE_FRAMES := [21, 22, 23, 24, 25, 26, 27]

var _frames: Array[Texture2D] = []
var _sprite: Sprite2D
var _stage: Stage = Stage.APPEAR
var _step: int = 0
var _acc: float = 0.0
var _t: float = 0.0
var _base_y: float = 0.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	for i in 28:
		_frames.append(load("res://assets/objects/gem/gem_%02d.png" % i) as Texture2D)
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 70.0
	shape.shape = circle
	add_child(shape)
	_sprite = Sprite2D.new()
	_sprite.texture = _frames[APPEAR_FRAMES[0]]
	_sprite.scale = Vector2(1.3, 1.3)
	add_child(_sprite)
	_base_y = position.y


func _process(delta: float) -> void:
	_t += delta
	_acc += delta
	if _acc >= 1.0 / FPS:
		_acc -= 1.0 / FPS
		_advance()
	if _stage == Stage.FLOAT or _stage == Stage.GLOW:
		_sprite.position.y = sin(_t * 2.4) * 10.0


func _physics_process(_delta: float) -> void:
	if _stage != Stage.FLOAT:
		return
	for body in get_overlapping_bodies():
		if body is PlayerPlatformer:
			_stage = Stage.FADE
			_step = 0
			var sfx := AudioStreamPlayer.new()          # som mágico ao coletar a Energia Matriz
			sfx.stream = SFX_COLLECT
			sfx.volume_db = 2.0
			get_tree().root.add_child(sfx)
			sfx.play()
			sfx.finished.connect(sfx.queue_free)
			return


func _advance() -> void:
	var list: Array
	match _stage:
		Stage.APPEAR: list = APPEAR_FRAMES
		Stage.MATERIALIZE: list = MATERIALIZE_FRAMES
		Stage.GLOW: list = GLOW_FRAMES
		Stage.FLOAT: list = FLOAT_FRAMES
		_: list = FADE_FRAMES
	_sprite.texture = _frames[list[_step % list.size()]]
	_step += 1
	if _step >= list.size() and _stage != Stage.FLOAT:
		_step = 0
		if _stage == Stage.FADE:
			set_process(false)
			collected.emit()
			var tween := create_tween()
			tween.tween_property(_sprite, "modulate:a", 0.0, 0.3)
			tween.tween_callback(queue_free)
		else:
			_stage = (_stage + 1) as Stage
