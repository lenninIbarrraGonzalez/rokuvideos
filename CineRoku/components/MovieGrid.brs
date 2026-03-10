sub init()
    m.posterGrid = m.top.FindNode("posterGrid")
    m.posterGrid.ObserveField("itemSelected", "onItemSelected")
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
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    return false
end function
