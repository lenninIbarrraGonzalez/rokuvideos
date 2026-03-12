# roku-deploy — Deploy & Verify

## Trigger
Invoke this skill when the user says: "despliega", "sideload", "instala en roku", "deploy", "/roku-deploy"

## Description
Deploy the current Roku project to the device via MCP, capture a screenshot, and verify startup logs for crashes.

## Instructions

You are executing a complete Roku deploy-and-verify workflow. Follow these steps in order:

### Step 1 — Sync project root
Check the current working directory. If the project root differs from what's configured in `~/.claude/settings.json` under `mcpServers.roku-dev.env.ROKU_PROJECT_ROOT`, note it for the user. The deploy will use whatever is currently configured.

### Step 2 — Deploy
Call `mcp__roku-dev__roku_deploy` with no required arguments (uses configured ROKU_PROJECT_ROOT).
- If it fails, show the error and stop.
- If it succeeds, confirm: "✅ Deploy exitoso"

### Step 3 — Screenshot
Call `mcp__roku-dev__roku_screenshot` immediately after deploy to capture the initial app state.
- Show the screenshot to the user.
- Describe what's visible on screen.

### Step 4 — Verify startup logs
Call `mcp__roku-dev__roku_log` with `duration=8` to capture 8 seconds of startup logs.
- Scan for: `BRIGHTSCRIPT ERROR`, `ERR_`, `ERROR`, `CRASH`, `nil object`
- If errors found: show them highlighted, suggest likely cause
- If clean: confirm "✅ Sin errores al arranque"

### Step 5 — Report
Output a summary:
```
## Deploy Report — CineRoku
- **Status**: ✅ Exitoso / ❌ Falló
- **Screenshot**: [imagen]
- **Startup logs**: limpio / [N errores encontrados]
- **Próximos pasos**: [sugerencia si hay errores]
```

## Notes
- Roku IP: 192.168.2.5
- MCP server: roku-dev
- Project: CineRoku at /home/satanas/Documentos/rokuvideos/CineRoku
