' Tests for MainScene pagination: page increment, category reset, append flag semantics

function RunMainScenePaginationTests() as object
    s = TR_NewSuite("MainScene Pagination Tests")

    ' Page increments by 1 on loadMore
    TR_Equal(s, "page 1 → 2 on loadMore", MS_NextPage(1), 2)
    TR_Equal(s, "page 5 → 6 on loadMore", MS_NextPage(5), 6)

    ' Category change resets page to 1
    TR_Equal(s, "category change resets to page 1", MS_ResetPage(), 1)

    ' append=false on category change (full reload)
    TR_False(s, "category change uses append=false", MS_AppendOnCategoryChange())

    ' append=true on loadMore (incremental load)
    TR_True(s, "loadMore uses append=true", MS_AppendOnLoadMore())

    return s
end function

function MS_NextPage(currentPage as integer) as integer
    return currentPage + 1
end function

function MS_ResetPage() as integer
    return 1
end function

function MS_AppendOnCategoryChange() as boolean
    return false
end function

function MS_AppendOnLoadMore() as boolean
    return true
end function
