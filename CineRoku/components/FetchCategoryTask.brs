sub init()
    m.top.functionName = "FetchCategory"
end sub

sub FetchCategory()
    m.top.status = "loading"

    apiKey = m.top.apiKey
    if apiKey = "" or apiKey = "TU_API_KEY_AQUI" or apiKey = "YOUR_TMDB_API_KEY_HERE" then
        print "CineRoku FetchCategoryTask: ERROR - API Key no configurada"
        m.top.status = "error"
        return
    end if

    category = m.top.category
    page = m.top.page
    if page < 1 then page = 1

    ' Mapeo de categoría a endpoint TMDB
    endpoint = "popular"
    if category = "top_rated" then
        endpoint = "top_rated"
    else if category = "now_playing" then
        endpoint = "now_playing"
    else if category = "upcoming" then
        endpoint = "upcoming"
    end if

    url = "https://api.themoviedb.org/3/movie/" + endpoint + "?api_key=" + apiKey + "&language=es-MX&page=" + page.ToStr()

    http = CreateObject("roUrlTransfer")
    http.SetUrl(url)
    http.SetCertificatesFile("common:/certs/ca-bundle.crt")
    http.AddHeader("Accept", "application/json")
    http.EnableHostVerification(true)
    http.EnablePeerVerification(true)

    ' Retry hasta 3 veces ante fallo de red
    maxRetries = 3
    response = ""
    attempt = 0
    while attempt < maxRetries and (response = "" or response = invalid)
        if attempt > 0 then
            print "CineRoku FetchCategoryTask: Reintento " + attempt.ToStr() + " de " + (maxRetries - 1).ToStr()
        end if
        response = http.GetToString()
        attempt = attempt + 1
    end while

    if response = "" or response = invalid then
        print "CineRoku FetchCategoryTask: ERROR - Respuesta vacía"
        m.top.status = "error"
        return
    end if

    json = ParseJson(response)

    if json = invalid or json.results = invalid then
        print "CineRoku FetchCategoryTask: ERROR - JSON inválido"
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

    print "CineRoku FetchCategoryTask: " + rootContent.GetChildCount().ToStr() + " películas cargadas (categoría=" + category + " página=" + page.ToStr() + ")"
end sub
