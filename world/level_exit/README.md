# world/level_exit
`LevelExit` (Area2D): saída da caverna do piso 3. Só abre quando NENHUM nó do grupo `must_kill` estiver vivo (monstros com `required_kill = true`). Senão avisa "Derrote todos os inimigos".
Ao abrir emite `activated`; a fase (`_on_exit_activated`) clareia a tela até o branco e termina (VITÓRIA).
