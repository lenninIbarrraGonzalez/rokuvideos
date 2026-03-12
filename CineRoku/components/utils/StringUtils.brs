' CineRoku — Utilidades de cadenas compartidas

' Formatea un float con el número de decimales indicado
' Ejemplo: FormatFloat(7.5, 1) → "7.5"
function FormatFloat(value as float, decimals as integer) as string
    multiplier = 1
    for i = 1 to decimals
        multiplier = multiplier * 10
    end for
    intPart = Int(value)
    fracPart = Int((value - intPart) * multiplier)
    return intPart.ToStr() + "." + fracPart.ToStr()
end function
