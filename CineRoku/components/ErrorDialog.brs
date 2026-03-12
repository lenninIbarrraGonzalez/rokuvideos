sub init()
    m.messageLabel = m.top.FindNode("messageLabel")
    m.selectedButton = 0  ' 0=retry, 1=cancel
    ' H-8: observar visibilidad para resetear estado al re-mostrarse
    m.top.ObserveField("visible", "onVisibleChange")
    updateButtonFocus()
end sub

' H-8: resetear botón seleccionado a Retry cada vez que el dialog se muestra
sub onVisibleChange()
    if m.top.visible then
        m.selectedButton = 0
        updateButtonFocus()
    end if
end sub

sub onErrorMessageChange()
    m.messageLabel.text = m.top.errorMessage
end sub

sub updateButtonFocus()
    retryBg = m.top.FindNode("retryBtnBg")
    cancelBg = m.top.FindNode("cancelBtnBg")
    if m.selectedButton = 0 then
        retryBg.color = "#E50914FF"
        cancelBg.color = "#333333FF"
    else
        retryBg.color = "#555555FF"
        cancelBg.color = "#E50914FF"
    end if
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if not press then return false

    if key = "left" or key = "right" then
        if m.selectedButton = 0 then
            m.selectedButton = 1
        else
            m.selectedButton = 0
        end if
        updateButtonFocus()
        return true
    else if key = "OK" then
        if m.selectedButton = 0 then
            m.top.retryRequested = not m.top.retryRequested
        end if
        m.top.visible = false
        return true
    else if key = "back" then
        m.top.visible = false
        return true
    end if
    return false
end function
