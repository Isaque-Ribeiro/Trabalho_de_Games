# world/spider_geyser
`SpiderGeyser`: quando o herói chega perto (uma vez só) cospe `count` aranhas (3), uma a cada 0,9 s, lançadas para cima.
Aranha = `entities/enemies/spider`. Ajustes: `count`, `spawn_interval`, `spider_scene`. Gatilho: retângulo 1800x400 (Trigger).

Bola de gelo: `ice_texture` (`assets/environments/mars/effects/spider_geyser_ice.png`) voa por `ice_time` s no lugar da aranha; depois ela "nasce" (anim `spawn`).
