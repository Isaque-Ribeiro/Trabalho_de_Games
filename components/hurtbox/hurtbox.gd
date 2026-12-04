class_name Hurtbox
extends Area2D
## "Zona que recebe dano". Projéteis e golpes só enxergam Hurtboxes.
##
## O dono (nave, inimigo, herói) tem um Hurtbox ligado ao seu HealthComponent.
## Defina a collision_layer do Hurtbox como a "facção" do dono
## (player = 2, enemy = 3) e deixe collision_mask = 0.

signal hit(damage: int)
## O golpe chegou mas este Hurtbox não aceita aquele tipo de ataque (monstro imune a isso).
signal blocked(tags: Array[StringName])

@export var health: HealthComponent
## Desligue para ficar "intocável" (ex.: piscando após levar dano).
@export var enabled: bool = true
## IMUNIDADES. Vazio = aceita qualquer ataque. Preenchido = só causa dano o golpe que traga PELO MENOS UMA
## destas etiquetas. Etiquetas usadas hoje: &"spear" (lança, corpo a corpo ou arremessada), &"sword" (espada),
## &"laser" (laser da arma) e &"low" (golpe corpo a corpo dado AGACHADO).
## Exemplos: lama = [spear] | nuvem = [laser] | aranha = [low]. Configure no Inspector de cada monstro.
@export var only_tags: Array[StringName] = []


## Devolve true se o golpe foi aceito (o projétil só some se for aceito).
## tags = tipo do ataque (veja only_tags). Golpe de tipo não aceito é ABSORVIDO: some, mas não causa dano.
func receive_hit(damage: int, tags: Array[StringName] = []) -> bool:
	if not enabled:
		return false
	if health != null and health.is_dead():
		return false
	if not only_tags.is_empty() and not _matches(tags):
		blocked.emit(tags)
		return true
	hit.emit(damage)
	if health != null:
		health.take_damage(damage)
	return true


func _matches(tags: Array[StringName]) -> bool:
	for t in tags:
		if only_tags.has(t):
			return true
	return false
