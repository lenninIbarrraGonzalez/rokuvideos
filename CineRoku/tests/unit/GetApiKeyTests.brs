' Tests for GetApiKey() from components/config/app.brs
' config/app.brs is included in TestScene.xml (pure function, no init())

function RunGetApiKeyTests() as object
    s = TR_NewSuite("GetApiKey Tests")

    key = GetApiKey()
    TR_True(s, "key is not empty", key <> "")
    TR_True(s, "key is not placeholder", key <> "TU_API_KEY_AQUI")
    TR_True(s, "key is not placeholder EN", key <> "YOUR_TMDB_API_KEY_HERE")

    return s
end function
