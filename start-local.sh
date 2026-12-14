#!/usr/bin/env bash
# Arranca OmniRoute solo en tu máquina (127.0.0.1) y abre Claude Code usándolo.
# Uso:  ./start-local.sh            -> OmniRoute + Claude Code
#       ./start-local.sh --solo     -> solo OmniRoute (para configurar el panel)
# La key de OmniRoute se lee de OMNIROUTE_API_KEY o del archivo .env (no se sube a git).
set -euo pipefail
cd "$(dirname "$0")"

PORT=20128
URL="http://127.0.0.1:$PORT"

[ -f .env ] && set -a && . ./.env && set +a
[ -d node_modules/omniroute ] || npm install

if curl -s -o /dev/null "$URL/"; then
  echo "OmniRoute ya está corriendo en $URL"
else
  echo "Arrancando OmniRoute en $URL ..."
  OMNIROUTE_SERVER_HOST=127.0.0.1 REQUIRE_API_KEY=true \
    nohup npx omniroute > omniroute.log 2>&1 &
  echo $! > .omniroute.pid
  for _ in $(seq 1 60); do
    curl -s -o /dev/null "$URL/" && break
    sleep 1
  done
  curl -s -o /dev/null "$URL/" || { echo "No arrancó. Revisa omniroute.log"; exit 1; }
  echo "Listo. Panel: $URL  (para detenerlo: kill \$(cat .omniroute.pid))"
fi

if [ "${1:-}" = "--solo" ]; then
  exit 0
fi

if [ -z "${OMNIROUTE_API_KEY:-}" ]; then
  echo
  echo "Falta tu key de OmniRoute."
  echo "1) Abre $URL, conecta proveedores y crea una API key."
  echo "2) Crea un archivo .env con:  OMNIROUTE_API_KEY=tu_key"
  echo "3) Vuelve a ejecutar ./start-local.sh"
  exit 1
fi

command -v claude >/dev/null || { echo "Instala Claude Code: npm install -g @anthropic-ai/claude-code"; exit 1; }

export ANTHROPIC_BASE_URL="$URL"
export ANTHROPIC_AUTH_TOKEN="$OMNIROUTE_API_KEY"
exec claude "$@"
