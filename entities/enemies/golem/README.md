# entities/enemies/golem
Golem de areia (`Golem`, CharacterBody2D). Só existe durante a tempestade; **imortal, não anda**, só cospe areia mirando o herói.

## Árvore
```
Golem (CharacterBody2D)        golem.gd | mouth_x / mouth_top / mouth_bottom = de onde sai a rajada
├─ CollisionShape2D            140x220 (só o chão; camada 0, não bloqueia o herói)
└─ Visual (AnimatedSprite2D)   MonsterSprite, preset GOLEM, sheet = assets/characters/monsters/golem/golem_sheet.png
```

## Ciclo de vida (máquina de estados em `golem.gd`)
`DORMANT` nasce invisível no marcador → herói a `wake_distance` (1500 px) → `FORMING` surge da tempestade (fade + areia, `form_time`)
→ `READY` (anim `idle`) → a cada `punch_interval` (7 s) `WINDUP` (boca abrindo, anim `windup`, dura `windup_time`)
→ `FIRING` (boca escancarada, anim `fire`) cospe o `SandBeam` pela boca → volta a `READY`.
Só some (`retreat`) quando a tempestade acaba. Não atira em quem está em outro piso (`sight_height`).

## Cuspe na altura da boca
A rajada nasce em `global_position + (dir * mouth_x, 0)` e abre entre `mouth_bottom` e `mouth_top` acima dos pés (medidos nos quadros
de disparo: 70 / 100 / 172 px). Mudou o sprite? Rode `python3 tools/slice_golem_sheet.py`: ele imprime a boca medida; copie para o Inspector do Golem.

## Sprite
Folha 4x3, célula 400x260, pés na linha 236, filtro NEAREST (pixel art). Linha 1 = `idle`, linha 2 = `windup`, linha 3 = `fire`.
Origem: `docs/art_reference/golem_sheet_source.jpg` (JPG com xadrez desenhado; o script remove o xadrez).

## Onde nascem
Nós `Marker2D` filhos de `Storm1` (piso 2) e `Storm2` (piso 3) em `levels/platformer/mars/mars_level.tscn`. Um marcador = um golem.
Piso 2: x 20400 e 18400 (começo), 2400 (fim). Piso 3: x 3900 (começo), 9000 e 10800 (fim, sob as pedras do gancho). Y = topo do chão.

## Diagnóstico (aba Output)
`[Storm] Storm1 iniciada: 3 golem(s) -> ...` (a tempestade começou e criou N golems) | `[Golem] criado (dormindo)` | `[Golem] acordou: formando`.
Sem a 1ª linha = o gatilho não disparou. Com ela mas sem `acordou` = o herói ainda não chegou perto (`wake_distance`).
