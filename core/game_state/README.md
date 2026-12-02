# core/game_state (autoload `GameState`)
Guarda só o que sobrevive entre fases: pontuação total, índice da fase e **progresso (planetas liberados)**.
O progresso é salvo em `user://progress.cfg` (`ConfigFile`) e carregado ao abrir o jogo.
Munição, mísseis e vidas NÃO ficam aqui (cada fase recomeça do zero).

**Sem cena.** Para apagar o progresso salvo: `GameState.reset_progress()` (na tela de seleção, F10 pelo editor).
Autoload: nome `GameState`, caminho `res://core/game_state/game_state.gd`.
