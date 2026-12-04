# components/hurtbox
`Hurtbox` (Area2D): a zona que recebe dano. Projéteis e a lança só enxergam Hurtboxes.

Como montar em qualquer personagem:
1. Add Child Node > **Area2D**, nome `Hurtbox`; anexe `hurtbox.gd`.
2. Filho: **CollisionShape2D** com um retângulo do tamanho do corpo.
3. Inspector do Hurtbox: `Health` = arraste o nó `HealthComponent` irmão.
4. Collision: **Layer** = facção do dono (player = 2, enemy = 3). **Mask** = nada.
5. Desmarque **Monitoring** (o Hurtbox só precisa ser detectado, não detectar).

`enabled = false` deixa o personagem intocável (usado no piscar da nave).

## Imunidades por tipo de ataque (`only_tags`)
`receive_hit(damage, tags)`: o golpe agora traz etiquetas. Se `only_tags` estiver **vazio**, aceita tudo (padrão).
Se tiver etiquetas, só causa dano o golpe que traga pelo menos uma; os outros são **absorvidos** (somem, sem dano) e emitem `blocked`.
Etiquetas: `spear` (lança, corpo a corpo ou arremessada), `sword` (espada), `laser`, `low` (corpo a corpo dado AGACHADO).
Hoje: lama = `[spear]`, nuvem = `[laser]`, aranha = `[low]`. Muda no Inspector: nó `Hurtbox` do monstro > `Only Tags`.
