# roku-debug — Debug BrightScript

## Trigger
Invoke this skill when the user says: "debug", "hay un error", "no funciona", "revisa los logs", "qué está fallando", "/roku-debug"

## Description
Capture live Roku logs, analyze BrightScript errors, inspect the SceneGraph node tree, and propose a concrete fix.

## Instructions

You are executing a Roku debug workflow. Follow these steps in order:

### Step 1 — Capture logs
Call `mcp__roku-dev__roku_log` with `duration=15` to get 15 seconds of recent logs.
- Look for these patterns (case-insensitive):
  - `BRIGHTSCRIPT ERROR` — runtime error with file + line number
  - `ERR_` — specific error codes (ERR_MEMBER_NOT_FOUND, ERR_USE_OF_UNINIT_VAR, etc.)
  - `ERROR` — general errors
  - `WARN` — warnings that may indicate issues
  - `nil object` / `invalid` — null reference issues

### Step 2 — Categorize errors
For each error found, identify:
- **File**: which `.brs` file
- **Line**: line number if available
- **Type**: runtime error / nil reference / network / etc.
- **Likely cause**: based on the error message

### Step 3 — UI inspection (if error seems UI-related)
If errors involve nodes, components, or UI rendering:
- Call `mcp__roku-dev__roku_sg_nodes` to inspect the SceneGraph node tree
- Call `mcp__roku-dev__roku_focused_element` to check what has focus
- Note any unexpected node states

### Step 4 — Screenshot
Call `mcp__roku-dev__roku_screenshot` to capture current screen state.
- Describe what's visible (blank screen, frozen UI, error dialog, etc.)

### Step 5 — Propose fix
For each error, read the relevant source file from the project and propose a specific code fix:
- Project source: `/home/satanas/Documentos/rokuvideos/CineRoku/`
- Show the current problematic code (with line numbers)
- Show the corrected code
- Explain why this fixes the issue

### Step 6 — Report
```
## Debug Report — CineRoku
### Errores encontrados: [N]
| # | Archivo | Línea | Tipo | Descripción |
|---|---------|-------|------|-------------|
| 1 | ... | ... | ... | ... |

### Screenshot actual
[imagen]

### Fix propuesto
[código corregido por error]
```

## Common BrightScript Error Patterns
- `ERR_MEMBER_NOT_FOUND` → accessing field on invalid/uninitialized node
- `ERR_USE_OF_UNINIT_VAR` → variable used before assignment
- `ERR_SYNTAX` → syntax error in .brs file
- `roUrlTransfer` errors → network/certificate issues
- `ContentNode` field errors → wrong field type or missing field

## Notes
- Roku IP: 192.168.2.5
- CineRoku uses: Task nodes (FetchMoviesTask), ContentNode, PosterGrid, ObserveField
