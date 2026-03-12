# roku-unit-test — Unit Tests

## Trigger
Invoke this skill when the user says: "tests unitarios", "unit tests", "run tests", "correr tests", "/roku-unit-test"

## Description
Deploy the CineRoku unit test build to device, capture telnet output, parse Rooibos-format results, and display a suite-by-suite report. Always restores the production manifest afterward.

## Instructions

You are executing the CineRoku unit test workflow. Follow these steps in order.

### Step 1 — Verify test infrastructure

Check that all required files exist:
- `CineRoku/manifest.test`
- `CineRoku/components/TestScene.xml`
- `CineRoku/tests/TestScene.brs`
- `CineRoku/tests/TestRunner.brs`
- `CineRoku/tests/unit/` directory with .brs test files

If any are missing, stop and tell the user which files are absent.

### Step 2 — Backup production manifest

Run:
```bash
cp /home/satanas/Documentos/rokuvideos/CineRoku/manifest \
   /home/satanas/Documentos/rokuvideos/CineRoku/manifest.prod.bak
```

### Step 3 — Activate test manifest

Run:
```bash
cp /home/satanas/Documentos/rokuvideos/CineRoku/manifest.test \
   /home/satanas/Documentos/rokuvideos/CineRoku/manifest
```

Verify the swap:
```bash
grep bs_const /home/satanas/Documentos/rokuvideos/CineRoku/manifest
```
Expected output: `bs_const=IS_TEST_MODE=true`

### Step 4 — Deploy test build

Call `mcp__roku-dev__roku_deploy` with no arguments.
- If deploy fails: **immediately restore manifest** (Step 7) then show the error.
- If deploy succeeds: confirm "✅ Test build deployed"

### Step 5 — Capture telnet output

Call `mcp__roku-dev__roku_log` with `duration=25` to capture the full test run.
The tests run in `TestScene.init()` synchronously, so 25 seconds is sufficient.

### Step 6 — Parse and display results

Scan the log output for lines matching the patterns below.

**Suite lines** (start with `ROOIBOS SUITE:`):
```
ROOIBOS SUITE: FormatFloat Tests
    [PASS] 7.5 with 1 decimal
    [FAIL] some test -- ...
  Passed: 4  Failed: 1
```

**Summary line** (starts with `ROOIBOS RESULTS:`):
```
ROOIBOS RESULTS:
Total: 50  Passed: 50  Failed: 0  Crashed: 0
```

Display the results as a formatted table:

```
## Unit Test Report — CineRoku

| Suite                       | Passed | Failed |
|-----------------------------|--------|--------|
| FormatFloat Tests           |   5    |   0    |
| GetApiKey Tests             |   3    |   0    |
| CategoryBar Tests           |  10    |   0    |
| MovieGrid Tests             |   6    |   0    |
| ErrorDialog Tests           |   6    |   0    |
| FetchCategoryTask Tests     |  13    |   0    |
| SearchTask Tests            |   7    |   0    |
| MainScene Pagination Tests  |   5    |   0    |
| **TOTAL**                   | **55** | **0**  |

✅ All tests passed
```

If there are failures, show the `[FAIL]` lines with their test names.

If the `ROOIBOS RESULTS:` line is not found in the logs:
- Check for `BRIGHTSCRIPT ERROR` — if found, show it
- Suggest running `/roku-debug` for more detail

### Step 7 — Restore production manifest (ALWAYS)

**This step must run even if previous steps failed.**

```bash
cp /home/satanas/Documentos/rokuvideos/CineRoku/manifest.prod.bak \
   /home/satanas/Documentos/rokuvideos/CineRoku/manifest
rm /home/satanas/Documentos/rokuvideos/CineRoku/manifest.prod.bak
```

Verify restore:
```bash
grep bs_const /home/satanas/Documentos/rokuvideos/CineRoku/manifest
```
Expected: `bs_const=IS_TEST_MODE=false`

Confirm: "✅ Manifest de producción restaurado"

### Step 8 — Offer to re-deploy production

Ask the user: "¿Quieres hacer deploy del build de producción ahora? (`/roku-deploy`)"

## Notes
- Roku IP: 192.168.2.7
- Project: CineRoku at /home/satanas/Documentos/rokuvideos/CineRoku
- Tests are pure-logic only (no live HTTP calls)
- Integration tests → use `/roku-test`
- The `#if IS_TEST_MODE` guard compiles away in production — zero runtime impact
