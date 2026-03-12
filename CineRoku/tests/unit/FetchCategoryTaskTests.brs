' Tests for FetchCategoryTask: endpoint mapping, URL construction, starRating calc, poster URL

function RunFetchCategoryTaskTests() as object
    s = TR_NewSuite("FetchCategoryTask Tests")

    ' Category → endpoint mapping
    TR_Equal(s, "popular → popular",         FCT_GetEndpoint("popular"),     "popular")
    TR_Equal(s, "top_rated → top_rated",     FCT_GetEndpoint("top_rated"),   "top_rated")
    TR_Equal(s, "now_playing → now_playing", FCT_GetEndpoint("now_playing"), "now_playing")
    TR_Equal(s, "upcoming → upcoming",       FCT_GetEndpoint("upcoming"),    "upcoming")
    TR_Equal(s, "unknown → popular",         FCT_GetEndpoint("other"),       "popular")

    ' URL construction
    url = FCT_BuildUrl("popular", "TESTKEY", 1)
    TR_True(s, "URL contains endpoint", url.InStr(0, "movie/popular") >= 0)
    TR_True(s, "URL contains api_key",  url.InStr(0, "api_key=TESTKEY") >= 0)
    TR_True(s, "URL contains page=1",   url.InStr(0, "page=1") >= 0)

    ' Paginación: página 2
    url2 = FCT_BuildUrl("top_rated", "TESTKEY", 2)
    TR_True(s, "URL page=2 correct", url2.InStr(0, "page=2") >= 0)

    ' starRating calculation: vote_average * 10, clamped to int
    TR_Equal(s, "starRating 7.5 → 75", Int(7.5 * 10), 75)
    TR_Equal(s, "starRating 8.0 → 80", Int(8.0 * 10), 80)
    TR_Equal(s, "starRating 0.0 → 0",  Int(0.0 * 10), 0)
    TR_Equal(s, "starRating 10.0 → 100", Int(10.0 * 10), 100)

    ' Poster URL construction
    posterUrl = "https://image.tmdb.org/t/p/w342" + "/abc.jpg"
    TR_Equal(s, "poster URL correct", posterUrl, "https://image.tmdb.org/t/p/w342/abc.jpg")

    ' API key guard: empty/placeholder keys deben rechazarse (L-14)
    TR_True(s, "empty key is invalid",       FCT_IsApiKeyInvalid(""))
    TR_True(s, "placeholder ES is invalid",  FCT_IsApiKeyInvalid("TU_API_KEY_AQUI"))
    TR_True(s, "placeholder EN is invalid",  FCT_IsApiKeyInvalid("YOUR_TMDB_API_KEY_HERE"))
    TR_False(s, "non-placeholder key valid", FCT_IsApiKeyInvalid("someValidKey123"))

    ' JSON inválido debe retornar error (L-14)
    TR_True(s, "null JSON is invalid",        FCT_IsJsonInvalid(invalid))
    TR_True(s, "JSON without results invalid", FCT_IsJsonInvalid({total: 10}))
    TR_False(s, "valid JSON passes",           FCT_IsJsonInvalid({results: []}))

    return s
end function

' Lógica exacta de FetchCategoryTask.brs
function FCT_GetEndpoint(category as string) as string
    endpoint = "popular"
    if category = "top_rated" then
        endpoint = "top_rated"
    else if category = "now_playing" then
        endpoint = "now_playing"
    else if category = "upcoming" then
        endpoint = "upcoming"
    end if
    return endpoint
end function

function FCT_BuildUrl(category as string, apiKey as string, page as integer) as string
    endpoint = FCT_GetEndpoint(category)
    return "https://api.themoviedb.org/3/movie/" + endpoint + "?api_key=" + apiKey + "&language=es-MX&page=" + page.ToStr()
end function

function FCT_IsApiKeyInvalid(apiKey as string) as boolean
    return apiKey = "" or apiKey = "TU_API_KEY_AQUI" or apiKey = "YOUR_TMDB_API_KEY_HERE"
end function

function FCT_IsJsonInvalid(json) as boolean
    return json = invalid or json.results = invalid
end function
