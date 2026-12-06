extends Node
## ATALHOS DE TESTE da fase de Marte. Funcionam em build de DEBUG (rodando pelo editor ou exportado
## com "Export With Debug"); no jogo exportado em release não fazem nada.
##
##  F1 / 1  início                    F6 / 6  piso 2 (aranhas)
##  F2 / 2  buraco 2 (plataformas)    F7 / 7  piso 3 (espada)
##  F3 / 3  buraco 3 (gancho)         F8 / 8  piso 3 (tempestade)
##  F4 / 4  chão que desaba           F9 / 9  saída da caverna
##  F5 / 5  piso 2 (queda)            F12 / 0 chefe (Golem)
##  F10 ganha GANCHO + ESPADA | F11 liga/desliga INVENCÍVEL | HOME enche a vida
##
## As teclas numéricas repetem as F (úteis quando o Godot roda o jogo embutido no editor e
## alguma F é capturada pelo editor, ex.: F8 = parar).
## Os pontos são os Marker2D filhos deste nó (nomes P_...); mova-os para testar outros lugares.
## Também dá para ENTRAR na fase já num ponto: no menu principal, Shift + 1..9 / 0 (ver main_menu.gd).

## Ordem dos pontos = teclas 1..9 (e F1..F9). O id "boss" (tecla 0 / F12) chama o BossEncounter.
const POINTS: Array[String] = [
	"P_F1_Start", "P_F1_Hole2", "P_F1_Hole3", "P_F1_Collapse",
	"P_F2_Landing", "P_F2_Spiders", "P_F3_Start", "P_F3_Storm", "P_F3_Exit",
]
const LABELS: Array[String] = [
	"início", "buraco 2", "buraco 3", "chão que desaba",
	"piso 2 (queda)", "piso 2 (aranhas)", "piso 3 (espada)", "piso 3 (tempestade)", "saída",
]
const BOSS := "boss"

const HELP := "TESTE: F1-F9 ou 1-9 pontos | F12/0 chefe | F10 itens | F11 invencível | HOME vida"


func _ready() -> void:
	if not OS.is_debug_build():
		return
	_apply_start_point.call_deferred()     # depois do MarsBaseLevel posicionar o herói e a câmera


## Entrada direta pelo menu (SceneManager.debug_start_point): pula para o ponto pedido.
func _apply_start_point() -> void:
	var point: String = SceneManager.debug_start_point
	SceneManager.debug_start_point = ""
	if point == BOSS:
		_start_boss()
	elif point != "":
		var index := POINTS.find(point)
		if index >= 0:
			_go_to(index)
	EventBus.toast_requested.emit(HELP)


func _unhandled_input(event: InputEvent) -> void:
	if not OS.is_debug_build():
		return
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	var key_event := event as InputEventKey
	if key_event.shift_pressed or key_event.ctrl_pressed or key_event.alt_pressed:
		return
	var key := key_event.keycode
	var index := _point_index(key)
	if index >= 0:
		_go_to(index)
	elif key == KEY_F12 or key == KEY_0:
		_start_boss()
	elif key == KEY_F10:
		var hero := _hero()
		if hero != null:
			hero.has_hook = true
			hero.has_sword = true
			EventBus.toast_requested.emit("DEBUG: gancho + espada")
	elif key == KEY_F11:
		var hero := _hero()
		if hero != null:
			hero.god_mode = not hero.god_mode
			EventBus.toast_requested.emit("DEBUG: invencível = %s" % hero.god_mode)
	elif key == KEY_HOME:
		var hero := _hero()
		if hero != null:
			hero.health.reset(hero.health.max_health)
	else:
		return
	get_viewport().set_input_as_handled()


## F1..F9 ou 1..9 -> índice 0..8; outra tecla -> -1.
func _point_index(key: Key) -> int:
	if key >= KEY_F1 and key <= KEY_F9:
		return key - KEY_F1
	if key >= KEY_1 and key <= KEY_9:
		return key - KEY_1
	return -1


func _hero() -> PlayerPlatformer:
	return get_tree().get_first_node_in_group(&"hero") as PlayerPlatformer


func _go_to(index: int) -> void:
	var hero := _hero()
	var point := get_node_or_null(NodePath(POINTS[index])) as Marker2D
	if hero == null or point == null:
		return
	hero.global_position = point.global_position
	hero.velocity = Vector2.ZERO
	var lock := get_tree().get_first_node_in_group(&"screen_lock") as ScreenLock
	if lock != null:
		lock.snap_to_target()
	EventBus.toast_requested.emit("DEBUG: %s" % LABELS[index])


func _start_boss() -> void:
	var encounter := get_node_or_null(^"../BossEncounter") as BossEncounter
	if encounter != null:
		encounter.start()
