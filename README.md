# IRON FORCE — Godot 4

Projeto Android nativo em Godot 4, migrado a partir de `IRON_FORCE_AMBIENTACAO.html`.

## Sistemas migrados/adaptados

- Lobby e fluxo de carregamento.
- Perfil local com apelido, moedas, partidas, marcações e vitórias.
- Loja de visuais com três skins e salvamento de desbloqueios.
- Missões, eventos, bônus diário, baús e Passe Booyah.
- Modo ranqueado com bônus de recompensa.
- Campo 3D procedural com seis regiões: Vila Central, Porto Velho, Vale Verde, Pedra Alta, Nova Esperança e Distrito Ferro.
- Construções, floresta, estradas, rio e pontes.
- Partida com 50 participantes (1 jogador e 49 bots).
- Avião de entrada, salto e descida com paraquedas.
- Bots com movimentação autônoma e aproximação para marcação.
- Zona segura dinâmica.
- Suprimentos coletáveis e mochila com 12 espaços.
- HUD touch: direcional, correr, pular, marcar, kit, agachar, chat local, som, tela cheia e mapa expansível.
- Minimap com jogador, bots, regiões e limite da zona.
- Configurações de qualidade gráfica e sensibilidade.
- Persistência local via `user://iron_force.cfg`.

## Adaptação de gameplay

O HTML original continha mecânicas de armas e disparos. Nesta migração, a disputa foi adaptada para uma mecânica esportiva de **marcação por proximidade**, mantendo a estrutura de sobrevivência, bots, loot, avião, paraquedas, zona segura e progressão sem implementar uso de armas.

## Abrir no Godot

1. Baixe o repositório.
2. Abra o Godot 4.4 ou superior.
3. Importe a pasta do projeto e abra `project.godot`.
4. Execute a cena principal.

## Validação

O repositório inclui uma ação de CI que importa o projeto em modo headless para detectar erros de parsing/carregamento. A execução em aparelho Android e a exportação APK ainda precisam ser confirmadas no pipeline Android.

## Observações de produção

O terreno e os elementos do cenário atuais são construídos proceduralmente em GDScript. Os modelos GLB embutidos no HTML original ainda não foram incorporados como arquivos externos ao projeto Godot.
