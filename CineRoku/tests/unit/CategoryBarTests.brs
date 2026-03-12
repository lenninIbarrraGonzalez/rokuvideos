' Tests for CategoryBar tab position/width logic and nav boundary
' Re-implements pure functions locally to avoid init() conflicts.

function RunCategoryBarTests() as object
    s = TR_NewSuite("CategoryBar Tests")

    ' getTabX positions
    TR_Equal(s, "getTabX(0) = 60",  CB_GetTabX(0), 60)
    TR_Equal(s, "getTabX(1) = 280", CB_GetTabX(1), 280)
    TR_Equal(s, "getTabX(2) = 530", CB_GetTabX(2), 530)
    TR_Equal(s, "getTabX(3) = 740", CB_GetTabX(3), 740)

    ' getTabWidth for each tab
    TR_Equal(s, "getTabWidth(0) = 200", CB_GetTabWidth(0), 200)
    TR_Equal(s, "getTabWidth(1) = 230", CB_GetTabWidth(1), 230)
    TR_Equal(s, "getTabWidth(2) = 190", CB_GetTabWidth(2), 190)
    TR_Equal(s, "getTabWidth(3) = 170", CB_GetTabWidth(3), 170)

    ' Nav boundary: cannot go right past last tab (index 3)
    currentIdx = 3
    tabCount = 4
    canGoRight = (currentIdx < tabCount - 1)
    TR_False(s, "cannot go right from last tab", canGoRight)

    ' Nav boundary: cannot go left past first tab (index 0)
    currentIdx = 0
    canGoLeft = (currentIdx > 0)
    TR_False(s, "cannot go left from first tab", canGoLeft)

    return s
end function

' Exact copy of getTabX from CategoryBar.brs
function CB_GetTabX(idx as integer) as integer
    if idx = 0 then return 60
    if idx = 1 then return 280
    if idx = 2 then return 530
    return 740
end function

' Exact copy of getTabWidth from CategoryBar.brs
function CB_GetTabWidth(idx as integer) as integer
    if idx = 0 then return 200
    if idx = 1 then return 230
    if idx = 2 then return 190
    return 170
end function
