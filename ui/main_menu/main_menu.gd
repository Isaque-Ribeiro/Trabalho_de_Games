extends Control
## Menu principal (RE:SOURCE). Botões clicáveis + atalhos: ENTER/ESPAÇO joga, ESC sai.
##
## ATALHOS DE TESTE (só em build de debug, como no menu original de Marte):
##   1 / 2 / 3          vai direto para a superfície de Mercúrio / Vênus / Marte (sem lore, viagem nem cutscene)
##   Shift + 1..9       entra em Marte já num ponto da fase (mesma ordem de F1..F9 do debug/mars_debug.gd)
##   Shift + 0          entra em Marte direto no chefe (Golem)

const TINT_HOVER := Color(1.2, 1.2, 1.28)
const TINT_PRESSED := Color(0.78, 0.78, 0.84)

## Atalhos de teste: índice de Marte na campanha e pontos da fase (mesmos nomes do MarsDebug).
const MARS := 2
const MARS_POINTS: Array[String] = [
	"P_F1_Start", "P_F1_Hole2", "P_F1_Hole3", "P_F1_Collapse",
	"P_F2_Landing", "P_F2_Spiders", "P_F3_Start", "P_F3_Storm", "P_F3_Exit",
]

@onready var _play: TextureButton = $Jogar
@onready var _credits: TextureButton = $Creditos
@onready var _exit: TextureButton = $Sair
@onready var _config: TextureButton = $Config


func _ready() -> void:
	_play.pressed.connect(_on_play_pressed)
	_credits.pressed.connect(_on_credits_pressed)
	_exit.pressed.connect(_on_exit_pressed)
	_config.pressed.connect(_on_config_pressed)

	# Feedback visual: clareia no hover, escurece enquanto o botão está apertado.
	for button: TextureButton in [_play, _credits, _exit, _config]:
		button.mouse_entered.connect(_set_tint.bind(button, TINT_HOVER))
		button.mouse_exited.connect(_set_tint.bind(button, Color.WHITE))
		button.button_down.connect(_set_tint.bind(button, TINT_PRESSED))
		button.button_up.connect(_on_button_up.bind(button))

	if OS.is_debug_build():
		_add_debug_hint()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if event.is_action_pressed(&"ui_accept"):
		_on_play_pressed()
	elif event.is_action_pressed(&"ui_cancel"):
		_on_exit_pressed()
	elif OS.is_debug_build() and event is InputEventKey and event.pressed:
		_debug_shortcut(event as InputEventKey)


## Atalhos de teste: pulam direto para a superfície de um planeta (ou para um ponto de Marte).
func _debug_shortcut(event: InputEventKey) -> void:
	var key := event.keycode
	if event.shift_pressed:
		if key >= KEY_1 and key <= KEY_9:
			SceneManager.debug_enter_planet(MARS, MARS_POINTS[key - KEY_1])
		elif key == KEY_0:
			SceneManager.debug_enter_planet(MARS, "boss")
		else:
			return
	elif key >= KEY_1 and key <= KEY_3:
		SceneManager.debug_enter_planet(key - KEY_1)
	else:
		return
	get_viewport().set_input_as_handled()


func _add_debug_hint() -> void:
	var hint := Label.new()
	hint.text = "TESTE: 1 Mercúrio | 2 Vênus | 3 Marte | Shift+1..9 pontos de Marte | Shift+0 chefe de Marte"
	hint.add_theme_font_size_override(&"font_size", 22)
	hint.add_theme_color_override(&"font_color", Color(1, 1, 1, 0.55))
	hint.anchor_top = 1.0
	hint.anchor_bottom = 1.0
	hint.offset_left = 16.0
	hint.offset_top = -44.0
	hint.offset_bottom = -12.0
	hint.grow_vertical = Control.GROW_DIRECTION_BEGIN
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hint)


func _set_tint(button: TextureButton, color: Color) -> void:
	button.modulate = color


func _on_button_up(button: TextureButton) -> void:
	if not is_instance_valid(button) or not button.is_inside_tree():
		return          # o clique já trocou de tela (ex.: JOGAR): o botão saiu da árvore
	var over := button.get_global_rect().has_point(button.get_global_mouse_position())
	button.modulate = TINT_HOVER if over else Color.WHITE


func _on_play_pressed() -> void:
	SceneManager.start_game()


func _on_credits_pressed() -> void:
	CreditsPopup.open(self)


func _on_config_pressed() -> void:
	SettingsPopup.open(self)


func _on_exit_pressed() -> void:
	get_tree().quit()
