# data/
Números do jogo fora do código (era o `consts.py`). Três tipos de **Resource**:

| Script | O que descreve | Arquivos `.tres` |
|---|---|---|
| `enemy_data.gd` | HP, pontos, tamanho do inimigo | `enemies/triangle.tres` |
| `weapon_data.gd` | pente, recarga, cooldown, projétil | `weapons/ship_cannon.tres`, `ship_missile.tres`, `laser_gun.tres` |
| `wave_plan.gd` | ondas, formação, velocidade, tiro inimigo | `waves/level_01_waves.tres`, `level_02_waves.tres` |
| `level_data.gd` | nome e cena de uma fase | `levels/level_01.tres`, `level_02.tres`, `level_03.tres` (Marte) |
| `planet_physics.gd` | gravidade, pulo e velocidade do herói num planeta | `physics/mars_physics.tres` |

`campaign.gd` lista a ordem das fases.

## Mexendo nos números
Dê duplo clique em um `.tres` e edite no Inspector. Ex.: `max_hp` do triângulo para 2; `capacity` do canhão para 20.

## Se um .tres der erro ao abrir, recrie no editor
1. FileSystem > botão direito na pasta > **Create New > Resource**.
2. Escolha o tipo (ex.: `WavePlan`), salve com o mesmo nome.
3. Preencha no Inspector os campos que estão listados no script correspondente.
   (Nos campos de cena, como `enemy_scene`, arraste o `.tscn` do FileSystem.)

## Para escalar
Novo inimigo = novo `EnemyData` + (se o visual mudar) nova cena de inimigo.
Nova arma = novo `WeaponData` + nova cena de projétil.

## Física de planeta (`PlanetPhysics`)
O herói dá o MESMO impulso de pulo em qualquer planeta; só a gravidade muda.
Marte: g = 3,7 m/s² (Terra = 9,81) -> pulo 2,65x mais alto: **238 px (2,65 alturas do herói)**; tempo no ar 3,2 s.
Para outro planeta, duplique `mars_physics.tres` e mude `gravity`.
Se o pulo parecer exagerado: reduza `earth_jump_height` (altura de pulo na Terra) ou `pixels_per_meter`.

## Regras de sobrevivência (`SurvivalRules`)
`physics/mars_survival.tres`: freeze_time 30, storm_duration_factor 5 (=150 s), suit_ground_limit 15, crouch_required 5, crouch_interval 75, crouch_grace 20, suffocation_limit 8.
Tudo ajustável no Inspector. (Tempo do aviso de agachar: ajuste `crouch_interval` conforme a duração real da fase.)
