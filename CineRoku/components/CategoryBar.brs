sub init()
    m.tabs = ["tab0", "tab1", "tab2", "tab3"]
    m.categories = ["popular", "top_rated", "now_playing", "upcoming"]
    m.tabPositions = [[30, 200], [250, 230], [500, 190], [710, 170]]
    m.currentIndex = 0
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if not press then return false

    if key = "right" then
        if m.currentIndex < m.tabs.Count() - 1 then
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
        return false  ' Pasar foco al grid
    end if
    return false
end function

sub setTabActive(idx as integer, active as boolean)
    tabNode = m.top.FindNode(m.tabs[idx])
    focusBar = m.top.FindNode("focusBar")
    if active then
        tabNode.color = "#FFFFFFFF"
        pos = m.tabPositions[idx]
        focusBar.translation = [pos[0], 46]
        focusBar.width = pos[1]
    else
        tabNode.color = "#888888FF"
    end if
end sub

sub emitCategory()
    m.top.selectedCategory = m.categories[m.currentIndex]
end sub
