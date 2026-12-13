; OPTEST: run the 6309 instructions the code bank's number reader (BNUM) uses
; on fixed inputs, in emulation mode and in native mode, and call BASIC's own
; number reader on "3000" and "500".  EXEC &H7000 fills:
;   $7800-$783F  the tests in emulation mode, 4 bytes each
;   $7840-$787F  the same tests in native mode
;   $7880-$7884  BASIC's reader on "3000": FP0EXP, FPA0 (4 bytes)
;   $7885-$7889  BASIC's reader on "500"
; OPTEST.BAS prints them.  Stock values: run it in XRoar.
        PRAGMA  6309
        ORG     $7000
FP0EXP  EQU     $4F
FPA0    EQU     $50
GETCCH  EQU     $A5
CHARAD  EQU     $A6
LBD12   EQU     $BD12

START   PSHS    CC,DP,D,X,Y,U
        CLRA
        TFR     A,DP
        PSHSW
        LDMD    #$00            ; EMULATION MODE
        LDU     #$7800
        BSR     TESTS
        LDMD    #$01            ; NATIVE MODE
        LDU     #$7840
        BSR     TESTS
        LDMD    #$00
        LDD     CHARAD          ; BASIC'S READER ON "3000" AND "500"
        PSHS    D
        LDX     #S3000
        LDU     #$7880
        BSR     READ
        LDX     #S500
        LDU     #$7885
        BSR     READ
        PULS    D
        STD     CHARAD
        PULSW
        PULS    CC,DP,D,X,Y,U,PC

READ    STX     CHARAD
        JSR     GETCCH          ; A = 1ST CHARACTER, CARRY SET IF A DIGIT
        JSR     LBD12
        LDA     FP0EXP
        STA     ,U+
        LDQ     FPA0
        STQ     ,U
        RTS

; EACH TEST LEAVES 4 BYTES AT U AND MOVES U ON 4
TESTS
; 0: LDQ IMMEDIATE, STQ
        LDQ     #$0000012C
        STQ     ,U++
        LEAU    2,U
; 1: ADDR W,W / ADCR D,D (TIMES 2): $12C -> $258
        LDQ     #$0000012C
        ADDR    W,W
        ADCR    D,D
        STQ     ,U++
        LEAU    2,U
; 2: THE SAME, CARRYING FROM W INTO D: $8000 -> $10000
        LDQ     #$00008000
        ADDR    W,W
        ADCR    D,D
        STQ     ,U++
        LEAU    2,U
; 3: BNUM'S TIMES 10 PLUS A DIGIT, EXACTLY: $12C, DIGIT 0 -> $BB8
        CLRA
        CLRB
        PSHS    D               ; THE DIGIT
        LDQ     #$0000012C
        ADDR    W,W
        ADCR    D,D             ; TIMES 2
        PSHSW
        PSHS    D
        ADDR    W,W
        ADCR    D,D
        ADDR    W,W
        ADCR    D,D             ; TIMES 8
        ADDW    2,S
        ADCD    ,S++            ; TIMES 10
        LEAS    2,S
        ADDW    ,S++
        ADCD    #0              ; PLUS THE DIGIT
        STQ     ,U++
        LEAU    2,U
; 4: ADCD #0 WITH CARRY SET: 5 -> 6; THEN CC
        LDD     #5
        ORCC    #$01
        ADCD    #0
        STD     ,U++
        TFR     CC,A
        ANDA    #$0F
        STA     ,U+
        CLR     ,U+
; 5: LDQ'S Z FLAG FOR 0, $00010000, $00000001 (CC & $0F EACH)
        LDQ     #0
        TFR     CC,A
        ANDA    #$0F
        STA     ,U+
        LDQ     #$00010000
        TFR     CC,A
        ANDA    #$0F
        STA     ,U+
        LDQ     #$00000001
        TFR     CC,A
        ANDA    #$0F
        STA     ,U+
        CLR     ,U+
; 6: CMPD #$1999 AND CMPW #$9998 WITH Q = $00000BB8 (CC & $0F EACH)
        LDQ     #$00000BB8
        CMPD    #$1999
        TFR     CC,A
        ANDA    #$0F
        STA     ,U+
        CMPW    #$9998
        TFR     CC,A
        ANDA    #$0F
        STA     ,U+
        CLR     ,U+
        CLR     ,U+
; 7: LDQ / STQ DIRECT (FPA0)
        LDQ     #$12345678
        STQ     <FPA0
        CLRD
        CLRW
        LDQ     <FPA0
        STQ     ,U++
        LEAU    2,U
; 8: TFR E,B / TFR F,E / CLRF ON $00000BB8 -> $000BB800
        LDQ     #$00000BB8
        TFR     B,A
        TFR     E,B
        TFR     F,E
        CLRF
        STQ     ,U++
        LEAU    2,U
; 9: BNUM9: $00000BB8 TO A MANTISSA (4 BYTES) ...
        LDQ     #$00000BB8
        BSR     NORM
        STQ     ,U++
        LEAU    2,U
; 10: ... AND ITS EXPONENT, THEN THE SAME FOR $000001F4 (500)
        TFR     X,D
        STB     ,U+
        LDQ     #$000001F4
        BSR     NORM
        TFR     X,D
        STB     ,U+
        STE     ,U+
        STF     ,U+
; 11: PSHSW / PULSW
        LDW     #$A55A
        PSHSW
        CLRW
        PULSW
        STW     ,U++
        CLR     ,U+
        CLR     ,U+
        RTS

; BNUM9 FROM THE ROM: Q TO A MANTISSA IN Q, EXPONENT IN X
NORM    LDX     #$A0
        TSTA                    ; (LDQ SET THE FLAGS IN THE ROM: Q IS NOT 0 HERE)
NORMA   TSTA
        BNE     NORMC
        TFR     B,A
        TFR     E,B
        TFR     F,E
        CLRF
        LEAX    -8,X
        BRA     NORMA
NORMB   ADDR    W,W
        ADCR    D,D
        LEAX    -1,X
NORMC   BPL     NORMB
        RTS

S3000   FCC     "3000"
        FCB     0
S500    FCC     "500"
        FCB     0
        END     START
