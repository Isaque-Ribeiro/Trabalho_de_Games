# entities/enemies/spider
`Spider` (CharacterBody2D): aranha de água e gelo (cuspida pelo SpiderGeyser). Persegue e morde: **1 de dano + paralisa 1 s**.
**`attack_interval` = tempo entre mordidas (AJUSTÁVEL; começa em 1.5 s).** Janela de revide = attack_interval - paralysis_time. Ela pisca amarelo 0,3 s antes de morder. 2 de vida.
**Hurtbox mais alto que o corpo** (70 x 80, do chão até 80 px): a aranha tem ~40 px, mas o laser e o golpe do herói saem na altura
do peito (~43-67 px acima do pé). Com o Hurtbox do tamanho do corpo, os ataques passavam por cima. Não reduza abaixo de ~70 px de altura.
