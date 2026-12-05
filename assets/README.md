# assets/
Arte final e áudio. Sem lógica. Organizada por **tipo e tema** (padrão do RE:SOURCE, ver `docs/ARCHITECTURE.md`):
```
assets/
├─ characters/            personagens vivos
│  ├─ player/             astronauta de Vênus (astro_*.png)
│  ├─ player_mercury/     antigo astronauta de Mercúrio (sem uso desde o herói único; guardado para uma skin futura)
│  ├─ enemies/             inimigos comuns de todos os planetas
│  │  ├─ flyer/, lava/, lampesouro/, robo_minerador/ (Vênus/Mercúrio)
│  │  └─ mars/{cloud,mud,spider}/ (Marte: sheets + monster_meta.json)
│  └─ bosses/<nome>/       magnar/ (boss_*, acid_*, meteor_*), program/ (Pr0gr4m-revive)
├─ objects/               itens genéricos do mapa: gem/ (Energia Matriz), heart/ (cura)
├─ objects/checkpoint_mercury/  poste de checkpoint de Mercúrio (4 quadros; folha em source/)
├─ objects/spikes_mercury/  espinhos de chão de Mercúrio: spikes_left/mid/right (fileira montada pelo spikes.gd) + pieces/ (12 peças soltas)
├─ objects/gem_mercury/  cristal azul de Mercúrio (33 quadros; folha original em source/, ignorada pelo Godot)
├─ ui/boss/program/      barra de vida e letreiro do Pr0gr4m-revive (peças recortadas; originais em source/)
├─ ui/boss/mars/         moldura da barra e letreiro do Golem Vulcânico
├─ environments/<planeta>/
│  ├─ mercury/            backgrounds/ (fundo_mercurio, arena_boss), tiles/ (atlas, TileSets .tres, shader do terreno),
│  │                      props/ (porta_chefe, vanish_platform)
│  ├─ venus/              backgrounds/ (bg_scene, bg_boss), tiles/ (tileset.png),
│  │                      geyser/ (quadros do LavaVent), props/ (props soltos da fase)
│  └─ mars/               backgrounds/, layers/, platforms/ (terrain_skin), effects/, tiles/ (mars_tileset.png + mars_tileset.tres)
├─ ui/                    backgrounds/ (menu_bg, planetas_bg), buttons/ (btn_*, icon_*),
│                         panels/ (panel_creditos), hud/, boss/mars/ (barra e letreiro do Golem Vulcânico), planetas/ (tela de seleção)
├─ audio/                 music/ (bgm_*.wav; bgm_mars = provisória; Mercúrio: under_the_white_sun.mp3,
│                         mercury_overclocked.mp3) e sfx/ (efeitos)
└─ cutscenes/             imagens das cutscenes (roteiro em data/cutscenes.gd)
```
Reservadas para quando houver: `fonts/`, `themes/` (Theme único de UI).

## Ao trocar polígonos por desenhos
- Projeto está em 1920x1080 com `stretch mode = canvas_items`: desenhe pensando nessa resolução.
- Estilo desenhado (não pixel art): importe com **Filter = Linear** e mipmaps ligados se for reduzir.
- Substitua o nó `Visual` (ver `components/shape_visual/README.md`).
- Ajuste os retângulos de `CollisionShape2D` ao tamanho do novo desenho.
- Luz e clima: `CanvasModulate` + `PointLight2D` dão o ar sombrio de Hollow Knight.
- Fundo em camadas: `components/platformer/backdrop/` (parallax próprio).

## Já incluído (arte provisória vetorial)
- `characters/player/astro_*.png`: frames do astronauta recortados dos sheets (256x256, pés alinhados). Montados em `entities/players/platformer/player_frames.tres`.
- `environments/venus/`: `backgrounds/bg_scene.png` (parallax), `tiles/tileset.png` (atlas 64px), `props/*.png`.
- Tudo gerado/reproduzível por `tools/art/` (Python + Pillow): `slice_player.py`, `gen_backgrounds.py`, `gen_tiles.py`, `gen_props.py`, `gen_level_layout.py`.
  Os scripts já gravam nas pastas novas.

## Marte — tileset e identidade do chefe
- `environments/mars/tiles/mars_tileset.png` é um atlas 4×4 de tiles 64×64; `mars_tileset.tres` registra os 16 tiles e colisão na camada `world`.
- O mapa atual continua usando `TerrainSkin` sobre os blocos de colisão (ver `components/platformer/terrain_skin/README.md`); o atlas é o recurso modular para substituir/preencher trechos no editor sem alterar a física existente.
- `ui/boss/mars/` contém a moldura cristalina rubra da barra e o cartão de apresentação do Golem Vulcânico. A barra é ligada ao `HealthComponent` no `BossEncounter`; a entrada segue o timing visual de Vênus. A tipografia continua usando a fonte padrão compartilhada do HUD (Vênus não possui uma fonte externa separada no projeto); Marte recebe acentos cobre/âmbar.
- Inimigos de Marte ficam agrupados em `characters/enemies/mars/`, evitando a antiga pasta paralela `characters/monsters/`. As cenas em `entities/enemies/` apontam para esses assets.
