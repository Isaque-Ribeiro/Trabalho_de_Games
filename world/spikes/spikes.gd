extends Area2D
## Espinhos de rocha (Mercúrio). Area2D com CollisionShape2D cobrindo os espinhos e um Sprite2D.
## Máscara na camada do herói (2). Fere e devolve o herói ao último chão seguro.

@export var damage := 1
## Depois de ferir, devolve o herói ao último chão seguro (evita dano repetido).
@export var return_to_safe := true


func _ready() -> void:
	add_to_group("hazard")  # os inimigos evitam andar para cá (enemy_safety.gd)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	var hero := body as PlayerPlatformer
	if hero == null:
		return
	# com dano: o herói volta ao chão seguro depois do atordoamento (como os espinhos de Vênus)
	if not hero.take_hit(damage, global_position.x, return_to_safe) and return_to_safe and hero.is_alive():
		hero.return_to_safe_position()      # invulnerável ou escudo: sem dano, mas sai dos espinhos
