' CineRoku Unit Test Runner
' Lightweight pure-BrightScript test framework.
' Output format mirrors Rooibos so the /roku-unit-test skill can parse it.

function TR_NewSuite(name as string) as object
    return {
        name: name,
        passed: 0,
        failed: 0,
        details: []
    }
end function

sub TR_Check(suite as object, testName as string, condition as boolean)
    if condition then
        suite.passed++
        suite.details.Push("    [PASS] " + testName)
    else
        suite.failed++
        suite.details.Push("    [FAIL] " + testName)
    end if
end sub

sub TR_Equal(suite as object, testName as string, actual as dynamic, expected as dynamic)
    TR_Check(suite, testName, actual = expected)
end sub

sub TR_True(suite as object, testName as string, condition as boolean)
    TR_Check(suite, testName, condition)
end sub

sub TR_False(suite as object, testName as string, condition as boolean)
    TR_Check(suite, testName, not condition)
end sub

sub TR_PrintSuite(suite as object)
    print "ROOIBOS SUITE: " + suite.name
    for each line in suite.details
        print line
    end for
    print "  Passed: " + suite.passed.ToStr() + "  Failed: " + suite.failed.ToStr()
    print ""
end sub
