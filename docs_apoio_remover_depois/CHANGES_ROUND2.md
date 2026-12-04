# Rodada 2 — mudanças, como mexer e alarmes

## Feito
| Pedido | O que mudou | Onde |
|---|---|---|
| Jato do gêiser de dano | Sprite `damage_geyser_jet.png` (700 px = área de dano) | `world/damage_geyser/` |
| `geyser_vent` antes do tiro | Virou a cratera (`Crack`), que pisca no aviso | `world/damage_geyser/` |
| Gêiser-plataforma | `geyser_platform.png` (topo alinhado à colisão) + jato embaixo | `world/geyser_platform/` |
| Aranha do gêiser | Bola de gelo voa 0,7 s e vira aranha (anim `spawn`) | `world/spider_geyser/` |
| "Poça nas costas" da aranha | Causa: quadros da folha cruzavam a grade de 120 px. Folha reempacotada em 160x100 | `assets/characters/monsters/spider/`, `components/monster_sprite/` |
| TerrainSkin | Rocha real (da sua referência), degradê areia→rocha granulado, franja orgânica | `assets/environments/mars/platforms/`, `tools/make_mars_terrain.py` |
| Golems | Piso 2: 2 no começo (x 20400, 18400) + 1 no fim (x 2400). Piso 3: 1 no começo (x 3900) + 2 no fim (x 9000, 10800) | `mars_level.tscn` (`Storm1`, `Storm2`) |
| Gatilho tempestade 2 | Movido de x 7600 para 2300 (senão o golem "do começo" nasceria atrás do herói) | `Triggers/Storm2Start` |
| Golem se forma | Fade-in 1,8 s + areia, só depois atira. Imortal, não anda (já era) | `entities/enemies/golem/golem.gd` |
| Fundo do piso 3 | Chão engrossado de 400 para 1000 (topo igual); câmera não vê mais abaixo | `Terrain/F3_Ground` |
| Pedras do gancho (piso 2) | Pedra clara + brilho + haste até o teto | `world/hook/hook_anchor.tscn` |
| Sprite do herói | `PlayerSprite`, animado por estado; skin trocável por fase | `components/player_sprite/` |
| Tempestade | Névoa, vinheta, 3 camadas de areia, rajadas | `ui/screen_overlays/` |
| Areia na lama | Partículas eletrostáticas com rastro | `effects/static_sand/` |
| Lama/nuvem/aranha | Imunidades por tipo de ataque (ver abaixo) | `Hurtbox.only_tags` |

## Imunidades: onde e como mexer
* **Quem aceita o quê:** cena do monstro > nó `Hurtbox` > propriedade `Only Tags`. Lama `[spear]`, nuvem `[laser]`, aranha `[low]`. Vazio = aceita tudo.
* **Quem gera cada etiqueta:** laser = `entities/projectiles/laser_bolt.tscn` (`Hit Tags`); lança arremessada = `spear_throw.tscn`; golpe corpo a corpo = `player_platformer.gd`, função `_start_melee` (`spear`/`sword`, mais `low` se agachado).
* **Nova etiqueta:** escolha um nome (ex. `&"fire"`), ponha em `hit_tags` do projétil e em `Only Tags` do monstro. Sem código novo.
* Golpe de tipo errado é **absorvido** (projétil some, sem dano) e o Hurtbox emite `blocked`. Ligue esse sinal quando quiser um "plim" visual.

## ALARMES (próximos passos seus)
1. **Arte da formação do golem** na tempestade: hoje é fade + poeira. Quando tiver a arte, trocar o `Tween` de `_ready` em `golem.gd` por a animação (o `form_time` já controla a duração).
2. **Altura do piso 1 / escalar até o gancho:** NÃO alterado, preciso de um desenho (ver mensagem).
3. `rock_fringe` e outras texturas de Marte foram geradas por script; se a artista quiser refinar, é só substituir os PNGs (mesmo nome, mesmo tamanho).
4. Quadros `engulf` do astronauta (índices 14-16) têm alinhamento vertical menos preciso (sem botas visíveis). Sem uso no jogo ainda.
5. O teto aberto do piso 3 à direita de x 8480 mostra fundo no alto da tela; se incomodar, estender `F3_Ceiling`.

## Apagar (se ainda existirem no seu projeto)
`assets/environments/mars/effects/spider_geyser_jet.png` e `.import` | `entities/enemies/golem/sand_blast.gd`, `.gd.uid`, `.tscn`

## Teste (Godot, ~10 min)
Apague `.godot/`; abra; F5. Marte (tecla 3): piso 2: 3 golens nascendo da tempestade, pedras do gancho visíveis, gêiser de dano (cratera pisca, jato) e de aranhas (bola de gelo vira aranha). Aranha: golpe de pé não machuca, agachado sim. Lama: só lança. Nuvem: só laser. Herói: correr/pular/agachar/gancho/morrer com animação. Piso 3: sem faixa de fundo; golem no começo.
