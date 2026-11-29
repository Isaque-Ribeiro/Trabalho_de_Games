class_name PlanetPhysics
extends Resource
## A física de UM planeta, em unidades do mundo real (metros, segundos).
## O jogo converte para pixels com "pixels_per_meter".
##
## REGRA "fisicamente perfeita": o herói dá o MESMO impulso de pulo em qualquer
## planeta. Só a gravidade muda. Logo, em Marte (g = 3,7 contra 9,81 da Terra)
## o pulo fica 9,81 / 3,7 = 2,65 vezes mais alto e dura 2,65 vezes mais.

@export var planet_name: String = "Marte"
@export var gravity: float = 3.7                  # m/s²  (Marte = Mercúrio)
@export var earth_gravity: float = 9.81           # m/s²  (referência)
@export var pixels_per_meter: float = 50.0        # herói de 1,8 m = 90 px
@export var earth_jump_height: float = 1.8        # m  (quanto ele pularia na Terra)
@export var walk_speed: float = 6.4               # m/s


func gravity_px() -> float:
	return gravity * pixels_per_meter


func walk_speed_px() -> float:
	return walk_speed * pixels_per_meter


## Velocidade de decolagem (px/s). Vem da altura de pulo na TERRA: v = raiz(2 * g * h).
func jump_velocity_px() -> float:
	return sqrt(2.0 * earth_gravity * earth_jump_height) * pixels_per_meter


## Altura máxima do pulo neste planeta, em pixels (informativo).
func jump_height_px() -> float:
	var v := jump_velocity_px()
	return v * v / (2.0 * gravity_px())
