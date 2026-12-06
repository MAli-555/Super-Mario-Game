; --------------------------------------
; data.asm: game flow
; --------------------------------------

; --- game flow ---
stateTimer      dw 0                ; frames in the current state
winPhase        db WIN_SLIDE        ; slide or walk after the flag
levelBonus      dw 0                ; time bonus given at the end
