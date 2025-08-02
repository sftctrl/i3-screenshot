# i3-screenshot

Um script simples e eficiente para capturar uma área selecionável da tela e copiá-la diretamente para a área de transferência no i3wm e outros ambientes X11.

## Filosofia

Este script foi criado seguindo os princípios de **simplicidade, funcionalidade e controle**. Ele utiliza ferramentas padrão do Unix que fazem uma única coisa e a fazem bem, alinhando-se à filosofia de "Construção com as próprias mãos".

## Funcionalidades

-   Captura de uma área da tela definida pelo usuário.
-   Copia a imagem capturada diretamente para a área de transferência (clipboard).
-   Envia uma notificação de sucesso ou cancelamento.
-   Verifica se as dependências necessárias estão instaladas antes de rodar.

## Dependências

Para executar este script, você precisará ter os seguintes pacotes instalados:

-   `maim`: Para a captura de tela.
-   `xclip`: Para copiar para a área de transferência.
-   `libnotify`: Para enviar notificações (`notify-send`).

Você pode instalá-los no Arch Linux com:
`sudo pacman -S maim xclip libnotify`

## Uso

1.  Torne o script executável:
    `chmod +x screenshot.sh`
2.  Execute o script:
    `./screenshot.sh`
    Seu cursor se transformará em uma cruz. Clique e arraste para selecionar a área desejada. Ao soltar o mouse, a captura será copiada para o clipboard.

## Integração com i3

Para usar este script de forma prática, adicione um atalho de teclado ao seu arquivo de configuração do i3 (`~/.config/i3/config`).

Exemplo para usar a tecla `Print Screen`:
`bindsym Print exec --no-startup-id "~/Projetos/i3-screenshot/screenshot.sh"`
