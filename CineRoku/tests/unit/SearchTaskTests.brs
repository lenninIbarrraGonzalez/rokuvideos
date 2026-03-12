' Tests for SearchTask: URL encoding, URL construction, empty query guard

function RunSearchTaskTests() as object
    s = TR_NewSuite("SearchTask Tests")

    ' URL encoding: espacios → %20
    TR_Equal(s, "single space encoded",    ST_EncodeQuery("star wars"),      "star%20wars")
    TR_Equal(s, "multiple spaces encoded", ST_EncodeQuery("the dark knight"), "the%20dark%20knight")
    TR_Equal(s, "no spaces unchanged",     ST_EncodeQuery("inception"),       "inception")

    ' URL encoding: caracteres especiales (C-3)
    TR_Equal(s, "colon encoded",       ST_EncodeQuery("Spider-Man: No Way Home"), "Spider-Man%3A%20No%20Way%20Home")
    TR_Equal(s, "ampersand encoded",   ST_EncodeQuery("Tom & Jerry"),             "Tom%20%26%20Jerry")
    TR_Equal(s, "hash encoded",        ST_EncodeQuery("Movie #1"),                "Movie%20%231")
    TR_Equal(s, "question mark encoded", ST_EncodeQuery("What?"),                 "What%3F")
    TR_Equal(s, "equals encoded",      ST_EncodeQuery("x=y"),                     "x%3Dy")
    TR_Equal(s, "percent encoded first", ST_EncodeQuery("100%"),                  "100%25")
    TR_Equal(s, "percent not double-encoded", ST_EncodeQuery("50% off"),          "50%25%20off")

    ' URL construction
    url = ST_BuildUrl("inception", "TESTKEY")
    TR_True(s, "URL contains search/movie", url.InStr(0, "search/movie") >= 0)
    TR_True(s, "URL contains query",        url.InStr(0, "query=inception") >= 0)
    TR_True(s, "URL contains page=1",       url.InStr(0, "page=1") >= 0)

    ' URL construction con caracteres especiales
    url2 = ST_BuildUrl("Spider-Man: No Way Home", "TESTKEY")
    TR_True(s, "special chars encoded in URL", url2.InStr(0, "Spider-Man%3A%20No%20Way%20Home") >= 0)

    ' Empty query guard: empty/invalid query should early-exit (status=done)
    TR_True(s, "empty string is guarded",  ST_IsEmptyQuery(""))
    TR_True(s, "invalid is guarded",       ST_IsEmptyQuery(invalid))

    return s
end function

' Lógica exacta de UrlEncodeQuery en SearchTask.brs
function ST_EncodeQuery(query as string) as string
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

function ST_BuildUrl(query as string, apiKey as string) as string
    encodedQuery = ST_EncodeQuery(query)
    return "https://api.themoviedb.org/3/search/movie?api_key=" + apiKey + "&language=es-MX&query=" + encodedQuery + "&page=1"
end function

function ST_IsEmptyQuery(query) as boolean
    return query = "" or query = invalid
end function
