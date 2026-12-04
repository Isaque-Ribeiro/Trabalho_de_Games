# Rodada 4 — golem novo + tempestade/golems robustos

## Por que os golems não apareciam (causa encontrada)
A tempestade só começava quando o herói **entrava** numa faixa pequena (`Storm1Start`: x 20396-23196; `Storm2Start`: faixa estreita).
* **F6** (piso 2, x=7500) cai FORA da faixa do piso 2: a tempestade nunca começava, logo nenhum golem.
* **F8** (piso 3, x=7400) era o ponto de partida ORIGINAL da tempestade 2. Ao mover esse gatilho para x=2300 (rodada 2) o F8 passou a cair depois dele: nunca disparava.
Qualquer queda do piso 1 fora de x 20396-23196 também pulava a tempestade.
**Correção:** os gatilhos agora cobrem o piso inteiro (`Storm1Start` x 800-23200; `Storm2Start` x 900-12800), conferido por cálculo contra F5/F6/F7/F8.

## Golem novo (seu sprite)
* `golem_sheet.png` (xadrez removido, pés alinhados) + preset `GOLEM` no `MonsterSprite` + `golem.tscn` com `Visual` animado.
* `golem.gd` reescrito: DORMANT → FORMING → READY → WINDUP (boca abrindo) → FIRING (boca aberta + cuspe) → READY.
* **Cuspe na boca:** sai a 70 px à frente dos pés, entre 100 e 172 px de altura (medido nos quadros). Ajustável no Inspector (`mouth_*`).
* Nasce dormindo e se forma quando o herói chega a 1500 px: a formação aparece na tela (não longe, fora da câmera).
* Pés travados no chão por raio (marcador torto não enterra nem deixa flutuando); não atira em outro piso (`sight_height`).
* Log no Output para diagnóstico (ver README do golem).

## Posições (todas conferidas com chão sob elas)
Piso 2: x 20400 + 18400 (começo), 2400 (fim). Piso 3: x 3900 (começo), 9000 + 10800 (fim).

## Teste (Godot)
Abra o Output. F6 (piso 2): deve aparecer `[Storm] Storm1 iniciada: 3 golem(s)`. Ande até x≈3900 (esquerda): o golem de x=2400 se forma e cospe pela boca. F5: os de 20400/18400 se formam ao chegar perto.
F8 (piso 3): `[Storm] Storm2 iniciada: 3 golem(s)`; vá até x≈1500-5400 e depois 7500-10800.
