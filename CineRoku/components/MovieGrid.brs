sub init()
    m.posterGrid = m.top.FindNode("posterGrid")
    m.posterGrid.ObserveField("itemSelected", "onItemSelected")
    m.top.ObserveField("focusedChild", "onFocusedChild")
end sub

sub onFocusedChild()
    if m.top.hasFocus() or m.top.isInFocusChain() then
        m.posterGrid.SetFocus(true)
    end if
end sub

sub onContentChange()
    m.posterGrid.content = m.top.content
end sub

sub onItemSelected()
    index = m.posterGrid.itemSelected
    contentNode = m.posterGrid.content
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

    ' Paginación: si estamos en los últimos 4 items, emitir loadMore
    totalItems = contentNode.GetChildCount()
    if index >= totalItems - 4 then
        m.top.loadMore = not m.top.loadMore
    end if
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    return false
end function
