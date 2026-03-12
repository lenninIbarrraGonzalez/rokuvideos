sub init()
    m.top.functionName = "FetchMovieDetail"
end sub

sub FetchMovieDetail()
    m.top.status = "loading"

    apiKey = m.top.apiKey
    movieId = m.top.movieId

    if apiKey = "" or apiKey = invalid then
        print "CineRoku FetchMovieDetailTask: ERROR - API Key no configurada"
        m.top.status = "error"
        return
    end if

    if movieId = "" or movieId = invalid then
        print "CineRoku FetchMovieDetailTask: ERROR - movieId no especificado"
        m.top.status = "error"
        return
    end if

    url = "https://api.themoviedb.org/3/movie/" + movieId + "?api_key=" + apiKey + "&language=es-MX"

    http = CreateObject("roUrlTransfer")
    http.SetUrl(url)
    http.SetCertificatesFile("common:/certs/ca-bundle.crt")
    http.AddHeader("Accept", "application/json")
    http.EnableHostVerification(true)
    http.EnablePeerVerification(true)

    port = CreateObject("roMessagePort")
    http.SetMessagePort(port)
    http.AsyncGetToString()

    msg = wait(10000, port)
    if msg = invalid then
        print "CineRoku FetchMovieDetailTask: TIMEOUT"
        http.AsyncCancel()
        m.top.status = "error"
        return
    end if

    if type(msg) <> "roUrlEvent" then
        m.top.status = "error"
        return
    end if

    response = msg.GetString()
    if response = "" or response = invalid then
        m.top.status = "error"
        return
    end if

    movie = ParseJson(response)
    if movie = invalid then
        print "CineRoku FetchMovieDetailTask: ERROR - JSON inválido"
        m.top.status = "error"
        return
    end if

    ' Construir assocarray compatible con MovieDetailPanel
    posterPath = movie.poster_path
    hdPosterUrl = ""
    if posterPath <> invalid and posterPath <> "" then
        hdPosterUrl = "https://image.tmdb.org/t/p/w342" + posterPath
    end if

    title = movie.title
    if title = invalid then title = "Sin título"

    overview = movie.overview
    if overview = invalid then overview = ""

    releaseDate = movie.release_date
    if releaseDate = invalid then releaseDate = ""

    starRating = 0
    ratingStr = "0"
    voteAvg = movie.vote_average
    if voteAvg <> invalid then
        starRating = Int(voteAvg * 10)
        ratingStr = voteAvg.ToStr()
    end if

    m.top.movieData = {
        title: title,
        description: overview,
        HDPosterUrl: hdPosterUrl,
        releaseDate: releaseDate,
        starRating: starRating,
        rating: ratingStr
    }
    m.top.status = "done"
    print "CineRoku FetchMovieDetailTask: cargada película '" + title + "' (id=" + movieId + ")"
end sub
