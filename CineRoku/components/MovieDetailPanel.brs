sub init()
    m.titleLabel = m.top.FindNode("titleLabel")
    m.ratingLabel = m.top.FindNode("ratingLabel")
    m.dateLabel = m.top.FindNode("dateLabel")
    m.overviewLabel = m.top.FindNode("overviewLabel")
    m.moviePoster = m.top.FindNode("moviePoster")
    m.slideIn = m.top.FindNode("slideIn")
    m.panelBg = m.top.FindNode("panelBg")
end sub

sub onMovieDataChange()
    movie = m.top.movieData
    if movie = invalid then return

    ' Poster
    m.moviePoster.uri = movie.HDPosterUrl

    ' Título
    m.titleLabel.text = movie.title

    ' Rating (starRating es vote_average * 10, mostramos sobre 100)
    ratingVal = movie.starRating
    if ratingVal <> invalid then
        m.ratingLabel.text = "Puntuación: " + FormatFloat(ratingVal / 10.0, 1) + " / 10"
    else
        m.ratingLabel.text = "Puntuación: N/D"
    end if

    ' Fecha
    releaseDate = movie.releaseDate
    if releaseDate <> invalid and releaseDate <> "" then
        m.dateLabel.text = "Estreno: " + releaseDate
    else
        m.dateLabel.text = "Estreno: N/D"
    end if

    ' Overview
    desc = movie.description
    if desc <> invalid and desc <> "" then
        m.overviewLabel.text = desc
    else
        m.overviewLabel.text = "Sin descripción disponible."
    end if

    ' Disparar animación slide-in
    m.slideIn.control = "start"
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if press then
        if key = "OK" or key = "play" then
            m.top.playRequested = not m.top.playRequested
            return true
        end if
    end if
    return false
end function

' Función auxiliar para formatear float con decimales
function FormatFloat(value as float, decimals as integer) as string
    multiplier = 1
    for i = 1 to decimals
        multiplier = multiplier * 10
    end for
    intPart = Int(value)
    fracPart = Int((value - intPart) * multiplier)
    return intPart.ToStr() + "." + fracPart.ToStr()
end function
