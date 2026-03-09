#!/bin/zsh

# Recordatorio de snack de ejercicio cada hora entre 10:00 y 02:00

# Zona horaria local (ajustá si es necesario)
export TZ="America/Buenos_Aires"

# Intentar resolver la ruta de `openclaw` automáticamente; ajustá si es necesario
OPENCLAW_BIN="$(which openclaw 2>/dev/null || echo /usr/local/bin/openclaw)"

current_hour=$(date +%H)

# Rango: 10:00 inclusivo hasta 02:00 del día siguiente exclusivo
if [[ $current_hour -ge 10 || $current_hour -lt 2 ]]; then
  # Enviar mensaje por WhatsApp
  "$OPENCLAW_BIN" message send \
    --target "+5491123965661" \
    --message "Snack de ejercicio"
fi
