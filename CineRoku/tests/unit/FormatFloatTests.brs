' Tests for FormatFloat helper (MovieDetailPanel.brs)
' Re-implements the pure function locally to avoid init() conflicts.

function RunFormatFloatTests() as object
    s = TR_NewSuite("FormatFloat Tests")

    TR_Equal(s, "7.5 with 1 decimal", FF_FormatFloat(7.5, 1), "7.5")
    TR_Equal(s, "starRating 75 → 7.5", FF_FormatFloat(75 / 10.0, 1), "7.5")
    TR_Equal(s, "10.0 with 1 decimal", FF_FormatFloat(10.0, 1), "10.0")
    TR_Equal(s, "0.0 with 1 decimal", FF_FormatFloat(0.0, 1), "0.0")
    TR_Equal(s, "starRating 0 → 0.0", FF_FormatFloat(0 / 10.0, 1), "0.0")

    return s
end function

' Exact copy of FormatFloat from MovieDetailPanel.brs
function FF_FormatFloat(value as float, decimals as integer) as string
    multiplier = 1
    for i = 1 to decimals
        multiplier = multiplier * 10
    end for
    intPart = Int(value)
    fracPart = Int((value - intPart) * multiplier)
    return intPart.ToStr() + "." + fracPart.ToStr()
end function
