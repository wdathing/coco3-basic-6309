"""Generate bench.bas, the BASIC speed benchmark.

Each test times itself with xroar's benchmark clock (machine-opt benchclock,
which run-bas.sh turns on) and reports milliseconds of real time, so results
compare across CPU speeds.  BASIC's TIMER can't be used: Super Extended BASIC
masks interrupts during its hi-res graphics commands, which stops TIMER.

usage: python3 tests/mkbench.py > tests/bench.bas
"""

# (name, BASIC line number, setup before timing, timed statements, after)
TESTS = [
    ('FOR', 1000, '', 'FORI=1TO6000:NEXT', ''),
    ('ARITH', 1010, 'X=0', 'FORI=1TO1500:X=X+I*2.5/3-1:NEXT', ''),
    ('GOSUB', 1020, '', 'FORI=1TO1000:GOSUB4001:NEXT', ''),
    ('STRING', 1030, '',
     'FORI=1TO400:A$=STR$(I)+"ABC":B$=MID$(A$,2,3)+LEFT$(A$,2):C$=RIGHT$(C$+B$,100):NEXT', ''),
    ('MATHFN', 1040, '', 'FORI=1TO300:X=SIN(I)+SQR(I)+LOG(I)+EXP(I/100)+ATN(I):NEXT', ''),
    ('ARRAY', 1050, 'X=0', 'FORI=1TO500:A(I)=I:NEXT:FORI=1TO500:X=X+A(I):NEXT', ''),
    ('VARS', 1060, '', 'FORI=1TO2000:ZZ=ZZ+1:NEXT', ''),
    ('PRINT32', 1070, 'CLS', 'FORI=1TO300:PRINT"HELLO WORLD";I:NEXT', ''),
    ('PRINT80', 1080, 'WIDTH80',
     'FORI=1TO300:PRINT"HELLO WORLD, THIS IS A LONGER LINE OF TEXT";I:NEXT', 'WIDTH32'),
    ('LINE', 1100, 'PMODE4,1:PCLS:SCREEN1,1',
     'FORI=0TO191STEP4:LINE(0,I)-(255,191-I),PSET:NEXT', ''),
    ('PCLS', 1110, '', 'FORI=1TO50:PCLS:NEXT', ''),
    ('CIRCLE', 1120, 'PCLS', 'FORI=4TO92STEP4:CIRCLE(128,96),I:NEXT', ''),
    ('PAINT', 1130, 'PCLS:CIRCLE(128,96),90', 'PAINT(128,96),1,1', 'SCREEN0,0'),
    ('HCLS', 1200, 'HSCREEN2', 'FORI=1TO30:HCLSIAND15:NEXT', ''),
    ('HLINE', 1210, 'HCLS0:HCOLOR1',
     'FORI=0TO191STEP2:HLINE(0,I)-(319,191-I),PSET:NEXT', ''),
    ('HBOX', 1220, 'HCLS0', 'FORI=1TO20:HLINE(I,I)-(319-I,191-I),PSET,BF:NEXT', ''),
    ('HCIRCLE', 1230, 'HCLS0', 'FORI=4TO92STEP4:HCIRCLE(160,96),I,IAND15:NEXT', ''),
    ('HDRAW', 1240, 'HCLS0', 'FORI=1TO20:HDRAW"BM100,50;C5;R80D60L80U60E20F20":NEXT', ''),
    ('HPAINT', 1250, 'HCLS0:HCIRCLE(160,96),80,2', 'HPAINT(160,96),3,2', ''),
    ('HPUT', 1260, 'HCLS0:HCOLOR7:HLINE(0,0)-(31,31),PSET,BF:HGET(0,0)-(31,31),1',
     'FORI=1TO100:X=I*2:HPUT(X,I)-(X+31,I+31),1,PSET:NEXT', ''),
    ('HGET', 1270, '', 'FORI=1TO100:HGET(I,I)-(I+31,I+31),1:NEXT', ''),
    ('HPRINT', 1280, '', 'FORI=1TO50:HPRINT(I/2,10),"HELLO WORLD":NEXT', 'HSCREEN0'),
]

L = []
a = L.append
a('10 CLEAR2000,&H6FFF:DIMA(500):ONERRGOTO9900')
a('15 DEFFNC(Z)=PEEK(&HFF70)*16777216+PEEK(&HFF71)*65536+PEEK(&HFF72)*256+PEEK(&HFF73)')
a('20 HBUFF1,600')
# P: where the next result goes; RSLT and the end mark are written last
a('25 I=0:T=0:X=0:C0=0:P=&H7004:N$="":R$=""')
# 40 variables ahead of ZZ, so VARS measures a realistic variable search
vs = [c1 + c2 for c1 in 'ABCDEFGHIJ' for c2 in 'ABCD']
a('30 ' + ':'.join(v + '=1' for v in vs) + ':ZZ=0')
a('100 GOSUB1990')  # the GOTO test, which comes back through 2997
a('110 ' + ':'.join(f'GOSUB{n}' for _, n, _, _, _ in TESTS[:12]))
a('120 ' + ':'.join(f'GOSUB{n}' for _, n, _, _, _ in TESTS[12:]))
a('130 GOTO9950')
for name, n, setup, timed, after in TESTS:
    parts = ([setup] if setup else []) + ['C0=FNC(0)', timed,
             'T=FNC(0)-C0'] + ([after] if after else []) + [f'N$="{name}"', 'GOSUB9800', 'RETURN']
    a(f'{n} ' + ':'.join(parts))
# GOTO: a backward jump that searches from the start of the program and a
# forward jump over 150 lines, 500 times each
a('1990 I=0:C0=FNC(0):GOTO2995')
a('2995 I=I+1:IFI<500THEN3999')
a('2997 T=FNC(0)-C0:N$="GOTO":GOSUB9800:RETURN')
for n in range(3000, 3300, 2):
    a(f'{n} REM PADDING SO LINE SEARCHES LOOK LIKE A REAL PROGRAM')
a('3999 GOTO2995')
a('4001 RETURN')
# Each result goes straight to memory: all of them won't fit in one string.
# Milliseconds from 0.895MHz cycles.
a('9800 R$=N$+"="+MID$(STR$(INT(T/894.886+.5)),2)+" "')
a('9810 FORJ=1TOLEN(R$):POKEP,ASC(MID$(R$,J,1)):P=P+1:NEXT:RETURN')
a('9900 N$="ERR":T=ERNO*894.886:GOSUB9800:N$="LINE":T=ERLIN*894.886:GOSUB9800')
a('9950 HSCREEN0:SCREEN0,0:POKEP,47:M=&H7000:POKEM,82:POKEM+1,83:POKEM+2,76:POKEM+3,84')
a('9970 POKE&H7FF0,32:POKE&H7FF1,254:EXEC&H7FF0')
for line in L:
    assert len(line) < 249, line
print('\n'.join(L))
