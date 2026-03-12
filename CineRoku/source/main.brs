sub Main(args as object)
    screen = CreateObject("roSGScreen")
    port = CreateObject("roMessagePort")
    screen.SetMessagePort(port)

#if IS_TEST_MODE
    scene = screen.CreateScene("TestScene")
    screen.Show()
#else
    scene = screen.CreateScene("MainScene")
    screen.Show()

    ' Pasar parámetros de deep link a la escena
    if args <> invalid then
        contentId = args.contentId
        mediaType = args.mediaType
        if contentId <> invalid and contentId <> "" then
            print "CineRoku Deep Link: contentId=" + contentId
            scene.deepLinkContentId = contentId
            if mediaType <> invalid then
                scene.deepLinkMediaType = mediaType
            end if
        end if
    end if
#end if

    while true
        msg = Wait(0, port)
        if type(msg) = "roSGScreenEvent" then
            if msg.IsScreenClosed() then
                exit while
            end if
        end if
    end while
end sub
