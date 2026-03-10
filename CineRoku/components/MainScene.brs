sub init()
    m.movieGrid = m.top.FindNode("movieGrid")
    m.detailPanel = m.top.FindNode("detailPanel")
    m.statusLabel = m.top.FindNode("statusLabel")

    ' Observar selección del grid
    m.movieGrid.ObserveField("selectedMovie", "onMovieSelected")

    ' Crear y ejecutar tarea de fetch
    m.fetchTask = CreateObject("roSGNode", "FetchMoviesTask")
    ' IMPORTANTE: reemplaza con tu API Key de TMDb
    m.fetchTask.apiKey = "TU_API_KEY_AQUI"
    m.fetchTask.ObserveField("movieData", "onMoviesReady")
    m.fetchTask.ObserveField("status", "onStatusChange")
    m.fetchTask.control = "RUN"

    m.movieGrid.SetFocus(true)
end sub

sub onStatusChange()
    status = m.fetchTask.status
    if status = "loading" then
        m.statusLabel.text = "Cargando películas..."
        m.statusLabel.visible = true
    else if status = "done" then
        m.statusLabel.visible = false
    else if status = "error" then
        m.statusLabel.text = "Error al cargar las películas. Verifica tu conexión y API Key."
        m.statusLabel.visible = true
    end if
end sub

sub onMoviesReady()
    movieData = m.fetchTask.movieData
    if movieData <> invalid then
        m.movieGrid.content = movieData
        m.movieGrid.SetFocus(true)
    end if
end sub

sub onMovieSelected()
    movie = m.movieGrid.selectedMovie
    if movie <> invalid then
        m.detailPanel.movieData = movie
        m.detailPanel.visible = true
        m.detailPanel.SetFocus(true)
    end if
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if press then
        if key = "back" then
            if m.detailPanel.visible then
                m.detailPanel.visible = false
                m.movieGrid.SetFocus(true)
                return true
            end if
        end if
    end if
    return false
end function
