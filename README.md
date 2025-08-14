# i3-screenshot

Um script simples e eficiente para capturar uma área selecionável da tela como **imagem** ou **vídeo** no i3wm e outros ambientes X11.

## Filosofia

Este script foi criado seguindo os princípios de **simplicidade, funcionalidade e controle**. Ele utiliza ferramentas padrão do Unix que fazem uma única coisa e a fazem bem, alinhando-se à filosofia de "Construção com as próprias mãos".

## Funcionalidades

-   **Modo Screenshot**:
    -   Captura uma área da tela definida pelo usuário.
    -   Copia a imagem capturada diretamente para a área de transferência (clipboard).
    -   Envia uma notificação de sucesso ou cancelamento.
-   **Modo Vídeo**:
    -   Grava um vídeo de uma área selecionada da tela.
    -   Salva o vídeo no formato MP4 no diretório `~/Videos`.
    -   Envia notificações para o início e fim da gravação.
-   Verifica se as dependências necessárias para o modo escolhido estão instaladas.

## Dependências

O script possui dependências diferentes para cada modo:

-   **Para o modo `screenshot` (imagem):**
    -   `maim`: Para a captura de tela.
    -   `slop`: Para selecionar a área na tela.
    -   `copyq`: Para copiar a imagem para a área de transferência.
    -   `libnotify`: Para enviar notificações (`notify-send`).

    Você pode instalá-los no Arch Linux com:
    `sudo pacman -S maim slop copyq libnotify`

-   **Para o modo `video`:**
    -   `ffmpeg`: Para a gravação do vídeo.
    -   `slop`: Para selecionar a área na tela.
    -   `libnotify`: Para enviar notificações (`notify-send`).

    Você pode instalá-lo no Arch Linux com:
    `sudo pacman -S ffmpeg slop libnotify`

## Uso

1.  **Torne o script executável:**
    ```bash
    chmod +x screenshot.sh
    ```

2.  **Execute o script especificando o modo:**

    -   **Para tirar um screenshot (modo padrão):**
        ```bash
        ./screenshot.sh
        # ou
        ./screenshot.sh screenshot
        ```
        Seu cursor se transformará em uma cruz. Clique e arraste para selecionar a área. Ao soltar o mouse, a imagem será copiada para o clipboard.

    -   **Para gravar um vídeo:**
        ```bash
        ./screenshot.sh video
        ```
        Selecione a área para gravar. Uma notificação aparecerá indicando que a gravação começou.

    -   **Para parar a gravação:**
        A gravação continuará até que você a interrompa enviando um sinal de interrupção para o `ffmpeg`. Abra um terminal e execute:
        ```bash
        pkill -INT ffmpeg
        ```
        Uma notificação confirmará que o vídeo foi salvo.

## Integração com i3

Para usar este script de forma prática, adicione os seguintes atalhos de teclado ao seu arquivo de configuração do i3 (`~/.config/i3/config`).

**Exemplo:**
-   Use a tecla `Print Screen` para screenshots.
-   Use `Shift + Print Screen` para gravar vídeos.

```i3config
# Screenshot (imagem)
# Substitua pelo caminho correto para o seu script
bindsym Print exec --no-startup-id ~/Projetos/i3-screenshot/screenshot.sh screenshot

# Gravação de vídeo
# Substitua pelo caminho correto para o seu script
bindsym --release Shift+Print exec --no-startup-id ~/Projetos/i3-screenshot/screenshot.sh video
```

Com esta configuração, você pode facilmente criar um atalho para parar a gravação, se desejar:
```i3config
# Parar gravação de vídeo (opcional)
bindsym --release Control+Print exec --no-startup-id "pkill -INT ffmpeg"
```