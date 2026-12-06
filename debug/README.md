# debug
`mars_debug.gd`: atalhos de teste da fase de Marte (nó `MarsDebug`). Funcionam em **build de debug** (`OS.is_debug_build()`:
rodando pelo editor ou exportado com "Export With Debug"); no jogo exportado em release não fazem nada.

| Tecla | Vai para |
|---|---|
| F1 ou 1 | início |
| F2 ou 2 | buraco 2 (plataformas de gêiser) |
| F3 ou 3 | buraco 3 (gancho) |
| F4 ou 4 | chão que desaba |
| F5 ou 5 | piso 2 (queda) |
| F6 ou 6 | piso 2 (aranhas) |
| F7 ou 7 | piso 3 (espada) |
| F8 ou 8 | piso 3 (tempestade) |
| F9 ou 9 | saída da caverna |
| F12 ou 0 | chefe (Golem) |

F10 ganha gancho + espada | F11 invencível liga/desliga | HOME enche a vida.
As teclas numéricas repetem as F (se o Godot rodar o jogo embutido no editor e capturar alguma F, como F8 = parar, use o número).
Os pontos são `Marker2D` filhos de `MarsDebug` (P_...); mova-os para testar outros lugares.

**Entrar já num ponto, pelo menu principal** (também só em debug): `1`/`2`/`3` vão direto para a superfície de
Mercúrio/Vênus/Marte (sem lore, viagem nem cutscene, já com os poderes desses planetas); `Shift + 1..9` entra em Marte no
ponto correspondente; `Shift + 0` entra em Marte direto no chefe. Ver `SceneManager.debug_enter_planet()`.
