sub init()
    m.top.functionName = "FetchMovies"
end sub

sub FetchMovies()
    m.top.status = "loading"

    apiKey = m.top.apiKey
    if apiKey = "" or apiKey = "TU_API_KEY_AQUI" then
        print "CineRoku: ERROR - API Key no configurada"
        m.top.status = "error"
        return
    end if

    url = "https://api.themoviedb.org/3/movie/popular?api_key=" + apiKey + "&language=es-MX&page=1"

    http = CreateObject("roUrlTransfer")
    http.SetUrl(url)
    http.SetCertificatesFile("common:/certs/ca-bundle.crt")
    http.AddHeader("Accept", "application/json")
    http.EnableHostVerification(true)
    http.EnablePeerVerification(true)

    response = http.GetToString()

    if response = "" or response = invalid then
        print "CineRoku: ERROR - Respuesta vacía de la API"
        m.top.status = "error"
        return
    end if

    json = ParseJson(response)

    if json = invalid then
        print "CineRoku: ERROR - JSON inválido"
        m.top.status = "error"
        return
    end if

    if json.results = invalid then
        print "CineRoku: ERROR - Sin campo 'results' en la respuesta"
        m.top.status = "error"
        return
    end if

    rootContent = CreateObject("roSGNode", "ContentNode")

    for each movie in json.results
        item = CreateObject("roSGNode", "ContentNode")

        ' Poster URL
        posterPath = movie.poster_path
        if posterPath <> invalid and posterPath <> "" then
            item.HDPosterUrl = "https://image.tmdb.org/t/p/w342" + posterPath
        end if

        ' Título
        title = movie.title
        if title <> invalid then
            item.title = title
        else
            item.title = "Sin título"
        end if

        ' Descripción / Overview
        overview = movie.overview
        if overview <> invalid then
            item.description = overview
        else
            item.description = ""
        end if

        ' Fecha de lanzamiento
        releaseDate = movie.release_date
        if releaseDate <> invalid then
            item.releaseDate = releaseDate
        else
            item.releaseDate = ""
        end if

        ' Rating: vote_average * 10 para usar StarRating (escala 0-100)
        voteAvg = movie.vote_average
        if voteAvg <> invalid then
            item.starRating = Int(voteAvg * 10)
            item.rating = voteAvg.ToStr()
        else
            item.starRating = 0
            item.rating = "0"
        end if

        rootContent.AppendChild(item)
    end for

    m.top.movieData = rootContent
    m.top.status = "done"

    print "CineRoku: " + rootContent.GetChildCount().ToStr() + " películas cargadas exitosamente"
end sub
