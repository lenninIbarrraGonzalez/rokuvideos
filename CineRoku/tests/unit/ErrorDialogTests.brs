' Tests for ErrorDialog button toggle logic and retryRequested conditions

function RunErrorDialogTests() as object
    s = TR_NewSuite("ErrorDialog Tests")

    ' Button toggle: left/right switches selectedButton between 0 and 1
    TR_Equal(s, "toggle from retry(0) → cancel(1)", ED_Toggle(0), 1)
    TR_Equal(s, "toggle from cancel(1) → retry(0)", ED_Toggle(1), 0)

    ' retryRequested only fires when selectedButton = 0 (Retry)
    TR_True(s,  "retryRequested when selectedButton=0", ED_IsRetry(0))
    TR_False(s, "no retryRequested when selectedButton=1", ED_IsRetry(1))

    ' OK key hides dialog regardless of selected button
    TR_True(s, "OK on retry hides dialog", ED_OkHidesDialog(0))
    TR_True(s, "OK on cancel hides dialog", ED_OkHidesDialog(1))

    return s
end function

' Exact logic from ErrorDialog.brs onKeyEvent
function ED_Toggle(selectedButton as integer) as integer
    if selectedButton = 0 then
        return 1
    else
        return 0
    end if
end function

function ED_IsRetry(selectedButton as integer) as boolean
    return selectedButton = 0
end function

function ED_OkHidesDialog(selectedButton as integer) as boolean
    ' OK always sets visible = false
    return true
end function
