@tool
class_name PlayerSprite
extends AnimatedSprite2D
## Visual DEFINITIVO do herói (substitui o ShapeVisual; o nó continua se chamando "Visual").
##
## Monta o SpriteFrames EM CÓDIGO a partir da spritesheet (grade uniforme), igual ao MonsterSprite.
## PNG já está no tamanho do jogo: mantenha scale = 1 (o player reescreve scale.x para virar de lado).
## A origem do nó é o CENTRO DO CORPO do herói; os pés ficam FOOT_Y px abaixo (corpo 45x90 => pés em +45).
##
## TROCAR O VISUAL POR FASE (skin): qualquer folha com a MESMA grade (176x144, 8 colunas, mesma ordem de quadros)
## serve. Em código de fase:   hero.get_node("Visual").sheet = preload("res://assets/characters/players/<skin>/x.png")
## Para um personagem com grade DIFERENTE, acrescente um novo preset em DEFS.
##
## Ações usadas pelo player_platformer.gd:  idle, run, jump, fall, crouch, hook, hang, hurt, death.
## Extras prontos (ainda sem uso): getup, engulf (engolido pela poeira), turn.

enum Preset { ASTRONAUT }

@export var sheet: Texture2D:
	set(value):
		sheet = value
		if is_inside_tree():
			_build()
@export var preset: Preset = Preset.ASTRONAUT:
	set(value):
		preset = value
		if is_inside_tree():
			_build()

const FOOT_Y := 45.0        # distância da origem do herói até o chão (metade da altura do corpo)

# cell = tamanho do quadro | feet = linha dos pés dentro do quadro
# anims: nome -> [quadros (índice = linha * cols + coluna), fps, repete?]   <- AJUSTE O RITMO/QUADROS AQUI
const DEFS := {
	0: {  # ASTRONAUT (astronauta de Marte) - 8 colunas
		"cell": Vector2i(176, 144), "cols": 8, "feet": 116,
		"anims": {
			&"idle":   [[21, 22, 23, 22], 4.0, true],
			&"run":    [[1, 3, 4, 5, 6], 15.0, true],      # fps a 100% da velocidade; o player acelera/desacelera via speed
			&"jump":   [[12], 1.0, true],                 # sem chama/fumaça (removidas da folha)
			&"fall":   [[10], 1.0, true],
			&"crouch": [[28], 1.0, true],
			&"hook":   [[26], 1.0, true],
			&"hang":   [[25], 1.0, true],
			&"hurt":   [[31], 1.0, true],
			&"death":  [[30, 31, 32, 33, 34], 9.0, false],
			&"getup":  [[35, 36, 37, 38], 8.0, false],
			&"engulf": [[14, 15, 16, 17, 18, 19, 20], 10.0, false],
			&"turn":   [[24], 1.0, true],
		},
	},
}


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_build()


func _build() -> void:
	if sheet == null:
		return
	var def: Dictionary = DEFS[int(preset)]
	var cell: Vector2i = def["cell"]
	var cols: int = def["cols"]
	var frames := SpriteFrames.new()
	if frames.has_animation(&"default"):
		frames.remove_animation(&"default")
	var anims: Dictionary = def["anims"]
	for anim_name: StringName in anims:
		var info: Array = anims[anim_name]
		frames.add_animation(anim_name)
		frames.set_animation_speed(anim_name, info[1])
		frames.set_animation_loop(anim_name, info[2])
		for idx: int in info[0]:
			var tex := AtlasTexture.new()
			tex.atlas = sheet
			tex.region = Rect2((idx % cols) * cell.x, (idx / cols) * cell.y, cell.x, cell.y)
			tex.filter_clip = true
			frames.add_frame(anim_name, tex)
	sprite_frames = frames
	centered = true
	var feet: int = def["feet"]
	offset = Vector2(0.0, FOOT_Y - (feet - cell.y / 2.0))     # pés exatamente no chão do corpo
	if not Engine.is_editor_hint():
		play(&"idle")
	else:
		animation = &"idle"
		frame = 0


## Toca uma animação (não reinicia se já está tocando a mesma). speed = multiplicador do fps.
func play_anim(anim: StringName, speed: float = 1.0) -> void:
	if sprite_frames == null or not sprite_frames.has_animation(anim):
		return
	speed_scale = speed
	if animation == anim and is_playing():
		return
	play(anim)


## true enquanto uma animação que NÃO repete (morte, levantar) ainda está rodando.
func is_busy() -> bool:
	return sprite_frames != null and is_playing() and not sprite_frames.get_animation_loop(animation)
