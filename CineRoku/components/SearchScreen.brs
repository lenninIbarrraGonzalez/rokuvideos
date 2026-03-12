sub init()
    m.searchKeyboard = m.top.FindNode("searchKeyboard")
    m.resultGrid = m.top.FindNode("resultGrid")
    m.resultsLabel = m.top.FindNode("resultsLabel")

    m.searchKeyboard.ObserveField("text", "onSearchTextChange")
    m.resultGrid.ObserveField("itemSelected", "onResultSelected")

    ' Timer de debounce (500ms)
    m.debounceTimer = CreateObject("roSGNode", "Timer")
    m.debounceTimer.duration = 0.5
    m.debounceTimer.repeat = false
    m.debounceTimer.ObserveField("fire", "onDebounceTimer")

    m.lastQuery = ""
    m.searchKeyboard.SetFocus(true)
end sub

sub onSearchTextChange()
    ' Reiniciar timer debounce
    m.debounceTimer.control = "stop"
    m.debounceTimer.control = "start"
end sub

sub onDebounceTimer()
    query = m.searchKeyboard.text
    if query = m.lastQuery or query = "" then return
    m.lastQuery = query
    runSearch(query)
end sub

sub runSearch(query as string)
    m.resultsLabel.text = "Buscando '" + query + "'..."
    m.resultGrid.visible = false

    m.searchTask = CreateObject("roSGNode", "SearchTask")
    m.searchTask.apiKey = GetApiKey()
    m.searchTask.query = query
    m.searchTask.ObserveField("movieData", "onSearchResults")
    m.searchTask.control = "RUN"
end sub

sub onSearchResults()
    movieData = m.searchTask.movieData
    if movieData = invalid then
        m.resultsLabel.text = "Sin resultados"
        return
    end if

    count = movieData.GetChildCount()
    if count = 0 then
        m.resultsLabel.text = "Sin resultados para '" + m.lastQuery + "'"
        m.resultGrid.visible = false
    else
        m.resultsLabel.text = count.ToStr() + " resultados para '" + m.lastQuery + "'"
        m.resultGrid.content = movieData
        m.resultGrid.visible = true
    end if
end sub

sub onResultSelected()
    index = m.resultGrid.itemSelected
    contentNode = m.resultGrid.content
    if contentNode = invalid then return

    child = contentNode.GetChild(index)
    if child = invalid then return

    movie = {
        title: child.title,
        description: child.description,
        HDPosterUrl: child.HDPosterUrl,
        releaseDate: child.releaseDate,
        starRating: child.starRating,
        rating: child.rating
    }
    m.top.selectedMovie = movie
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if press then
        if key = "back" then
            m.top.closeSearch = true
            return true
        end if
    end if
    return false
end function
