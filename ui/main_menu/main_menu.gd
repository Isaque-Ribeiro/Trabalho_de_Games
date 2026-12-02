extends Control
## Menu principal, o mais simples possível. ENTER/ESPAÇO começa; ESC sai.


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if event is InputEventKey and event.pressed and event.physical_keycode in [KEY_1, KEY_KP_1]:
		# Atalho de teste: abre direto a fase de Mercúrio (levels/platformer/mercury).
		MercuryManager.go_to_level("mercury")
	elif event.is_action_pressed(&"ui_accept"):
		SceneManager.start_campaign()
	elif event.is_action_pressed(&"ui_cancel"):
		get_tree().quit()
