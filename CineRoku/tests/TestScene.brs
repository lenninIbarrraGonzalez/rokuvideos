sub init()
    m.statusLabel = m.top.FindNode("statusLabel")

    print ""
    print "===== CineRoku Unit Tests ====="
    print ""

    allSuites = [
        RunFormatFloatTests(),
        RunGetApiKeyTests(),
        RunCategoryBarTests(),
        RunMovieGridTests(),
        RunErrorDialogTests(),
        RunFetchCategoryTaskTests(),
        RunSearchTaskTests(),
        RunMainScenePaginationTests()
    ]

    totalPassed = 0
    totalFailed = 0

    for each suite in allSuites
        TR_PrintSuite(suite)
        totalPassed += suite.passed
        totalFailed += suite.failed
    end for

    total = totalPassed + totalFailed
    print "================================"
    print "ROOIBOS RESULTS:"
    print "Total: " + total.ToStr() + "  Passed: " + totalPassed.ToStr() + "  Failed: " + totalFailed.ToStr() + "  Crashed: 0"
    print "================================"
    print ""

    if totalFailed = 0 then
        m.statusLabel.text = "Tests: " + totalPassed.ToStr() + "/" + total.ToStr() + " PASSED — see telnet port 8085"
    else
        m.statusLabel.text = "Tests: " + totalFailed.ToStr() + " FAILED — see telnet port 8085"
    end if
end sub
