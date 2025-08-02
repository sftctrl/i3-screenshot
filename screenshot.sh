#!/bin/bash
# -----------------------------------------------------------------------------
# Script: screenshot.sh
# Autor: Lucas Bastos Barboza (sftcrl
# Versão: 1.0
# Data: 02-08-2025
#
# Descrição:
#   Este script captura uma área selecionável da tela, copia a imagem para a
#   área de transferência e envia uma notificação de sucesso.
#
# Dependências:
#   - maim: para a captura de tela.
#   - xclip: para interagir com a área de transferência.
#   - libnotify: para enviar notificações (via notify-send).
#
# Uso:
#   ./screenshot.sh
# -----------------------------------------------------------------------------

# -- Verificação de Dependências --
# Garante que todas as ferramentas necessárias estão instaladas.
DEPS=("maim" "xclip" "notify-send")
for dep in "${DEPS[@]}"; do
  if ! command -v "$dep" &> /dev/null; then
    echo "Erro: A dependência '$dep' não está instalada. Por favor, instale-a."
    exit 1
  fi
done

# -- Lógica Principal --
# 1. `maim -s`: Inicia o modo de seleção (-s). O cursor vira uma cruz.
#    O `maim` envia os dados da imagem (PNG) diretamente para a saída padrão (stdout).
#
# 2. `|`: O "pipe". Pega a saída do comando anterior...
#
# 3. `xclip -selection clipboard -t image/png`: ...e a envia para o xclip.
#    - `-selection clipboard`: Especifica que queremos usar a área de transferência principal.
#    - `-t image/png`: Informa à área de transferência que os dados recebidos
#      são do tipo "imagem PNG", e não texto. Este é o passo crucial.

if maim -s | xclip -selection clipboard -t image/png; then
  # Se o comando for bem-sucedido, envia uma notificação.
  notify-send "Screenshot Copiado" "A área selecionada foi copiada para a área de transferência." -i "camera-photo"
else
  # Se o usuário cancelar a seleção (pressionando Esc), notifica o cancelamento.
  notify-send "Screenshot Cancelado" "A captura de tela foi cancelada." -i "dialog-error"
fi

exit 0
