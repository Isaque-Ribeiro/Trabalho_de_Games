extends Node
## GameState (autoload) - só o que SOBREVIVE entre fases.
##
## Regra do projeto: cada fase começa do zero (munição, mísseis, vidas).
## Fica aqui apenas a pontuação acumulada, o índice da fase e o caminho da
## fase atual (para o "tentar de novo" recarregar a fase certa).

var total_score: int = 0
var level_index: int = 0
var current_level_path: String = ""


func reset_run() -> void:
	total_score = 0
	level_index = 0
