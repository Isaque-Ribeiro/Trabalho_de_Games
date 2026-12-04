# effects/static_sand
`StaticSand` (CPUParticles2D): areia FINA "eletrostática" que flutua e segue o monstro, deixando rastro.
Os grãos são emitidos em coordenadas do MUNDO (`local_coords = false`), então quanto mais rápido o dono anda,
maior o rastro. Quase sem gravidade, com giro lento (orbit/tangential) para parecer atraída por carga estática.
Sem textura de arquivo: o grão é um gradiente radial criado na própria cena.

Uso: instancie como filho do monstro (hoje: `entities/enemies/mud/mud_monster.tscn`).
Ajustes no Inspector: `amount` (quantidade), `lifetime` (comprimento do rastro), `scale_amount_*` (tamanho do grão),
`emission_sphere_radius` (nuvem ao redor do corpo), `position` (altura em relação aos pés).
Se quiser um grão desenhado pela artista: troque `texture` por um PNG pequeno (16-32 px, branco com alfa).
