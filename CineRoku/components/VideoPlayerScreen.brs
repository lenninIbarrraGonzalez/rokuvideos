sub init()
    m.videoNode = m.top.FindNode("videoNode")
    m.hudOverlay = m.top.FindNode("hudOverlay")
    m.movieTitleLabel = m.top.FindNode("movieTitleLabel")
    m.statusLabel = m.top.FindNode("statusLabel")
    m.bufferingLabel = m.top.FindNode("bufferingLabel")

    m.videoNode.ObserveField("state", "onVideoStateChange")

    ' Log timer cada 30s
    m.logTimer = CreateObject("roSGNode", "Timer")
    m.logTimer.duration = 30
    m.logTimer.repeat = true
    m.logTimer.ObserveField("fire", "onLogTimer")

    m.isPlaying = false
    m.movieTitle = ""
end sub

sub onMovieDataChange()
    movie = m.top.movieData
    if movie = invalid then return

    m.movieTitle = movie.title
    m.movieTitleLabel.text = m.movieTitle

    ' Usar stream de demo (Big Buck Bunny) ya que TMDB no provee streams directos (H-5)
    streamUrl = movie.streamUrl
    if streamUrl = invalid or streamUrl = "" then
        streamUrl = "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4"
        m.statusLabel.text = "Demo: reproducción de muestra"
        m.statusLabel.visible = true
    end if

    content = CreateObject("roSGNode", "ContentNode")
    content.url = streamUrl
    content.streamFormat = "mp4"
    content.title = m.movieTitle

    m.videoNode.content = content
    m.videoNode.control = "play"
    m.isPlaying = true
    m.logTimer.control = "start"

    m.bufferingLabel.visible = true
    m.hudOverlay.visible = false
end sub

sub onVideoStateChange()
    state = m.videoNode.state
    print "CineRoku VideoPlayer: estado=" + state

    if state = "buffering" then
        m.bufferingLabel.visible = true
        m.statusLabel.text = "Cargando..."
    else if state = "playing" then
        m.bufferingLabel.visible = false
        m.isPlaying = true
        m.statusLabel.text = "Reproduciendo"
    else if state = "paused" then
        m.bufferingLabel.visible = false
        m.isPlaying = false
        m.hudOverlay.visible = true
        m.statusLabel.text = "Pausado"
    else if state = "finished" then
        m.bufferingLabel.visible = false
        m.logTimer.control = "stop"
        m.top.closePlayer = true
    else if state = "error" then
        m.bufferingLabel.visible = false
        m.logTimer.control = "stop"
        print "CineRoku VideoPlayer: ERROR reproduciendo " + m.movieTitle
        m.statusLabel.text = "Error de reproducción"
        m.hudOverlay.visible = true
    end if
end sub

sub onLogTimer()
    print "CineRoku VideoPlayer: reproduciendo - " + m.movieTitle
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if not press then return false

    if key = "back" then
        m.videoNode.control = "stop"
        m.logTimer.control = "stop"
        m.top.closePlayer = true
        return true
    else if key = "OK" or key = "play" then
        if m.isPlaying then
            m.videoNode.control = "pause"
            m.hudOverlay.visible = true
        else
            m.videoNode.control = "resume"
            m.hudOverlay.visible = false
        end if
        return true
    else if key = "fastforward" then
        m.videoNode.seek = m.videoNode.position + 30
        return true
    else if key = "rewind" then
        newPos = m.videoNode.position - 30
        if newPos < 0 then newPos = 0
        m.videoNode.seek = newPos
        return true
    end if
    return false
end function
