# roku-certify — Pre-Certificación Roku

## Trigger
Invoke this skill when the user says: "certifica", "pre-cert", "verifica requisitos", "listo para publicar", "certificación", "/roku-certify"

## Description
Run all Roku Channel Store certification checks and generate a Markdown compliance report with ✅/❌ per item.

## Instructions

You are executing a pre-certification checklist for CineRoku. Run all checks and generate a full compliance report.

### Check 1 — Resolution (Required)
Call `mcp__roku-dev__roku_check_resolution` for HD (1280x720) and FHD (1920x1080).
- ✅ PASS: app renders correctly at both resolutions
- ❌ FAIL: UI elements cut off, overlapping, or missing

### Check 2 — Screenshot at FHD
Call `mcp__roku-dev__roku_screenshot` to document current UI state.

### Check 3 — Accessibility
Call `mcp__roku-dev__roku_check_accessibility` to verify:
- Audio Description Guide support
- Closed captions / subtitles support
- ✅ PASS: accessibility features present or explicitly N/A for this content type
- ❌ FAIL: missing required accessibility features

### Check 4 — Deep Link
Call `mcp__roku-dev__roku_deep_link` with a test `contentId` and `mediaType`.
- Use: `contentId="tt0111161"` (example), `mediaType="movie"`
- ✅ PASS: app launches directly to correct content
- ❌ FAIL: app ignores deep link or crashes

### Check 5 — Media Player (if applicable)
Call `mcp__roku-dev__roku_media_player` to verify playback state.
- Check: buffering behavior, transport controls visible
- ✅ PASS: playback works with standard controls
- ❌ FAIL: playback fails or controls missing

### Check 6 — DRM Check
Call `mcp__roku-dev__roku_check_drm` if the app has protected content.
- For CineRoku (TMDB/demo content): likely N/A
- ✅ PASS / N/A: no protected content or DRM properly configured
- ❌ FAIL: DRM misconfigured

### Check 7 — RAF (Roku Advertising Framework)
Call `mcp__roku-dev__roku_check_raf` if the app has ads.
- For CineRoku: likely N/A
- ✅ PASS / N/A

### Check 8 — SceneGraph Node Inspection
Call `mcp__roku-dev__roku_sg_nodes` to verify:
- No leaked/orphaned nodes
- Proper component hierarchy
- ✅ PASS: clean node tree

### Check 9 — Runtime Log Check
Call `mcp__roku-dev__roku_log` with `duration=10`.
- Scan for any errors during normal operation
- ✅ PASS: no runtime errors in logs
- ❌ FAIL: errors present

### Final Report

Generate this Markdown report:

```markdown
# Pre-Certificación Report — CineRoku
**Fecha**: [date]
**Versión**: 1.0.00001
**Dispositivo**: Roku @ 192.168.2.5

## Checklist de Certificación

| # | Requisito | Estado | Notas |
|---|-----------|--------|-------|
| 1 | Resolución HD (1280x720) | ✅/❌ | |
| 2 | Resolución FHD (1920x1080) | ✅/❌ | |
| 3 | Accesibilidad (Audio Guide) | ✅/❌/N/A | |
| 4 | Subtítulos / Closed Captions | ✅/❌/N/A | |
| 5 | Deep Link funcional | ✅/❌ | contentId=... |
| 6 | Media Player / Playback | ✅/❌/N/A | |
| 7 | DRM | ✅/❌/N/A | |
| 8 | RAF (Anuncios) | ✅/❌/N/A | |
| 9 | SceneGraph limpio | ✅/❌ | |
| 10 | Sin errores en runtime | ✅/❌ | |

## Resultado: ✅ LISTO / ❌ REQUIERE CAMBIOS

## Issues encontrados
[lista de items ❌ con descripción del problema y fix recomendado]

## Screenshot
[imagen del estado actual]
```

## Roku Certification Key Requirements
- Must support HD resolution minimum
- Deep linking required for all content apps
- No crashes during normal navigation
- Accessible focus management
- Proper back-button behavior (exits app from root screen)

## Notes
- Roku IP: 192.168.2.5
- CineRoku manifest: `ui_resolutions=FHD`, no DRM, no ads (TMDB content)
