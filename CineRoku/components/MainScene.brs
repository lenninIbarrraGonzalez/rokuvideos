sub init()
    m.movieGrid = m.top.FindNode("movieGrid")
    m.detailPanel = m.top.FindNode("detailPanel")
    m.statusLabel = m.top.FindNode("statusLabel")
    m.categoryBar = m.top.FindNode("categoryBar")
    m.videoPlayer = m.top.FindNode("videoPlayer")

    ' Observar selección del grid
    m.movieGrid.ObserveField("selectedMovie", "onMovieSelected")
    m.movieGrid.ObserveField("loadMore", "onLoadMore")

    ' Observar categoría seleccionada
    m.categoryBar.ObserveField("selectedCategory", "onCategoryChanged")

    ' Observar player
    m.detailPanel.ObserveField("playRequested", "onPlayRequested")
    m.videoPlayer.ObserveField("closePlayer", "onClosePlayer")

    m.searchScreen = m.top.FindNode("searchScreen")
    m.searchScreen.ObserveField("selectedMovie", "onSearchMovieSelected")  ' L-17: selectedMovie
    m.searchScreen.ObserveField("closeSearch", "onCloseSearch")

    m.errorDialog = m.top.FindNode("errorDialog")
    m.errorDialog.ObserveField("retryRequested", "onRetryRequested")

    m.currentPage = 1
    m.currentCategory = "popular"
    m.fetchTask = invalid

    ' Cargar categoría inicial
    loadCategory("popular", 1, false)

    ' Dar foco al PosterGrid via interfaz pública del componente
    m.movieGrid.focusPosterGrid = true
end sub

sub loadCategory(category as string, page as integer, append as boolean)
    ' H-7: cancelar tarea en vuelo antes de crear nueva (evita race condition)
    if m.fetchTask <> invalid then
        m.fetchTask.control = "STOP"
        m.fetchTask = invalid
    end if

    m.fetchTask = CreateObject("roSGNode", "FetchCategoryTask")
    m.fetchTask.apiKey = GetApiKey()
    m.fetchTask.category = category
    m.fetchTask.page = page
    m.fetchTask.ObserveField("movieData", "onMoviesReady")
    m.fetchTask.ObserveField("status", "onStatusChange")
    m.fetchTask.append = append
    m.fetchTask.control = "RUN"
end sub

sub onCategoryChanged()
    m.currentCategory = m.categoryBar.selectedCategory
    m.currentPage = 1
    m.movieGrid.content = invalid
    loadCategory(m.currentCategory, 1, false)
end sub

sub onStatusChange()
    status = m.fetchTask.status
    if status = "loading" then
        m.statusLabel.text = "Cargando películas..."
        m.statusLabel.visible = true
    else if status = "done" then
        m.statusLabel.visible = false
    else if status = "error" then
        m.statusLabel.visible = false
        showError("No se pudieron cargar las películas. Verifica tu conexión a Internet y la API Key de TMDB.")
    end if
end sub

' H-8: helper que fuerza ciclo de visibilidad para re-mostrar el dialog correctamente
sub showError(message as string)
    m.errorDialog.visible = false
    m.errorDialog.errorMessage = message
    m.errorDialog.visible = true
    m.errorDialog.SetFocus(true)
end sub

sub onMoviesReady()
    movieData = m.fetchTask.movieData
    if movieData = invalid then return

    if m.fetchTask.append then
        ' Agregar al contenido existente
        existingContent = m.movieGrid.content
        if existingContent <> invalid then
            count = movieData.GetChildCount()
            for i = 0 to count - 1
                child = movieData.GetChild(i)
                if child <> invalid then
                    existingContent.AppendChild(child)
                end if
            end for
            m.movieGrid.content = existingContent
        else
            m.movieGrid.content = movieData
        end if
    else
        m.movieGrid.content = movieData
        m.movieGrid.focusPosterGrid = not m.movieGrid.focusPosterGrid
    end if
end sub

sub onMovieSelected()
    movie = m.movieGrid.selectedMovie
    if movie <> invalid then
        m.detailPanel.movieData = movie
        m.detailPanel.visible = true   ' M-9: visible antes de SetFocus
        m.detailPanel.SetFocus(true)
    end if
end sub

sub onPlayRequested()
    movie = m.movieGrid.selectedMovie
    if movie = invalid then return
    m.videoPlayer.movieData = movie
    m.videoPlayer.visible = true
    m.videoPlayer.SetFocus(true)
    m.detailPanel.visible = false
end sub

sub onClosePlayer()
    if m.videoPlayer.closePlayer then
        m.videoPlayer.visible = false
        m.videoPlayer.closePlayer = false
        m.detailPanel.visible = true
        m.detailPanel.SetFocus(true)
    end if
end sub

sub onLoadMore()
    m.currentPage = m.currentPage + 1
    m.statusLabel.text = "Cargando más..."
    m.statusLabel.visible = true
    loadCategory(m.currentCategory, m.currentPage, true)
end sub

sub onRetryRequested()
    ' H-7: preservar modo append al reintentar (si falló en página >1, no perder página 1)
    loadCategory(m.currentCategory, m.currentPage, m.currentPage > 1)
end sub

' H-4: deep link handler funcional con FetchMovieDetailTask
sub onDeepLink()
    contentId = m.top.deepLinkContentId
    if contentId = "" or contentId = invalid then return

    print "CineRoku: Deep link recibido, contentId=" + contentId

    m.deepLinkTask = CreateObject("roSGNode", "FetchMovieDetailTask")
    m.deepLinkTask.apiKey = GetApiKey()
    m.deepLinkTask.movieId = contentId
    m.deepLinkTask.ObserveField("status", "onDeepLinkStatus")
    m.deepLinkTask.control = "RUN"
end sub

sub onDeepLinkStatus()
    if m.deepLinkTask.status = "done" then
        movie = m.deepLinkTask.movieData
        if movie <> invalid then
            m.detailPanel.movieData = movie
            m.detailPanel.visible = true
            m.detailPanel.SetFocus(true)
        end if
    else if m.deepLinkTask.status = "error" then
        showError("No se pudo cargar la película solicitada.")
    end if
end sub

sub showSearchScreen()
    m.searchScreen.visible = true
    m.searchScreen.SetFocus(true)
end sub

' L-17: usa selectedMovie (era movieSelected)
sub onSearchMovieSelected()
    movie = m.searchScreen.selectedMovie
    if movie <> invalid then
        m.detailPanel.movieData = movie
        m.detailPanel.visible = true
        m.searchScreen.visible = false
        m.detailPanel.SetFocus(true)
    end if
end sub

sub onCloseSearch()
    if m.searchScreen.closeSearch then
        m.searchScreen.visible = false
        m.searchScreen.closeSearch = false
        m.movieGrid.focusPosterGrid = not m.movieGrid.focusPosterGrid
    end if
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if press then
        if key = "back" then
            if m.detailPanel.visible then
                m.detailPanel.visible = false
                m.movieGrid.focusPosterGrid = not m.movieGrid.focusPosterGrid
                return true
            end if
        else if key = "search" then
            showSearchScreen()
            return true
        else if key = "up" then
            if m.movieGrid.isInFocusChain() then
                m.categoryBar.SetFocus(true)
                return true
            end if
        else if key = "down" then
            if m.categoryBar.hasFocus() then
                m.movieGrid.focusPosterGrid = not m.movieGrid.focusPosterGrid
                return true
            end if
        end if
    end if
    return false
end function
