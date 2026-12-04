extends Area2D
## Bandeira de checkpoint. Use index 0, 1 e 2 (o último fica antes do chefe).
## O índice alcançado fica no GameState (salvo junto do progresso). Ao morrer, o "tentar de novo"
## recarrega a fase e o herói nasce no último checkpoint. Entrar no planeta de novo pela seleção
## de planetas começa do início.

@export var index := 0
## Fase dona do checkpoint (chave no GameState). Igual ao level_id da MercuryLevel.
@export var level_id := "mercury"
@export var activated_sprite: Node2D  # opcional: algo que acende ao ativar

var _activated := false


func _ready() -> void:
	add_to_group("checkpoints")
	collision_layer = 0
	collision_mask = 2            # detecta o herói (camada 2, player)
	body_entered.connect(_on_body_entered)
	if GameState.get_checkpoint(level_id) >= index:
		_activate(false)


func _on_body_entered(body: Node2D) -> void:
	if _activated or not body.is_in_group("player"):
		return
	_activate(true)


func _activate(save: bool) -> void:
	_activated = true
	if save:
		GameState.set_checkpoint(level_id, index)
	if activated_sprite:
		activated_sprite.visible = true
