#!/bin/bash
# ----------------------------------------------------------------------------
# Script: screenshot.sh
# Autor: Lucas Bastos Barboza (sftcrl)
# Versão: 2.0
# Data: 14-08-2025
#
# Descrição:
#   Captura uma área selecionável da tela como imagem ou vídeo.
#   - Imagem: copia para a área de transferência e notifica.
#   - Vídeo: salva em ~/Videos e notifica o início/fim.
#
# Uso:
#   ./screenshot.sh [modo]
#
# Modos:
#   screenshot (padrão): Captura uma imagem.
#   video: Grava um vídeo.
#
# Dependências:
#   - Para 'screenshot': maim, slop, copyq, libnotify-bin
#   - Para 'video': ffmpeg, slop, libnotify-bin
# ----------------------------------------------------------------------------

# -- Configuração e Modo --
MODE=${1:-screenshot} # Padrão é 'screenshot' 

# -- Verificação de Dependências --
if [ "$MODE" == "screenshot" ]; then
    DEPS=("maim" "slop" "copyq" "notify-send")
elif [ "$MODE" == "video" ]; then
    DEPS=("ffmpeg" "slop" "notify-send")
else
    echo "Erro: Modo '$MODE' inválido. Use 'screenshot' ou 'video'."
    exit 1
fi

for dep in "${DEPS[@]}"; do
  if ! command -v "$dep" &> /dev/null; then
    echo "Erro: A dependência '$dep' não está instalada para o modo '$MODE'. Por favor, instale-a."
    exit 1
  fi
done

# -- Lógica Principal --

# Passo 1: Capturar a geometria da seleção usando slop.
# Usamos -f com especificadores para obter as coordenadas e dimensões.
# Isso é mais robusto do que parsear a string de geometria.
read -r X Y W H < <(slop -b 1 -c 0.3,0.4,0.6,0.4 -l -f "%x %y %w %h")

# Passo 2: Verificar se a seleção foi cancelada (W ou H estarão vazios).
if [ -z "$W" ] || [ -z "$H" ]; then
    notify-send "Operação Cancelada" "Nenhuma área foi selecionada." -i "dialog-error"
    exit 1
fi

# Passo 3: Executar a ação com base no modo.
if [ "$MODE" == "screenshot" ]; then
    # --- MODO SCREENSHOT ---
    GEOMETRY="${W}x${H}+${X}+${Y}"
    maim -g "$GEOMETRY" | copyq copy image/png -

    if [ $? -eq 0 ]; then
        notify-send "Screenshot Copiado" "A imagem foi copiada para a área de transferência." -i "camera-photo"
    else
        notify-send "Erro na Captura" "Ocorreu uma falha ao capturar ou copiar a imagem." -i "dialog-error"
    fi
else
    # --- MODO VÍDEO ---
    VIDEO_DIR="$HOME/Videos"
    mkdir -p "$VIDEO_DIR"
    VIDEO_FILE="$VIDEO_DIR/rec_$(date +%Y-%m-%d_%H-%M-%S).mp4"

    # Notificar o início da gravação com instruções para parar.
    notify-send "Gravação de Vídeo Iniciada" \
        "Gravando a área selecionada.\nPara parar, execute no terminal: <b>pkill -INT ffmpeg</b>\nO vídeo será salvo em: $VIDEO_FILE" \
        -i "media-record" -t 7000 # Aumenta o tempo do popup

    # Iniciar a gravação com ffmpeg.
    # -preset ultrafast usa menos CPU, evitando lentidão.
    # Redirecionamos a saída para /dev/null para não poluir o terminal.
    ffmpeg -f x11grab -video_size "${W}x${H}" -framerate 30 -i ":0.0+${X},${Y}" \
           -c:v libx264 -preset ultrafast -y "$VIDEO_FILE" > /dev/null 2>&1
    
    EXIT_CODE=$?

    # Notificar o fim da gravação.
    # ffmpeg sai com código 255 quando interrompido por SIGINT (pkill -INT).
    if [ $EXIT_CODE -eq 0 ] || [ $EXIT_CODE -eq 255 ]; then
        notify-send "Gravação Concluída" "Vídeo salvo em: <b>$VIDEO_FILE</b>" -i "video-x-generic"
    else
        notify-send "Erro na Gravação" "Ocorreu uma falha ao gravar o vídeo (código: $EXIT_CODE)." -i "dialog-error"
    fi
fi

exit 0