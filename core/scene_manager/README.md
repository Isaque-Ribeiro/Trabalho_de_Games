# core/scene_manager (autoload `SceneManager`)
O fluxo do jogo: menu > fase 1 > fase 2 > fase 3 (Marte) > ... > tela final.

- `start_campaign()`: começa da fase 0. `start_level(n)`: começa da fase n (atalhos 1/2/3 do menu).
- Fase concluída (`EventBus.level_completed`): vai DIRETO para a próxima; se era a última, mostra VITÓRIA.
- Fase perdida (`EventBus.level_failed`): mostra FIM DE JOGO; ENTER recarrega a MESMA fase (`retry_level()`), ESC volta ao menu.
- A lista de fases vem de `data/campaign.gd`.

**Sem cena.** Autoload: nome `SceneManager`, caminho `res://core/scene_manager/scene_manager.gd`.
