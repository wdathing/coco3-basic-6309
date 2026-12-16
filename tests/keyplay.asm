; KEYPLAY: A KEY PLAYER FOR TESTS (SCREENEDIT.BAS CARRIES IT AS HEX)
; KEY PLAYER: EACH 8TH IRQ, ONE SCRIPT BYTE AT (PTR): K PRESSES KEY K,
; K+$80 RELEASES IT, $FE WAITS, $FF ENDS.  INSTALL BY EXEC &H7400.
        ORG   $7400
INST    LDX   $10D
        STX   OLD+1
        LDX   #TICK
        STX   $10D
        RTS
TICK    DEC   CNT
        BNE   OUT
        LDA   #8
        STA   CNT
        LDX   PTR
        LDA   ,X
        CMPA  #$FF
        BEQ   OUT
        LEAX  1,X
        STX   PTR
        CMPA  #$FE
        BEQ   OUT
        TSTA
        BMI   REL
        STA   $FF75
        BRA   OUT
REL     ANDA  #$7F
        STA   $FF76
OUT     JMP   >$0000
OLD     EQU   OUT
CNT     FCB   4
PTR     FDB   $7500
