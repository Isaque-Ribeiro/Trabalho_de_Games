extends Node
## Trilha sonora (autoload "Music"). Uma música por situação, em loop, que continua entre as cenas.
##   Music.play_track(&"venus")   troca de música (fade curto)
##   Music.set_silenced(true)     silêncio durante diálogos e cutscenes (volta com play_track / set_silenced(false))
##   Music.stop_music()           para com fade
## Os arquivos vêm de tools/audio/gen_music.py e gen_music2.py (troque pelos seus mantendo os nomes).
## "gain" = ajuste de volume por faixa (dB): as de batalha são mais densas e ficam mais baixas.

const TRACKS := {
	&"space": {"path": "res://assets/audio/bgm_space.wav", "gain": 0.0},                # menu, seleção de planetas
	&"activists": {"path": "res://assets/audio/bgm_activists.wav", "gain": -5.5},       # Space Invaders de Mercúrio (ativistas)
	&"travel_venus": {"path": "res://assets/audio/bgm_travel_venus.wav", "gain": -5.5}, # Space Invaders de Vênus
	&"travel_mars": {"path": "res://assets/audio/bgm_travel_mars.wav", "gain": -5.5},   # Space Invaders de Marte
	&"venus": {"path": "res://assets/audio/bgm_venus.wav", "gain": -6.0},               # fase de plataforma de Vênus
	&"boss": {"path": "res://assets/audio/bgm_boss.wav", "gain": -4.5},                 # MAGNAR
}
const BASE_DB := -9.0
const BUS := &"Music"

var _player: AudioStreamPlayer
var _current: StringName = &""
var _silenced: bool = false
var _tween: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS          # continua tocando com o jogo pausado
	_ensure_buses()
	_player = AudioStreamPlayer.new()
	_player.bus = BUS
	_player.volume_db = BASE_DB
	add_child(_player)
	play_track(&"space")


## Cria os barramentos "Music" e "SFX" (volumes separados nas configurações) se ainda não existirem.
func _ensure_buses() -> void:
	for bus_name in [&"Music", &"SFX"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			var idx := AudioServer.get_bus_count() - 1
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, &"Master")


func _target_db() -> float:
	if TRACKS.has(_current):
		return BASE_DB + float(TRACKS[_current]["gain"])
	return BASE_DB


## Troca de música com fade curto. Se já está tocando a mesma, só tira do silêncio.
func play_track(id: StringName) -> void:
	if not TRACKS.has(id):
		return
	if id == _current and _player.playing:
		set_silenced(false)
		return
	_current = id
	_silenced = false
	var stream := load(TRACKS[id]["path"]) as AudioStreamWAV
	if stream == null:
		return
	if stream.loop_mode == AudioStreamWAV.LOOP_DISABLED:      # garante o loop mesmo sem a marca no arquivo
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = stream.data.size() / (4 if stream.stereo else 2)
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	if _player.playing and not _player.stream_paused:
		_tween.tween_property(_player, "volume_db", -40.0, 0.5)
	_tween.tween_callback(func() -> void:
		_player.stream_paused = false
		_player.stream = stream
		_player.volume_db = -40.0
		_player.play())
	_tween.tween_property(_player, "volume_db", _target_db(), 0.8)


## Silêncio (sensação de atenção) durante diálogos e cutscenes.
func set_silenced(on: bool) -> void:
	if on == _silenced:
		return
	_silenced = on
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	if on:
		_tween.tween_property(_player, "volume_db", -60.0, 0.35)
		_tween.tween_callback(func() -> void: _player.stream_paused = true)
	else:
		_player.stream_paused = false
		_tween.tween_property(_player, "volume_db", _target_db(), 0.6)


func stop_music(fade: float = 0.6) -> void:
	_current = &""
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_player, "volume_db", -60.0, fade)
	_tween.tween_callback(_player.stop)
