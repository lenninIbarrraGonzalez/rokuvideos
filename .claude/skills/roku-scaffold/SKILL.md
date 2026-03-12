# roku-scaffold — Generar Componentes BrightScript

## Trigger
Invoke this skill when the user says: "crea componente", "genera tarea", "scaffold", "nuevo componente roku", "crea un Task", "crea un Grid", "/roku-scaffold"

## Description
Generate a new Roku SceneGraph component (.xml + .brs) following CineRoku's existing patterns and conventions.

## Instructions

You are a BrightScript/SceneGraph component generator for the CineRoku project. Follow this workflow:

### Step 1 — Determine component type
If not specified in the command, ask the user:
> "¿Qué tipo de componente quieres crear?"
> 1. **Task** — Operación async (red, IO, procesamiento)
> 2. **Grid** — Grid de contenido con PosterGrid
> 3. **DetailPanel** — Panel de detalle para item seleccionado
> 4. **VideoPlayer** — Reproductor de video con controles
> 5. **Dialog** — Diálogo modal (error, confirmación, info)

### Step 2 — Get component name
If not specified, ask:
> "¿Cómo se llamará el componente? (ej: FetchSeriesTask, SeriesGrid, EpisodeDetail)"

### Step 3 — Generate files

Use the patterns from the existing CineRoku components:
- Project root: `/home/satanas/Documentos/rokuvideos/CineRoku/`
- Components dir: `components/`

---

#### Template: Task
**`<ComponentName>.xml`**:
```xml
<?xml version="1.0" encoding="utf-8" ?>
<component name="<ComponentName>" extends="Task">
    <interface>
        <!-- Input fields -->
        <field id="inputParam" type="string" />
        <!-- Output fields -->
        <field id="resultData" type="node" />
        <field id="status" type="string" value="none" />
        <!-- status values: none | loading | done | error -->
    </interface>

    <script type="text/brightscript" uri="pkg:/components/<ComponentName>.brs" />
</component>
```

**`<ComponentName>.brs`**:
```brightscript
sub init()
    m.top.functionName = "<FunctionName>"
end sub

sub <FunctionName>()
    m.top.status = "loading"

    ' Validate inputs
    param = m.top.inputParam
    if param = "" or param = invalid then
        print "<ComponentName>: ERROR - inputParam no configurado"
        m.top.status = "error"
        return
    end if

    ' TODO: implement logic here
    ' Example: HTTP request
    ' http = CreateObject("roUrlTransfer")
    ' http.SetUrl(url)
    ' http.SetCertificatesFile("common:/certs/ca-bundle.crt")
    ' response = http.GetToString()

    ' Build result ContentNode
    rootContent = CreateObject("roSGNode", "ContentNode")

    ' ... populate rootContent ...

    m.top.resultData = rootContent
    m.top.status = "done"

    print "<ComponentName>: completado exitosamente"
end sub
```

---

#### Template: Grid
**`<ComponentName>.xml`**:
```xml
<?xml version="1.0" encoding="utf-8" ?>
<component name="<ComponentName>" extends="Group">
    <interface>
        <field id="content" type="node" onChange="onContentChange" />
        <field id="selectedItem" type="assocarray" />
    </interface>

    <script type="text/brightscript" uri="pkg:/components/<ComponentName>.brs" />

    <children>
        <PosterGrid
            id="posterGrid"
            translation="[30, 40]"
            basePosterSize="[170, 255]"
            numColumns="8"
            itemSpacing="[15, 20]"
            posterDisplayMode="scaleToFill"
            drawFocusFeedback="true"
            focusBitmapUri=""
            focusFootprintBitmapUri="" />
    </children>
</component>
```

**`<ComponentName>.brs`**:
```brightscript
sub init()
    m.posterGrid = m.top.findNode("posterGrid")
    m.posterGrid.observeField("itemSelected", "onItemSelected")
end sub

sub onContentChange()
    m.posterGrid.content = m.top.content
    m.posterGrid.setFocus(true)
end sub

sub onItemSelected()
    selectedIndex = m.posterGrid.itemSelected
    item = m.top.content.getChild(selectedIndex)
    if item <> invalid then
        m.top.selectedItem = {
            title: item.title,
            description: item.description,
            hdPosterUrl: item.hdPosterUrl,
            rating: item.rating
        }
    end if
end sub
```

---

#### Template: DetailPanel
**`<ComponentName>.xml`**:
```xml
<?xml version="1.0" encoding="utf-8" ?>
<component name="<ComponentName>" extends="Group">
    <interface>
        <field id="itemData" type="assocarray" onChange="onItemDataChange" />
    </interface>

    <script type="text/brightscript" uri="pkg:/components/<ComponentName>.brs" />

    <children>
        <Rectangle
            id="background"
            width="600"
            height="1080"
            color="#1A1A1AFF" />
        <Poster
            id="poster"
            translation="[30, 50]"
            width="300"
            height="450"
            scaleRotateCenter="[150, 225]" />
        <Label
            id="titleLabel"
            translation="[30, 520]"
            width="540"
            font="font:LargeBoldSystemFont"
            color="#FFFFFFFF"
            wrap="true" />
        <Label
            id="descriptionLabel"
            translation="[30, 580]"
            width="540"
            color="#CCCCCCFF"
            font="font:SmallSystemFont"
            wrap="true"
            maxLines="6" />
        <Label
            id="ratingLabel"
            translation="[30, 780]"
            color="#FFD700FF"
            font="font:MediumBoldSystemFont" />
    </children>
</component>
```

**`<ComponentName>.brs`**:
```brightscript
sub init()
    m.poster = m.top.findNode("poster")
    m.titleLabel = m.top.findNode("titleLabel")
    m.descriptionLabel = m.top.findNode("descriptionLabel")
    m.ratingLabel = m.top.findNode("ratingLabel")
end sub

sub onItemDataChange()
    item = m.top.itemData
    if item = invalid then return

    if item.hdPosterUrl <> invalid and item.hdPosterUrl <> "" then
        m.poster.uri = item.hdPosterUrl
    end if
    if item.title <> invalid then
        m.titleLabel.text = item.title
    end if
    if item.description <> invalid then
        m.descriptionLabel.text = item.description
    end if
    if item.rating <> invalid then
        m.ratingLabel.text = "⭐ " + item.rating
    end if
end sub
```

---

#### Template: VideoPlayer
**`<ComponentName>.xml`**:
```xml
<?xml version="1.0" encoding="utf-8" ?>
<component name="<ComponentName>" extends="Group">
    <interface>
        <field id="contentItem" type="node" onChange="onContentChange" />
        <field id="playerState" type="string" value="stopped" />
    </interface>

    <script type="text/brightscript" uri="pkg:/components/<ComponentName>.brs" />

    <children>
        <Video
            id="videoPlayer"
            width="1920"
            height="1080"
            translation="[0, 0]" />
    </children>
</component>
```

**`<ComponentName>.brs`**:
```brightscript
sub init()
    m.videoPlayer = m.top.findNode("videoPlayer")
    m.videoPlayer.observeField("state", "onPlayerStateChange")
    m.videoPlayer.observeField("position", "onPositionChange")
end sub

sub onContentChange()
    content = m.top.contentItem
    if content = invalid then return
    m.videoPlayer.content = content
    m.videoPlayer.control = "play"
    m.top.playerState = "playing"
end sub

sub onPlayerStateChange()
    state = m.videoPlayer.state
    m.top.playerState = state
    print "<ComponentName>: player state = " + state
    if state = "error" then
        print "<ComponentName>: ERROR de reproducción"
    end if
end sub

sub onPositionChange()
    ' Handle position updates for progress bar, etc.
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if press then
        if key = "back" then
            m.videoPlayer.control = "stop"
            return true
        end if
    end if
    return false
end function
```

---

#### Template: Dialog
**`<ComponentName>.xml`**:
```xml
<?xml version="1.0" encoding="utf-8" ?>
<component name="<ComponentName>" extends="Group">
    <interface>
        <field id="title" type="string" onChange="onTitleChange" />
        <field id="message" type="string" onChange="onMessageChange" />
        <field id="confirmed" type="boolean" value="false" />
        <field id="dismissed" type="boolean" value="false" />
    </interface>

    <script type="text/brightscript" uri="pkg:/components/<ComponentName>.brs" />

    <children>
        <Rectangle id="overlay" width="1920" height="1080" color="#000000AA" />
        <Rectangle id="dialogBox" translation="[660, 390]" width="600" height="300" color="#222222FF" />
        <Label id="titleLabel" translation="[710, 430]" width="500" font="font:LargeBoldSystemFont" color="#FFFFFFFF" horizAlign="center" />
        <Label id="messageLabel" translation="[710, 500]" width="500" color="#CCCCCCFF" font="font:MediumSystemFont" horizAlign="center" wrap="true" />
        <Label id="confirmLabel" translation="[710, 620]" text="OK" color="#00AAFFFF" font="font:MediumBoldSystemFont" horizAlign="center" />
    </children>
</component>
```

**`<ComponentName>.brs`**:
```brightscript
sub init()
    m.titleLabel = m.top.findNode("titleLabel")
    m.messageLabel = m.top.findNode("messageLabel")
end sub

sub onTitleChange()
    m.titleLabel.text = m.top.title
end sub

sub onMessageChange()
    m.messageLabel.text = m.top.message
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if press then
        if key = "OK" or key = "select" then
            m.top.confirmed = true
            return true
        end if
        if key = "back" then
            m.top.dismissed = true
            return true
        end if
    end if
    return false
end function
```

---

### Step 4 — Create the files
Write the generated `.xml` and `.brs` files to:
- `/home/satanas/Documentos/rokuvideos/CineRoku/components/<ComponentName>.xml`
- `/home/satanas/Documentos/rokuvideos/CineRoku/components/<ComponentName>.brs`

Replace all template placeholders:
- `<ComponentName>` → the actual component name
- `<FunctionName>` → for Task: the name of the function (usually ComponentName minus "Task")

### Step 5 — Integration hint
After creating the files, show the user how to add the component to their scene:

For a Task component, example usage in a parent `.brs`:
```brightscript
m.<taskName> = CreateObject("roSGNode", "<ComponentName>")
m.<taskName>.inputParam = "value"
m.<taskName>.observeField("status", "on<ComponentName>Status")
m.<taskName>.observeField("resultData", "on<ComponentName>Done")
m.<taskName>.control = "RUN"
```

## Notes
- Project: /home/satanas/Documentos/rokuvideos/CineRoku/
- Roku IP: 192.168.2.5
- FHD resolution: 1920x1080
- PosterGrid standard config: 8 columns, basePosterSize [170, 255]
- Always use `pkg:/components/` URI scheme for scripts
- Always set `functionName` in Task `init()`
- Always use `common:/certs/ca-bundle.crt` for HTTPS
