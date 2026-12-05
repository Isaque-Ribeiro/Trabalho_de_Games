# PlayerCombatComponent

Componente de combate do `PlayerPlatformer`. Controla laser e recarga por meio do `WeaponComponent`, golpes da área
`SpearHitbox`, detecção de alvos via `Damage` e arremesso de lança via `Projectile`.

O personagem continua responsável por movimento, vida e estado físico. O componente usa o `PlayerPlatformer` como pai
e mantém a lógica de combate separada para facilitar balanceamento e evolução sem alterar a interface usada por inimigos,
chefes, fases e HUD.

Dano, tamanho/alcance/duração dos golpes, alcance do laser e recarga da lança ficam neste script.
