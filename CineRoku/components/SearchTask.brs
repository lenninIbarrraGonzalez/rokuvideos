sub init()
    m.top.functionName = "SearchMovies"
end sub

sub SearchMovies()
    m.top.status = "loading"

    apiKey = m.top.apiKey
    query = m.top.query

    if query = "" or query = invalid then
        m.top.status = "done"
        return
    end if

    ' URL encoding completo: codificar caracteres especiales (C-3)
    encodedQuery = UrlEncodeQuery(query)
    url = "https://api.themoviedb.org/3/search/movie?api_key=" + apiKey + "&language=es-MX&query=" + encodedQuery + "&page=1"

    ' HTTP con timeout de 10 segundos (C-2)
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
        print "CineRoku SearchTask: TIMEOUT"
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

    json = ParseJson(response)
    if json = invalid or json.results = invalid then
        m.top.status = "error"
        return
    end if

    rootContent = CreateObject("roSGNode", "ContentNode")

    for each movie in json.results
        item = CreateObject("roSGNode", "ContentNode")

        posterPath = movie.poster_path
        if posterPath <> invalid and posterPath <> "" then
            item.HDPosterUrl = "https://image.tmdb.org/t/p/w342" + posterPath
        end if

        title = movie.title
        if title <> invalid then
            item.title = title
        else
            item.title = "Sin título"
        end if

        overview = movie.overview
        if overview <> invalid then
            item.description = overview
        else
            item.description = ""
        end if

        releaseDate = movie.release_date
        if releaseDate <> invalid then
            item.releaseDate = releaseDate
        else
            item.releaseDate = ""
        end if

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
    print "CineRoku SearchTask: " + rootContent.GetChildCount().ToStr() + " resultados para '" + query + "'"
end sub

' Codifica caracteres especiales en un query string (C-3)
' IMPORTANTE: % debe procesarse primero para evitar doble codificación
function UrlEncodeQuery(query as string) as string
    result = query
    result = result.Replace("%", "%25")
    result = result.Replace("+", "%2B")
    result = result.Replace("&", "%26")
    result = result.Replace("#", "%23")
    result = result.Replace("?", "%3F")
    result = result.Replace("/", "%2F")
    result = result.Replace(":", "%3A")
    result = result.Replace("=", "%3D")
    result = result.Replace("@", "%40")
    result = result.Replace(" ", "%20")
    return result
end function
