sub init()
    m.tabs = ["tab0", "tab1", "tab2", "tab3"]
    m.categories = ["popular", "top_rated", "now_playing", "upcoming"]
    m.currentIndex = 0
end sub

' Retorna la posición X de cada tab
function getTabX(idx as integer) as integer
    if idx = 0 then return 30
    if idx = 1 then return 250
    if idx = 2 then return 500
    return 710
end function

' Retorna el ancho del indicador de foco para cada tab
function getTabWidth(idx as integer) as integer
    if idx = 0 then return 200
    if idx = 1 then return 230
    if idx = 2 then return 190
    return 170
end function

function onKeyEvent(key as string, press as boolean) as boolean
    if not press then return false

    tabs = m.tabs
    if key = "right" then
        if m.currentIndex < tabs.Count() - 1 then
            setTabActive(m.currentIndex, false)
            m.currentIndex = m.currentIndex + 1
            setTabActive(m.currentIndex, true)
            emitCategory()
        end if
        return true
    else if key = "left" then
        if m.currentIndex > 0 then
            setTabActive(m.currentIndex, false)
            m.currentIndex = m.currentIndex - 1
            setTabActive(m.currentIndex, true)
            emitCategory()
        end if
        return true
    else if key = "down" then
        return false
    end if
    return false
end function

sub setTabActive(idx as integer, active as boolean)
    tabs = m.tabs
    tabName = tabs[idx]
    tabNode = m.top.FindNode(tabName)
    focusBar = m.top.FindNode("focusBar")
    if active then
        tabNode.color = &hFFFFFFFF
        tabX = getTabX(idx)
        tabW = getTabWidth(idx)
        focusBar.translation = [tabX, 46]
        focusBar.width = tabW
    else
        tabNode.color = &h888888FF
    end if
end sub

sub emitCategory()
    categories = m.categories
    m.top.selectedCategory = categories[m.currentIndex]
end sub
