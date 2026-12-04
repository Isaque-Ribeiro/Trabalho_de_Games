# Arquitetura do projeto

Objetivo: qualquer pessoa nova no projeto acha o que procura em poucos segundos e sabe **onde colocar** algo novo sem perguntar.

## 1. Mapa de pastas (uma linha por pasta)

| Pasta | O que mora aqui | Regra de ouro |
|---|---|---|
| `assets/` | Arte final (sprites, fundos, áudio, fontes). Sem lógica. | Organizada por **tipo e tema**: `characters/`, `environments/<planeta>/`, e (reservadas) `audio/`, `fonts/`, `ui/`. |
| `core/` | Autoloads (serviços globais): `EventBus`, `GameState`, `Controls`, `SceneManager`. | Sem cenas. Só o que precisa existir o jogo inteiro. |
| `data/` | Números e configuração do jogo. `definitions/` = o *formato* (scripts `Resource`); demais subpastas = os *valores* (`.tres`). `campaign.gd` = ordem das fases. | Balancear o jogo = editar `.tres`, nunca código. |
| `components/` | Blocos reutilizáveis que se **encaixam** em qualquer cena (`HealthComponent`, `Hurtbox`, `WeaponComponent`, `ShapeVisual`, `MonsterSprite`, `KillZone`). | Se serve a qualquer gênero, fica na raiz de `components/`. |
| `components/platformer/` | Blocos que só fazem sentido em fases de plataforma (câmera, zonas de piso, sobrevivência, tempestade). | Se um dia houver outro gênero, ele não deve precisar disto. |
| `entities/` | Personagens vivos. `players/`, `enemies/`, `bosses/`, `projectiles/`. | Um jogador, inimigo ou chefe = uma pasta com cena + script + README. |
| `world/` | Objetos do mapa que **não são personagens** (plataformas, gêiseres, itens, saídas). | Reutilizáveis em qualquer fase. |
| `effects/` | Efeitos visuais (explosão, fumaça, areia, estrelas). | Só aparência; não decidem regras do jogo. |
| `levels/` | Fases. `base/` = contrato (`LevelBase`); `shooter/` e `platformer/` = gêneros; dentro de `platformer/mars/` ficam as peças **exclusivas** daquela fase (`mars_level`, `boss_encounter`, `backdrop/`). | Coisa usada por **uma só fase** mora com a fase. |
| `ui/` | HUD, menus, overlays. | Uma pasta por tela/elemento. |
| `debug/` | Atalhos de teste. | **Remover antes de publicar.** |
| `docs/` | Documentação de arquitetura e histórico. | |

## 2. Direção das dependências (a regra que mantém tudo escalável)

```
levels  ──►  entities / world / ui / effects  ──►  components  ──►  core + data
(específico)                                                      (genérico)
```

- **Setas só apontam para a direita.** `components/` nunca importa de `entities/`, `world/` ou `levels/`.
- Algo genérico **não pode** depender de algo específico de uma fase (ex.: `world/` não deve citar `levels/platformer/mars/`).
- Comunicação entre partes distantes: **sinais** pelo `EventBus`, não referência direta. Pai chama filho; filho avisa pai (sinal).
- Dados vêm de `data/` (`.tres`); código não tem número de balanceamento.

## 3. Onde colocar algo novo

| Quero adicionar... | Coloque em... |
|---|---|
| Um inimigo comum | `entities/enemies/<nome>/` (cena + script + README) |
| Um chefe | `entities/bosses/<nome>/` |
| Um componente reutilizável | `components/<nome>/` (ou `components/platformer/<nome>/` se for só de plataforma) |
| Uma peça usada por **uma única** fase | `levels/<gênero>/<fase>/` |
| Uma plataforma, item, armadilha | `world/<nome>/` |
| Uma fase nova de nave | `levels/shooter/level_NN/` + `data/levels/level_NN.tres` + linha em `data/campaign.gd` |
| Um planeta/ambiente novo | `assets/environments/<planeta>/` e `levels/platformer/<planeta>/` |
| Um novo tipo de dado configurável | script em `data/definitions/` + instâncias `.tres` em `data/<categoria>/` |

## 4. Convenções

- **Pastas** em `snake_case`; **uma pasta por módulo**, com `README.md` curto.
- **Arquivos** em `snake_case`; `class_name` em `PascalCase`. Os `class_name` são globais: mover um arquivo de pasta **não** quebra o código.
- Cena e script do mesmo módulo têm o mesmo nome base (`hud.tscn` + `hud.gd`).
- Comece pelo `README.md` da pasta; ele traz a árvore de nós e como remontar a cena.
- Camadas de colisão: ver `README.md` raiz (1 world … 6 breakable).

## 5. Pendências de arquitetura (exigem mudança de código, serão tratadas com calma)

Veja `docs/MIGRATION.md`, seção "Fase 2".
