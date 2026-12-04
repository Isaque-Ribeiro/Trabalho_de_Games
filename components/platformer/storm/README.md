# components/platformer/storm
`StormController` (Node): UMA tempestade de areia.
- Dura `freeze_time x storm_duration_factor` = 30 x 5 = **150 s** (em `mars_survival.tres`).
- Ao começar: tela escurece/avermelha, rajadas de areia, liga o FRIO e cria um **golem** em cada `Marker2D` filho.
- Ao acabar (por tempo ou `end_storm()`): tudo volta ao normal e os golens somem.

## Montagem
```
Storm1 (Node)         storm_controller.gd | Rules = mars_survival.tres | Golem Scene = entities/enemies/golem/golem.tscn
├─ Golem1 (Marker2D)  onde o golem 1 aparece (no chão)
└─ Golem2 (Marker2D)
```
Ligue um `ZoneTrigger` ao método `start_storm()` (aba Nó > Sinais > triggered). Na fase de Marte: `Storm1` (piso 2) e `Storm2` (piso 3).

**Spawn robusto:** `_spawn_golems()` cria um golem por `Marker2D` (dormindo; ele mesmo se forma quando o herói chega perto) e escreve no Output
`[Storm] <nome> iniciada: N golem(s) -> posições`. Avisa (erro vermelho) se `golem_scene` estiver vazio.
**Gatilhos:** `Storm1Start` cobre o piso 2 INTEIRO e `Storm2Start` o piso 3 inteiro (a partir de x=900, para não encostar no `Storm1End`, x 0-800).
Assim a tempestade começa em qualquer ponto de teste (F5/F6/F8) e em qualquer caminho de queda.
