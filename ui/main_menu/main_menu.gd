extends Control
## Menu principal, o mais simples possível. ENTER/ESPAÇO começa; ESC sai.
## Atalhos de TESTE: teclas 1, 2 e 3 pulam direto para a fase (remova na versão final).


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if event.is_action_pressed(&"ui_accept"):
		SceneManager.start_campaign()
	elif event.is_action_pressed(&"ui_cancel"):
		get_tree().quit()
	elif event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_1: SceneManager.start_level(0)
			KEY_2: SceneManager.start_level(1)
			KEY_3: SceneManager.start_level(2)
