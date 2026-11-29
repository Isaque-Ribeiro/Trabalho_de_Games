# levels/platformer
`PlatformerLevel` (`platformer_level.gd` + `platformer_level.tscn`): a BASE de toda fase de plataforma.
Já traz herói, câmera que não volta (ScreenLock), HUD de vida, pausa e o nó `Projectiles`.
Segue o contrato da `LevelBase`: `complete_level()` ao vencer, `fail_level()` ao perder (morrer reinicia a fase com ENTER).

## Árvore de nós da base
```
PlatformerLevel (Node2D)     platformer_level.gd (herda LevelBase)
├─ Projectiles (Node2D)      grupo "projectile_container"
├─ PlayerPlatformer          instância de entities/players/platformer
├─ ScreenLock (Camera2D)     screen_lock.gd | Target = ../PlayerPlatformer | Smoothing ON
├─ Hud                       instância de ui/platformer_hud
└─ PauseMenu                 instância de ui/pause_menu
```
A base sozinha não tem chão. As fases são cenas HERDADAS dela (`mars/mars_level.tscn`).

## Fase nova de plataforma (receita)
1. Scene > **New Inherited Scene** > `platformer_level.tscn`.
2. Adicione `Marker2D` chamado exatamente **HeroStart** onde o herói começa.
3. Adicione o terreno (StaticBody2D, **layer 1**), um **FloorZone** por piso e **KillZone** nos buracos.
4. Crie um `LevelData` (.tres) e acrescente em `data/campaign.gd`.
5. Chefe: quando existir, `boss.died.connect(complete_level)`.
