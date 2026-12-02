extends Node
## SceneManager (autoload) - o "fluxo do jogo":
## menu -> seleção de planetas -> fase (Space Invaders na viagem) -> volta à seleção.
##
## As fases NÃO chamam o SceneManager. Elas emitem EventBus.level_completed
## ou EventBus.level_failed, e este script decide o que vem depois.

const MAIN_MENU_SCENE := "res://ui/main_menu/main_menu.tscn"
const LEVEL_SELECT_SCENE := "res://ui/level_select/level_select.tscn"
const END_SCREEN_SCENE := "res://ui/end_screen/end_screen.tscn"
const CUTSCENE_SCENE := "res://ui/cutscene/cutscene.tscn"

## Em que parte do planeta estamos: viagem (nave) ou superfície (plataforma).
enum Phase { TRAVEL, PLANET, BOSS }
var phase: Phase = Phase.TRAVEL

# Cutscene em andamento (lida por ui/cutscene/cutscene.gd) e o que fazer quando ela acabar.
var current_cutscene: StringName = &""
var _after_cutscene: Callable = Callable()

# Texto da tela final (lido por end_screen.gd).
var end_title: String = ""
var end_subtitle: String = ""
var end_color: Color = Color.WHITE


func _ready() -> void:
	EventBus.level_completed.connect(_on_level_completed)
	EventBus.level_failed.connect(_on_level_failed)


func go_to_menu() -> void:
	Music.play_track(&"space")
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)


func go_to_level_select() -> void:
	Music.play_track(&"space")
	get_tree().paused = false
	get_tree().change_scene_to_file(LEVEL_SELECT_SCENE)


## Começa a viagem até o planeta `index` (0 = Mercúrio, 1 = Vênus, 2 = Marte).
## Botão JOGAR do menu: toca a lore (3 cenas) e vai para a seleção de planetas.
func start_game() -> void:
	_play_cutscene(&"intro", go_to_level_select)


func start_planet(index: int) -> void:
	GameState.reset_run()
	GameState.level_index = index
	var level_data: LevelData = Campaign.get_level(index)
	var intro := level_data.intro_cutscene
	if intro in Cutscenes.ONCE:
		if GameState.has_seen(intro):
			intro = &""
		else:
			GameState.mark_seen(intro)
	_play_cutscene(intro, _load_level.bind(index))


## Toca uma cutscene e depois executa `then`. Sem id (vazio), executa `then` direto.
func _play_cutscene(id: StringName, then: Callable) -> void:
	if id == &"" or Cutscenes.get_scene(id).is_empty():
		then.call()
		return
	current_cutscene = id
	_after_cutscene = then
	get_tree().paused = false
	get_tree().change_scene_to_file(CUTSCENE_SCENE)


## Chamado pela cena de cutscene quando termina (ou é pulada).
func cutscene_finished() -> void:
	current_cutscene = &""
	var then := _after_cutscene
	_after_cutscene = Callable()
	if then.is_valid():
		then.call_deferred()


func _load_level(index: int) -> void:
	Music.play_track(Campaign.get_level(index).travel_music)
	phase = Phase.TRAVEL
	GameState.level_index = index
	var level_data: LevelData = Campaign.get_level(index)
	get_tree().change_scene_to_packed(level_data.scene)


## Chegou ao planeta: carrega a fase de plataforma dele (se existir).
func _load_planet(index: int) -> void:
	var level_data: LevelData = Campaign.get_level(index)
	_play_cutscene(level_data.arrival_cutscene, _enter_planet.bind(index))


func _enter_planet(index: int) -> void:
	Music.play_track(Campaign.get_level(index).planet_music)
	var level_data: LevelData = Campaign.get_level(index)
	if level_data.planet_scene == null:
		_finish_planet()                 # planeta ainda sem fase de plataforma: conta como concluído
		return
	phase = Phase.PLANET
	get_tree().change_scene_to_packed(level_data.planet_scene)


## Depois da fase de plataforma, entra a arena do chefe (se o planeta tiver uma).
func _enter_boss(index: int) -> void:
	Music.set_silenced(true)                       # a arena do chefe começa em silêncio (a música entra na luta)
	var level_data: LevelData = Campaign.get_level(index)
	if level_data.boss_scene == null:
		_finish_planet()
		return
	phase = Phase.BOSS
	get_tree().change_scene_to_packed(level_data.boss_scene)


func _finish_planet() -> void:
	GameState.unlock_planet(GameState.level_index + 1)
	go_to_level_select()


## "Tentar de novo" da tela de fim: repete a parte em que o jogador caiu.
func retry_current() -> void:
	if phase == Phase.BOSS:
		_enter_boss(GameState.level_index)
	elif phase == Phase.PLANET:
		_enter_planet(GameState.level_index)      # sem repetir a cutscene
	else:
		_load_level(GameState.level_index)


func _on_level_completed(score: int) -> void:
	GameState.total_score += score
	if phase == Phase.TRAVEL:
		var ld: LevelData = Campaign.get_level(GameState.level_index)
		GameState.grant_ability(ld.reward_ability)       # venceu o Space Invaders: ganha o poder
		_load_planet(GameState.level_index)      # viagem concluída -> desce no planeta
	elif phase == Phase.PLANET:
		_enter_boss(GameState.level_index)       # fase concluída -> desbloqueia a arena do chefe
	else:
		_finish_planet()                         # chefe derrotado -> libera o próximo planeta


func _on_level_failed(score: int) -> void:
	_show_end("FIM DE JOGO", GameState.total_score + score, Color(0.92, 0.35, 0.35))


func _show_end(title: String, points: int, color: Color) -> void:
	end_title = title
	end_subtitle = "Pontos: %d    -    ENTER tenta de novo    -    ESC volta aos planetas" % points
	end_color = color
	get_tree().change_scene_to_file(END_SCREEN_SCENE)
