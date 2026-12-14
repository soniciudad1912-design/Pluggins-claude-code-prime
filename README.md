# Pluggins-claude-code-prime
repositoruas clave para proyectos

## OmniRoute

Este repo incluye [OmniRoute](https://github.com/cheaper-inference/OmniRoute) (router de IA self-hosted, MIT) como dependencia.

Requisitos: Node `22.22.2+` (o 24–26). Ver `.nvmrc`.

```bash
npm install          # instala omniroute
npm start            # levanta el servidor + dashboard en http://localhost:20128
npx omniroute --help # todos los comandos del CLI
```

1. Abre `http://localhost:20128`, conecta un proveedor y crea una API key en el dashboard.
2. Llama al endpoint compatible con OpenAI usando el modelo `auto`:

```bash
curl http://localhost:20128/v1/chat/completions \
  -H "Authorization: Bearer TU_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"auto","messages":[{"role":"user","content":"hola"}]}'
```

Si olvidas la contraseña del dashboard: `npm run omniroute:reset-password`.
