extends Node
## GameState (autoload) - só o que SOBREVIVE entre fases.
##
## Regra do projeto: cada fase começa do zero (munição, mísseis, vidas).
## Fica aqui a pontuação, o índice da fase atual e o PROGRESSO (planetas liberados),
## que é salvo em disco para continuar de onde parou.

const SAVE_PATH := "user://progress.cfg"

var total_score: int = 0
var level_index: int = 0          # fase em andamento = índice do planeta

## Quantos planetas estão liberados, em ordem (1 = só Vênus).
## DESENVOLVIMENTO: Mercúrio (sem fase de plataforma ainda) e Vênus já nascem liberados.
## Quando Mercúrio tiver fase, volte MIN_UNLOCKED para 1.
const MIN_UNLOCKED := 2
var unlocked_planets: int = MIN_UNLOCKED
## Planeta recém-liberado (a tela de seleção toca a animação e volta para -1).
var newly_unlocked: int = -1
## Cutscenes "só uma vez" já exibidas NESTA sessão do jogo (zera ao fechar o jogo).
var seen_cutscenes: Array = []

## Poderes do astronauta (ganhos ao vencer o Space Invaders de cada planeta; acumulativos):
## Mercúrio -> "cannon" (canhão), Vênus -> "shield" (escudo), Marte -> "pulse" (pulso).
## Ponha DEV_ALL_ABILITIES = true para testar com tudo liberado.
const DEV_ALL_ABILITIES := false
var abilities: Array = []


func _ready() -> void:
	load_progress()


func reset_run() -> void:
	total_score = 0
	level_index = 0


func is_planet_unlocked(index: int) -> bool:
	return index < unlocked_planets


## Libera o planeta `index` (e, por consequência, todos os anteriores).
func unlock_planet(index: int) -> void:
	if index >= Campaign.count() or index < unlocked_planets:
		return
	unlocked_planets = index + 1
	newly_unlocked = index
	save_progress()


func unlock_all() -> void:
	unlocked_planets = Campaign.count()
	save_progress()


func reset_progress() -> void:
	unlocked_planets = MIN_UNLOCKED
	newly_unlocked = -1
	seen_cutscenes = []
	abilities = []
	save_progress()


func save_progress() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "unlocked_planets", unlocked_planets)
	cfg.set_value("progress", "abilities", abilities)
	cfg.save(SAVE_PATH)


func load_progress() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	abilities = cfg.get_value("progress", "abilities", [])
	unlocked_planets = clampi(int(cfg.get_value("progress", "unlocked_planets", MIN_UNLOCKED)), MIN_UNLOCKED, Campaign.count())


func has_ability(id: StringName) -> bool:
	return DEV_ALL_ABILITIES or String(id) in abilities


func grant_ability(id: StringName) -> void:
	if id != &"" and not has_ability(id):
		abilities.append(String(id))
		save_progress()


func has_seen(id: StringName) -> bool:
	return String(id) in seen_cutscenes


func mark_seen(id: StringName) -> void:
	if not has_seen(id):
		seen_cutscenes.append(String(id))
