# components/player_sprite
`PlayerSprite` (AnimatedSprite2D, nó `Visual` do herói): monta o SpriteFrames em código a partir de `astronaut_sheet.png`
(grade 176x144, 8 colunas, já no tamanho do jogo, scale = 1, pés alinhados). Ações: idle, run, jump, fall, crouch, hook, hang,
hurt, death (+ getup, engulf, turn prontos). Tabela `DEFS` = quadros/fps de cada ação: ajuste lá.
**Skin por fase:** `hero.get_node("Visual").sheet = preload(...)` com folha de mesma grade. Outra grade: novo preset em `DEFS`.
Folha gerada por `tools/slice_astronaut_sheet.py` a partir de `docs/art_reference/astronaut_sheet_source.png`.
