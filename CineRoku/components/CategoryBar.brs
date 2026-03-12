sub init()
    m.tabs = ["tab0", "tab1", "tab2", "tab3"]
    m.categories = ["popular", "top_rated", "now_playing", "upcoming"]
    ' M-10: posiciones y anchos como arrays — agregar nueva categoría es un cambio de una línea
    m.tabPositions = [60, 280, 530, 740]
    m.tabWidths = [200, 230, 190, 170]
    m.currentIndex = 0
end sub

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
        focusBar.translation = [m.tabPositions[idx], 81]
        focusBar.width = m.tabWidths[idx]
    else
        tabNode.color = &h8A95A3FF
    end if
end sub

sub emitCategory()
    categories = m.categories
    m.top.selectedCategory = categories[m.currentIndex]
end sub
