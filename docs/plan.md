# CineRoku — Development Plan

## Overview

CineRoku is a Roku channel that displays popular movies from TMDB, allows browsing by category, searching, and playing video content. Built with BrightScript/SceneGraph for FHD resolution.

---

## Stage 0 — Git Init & Baseline

**Objective:** Establish version control and document the development plan.

**Tasks:**
- Initialize git repository
- Create `.gitignore` (excludes zips, out/, .env, logs, secret config)
- Create `docs/plan.md` (this file)
- Commit existing prototype (manifest, source/, components/)

**Verification:**
- `git log` shows initial commit
- `.gitignore` excludes sensitive files
- All prototype files tracked

---

## Stage 1 — Assets & API Key

**Objective:** Add placeholder images and externalize the TMDB API key from source code.

**Tasks:**
- Generate `images/splash_hd.png` (1920x1080, black, "CineRoku" text)
- Generate `images/loading_poster.png` (170x255, dark gray placeholder)
- Generate `images/focus_hd.png` (200x290, transparent with white border)
- Create `components/config/app.brs` with `GetApiKey()` function (git-ignored)
- Create `components/config/app.brs.example` as template (tracked in git)
- Update `MainScene.brs` to call `GetApiKey()` instead of hardcoded string
- Update `MainScene.xml` to import config script
- Update `MovieGrid.xml` to reference focus bitmap images

**Verification:**
- Images exist and manifest splash references work
- API key no longer hardcoded in tracked files
- `app.brs` not committed to git
- `app.brs.example` committed as reference

---

## Stage 2 — VideoPlayer Component

**Objective:** Add a full-screen video player that launches from the detail panel.

**Tasks:**
- Create `VideoPlayerScreen.xml` with Video node, HUD overlay, buffering indicator
- Create `VideoPlayerScreen.brs` with play/pause/seek/back key handling
- Add `playRequested` field to `MovieDetailPanel` interface
- Update `MovieDetailPanel.brs` `onKeyEvent` to emit `playRequested` on OK
- Add "Ver Película" button to `MovieDetailPanel.xml`
- Add `VideoPlayerScreen` to `MainScene.xml`
- Wire `playRequested` → show player and `closePlayer` → hide player in `MainScene.brs`

**Verification:**
- Pressing OK on detail panel starts video playback
- BACK key from player returns to detail panel
- Play/pause toggle works with OK key
- Fast forward / rewind ±30s works
- Buffering indicator shows during load

---

## Stage 3 — Categories

**Objective:** Replace single "popular" list with tabbed category navigation.

**Tasks:**
- Create `CategoryBar.xml` with 4 tabs: Popular, Mejor Valoradas, Estrenos, Próximos
- Create `CategoryBar.brs` with left/right navigation and active tab highlight
- Create `FetchCategoryTask.xml` with category + page + append fields
- Create `FetchCategoryTask.brs` mapping categories to TMDB endpoints
- Rewrite `MainScene.xml` to include CategoryBar above MovieGrid
- Rewrite `MainScene.brs` to use `FetchCategoryTask` and handle category changes

**TMDB Endpoint Mapping:**
- `popular` → `/movie/popular`
- `top_rated` → `/movie/top_rated`
- `now_playing` → `/movie/now_playing`
- `upcoming` → `/movie/upcoming`

**Verification:**
- Four category tabs visible at top of screen
- Left/right navigation switches tabs
- Grid reloads with correct movies per category
- Focus moves from category bar down to grid with DOWN key

---

## Stage 4 — Search

**Objective:** Add full-text movie search using TMDB search API.

**Tasks:**
- Create `SearchTask.xml` and `SearchTask.brs` for TMDB `/search/movie` endpoint
- Create `SearchScreen.xml` with Roku Keyboard widget and PosterGrid for results
- Create `SearchScreen.brs` with debounce timer (500ms) to avoid excessive API calls
- Add `SearchScreen` to `MainScene.xml`
- Wire search key → show search screen in `MainScene.brs`
- Handle movie selection from search results → show detail panel

**Verification:**
- Search key opens search screen
- Typing triggers search after 500ms debounce
- Results appear in grid
- Selecting result opens detail panel
- BACK returns to main grid

---

## Stage 5 — Pagination

**Objective:** Add infinite scroll / load-more for movie grids.

**Tasks:**
- Add `append` field to `FetchCategoryTask.xml`
- Add `loadMore` field to `MovieGrid.xml` interface
- Update `MovieGrid.brs` to emit `loadMore` when near last 4 items
- `MainScene.brs` already handles `loadMore` event (increments page, appends results)

**Verification:**
- Scrolling to end of grid triggers additional page load
- New items appended without resetting scroll position
- Page counter increments correctly
- Loading indicator shows during page fetch

---

## Stage 6 — Deep Link

**Objective:** Add deep link support required for Roku Channel Store certification.

**Tasks:**
- Rewrite `source/main.brs` to accept `args` parameter with `contentId` and `mediaType`
- Add `deepLinkContentId` and `deepLinkMediaType` fields to `MainScene` interface
- Add `onDeepLink` handler in `MainScene.brs`
- Add `supports_input_launch=1` to manifest

**Deep Link Flow:**
```
Launch with args.contentId → scene.deepLinkContentId set → onDeepLink() called → navigate to content
```

**Verification:**
- App launches normally without deep link args
- Deep link parameters logged when present
- `supports_input_launch=1` in manifest
- `main.brs` accepts `args as object` parameter

---

## Stage 7 — Polish & Release

**Objective:** Add error handling, retry logic, and prepare for certification.

**Tasks:**
- Create `ErrorDialog.xml` with semi-transparent overlay, error message, Retry/Cancel buttons
- Create `ErrorDialog.brs` with button focus and key handling
- Add retry logic (3 attempts) to `FetchCategoryTask.brs`
- Wire `ErrorDialog` into `MainScene.xml` and `MainScene.brs`
- Show error dialog on fetch failure, allow retry
- Update `manifest` build_version to `00007`
- Tag release as `v1.0.0`

**Certification Checklist:**
- `ui_resolutions=FHD` in manifest ✓
- `supports_input_launch=1` for deep link ✓
- No DRM (TMDB/demo content) ✓
- No RAF (no ads) ✓
- BACK button exits from root screen ✓
- Splash screen image present ✓
- Error handling with user-facing messages ✓
- HTTP uses `common:/certs/ca-bundle.crt` ✓

**Verification:**
- Network error shows ErrorDialog
- Retry button re-fetches current category
- v1.0.0 tag created
- All 8 stages committed

---

## Component Architecture

```
MainScene (Scene)
├── CategoryBar (Group) — tab navigation
├── MovieGrid (Group) — PosterGrid wrapper
├── MovieDetailPanel (Group) — slide-in detail
├── VideoPlayerScreen (Group) — full-screen player
├── SearchScreen (Group) — keyboard + results
└── ErrorDialog (Group) — error overlay
```

## Task Architecture

```
FetchCategoryTask (Task) — category + page fetch from TMDB
FetchMoviesTask (Task)   — legacy popular movies fetch
SearchTask (Task)        — search query fetch from TMDB
```
