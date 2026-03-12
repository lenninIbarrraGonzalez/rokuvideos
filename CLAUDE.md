# CineRoku — Contexto de Proyecto

## Dispositivo Roku

- **Credenciales dev**: usuario `rokudev`, password en settings.json
- **MCP Server**: `roku-dev` (node /home/roku-mcp/dist/index.js)

## Estructura del Proyecto

```
CineRoku/
├── manifest                    # title=CineRoku, ui_resolutions=FHD
├── source/
│   └── main.brs               # Entry point: CreateScene("MainScene")
├── components/
│   ├── MainScene.xml/.brs     # Root scene, orquesta Task + Grid + Detail
│   ├── MovieGrid.xml/.brs     # PosterGrid 8 cols, emite selectedMovie
│   ├── MovieDetailPanel.xml/.brs # Panel lateral con poster, título, desc, rating
│   └── FetchMoviesTask.xml/.brs  # Task async → TMDB API → ContentNode
└── images/
    └── splash_hd.png
```

## Patrones BrightScript Usados

### Task Async (patrón FetchMoviesTask)

```brightscript
sub init()
    m.top.functionName = "FetchMovies"  ' siempre en init()
end sub

sub FetchMovies()
    m.top.status = "loading"
    ' ... trabajo async ...
    m.top.status = "done"  ' o "error"
end sub
```

### ContentNode para listas

```brightscript
rootContent = CreateObject("roSGNode", "ContentNode")
item = CreateObject("roSGNode", "ContentNode")
item.title = movie.title
item.HDPosterUrl = "https://..."
rootContent.AppendChild(item)
m.top.movieData = rootContent
```

### ObserveField

```brightscript
m.myTask.observeField("status", "onTaskStatus")
m.myTask.observeField("movieData", "onMovieDataReady")
m.myTask.control = "RUN"
```

### HTTP con certificados

```brightscript
http = CreateObject("roUrlTransfer")
http.SetUrl(url)
http.SetCertificatesFile("common:/certs/ca-bundle.crt")
http.EnableHostVerification(true)
http.EnablePeerVerification(true)
response = http.GetToString()
```

### PosterGrid FHD estándar

```xml
<PosterGrid
    translation="[30, 40]"
    basePosterSize="[170, 255]"
    numColumns="8"
    itemSpacing="[15, 20]"
    posterDisplayMode="scaleToFill" />
```

## API

- **TMDB**: `https://api.themoviedb.org/3/movie/popular?api_key=KEY&language=es-MX`
- **Posters**: `https://image.tmdb.org/t/p/w342{poster_path}`
- **starRating**: `vote_average * 10` (escala 0-100)

## Skills Disponibles

| Comando          | Descripción                                |
| ---------------- | ------------------------------------------ |
| `/roku-deploy`   | Deploy + screenshot + verify logs          |
| `/roku-debug`    | Captura logs, analiza errores, propone fix |
| `/roku-test`     | Tests automatizados con WebDriver          |
| `/roku-certify`  | Pre-certificación Channel Store            |
| `/roku-scaffold` | Genera componente nuevo (.xml + .brs)      |

## Comandos Rápidos

```bash
# Ver logs en vivo (desde roku-mcp)
# Usar MCP: roku_log duration=15

# Deploy manual (desde roku-mcp)
# Usar MCP: roku_deploy

# Screenshot
# Usar MCP: roku_screenshot
```

## Notas de Certificación

- `ui_resolutions=FHD` en manifest
- Sin DRM (contenido TMDB/demo)
- Sin anuncios (no RAF)
- Deep link requerido para publicar
- Back button debe salir desde pantalla raíz
