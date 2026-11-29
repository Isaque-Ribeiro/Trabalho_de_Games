# Re-Source
(nave e plataforma)

### Se aparecerem erros vermelhos na primeira abertura
- `Could not find type "Enemy"` (ou outro nome): é o cache de classes ainda sendo criado.
  Use **Project > Reload Current Project**. Costuma resolver tudo.
- Erro em uma cena `.tscn` específica: abra o README da pasta dela. Cada um traz a árvore de nós
  e o passo a passo para remontar a cena no editor.

## Arquitetura de pastas
Cada pasta reúne a cena (`.tscn`), o script (`.gd`) e o `README.md`.
Regras de organização e de dependência entre pastas: **`docs/ARCHITECTURE.md`**.

```
res://
├─ README.md
├─ assets/   ← arte final (a artista usa)
│  ├─ characters/   ← sprite sheets de personagens
│  │  └─ monsters/
│  │     ├─ cloud/
│  │     ├─ mud/
│  │     ├─ spider/
│  │     └─ monster_meta.json
│  ├─ environments/   ← cenários por planeta (backgrounds, plataformas, efeitos)
│  │  └─ mars/
│  │     ├─ backgrounds/
│  │     ├─ effects/
│  │     ├─ layers/
│  │     └─ platforms/
│  └─ README.md
├─ components/   ← blocos reutilizáveis (vida, dano, arma, visual) + components/platformer
│  ├─ health/
│  │  ├─ README.md
│  │  └─ health_component.gd
│  ├─ hurtbox/
│  │  ├─ README.md
│  │  └─ hurtbox.gd
│  ├─ kill_zone/   ← morte instantânea (buracos)
│  │  ├─ README.md
│  │  └─ kill_zone.gd
│  ├─ monster_sprite/
│  │  ├─ README.md
│  │  └─ monster_sprite.gd
│  ├─ platformer/   ← blocos exclusivos de fases de plataforma (câmera, zonas, sobrevivência, tempestade)
│  │  ├─ floor_zone/   ← região de um piso (+ vento nas bordas)
│  │  │  ├─ README.md
│  │  │  └─ floor_zone.gd
│  │  ├─ safe_fall_zone/
│  │  │  ├─ README.md
│  │  │  └─ safe_fall_zone.gd
│  │  ├─ screen_lock/   ← câmera presa ao piso + vento nos limites
│  │  │  ├─ README.md
│  │  │  └─ screen_lock.gd
│  │  ├─ storm/
│  │  │  ├─ README.md
│  │  │  └─ storm_controller.gd
│  │  ├─ survival/
│  │  │  ├─ README.md
│  │  │  └─ survival_manager.gd
│  │  └─ terrain_skin/
│  │     ├─ README.md
│  │     └─ terrain_skin.gd
│  ├─ shape_visual/   ← visual provisório em polígono
│  │  ├─ README.md
│  │  └─ shape_visual.gd
│  └─ weapon/
│     ├─ README.md
│     └─ weapon_component.gd
├─ core/   ← autoloads: serviços globais (sem cenas)
│  ├─ controls/
│  │  ├─ README.md
│  │  └─ controls.gd
│  ├─ event_bus/
│  │  ├─ README.md
│  │  └─ event_bus.gd
│  ├─ game_state/
│  │  ├─ README.md
│  │  └─ game_state.gd
│  └─ scene_manager/
│     ├─ README.md
│     └─ scene_manager.gd
├─ data/   ← números do jogo (Resources .tres) e a ordem das fases
│  ├─ definitions/   ← "formas" dos dados: scripts Resource (WavePlan, WeaponData, ...)
│  │  ├─ enemy_data.gd
│  │  ├─ level_data.gd
│  │  ├─ planet_physics.gd
│  │  ├─ survival_rules.gd
│  │  ├─ wave_plan.gd
│  │  └─ weapon_data.gd
│  ├─ enemies/
│  │  └─ triangle.tres
│  ├─ levels/   ← fases (base + shooter + platformer)
│  │  ├─ level_01.tres
│  │  ├─ level_02.tres
│  │  └─ level_03.tres
│  ├─ physics/
│  │  ├─ mars_physics.tres
│  │  └─ mars_survival.tres
│  ├─ waves/
│  │  ├─ level_01_waves.tres
│  │  └─ level_02_waves.tres
│  ├─ weapons/
│  │  ├─ laser_gun.tres
│  │  ├─ ship_cannon.tres
│  │  └─ ship_missile.tres
│  ├─ README.md
│  └─ campaign.gd
├─ debug/   ← atalhos de teste (remover no final)
│  ├─ README.md
│  └─ mars_debug.gd
├─ docs/   ← documentação de arquitetura
│  ├─ ARCHITECTURE.md
│  └─ MIGRATION.md
├─ effects/   ← efeitos visuais
│  ├─ effects_spawner/
│  │  ├─ README.md
│  │  ├─ effects_spawner.gd
│  │  └─ effects_spawner.tscn
│  ├─ explosion/
│  │  ├─ README.md
│  │  ├─ explosion.gd
│  │  ├─ explosion_enemy.tscn
│  │  └─ explosion_player.tscn
│  ├─ red_smoke/
│  │  ├─ README.md
│  │  └─ red_smoke.tscn
│  ├─ sand_burst/   ← explosão de areia (partículas em código)
│  │  ├─ README.md
│  │  └─ sand_burst.gd
│  └─ starfield/
│     ├─ README.md
│     └─ starfield.gd
├─ entities/   ← personagens, monstros e projéteis
│  ├─ bosses/   ← chefes (cada um é uma cena própria)
│  │  └─ golem/
│  │     ├─ README.md
│  │     ├─ boss_golem.gd
│  │     ├─ boss_golem.tscn
│  │     ├─ boss_region.gd
│  │     ├─ boss_sand_blade.gd
│  │     └─ boss_sand_column.gd
│  ├─ enemies/   ← inimigos comuns (triangle = nave; cloud/golem/mud/spider = Marte)
│  │  ├─ cloud/
│  │  │  ├─ README.md
│  │  │  ├─ cloud_monster.gd
│  │  │  └─ cloud_monster.tscn
│  │  ├─ golem/
│  │  │  ├─ README.md
│  │  │  ├─ golem.gd
│  │  │  ├─ golem.tscn
│  │  │  ├─ sand_beam.gd
│  │  │  ├─ sand_beam.tscn
│  │  │  ├─ sand_blast.gd
│  │  │  └─ sand_blast.tscn
│  │  ├─ mud/
│  │  │  ├─ README.md
│  │  │  ├─ mud_monster.gd
│  │  │  └─ mud_monster.tscn
│  │  ├─ spider/
│  │  │  ├─ README.md
│  │  │  ├─ spider.gd
│  │  │  └─ spider.tscn
│  │  └─ triangle/
│  │     ├─ README.md
│  │     ├─ enemy.gd
│  │     └─ enemy.tscn
│  ├─ players/   ← o que o jogador controla (nave e astronauta)
│  │  ├─ platformer/
│  │  │  ├─ README.md
│  │  │  ├─ player_platformer.gd
│  │  │  └─ player_platformer.tscn
│  │  └─ ship/
│  │     ├─ README.md
│  │     ├─ player_ship.gd
│  │     └─ player_ship.tscn
│  └─ projectiles/   ← projéteis compartilhados (nave e astronauta)
│     ├─ README.md
│     ├─ bullet.tscn
│     ├─ enemy_bullet.tscn
│     ├─ laser_bolt.tscn
│     ├─ missile.tscn
│     ├─ projectile.gd
│     └─ spear_throw.tscn
├─ levels/   ← fases (base + shooter + platformer)
│  ├─ base/
│  │  ├─ README.md
│  │  └─ level_base.gd
│  ├─ platformer/   ← plataforma (fase de teste + Marte)
│  │  ├─ mars/   ← Fase 3 (caixa cinza)
│  │  │  ├─ backdrop/   ← fundo em camadas da fase de Marte (parallax)
│  │  │  │  ├─ README.md
│  │  │  │  └─ mars_backdrop.gd
│  │  │  ├─ README.md
│  │  │  ├─ boss_encounter.gd
│  │  │  ├─ mars_level.gd
│  │  │  └─ mars_level.tscn
│  │  ├─ README.md
│  │  ├─ platformer_level.gd
│  │  └─ platformer_level.tscn
│  └─ shooter/   ← fases de nave
│     ├─ level_01/
│     │  └─ level_01.tscn
│     ├─ level_02/
│     │  └─ level_02.tscn
│     ├─ README.md
│     ├─ shooter_level.gd
│     ├─ shooter_level.tscn
│     └─ wave_manager.gd
├─ ui/   ← interface (HUD, menus, overlays)
│  ├─ end_screen/
│  │  ├─ README.md
│  │  ├─ end_screen.gd
│  │  └─ end_screen.tscn
│  ├─ hud/
│  │  ├─ README.md
│  │  ├─ hud.gd
│  │  └─ hud.tscn
│  ├─ main_menu/
│  │  ├─ README.md
│  │  ├─ main_menu.gd
│  │  └─ main_menu.tscn
│  ├─ pause_menu/
│  │  ├─ README.md
│  │  ├─ pause_menu.gd
│  │  └─ pause_menu.tscn
│  ├─ platformer_hud/
│  │  ├─ README.md
│  │  ├─ platformer_hud.gd
│  │  └─ platformer_hud.tscn
│  └─ screen_overlays/
│     ├─ README.md
│     ├─ screen_overlays.gd
│     └─ screen_overlays.tscn
├─ world/   ← objetos do mapa (plataformas, gêiseres, itens)
│  ├─ breakable/
│  │  ├─ README.md
│  │  ├─ breakable_block.gd
│  │  ├─ cracked_wall.tscn
│  │  └─ stalactite.tscn
│  ├─ crumble_platform/
│  │  ├─ README.md
│  │  ├─ collapse_floor.tscn
│  │  ├─ crumble_platform.gd
│  │  └─ crumble_platform.tscn
│  ├─ damage_geyser/
│  │  ├─ README.md
│  │  ├─ damage_geyser.gd
│  │  └─ damage_geyser.tscn
│  ├─ geyser_platform/
│  │  ├─ README.md
│  │  ├─ geyser_platform.gd
│  │  └─ geyser_platform.tscn
│  ├─ hook/
│  │  ├─ README.md
│  │  └─ hook_anchor.tscn
│  ├─ level_exit/
│  │  ├─ README.md
│  │  ├─ level_exit.gd
│  │  └─ level_exit.tscn
│  ├─ pickup/
│  │  ├─ README.md
│  │  ├─ hook_item.tscn
│  │  ├─ pickup.gd
│  │  └─ sword_item.tscn
│  ├─ spider_geyser/
│  │  ├─ README.md
│  │  ├─ spider_geyser.gd
│  │  └─ spider_geyser.tscn
│  └─ zone_trigger/
│     ├─ README.md
│     └─ zone_trigger.gd
├─ .gitattributes
├─ .gitignore
└─ project.godot
```

## Controles para a fase shooter
Nave: setas ou A/D mover | ESPAÇO atirar (segurar) | M míssil | R recarregar | P ou ESC pausa
Astronauta (Marte): ver `entities/player_platformer/README.md` (S agacha, Q gancho, I/U arremessa a lança, L estocada). Teste: tecla 3 no menu; atalhos F1-F11.

## Regras shooter
- Ondas de 5, 6, 7, 8, 9 e 10 naves. Cada nave aguenta 5 tiros.
- Pente de 7 tiros, recarga automática ao esvaziar (ou R).
- A cada 3 abates: +1 míssil (mata uma nave na hora).
- Perde ao levar 3 tiros ou se as naves chegarem à sua linha.
- Vencer a onda de 10 conclui a fase e abre a próxima (a Fase 2 é mais difícil).
- Cada fase começa do zero (munição, mísseis, vidas). Só a pontuação acumula.


## Arquitetura em 5 linhas
1. **Cena = módulo.** Quase toda cena roda sozinha com F6.
2. **Dados fora do código.** Números de balanceamento vivem em `.tres`, editáveis no Inspector.
3. **Sinais sobem, chamadas descem.** Filho emite; pai/EventBus escuta.
4. **Componentes** (`HealthComponent`, `Hurtbox`, `WeaponComponent`) servem nave, inimigo e astronauta.
5. **Contrato de fase** (`LevelBase`): toda fase termina com `complete_level()` ou `fail_level()`.

## Camadas de colisão (já nomeadas em Project Settings)
1 world | 2 player | 3 enemy | 4 player_projectile | 5 enemy_projectile
Tiro do jogador: layer 4, mask 3. Tiro inimigo: layer 5, mask 2. Hurtboxes: layer = facção do dono, mask 0.

## Como criar uma fase nova de nave (3 passos)
1. Duplique `data/waves/level_02_waves.tres` e mude os números.
2. Crie uma cena herdada de `levels/shooter/shooter_level.tscn` (Scene > New Inherited Scene) e troque o `plan` do WaveManager.
3. Crie um `LevelData` (.tres) apontando para a cena e acrescente o caminho em `data/campaign.gd`.

## Fase 3 - Marte (em construção por etapas)
Teste pelo menu: tecla **3**. Detalhes em `levels/platformer/mars/README.md`.

| Etapa | Conteúdo | Estado |
|---|---|---|
| 1 | Física de Marte, escalada, câmera/vento, vida 10, reinício | pronta |
| A | Sobrevivência, gêiseres, 4 monstros, tempestade/golem, gancho, espada, quebráveis |
| B | Mapa dos 3 pisos, descida, fim com branco, ambientação, canais de som | Boss |

Física: gravidade 3,7 m/s², pulo 2,65x mais alto que na Terra (238 px = 2,65 alturas do herói), 10 pontos de vida.

## Ordem de leitura sugerida
`core/` > `data/` > `components/` > `entities/` > `levels/shooter/` > `ui/` > `effects/`
