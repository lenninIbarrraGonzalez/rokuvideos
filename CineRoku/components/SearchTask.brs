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

    ' URL encode básico: reemplazar espacios
    encodedQuery = query.Replace(" ", "%20")
    url = "https://api.themoviedb.org/3/search/movie?api_key=" + apiKey + "&language=es-MX&query=" + encodedQuery + "&page=1"

    http = CreateObject("roUrlTransfer")
    http.SetUrl(url)
    http.SetCertificatesFile("common:/certs/ca-bundle.crt")
    http.AddHeader("Accept", "application/json")
    http.EnableHostVerification(true)
    http.EnablePeerVerification(true)

    response = http.GetToString()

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
