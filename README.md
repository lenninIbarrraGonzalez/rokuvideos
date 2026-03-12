<div align="center">

![CineRoku Demo](cinepoku-demo.gif)

# CineRoku

[![Version](https://img.shields.io/badge/version-1.0.00007-blue.svg)](manifest)
[![BrightScript](https://img.shields.io/badge/BrightScript-SceneGraph-purple.svg)](https://developer.roku.com/docs/references/brightscript/language/brightscript-language-reference.md)
[![Resolution](https://img.shields.io/badge/resolution-FHD%201080p-green.svg)](manifest)
[![TMDB](https://img.shields.io/badge/API-TMDB-01b4e4.svg)](https://www.themoviedb.org/documentation/api)
[![License](https://img.shields.io/badge/license-MIT-lightgrey.svg)](LICENSE)

Canal Roku para explorar películas populares usando la API de TMDB. Navega entre categorías, busca títulos, consulta detalles y reproduce trailers directamente en tu televisor.

</div>

---

## Características

- **Grid FHD 8 columnas** — PosterGrid fluida a 1920×1080 con pósters en alta resolución
- **Categorías** — Popular, Top Rated, Now Playing y Upcoming
- **Búsqueda** — Búsqueda de títulos en tiempo real contra TMDB
- **Panel de detalle lateral** — Póster, título, descripción, rating y año sin salir de la grid
- **Video player** — Reproducción de trailers con controles nativos Roku
- **Deep linking** — Soporte completo para deep link (requerido para Channel Store)
- **Paginación** — Carga automática de más resultados al llegar al final de la lista
- **Manejo de errores** — Estados de carga, error y reintento en todos los flujos async

---

## Stack / Tecnologías

| Componente | Tecnología |
|---|---|
| Lenguaje | BrightScript + SceneGraph XML |
| API de contenido | [TMDB API v3](https://developers.themoviedb.org/3) |
| Tests unitarios | [Rooibos](https://github.com/rokucommunity/rooibos) |
| Linting / tooling | [BrighterScript](https://github.com/rokucommunity/brighterscript) |
| Deploy / debug | [roku-mcp](https://github.com/anthropics/roku-mcp) + Claude Code skills |

---

## Prerrequisitos

- Dispositivo Roku con **developer mode habilitado** (Settings → System → Advanced → Developer Mode)
- Cuenta y API key gratuita en [TMDB](https://www.themoviedb.org/settings/api)
- Node.js ≥ 18 (para las herramientas de desarrollo)
- [Claude Code](https://claude.ai/code) con el MCP server `roku-dev` configurado (opcional, para skills `/roku-*`)

---

## Setup

```bash
# 1. Clonar el repositorio
git clone https://github.com/tu-usuario/rokuvideos.git
cd rokuvideos

# 2. Copiar los archivos de configuración de ejemplo
cp CineRoku/config/settings.example.json CineRoku/config/settings.json

# 3. Agregar tu API key de TMDB
#    Edita settings.json y reemplaza TMDB_API_KEY con tu clave real

# 4. Configurar la IP del dispositivo Roku
#    Edita settings.json → ROKU_DEV_TARGET con la IP de tu Roku

# 5. Deploy
#    Con Claude Code skill:
/roku-deploy

#    O manualmente via ECP:
curl -u rokudev:<password> --digest \
  -F "mysubmit=Install" \
  -F "archive=@CineRoku.zip" \
  http://<roku-ip>/plugin_install
```

---

## Estructura del Proyecto

```
rokuvideos/
├── CineRoku/
│   ├── manifest                        # Metadatos del canal (título, versión, resolución)
│   ├── source/
│   │   └── main.brs                    # Entry point: CreateScene("MainScene")
│   ├── components/
│   │   ├── MainScene.xml/.brs          # Escena raíz — orquesta Task + Grid + Detail
│   │   ├── MovieGrid.xml/.brs          # PosterGrid 8 cols FHD + categorías + búsqueda
│   │   ├── MovieDetailPanel.xml/.brs   # Panel lateral con info completa de la película
│   │   ├── FetchMoviesTask.xml/.brs    # Task async → TMDB API → ContentNode
│   │   ├── VideoPlayerScene.xml/.brs   # Reproductor con controles nativos
│   │   └── SearchTask.xml/.brs         # Task async para búsqueda de títulos
│   ├── images/
│   │   └── splash_hd.png               # Splash screen FHD
│   └── tests/
│       ├── MainSceneTest.brs
│       ├── MovieGridTest.brs
│       └── FetchMoviesTaskTest.brs
├── config/
│   ├── settings.json                   # Credenciales y configuración (no commitear)
│   └── settings.example.json           # Plantilla de configuración
├── cinepoku-demo.gif                   # Demo animado
└── README.md
```

---

## Componentes Clave

| Componente | Archivo | Propósito |
|---|---|---|
| `MainScene` | `components/MainScene.xml/.brs` | Escena raíz. Inicializa la Task, escucha eventos de la Grid y orquesta la navegación entre vistas |
| `MovieGrid` | `components/MovieGrid.xml/.brs` | PosterGrid FHD de 8 columnas. Maneja categorías, paginación y emite `selectedMovie` al seleccionar |
| `MovieDetailPanel` | `components/MovieDetailPanel.xml/.brs` | Panel lateral superpuesto que muestra póster grande, título, descripción, rating y año |
| `FetchMoviesTask` | `components/FetchMoviesTask.xml/.brs` | Task asíncrona. Llama a TMDB, construye el ContentNode y expone `movieData` + `status` |
| `SearchTask` | `components/SearchTask.xml/.brs` | Task asíncrona para búsqueda. Recibe `query`, retorna resultados via `searchResults` |
| `VideoPlayerScene` | `components/VideoPlayerScene.xml/.brs` | Reproductor de video con Video node nativo, manejo de errores y regreso al grid |

---

## Tests

Los tests unitarios usan [Rooibos](https://github.com/rokucommunity/rooibos).

```bash
# Ejecutar suite completa (deploy + run + reporte)
/roku-unit-test

# Ver resultados en los logs
# Los tests se ejecutan como parte del canal en modo dev y reportan en el telnet log
```

Los tests cubren:
- Parseo de respuesta TMDB y construcción de ContentNode
- Lógica de paginación
- Manejo de errores HTTP (4xx, 5xx, timeout)
- Navegación entre grid y panel de detalle

---

## Deploy

```bash
# Deploy completo con screenshot y verificación de logs
/roku-deploy

# Debug: captura logs, analiza errores y propone fix
/roku-debug

# Pre-certificación: checklist completo para Channel Store
/roku-certify
```

Los skills `/roku-*` requieren Claude Code con el MCP server `roku-dev` configurado en `~/.claude/settings.json`.

---

## Arquitectura

### Patrón Task Asíncrona

Todas las llamadas de red se ejecutan en Tasks separadas para no bloquear el UI thread:

```brightscript
' En init() — siempre registrar functionName
sub init()
    m.top.functionName = "FetchMovies"
end sub

' Trabajo async
sub FetchMovies()
    m.top.status = "loading"
    ' ... llamada HTTP a TMDB ...
    m.top.movieData = rootContent  ' ContentNode con resultados
    m.top.status = "done"          ' o "error"
end sub
```

### ContentNode para Listas

```brightscript
rootContent = CreateObject("roSGNode", "ContentNode")
item = CreateObject("roSGNode", "ContentNode")
item.title = movie.title
item.HDPosterUrl = "https://image.tmdb.org/t/p/w342" + movie.poster_path
item.description = movie.overview
item.starRating = movie.vote_average * 10  ' escala 0-100
rootContent.AppendChild(item)
m.top.movieData = rootContent
```

### ObserveField

```brightscript
m.fetchTask = CreateObject("roSGNode", "FetchMoviesTask")
m.fetchTask.observeField("status", "onTaskStatus")
m.fetchTask.observeField("movieData", "onMovieDataReady")
m.fetchTask.control = "RUN"
```

### HTTP con Certificados

```brightscript
http = CreateObject("roUrlTransfer")
http.SetUrl(url)
http.SetCertificatesFile("common:/certs/ca-bundle.crt")
http.EnableHostVerification(true)
http.EnablePeerVerification(true)
response = http.GetToString()
```

---

## Notas de Certificación

| Requisito | Estado |
|---|---|
| Resolución FHD (1920×1080) | `ui_resolutions=FHD` en manifest |
| DRM | No aplica (contenido TMDB/demo) |
| Anuncios (RAF) | No incluidos |
| Deep link | Soportado — `roInput` observado en MainScene |
| Botón Back desde pantalla raíz | Sale del canal correctamente |
| Splash screen | `splash_hd.png` 1920×1080 incluido |

---

## License

MIT © 2026 — Ver [LICENSE](LICENSE) para detalles.

---

<div align="center">
  Built with BrightScript + SceneGraph &nbsp;·&nbsp; Powered by <a href="https://www.themoviedb.org/">TMDB</a>
</div>
