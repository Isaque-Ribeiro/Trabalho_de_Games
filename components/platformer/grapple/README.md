# PlatformerGrappleComponent

Componente de gancho usado pelo `PlayerPlatformer` nos três planetas. É responsável por localizar âncoras nos grupos
`grapple_anchor`, `grapple_point` e `hook_anchors`, validar linha de visão, destacar pontos, desenhar a corda,
controlar balanço, recarga e impulso ao soltar.

O `CharacterBody2D` continua pertencendo ao `PlayerPlatformer`: o componente recebe o personagem como pai e altera
sua velocidade/posição por meio da API de `CharacterBody2D`. Não deve ser usado como personagem independente.

Ajustes de alcance e balanço ficam nos `@export` deste componente.
