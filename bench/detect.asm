; DETECT: machine checks for BENCH.BAS.  Loaded at $7C00 (BENCH.BAS clears
; memory from $7C00 up); EXEC &H7C00 fills the table at $7E00.  Interrupts
; are off while it runs.  Runs on any 6809 or 6309 CoCo 1, 2 or 3.
;
;   $7E00     CPU: 0 6809, 1 6309
;   $7E01-02  loops of LOOP1 (15 cycles) in one video field
;   $7E03-04  scan lines in one video field (262 NTSC, 312 PAL)
;   $7E05     CoCo SDC answered at $FF42/$FF43 (only if $7E10 is 0)
;   $7E06     a WD17xx floppy controller's track register at $FF49 holds values
;   $7E07     CoCo 3 with 512K: RAM blocks $00 and $30 differ (only if $7E11)
;   $7E08-09  address just after "AUTOEXECBAS" in $C000-$DFFF (the DOS's name
;             follows it in HDB-DOS, FujiDOS), or 0
;   $7E0A-0B  address of "DISK EXTENDED COLOR BASIC" in $C000-$DFFF, or 0
;   $7E10     input, set by BENCH.BAS: 1 = don't probe $FF42 (a Becker port's
;             data register: a write there goes to the DriveWire server)
;   $7E11     input: 1 = a CoCo 3 (MMU at $FFA0)
        ORG     $7C00
RES     EQU     $7E00
START   PSHS    CC
        ORCC    #$50
; 6309: CLRD clears D.  A 6809 runs $10 $4F as CLRA, leaving B.
        LDD     #$FFFF
        FCB     $10,$4F         ; CLRD
        CLRA
        TSTB
        BNE     CPU1
        INCA
CPU1    STA     RES
; loops in one field: wait for the field sync flag (PIA0 CB1), count to the next
        LDA     $FF02           ; clear the flag
W1      TST     $FF03
        BPL     W1
        LDA     $FF02
        LDX     #0
LOOP1   LEAX    1,X             ; 5
        TST     $FF03           ; 7
        BPL     LOOP1           ; 3
        STX     RES+1
; scan lines in one field: horizontal sync flags (PIA0 CA1) between field syncs
        LDA     $FF02
W2      TST     $FF03
        BPL     W2
        LDA     $FF02
        LDA     $FF00
        LDX     #0
LOOP2   TST     $FF01           ; HSYNC FLAG?
        BPL     L2B
        LDA     $FF00           ; CLEAR IT
        LEAX    1,X
L2B     TST     $FF03
        BPL     LOOP2
        LDA     $FF02
        STX     RES+3
; CoCo SDC (from cocosdc-commander's FindSDC): $64 to the flash data register,
; then 0: bits 5 and 6 of the flash control register follow
        CLR     RES+5
        TST     RES+$10
        BNE     NOSDC
        LDA     #$64
        STA     $FF42
        LDB     $FF43
        CLR     $FF42
        EORB    $FF43
        CMPB    #$60
        BNE     NOSDC
        INC     RES+5
NOSDC
; WD17xx: its track register keeps what is written (put it back after)
        CLR     RES+6
        LDA     $FF49
        PSHS    A
        LDA     #$5A
        STA     $FF49
        NOP
        NOP
        CMPA    $FF49
        BNE     NOWD
        LDA     #$A5
        STA     $FF49
        NOP
        NOP
        CMPA    $FF49
        BNE     NOWD
        INC     RES+6
NOWD    PULS    A
        STA     $FF49
; CoCo 3 512K: blocks $00 and $30 are the same RAM in a 128K machine.  Use
; CPU block 2 ($4000), then put its usual block, $3A, back.
        CLR     RES+7
        TST     RES+$11
        BEQ     NO512
        LDA     #$30
        STA     $FFA2
        LDB     $4000           ; save block $30's byte
        PSHS    B
        CLR     $4000
        LDA     #$00
        STA     $FFA2
        LDB     $4000           ; save block $00's byte
        PSHS    B
        LDA     #$A5
        STA     $4000
        LDA     #$30
        STA     $FFA2
        LDA     $4000           ; $A5 IF THE SAME RAM
        CMPA    #$A5
        BEQ     IS128
        INC     RES+7
IS128   CLR     $FFA2           ; block $00: put its byte back
        PULS    B
        STB     $4000
        LDA     #$30
        STA     $FFA2
        PULS    B
        STB     $4000
        LDA     #$3A
        STA     $FFA2
NO512
; the DOS's strings
        LDY     #S1
        BSR     FIND
        BEQ     F1
        LEAX    11,X
F1      STX     RES+8
        LDY     #S2
        BSR     FIND
        STX     RES+10
        PULS    CC,PC
; find the string at Y (length first) in $C000-$DFFF: X its address, or 0 (Z set)
FIND    LDX     #$C000
FN1     LDB     ,Y
        PSHS    X,Y
        LEAY    1,Y
FN2     LDA     ,X+
        CMPA    ,Y+
        BNE     FN3
        DECB
        BNE     FN2
        PULS    X,Y             ; found
        CMPX    #0
        RTS
FN3     PULS    X,Y
        LEAX    1,X
        CMPX    #$E000-24
        BLO     FN1
        LDX     #0
        RTS
S1      FCB     11
        FCC     "AUTOEXECBAS"
S2      FCB     25
        FCC     "DISK EXTENDED COLOR BASIC"
        END     START
