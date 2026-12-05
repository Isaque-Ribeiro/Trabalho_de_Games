# Patch — refatoração do personagem de plataforma (Godot 4.7.2)

Este pacote é um **patch incremental** para aplicar sobre o projeto principal `re-source_main.zip` (não sobre a branch antiga `re-source_projetct.zip`). Os caminhos do ZIP são relativos à pasta que contém `project.godot`.

## Aplicação

1. Faça uma cópia de segurança da pasta atual do projeto.
2. Feche o Godot.
3. Extraia o conteúdo deste ZIP diretamente na raiz do projeto, isto é, na pasta onde está `project.godot`. Aceite sobrescrever os arquivos existentes.
4. Apague as pastas listadas em `DELETE_THESE_PATHS.txt`. São implementações antigas substituídas; não apague as pastas `entities/players/platformer/` nem `entities/players/ship/`.
5. Apague a pasta `.godot/` do projeto para reconstruir o cache de classes e recursos.
6. Abra o `project.godot` no Godot 4.7.2 e aguarde a importação. Se aparecer erro de classe global na primeira abertura, use **Project > Reload Current Project** uma vez.

## O que mudou

- `PlayerPlatformer` continua sendo o único herói das fases de plataforma e mantém seus métodos públicos usados pelo restante do jogo.
- O gancho passou para `components/platformer/grapple/grapple_component.gd` (`PlatformerGrappleComponent`).
- Laser, recarga, golpes corpo a corpo e lança arremessada passaram para `components/platformer/combat/player_combat_component.gd` (`PlayerCombatComponent`).
- A cena `player_platformer.tscn` agora instancia os dois componentes.
- `MarsHud.bind_hero()` foi atualizado para receber `PlayerPlatformer`.
- Os heróis antigos de Marte e Mercúrio e o HUD antigo exclusivo de Mercúrio foram removidos.
- `PlayerShip` **não foi removido**: as fases de nave dependem de `entities/players/ship/player_ship.tscn` e `PlayerShip`.

## Verificações feitas

- Busca estática por referências às classes/caminhos removidos nos scripts e cenas ativos.
- Conferência de todos os caminhos `res://` usados como `ext_resource` nas cenas: nenhum caminho ausente.
- Comparação da API pública de `PlayerPlatformer` antes/depois: os métodos públicos foram preservados.

**Limitação:** não foi possível executar o Godot nesta sessão. Portanto, este patch ainda precisa ser aberto e testado no Godot 4.7.2; as verificações acima são estáticas, não uma garantia de execução.
