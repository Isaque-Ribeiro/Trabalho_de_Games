# assets/
Coloque aqui a arte final, organizada por tipo:
```
assets/
├─ sprites/   (player, enemies, projectiles)
├─ backgrounds/  (menu_bg.png, planetas_bg.png)
├─ ui/           (btn_*.png; planetas/ = tela de seleção)
├─ audio/     (sfx, music)
├─ fonts/
└─ themes/    (Theme único de UI)
```
## Ao trocar polígonos por desenhos
- Projeto está em 1920x1080 com `stretch mode = canvas_items`: desenhe pensando nessa resolução.
- Estilo desenhado (não pixel art): importe com **Filter = Linear** e mipmaps ligados se for reduzir.
- Substitua o nó `Visual` (ver `components/shape_visual/README.md`).
- Ajuste os retângulos de `CollisionShape2D` ao tamanho do novo desenho.
- Luz e clima: `CanvasModulate` + `PointLight2D` dão o ar sombrio de Hollow Knight.
- Fundo em camadas: `Parallax2D`.

## Já incluído (arte provisória vetorial)
- `sprites/player/astro_*.png`: frames do astronauta recortados dos sheets (256x256, pés alinhados). Montados em `entities/player_platformer/player_frames.tres`.
- `levels/venus/`: `bg_*.png` (parallax), `tileset.png` (atlas 64px), `props/*.png`.
- Tudo gerado/reproduzível por `tools/art/` (Python + Pillow): `slice_player.py`, `gen_backgrounds.py`, `gen_tiles.py`, `gen_props.py`, `gen_level_layout.py`.
