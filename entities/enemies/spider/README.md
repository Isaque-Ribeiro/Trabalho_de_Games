# entities/enemies/spider
`Spider` (CharacterBody2D): aranha de água e gelo (cuspida pelo SpiderGeyser). Persegue e morde: **1 de dano + paralisa 1 s**.
**`attack_interval` = tempo entre mordidas (AJUSTÁVEL; começa em 1.5 s).** Janela de revide = attack_interval - paralysis_time. Ela pisca amarelo 0,3 s antes de morder. 2 de vida.

**Só morre com golpe corpo a corpo AGACHADO** (`Hurtbox.only_tags = [low]`). Sheet em células de 160x100 (reempacotado: antes os respingos do ataque invadiam o quadro vizinho = "poça nas costas"). Cuspida pelo gêiser, nasce como bola de gelo (`world/spider_geyser`).
