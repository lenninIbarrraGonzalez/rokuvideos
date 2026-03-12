# roku-test — Tests Automatizados

## Trigger
Invoke this skill when the user says: "corre tests", "prueba la app", "test automatizado", "verifica el flujo", "ejecuta pruebas", "/roku-test"

## Description
Deploy a fresh build, run automated WebDriver tests with screenshots at each key step, and report PASS/FAIL with visual evidence.

## Instructions

You are executing a full automated test workflow for CineRoku. Follow these steps in order:

### Step 1 — Fresh deploy
Call `mcp__roku-dev__roku_deploy` to install a clean build.
- If deploy fails, abort and show error.

### Step 2 — Wait for app to initialize
Call `mcp__roku-dev__roku_log` with `duration=5` to verify the app started without errors.
- Look for: `películas cargadas exitosamente` (success marker from FetchMoviesTask)
- Look for errors: `BRIGHTSCRIPT ERROR`, `status = "error"`

### Step 3 — Run test suite
For each test case below, call `mcp__roku-dev__roku_run_test` with the appropriate sequence, then take a screenshot:

**Test 1: App Launch**
- Verify: app launches, PosterGrid is visible, movies are loaded
- `mcp__roku-dev__roku_screenshot` → describe what's visible

**Test 2: Navigation**
- Send key: DOWN, RIGHT to navigate the grid
- `mcp__roku-dev__roku_screenshot` → verify focus moves correctly
- `mcp__roku-dev__roku_focused_element` → confirm focused element

**Test 3: Detail Panel**
- Send key: OK/SELECT on a movie poster
- `mcp__roku-dev__roku_screenshot` → verify MovieDetailPanel appears
- Check: title, description, rating are visible

**Test 4: Back Navigation**
- Send key: BACK
- `mcp__roku-dev__roku_screenshot` → verify return to grid

**Test 5: Log check during tests**
- `mcp__roku-dev__roku_log` with `duration=5`
- Verify no errors during navigation

### Step 4 — Final log capture
Call `mcp__roku-dev__roku_log` with `duration=3` to capture any final errors.

### Step 5 — Test Report
```
## Test Report — CineRoku
**Date**: [current date]
**Build**: CineRoku v1.0

| Test | Status | Notes |
|------|--------|-------|
| App Launch | ✅ PASS / ❌ FAIL | [screenshot description] |
| Navigation | ✅ PASS / ❌ FAIL | [focused element] |
| Detail Panel | ✅ PASS / ❌ FAIL | [fields visible] |
| Back Navigation | ✅ PASS / ❌ FAIL | |
| No Runtime Errors | ✅ PASS / ❌ FAIL | [errors if any] |

**Overall: ✅ PASS / ❌ FAIL ([N]/5 tests passed)**

### Screenshots
[embed screenshots per step]

### Log Summary
[any warnings or errors found]
```

## Notes
- Roku IP: 192.168.2.5
- CineRoku components: MainScene, MovieGrid (PosterGrid 8 cols), MovieDetailPanel, FetchMoviesTask
- Success log marker: `CineRoku: [N] películas cargadas exitosamente`
