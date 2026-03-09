#!/usr/bin/env bash
set -euo pipefail

SRC="/Users/jota/openclaw/scripts/posture-reminder.sh"
TARGET_DIR="$HOME/.openclaw/scripts"
TARGET="$TARGET_DIR/posture-reminder.sh"

if [ ! -f "$SRC" ]; then
  echo "Origen no encontrado: $SRC" >&2
  exit 1
fi

mkdir -p "$TARGET_DIR"
mv -f "$SRC" "$TARGET"
chmod +x "$TARGET"

# Detect openclaw binary and replace invocations inside the script if found
OPENCLAW_BIN="$(which openclaw 2>/dev/null || true)"
if [ -n "$OPENCLAW_BIN" ]; then
  # Try safe in-place replacement (works on macOS and Linux)
  if sed --version >/dev/null 2>&1; then
    # GNU sed
    sed -i.bak "s|/usr/local/bin/openclaw|$OPENCLAW_BIN|g" "$TARGET" || true
    sed -i.bak "s|\bopenclaw\b|$OPENCLAW_BIN|g" "$TARGET" || true
    rm -f "$TARGET.bak"
  else
    # BSD/macOS sed
    sed -i.bak "s|/usr/local/bin/openclaw|$OPENCLAW_BIN|g" "$TARGET" || true
    sed -i.bak "s|\bopenclaw\b|$OPENCLAW_BIN|g" "$TARGET" || true
    rm -f "$TARGET.bak"
  fi
fi

# Install crontab entry if missing
CRON_LINE="0 * * * * $TARGET >> /tmp/posture-reminder.log 2>&1"
if crontab -l 2>/dev/null | grep -F "$TARGET" >/dev/null 2>&1; then
  echo "Crontab ya contiene el script: $TARGET"
else
  (crontab -l 2>/dev/null; echo "$CRON_LINE") | crontab -
  echo "Crontab instalado: $CRON_LINE"
fi

echo "Instalación completada: $TARGET"
