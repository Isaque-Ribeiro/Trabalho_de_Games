extends Node
## SceneManager (autoload) - o "fluxo do jogo": menu -> fase 1 -> fase 2 -> ... -> fim.
##
## As fases NÃO chamam o SceneManager. Elas emitem EventBus.level_completed
## ou EventBus.level_failed, e este script decide o que vem depois.
##   - Fase concluída: vai direto para a próxima (ou VITÓRIA se for a última).
##   - Fase perdida: tela de FIM DE JOGO; ENTER recarrega a MESMA fase.

const MAIN_MENU_SCENE := "res://ui/main_menu/main_menu.tscn"
const END_SCREEN_SCENE := "res://ui/end_screen/end_screen.tscn"

# Texto e ação da tela final (lidos por end_screen.gd).
var end_title: String = ""
var end_subtitle: String = ""
var end_color: Color = Color.WHITE
var end_is_victory: bool = false


func _ready() -> void:
	EventBus.level_completed.connect(_on_level_completed)
	EventBus.level_failed.connect(_on_level_failed)


func go_to_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)


func start_campaign() -> void:
	start_level(0)


## Começa a campanha a partir da fase "index" (usado também pelos atalhos de teste do menu).
func start_level(index: int) -> void:
	GameState.reset_run()
	_load_level(index)


## Recarrega a fase atual do zero (depois de morrer).
func retry_level() -> void:
	get_tree().paused = false
	if GameState.current_level_path != "":
		get_tree().change_scene_to_file(GameState.current_level_path)
	else:
		start_campaign()


## O que o ENTER faz na tela final.
func confirm_end() -> void:
	if end_is_victory:
		start_campaign()
	else:
		retry_level()


func _load_level(index: int) -> void:
	GameState.level_index = index
	var level_data: LevelData = Campaign.get_level(index)
	get_tree().change_scene_to_packed(level_data.scene)


func _on_level_completed(score: int) -> void:
	GameState.total_score += score
	var next_index := GameState.level_index + 1
	if next_index < Campaign.count():
		_load_level(next_index)
	else:
		_show_end("VITÓRIA!", GameState.total_score, Color(0.55, 0.9, 0.65), true)


func _on_level_failed(score: int) -> void:
	_show_end("FIM DE JOGO", GameState.total_score + score, Color(0.92, 0.35, 0.35), false)


func _show_end(title: String, points: int, color: Color, victory: bool) -> void:
	end_title = title
	end_is_victory = victory
	var action := "ENTER reinicia o jogo" if victory else "ENTER tenta a fase de novo"
	end_subtitle = "Pontos: %d    -    %s    -    ESC volta ao menu" % [points, action]
	end_color = color
	get_tree().change_scene_to_file(END_SCREEN_SCENE)
