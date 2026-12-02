# core/scene_manager (autoload `SceneManager`)
O fluxo do jogo: menu > seleção de planetas > fase (viagem em Space Invaders) > volta à seleção.

- `go_to_menu()` / `go_to_level_select()`: trocam de tela.
- `start_planet(index)`: começa a fase do planeta `index` (0 = Vênus).
- Escuta `EventBus.level_completed` (libera o próximo planeta e volta à seleção) e `level_failed` (FIM DE JOGO; ENTER tenta de novo, ESC volta aos planetas).
- A lista de fases vem de `data/campaign.gd`.

**Sem cena.** Para adicionar transições (fade) no futuro, crie o efeito aqui, antes do `change_scene_*`.
Autoload: nome `SceneManager`, caminho `res://core/scene_manager/scene_manager.gd`.
