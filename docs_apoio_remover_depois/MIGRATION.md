# Reorganização de arquitetura — histórico

## O que foi feito (Fase 1: só mover, nada de lógica)
**Nenhuma linha de código `.gd` foi alterada.** Mudaram apenas: a localização de arquivos/pastas e as linhas `path="res://..."`
nas cenas (`.tscn`) e recursos (`.tres`), mais os textos dos READMEs. Nomes de arquivos, `class_name`, UIDs (`.uid`), nós e
configurações do `project.godot` permanecem idênticos.

Por que é seguro: o código só referencia 6 caminhos fixos (`campaign.gd`, `scene_manager.gd`, `terrain_skin.gd`) e todos
apontam para pastas que **não** mudaram. O resto do código usa `class_name`, que é global e independe da pasta.

### Mapa antigo → novo
| Antes | Depois |
|---|---|
| `components/floor_zone/` | `components/platformer/floor_zone/` |
| `components/screen_lock/` | `components/platformer/screen_lock/` |
| `components/safe_fall_zone/` | `components/platformer/safe_fall_zone/` |
| `components/storm/` | `components/platformer/storm/` |
| `components/survival/` | `components/platformer/survival/` |
| `components/terrain_skin/` | `components/platformer/terrain_skin/` |
| `components/sand_fx/` | `effects/sand_burst/` |
| `components/mars_backdrop/` | `levels/platformer/mars/backdrop/` |
| `entities/player_ship/` | `entities/players/ship/` |
| `entities/player_platformer/` | `entities/players/platformer/` |
| `entities/enemy/` | `entities/enemies/triangle/` |
| `entities/enemy_cloud/` | `entities/enemies/cloud/` |
| `entities/enemy_mud/` | `entities/enemies/mud/` |
| `entities/enemy_spider/` | `entities/enemies/spider/` |
| `entities/enemy_golem/` | `entities/enemies/golem/` |
| `entities/boss_golem/` | `entities/bosses/golem/` |
| `data/{enemy_data,level_data,planet_physics,survival_rules,wave_plan,weapon_data}.gd` | `data/definitions/` (mesmos nomes) |
| `monster_meta.json` (raiz) | `assets/characters/monsters/monster_meta.json` |
| `assets/LEMBRAR DE TIRAR ISSO DAQUI...` (pasta vazia) | removida (ver pendência abaixo) |

Todo o conteúdo de cada pasta acima acompanhou o movimento (scripts, cenas, README, `.uid`).

### Critérios usados
- `components/` ficou só com o que serve a **qualquer gênero**; o que é de plataforma foi para `components/platformer/`.
- Efeito visual (`sand_fx`) saiu de `components/` e foi para `effects/` (renomeado `sand_burst`).
- Peça usada **somente** pela fase de Marte (`mars_backdrop`) passou a morar com a fase.
- `entities/` agrupado por papel (`players/`, `enemies/`, `bosses/`) em vez de prefixos nos nomes das pastas.
- Scripts `Resource` (as "formas" dos dados) separados dos valores `.tres` em `data/definitions/`.

### Como foi verificado (análise estática, sem rodar o Godot)
261 arquivos antes e depois; binários, `.uid` e `.import` byte-idênticos; 0 caminhos `res://` quebrados; 0 UIDs divergentes;
os 51 `class_name` idênticos e sem duplicatas; 0 linhas de `.gd` alteradas; nas cenas/recursos só mudaram trechos `path=`.
**Não foi possível abrir o jogo no Godot** — o teste real é o checklist abaixo.

## Checklist de teste (5 minutos, no Godot)
1. Apague a pasta `.godot/` do projeto (é cache; o Godot recria) e abra o projeto.
2. `Project > Reload Current Project` se aparecerem erros de classe na 1ª abertura.
3. F5: menu abre → ENTER inicia fase 1 → jogue até o fim da onda → fase 2.
4. Menu, tecla **3**: fase de Marte carrega (céu/montanhas, monstros, gêiser, plataformas que desabam).
5. Chegue ao boss (atalhos F1–F11) e confirme que o golem aparece e ataca.
6. Abra `entities/players/platformer/player_platformer.tscn` e rode com F6 (deve rodar isolada).
7. Painel **Output**: não deve haver erro vermelho de "Cannot open file" / "Invalid scene".

## Fase 2 — pendências que EXIGEM mudança de código (não feitas; faremos devagar)
| # | Situação | Por quê importa | Proposta |
|---|---|---|---|
| 1 | `terrain_skin.gd` tem `DIR := "res://assets/environments/mars/platforms/"` fixo | Componente genérico preso a Marte; outro planeta exigiria editar o código | Trocar por `@export var skin_dir` (valor padrão = Marte). Comportamento atual idêntico. |
| 2 | `entities/enemies/golem/sand_blast.gd/.tscn` | Código morto: o próprio `sand_beam.gd` diz que o "substitui". Nada o instancia | Remover os 2 arquivos após você confirmar. |
| 3 | `debug/mars_debug.gd` ligado dentro de `mars_level.tscn` | Atalhos de teste no jogo final | Manter até o fim do desenvolvimento; depois remover o nó `MarsDebug` e a pasta. |
| 4 | Pasta vazia `LEMBRAR DE TIRAR ISSO DAQUI E COLOCAR NA FASE DE MARTE OU SLA` | Era um lembrete, não assets (Git nem versiona pasta vazia) | Removida. Se o lembrete ainda vale: arte de Marte que ficou solta deve entrar em `assets/environments/mars/`. |
| 5 | READMEs citam `tools/build_assets.py` e `tools/build_boss_scene.py`, **que não estão no projeto** | Esses geradores criaram os sprite sheets e `boss_golem.tscn`; sem eles não dá para regenerar | Envie os scripts (vão para `tools/`) ou decida que o `.tscn` passa a ser editado só no editor e atualizamos os READMEs. |
| 6 | 5 PNGs de Marte **não estão ligados a nenhuma cena/script**: `effects/geyser_vent`, `effects/damage_geyser_jet`, `effects/spider_geyser_ice`, `effects/spider_geyser_jet`, `platforms/geyser_platform` | Arte pronta aguardando uso (os de `platforms/` `rock_body`, `rock_fringe`, `sand_cap` são carregados por nome pelo `terrain_skin`, esses estão ok) | Confirmar se entram nas cenas dos gêiseres ou se são sobra. |
| 7 | `monster_meta.json` não é lido por nenhum código | Metadado do pipeline de arte | Fica ao lado dos sheets como documentação. |
| 8 | `level_type` em `LevelData` é `String` ("shooter"/"platformer") | Erro de digitação passa batido | Trocar por `enum` (hoje é texto livre, "para menus futuros"). |
