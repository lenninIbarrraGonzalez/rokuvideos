' Tests for SearchTask: URL encoding, URL construction, empty query guard

function RunSearchTaskTests() as object
    s = TR_NewSuite("SearchTask Tests")

    ' URL encoding: spaces → %20
    TR_Equal(s, "single space encoded",  ST_EncodeQuery("star wars"), "star%20wars")
    TR_Equal(s, "multiple spaces encoded", ST_EncodeQuery("the dark knight"), "the%20dark%20knight")
    TR_Equal(s, "no spaces unchanged",   ST_EncodeQuery("inception"), "inception")

    ' URL construction
    url = ST_BuildUrl("inception", "TESTKEY")
    TR_True(s, "URL contains search/movie", url.InStr(0, "search/movie") >= 0)
    TR_True(s, "URL contains query",        url.InStr(0, "query=inception") >= 0)
    TR_True(s, "URL contains page=1",       url.InStr(0, "page=1") >= 0)

    ' Empty query guard: empty/invalid query should early-exit (status=done)
    TR_True(s, "empty string is guarded",  ST_IsEmptyQuery(""))
    TR_True(s, "invalid is guarded",       ST_IsEmptyQuery(invalid))

    return s
end function

' Exact logic from SearchTask.brs
function ST_EncodeQuery(query as string) as string
    return query.Replace(" ", "%20")
end function

function ST_BuildUrl(query as string, apiKey as string) as string
    encodedQuery = ST_EncodeQuery(query)
    return "https://api.themoviedb.org/3/search/movie?api_key=" + apiKey + "&language=es-MX&query=" + encodedQuery + "&page=1"
end function

function ST_IsEmptyQuery(query) as boolean
    return query = "" or query = invalid
end function
