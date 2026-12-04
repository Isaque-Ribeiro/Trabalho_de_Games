class_name ScreenOverlays
extends CanvasLayer
## Camadas de cor sobre o jogo: tempestade (avermelhado), frio (azulado) e o branco do fim.
## Fica ABAIXO do HUD (layer 4). A artista pode trocar os ColorRect por imagens com transparência.

@export var storm_max_alpha: float = 0.45
@export var cold_max_alpha: float = 0.55

@onready var _storm: ColorRect = %StormTint
@onready var _cold: ColorRect = %ColdTint
@onready var _white: ColorRect = %WhiteFade
@onready var _sand: CPUParticles2D = %SandStreaks          ## riscos de vento (camada rápida, na frente)
@onready var _fine: CPUParticles2D = %SandFine              ## grãos finos
@onready var _puffs: CPUParticles2D = %SandPuffs            ## nuvens lentas de poeira (volume)
@onready var _fx: Control = %StormFX                        ## névoa (densa embaixo) + vinheta avermelhada

var _storm_tween: Tween
var _storm_on: bool = false
var _t: float = 0.0


func _ready() -> void:
	add_to_group(&"screen_overlays")
	_storm.color.a = 0.0
	_cold.color.a = 0.0
	_white.color.a = 0.0
	_sand.emitting = false
	_fine.emitting = false
	_puffs.emitting = false


## Liga/desliga a tempestade (céu escuro avermelhado + rajadas de areia).
func set_storm(on: bool, fade_time: float = 3.0) -> void:
	if _storm_tween != null:
		_storm_tween.kill()
	_storm_tween = create_tween()
	_storm_tween.set_parallel(true)
	_storm_tween.tween_property(_storm, "color:a", storm_max_alpha if on else 0.0, fade_time)
	_storm_tween.tween_property(_fx, "modulate:a", 1.0 if on else 0.0, fade_time)
	_storm_on = on
	_sand.emitting = on
	_fine.emitting = on
	_puffs.emitting = on
	if not on:
		_sand.speed_scale = 1.0
		_fine.speed_scale = 1.0
		_puffs.speed_scale = 1.0
		_fx.self_modulate.a = 1.0


## strength 0..1: quão azulada fica a tela (frio / aviso de agachar).
func set_cold(strength: float) -> void:
	_cold.color.a = clampf(strength, 0.0, 1.0) * cold_max_alpha


## Clareia a tela até o branco total (final da fase).
func fade_to_white(duration: float) -> void:
	create_tween().tween_property(_white, "color:a", 1.0, duration)


## RAJADAS: o vento aperta e alivia em ondas lentas (areia mais rápida/densa nos picos, névoa pulsando).
func _process(delta: float) -> void:
	if not _storm_on:
		return
	_t += delta
	var gust := 0.5 + 0.5 * sin(_t * 0.8) * sin(_t * 0.37 + 1.3)         # 0..1, irregular
	_sand.speed_scale = 0.75 + 0.9 * gust
	_fine.speed_scale = 0.8 + 0.7 * gust
	_puffs.speed_scale = 0.7 + 0.8 * gust
	_fx.self_modulate.a = 0.75 + 0.25 * gust
