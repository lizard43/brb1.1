; ============================================================================
; BLUE RAM BASIC 1.1 - BALLY ASTROCADE
; RE disassembly version: v20260829
; ============================================================================
;
; ROM image:    brbsic11.bin
; ROM mapping:  $2000-$3FFF
; ROM size:     8192 bytes
; CRC32:        4DA03DFE
; SHA-1:        9C6759075C2E99D261D0B48B49983AE195D8FDA4
;
; Written by Jay Fenton and John Perkins, (C) 1982 Perkins Engineering, Inc.
; Derived from Hot Rod Bally BASIC and Bally BASIC, with ancestry in Li-Chen
; Wang's Palo Alto Tiny BASIC.
;
; Routine and RAM names follow Richard C. Degler's Blue RAM BASIC disassembly,
; Ken Lill's memory allocation, and Jay Fenton's AstroBASIC source where those
; names agree with the BRB 1.1 ROM and its call graph. Unidentified locations
; retain address-based labels.
;
; Assemble with zmac v1.3:
;     zmac -i -m blue_ram_basic_1_1.asm
;
; The resulting blue_ram_basic_1_1.bin is byte-identical to the
; brbsic11.bin image identified above.
; ============================================================================

        NOLIST

TSTC    MACRO   CHAR,TARGET
        CALL    TEST_CHARACTER
        DB      CHAR
        DB      (TARGET-$)-1
        ENDM

SYSTEM  MACRO   SELECTOR
        RST     $38
        DB      SELECTOR
        ENDM

; Blue RAM INS8154 I/O registers and individually addressed port bits.
BLUERAM_PORT_A_DATA             EQU     $A0
BLUERAM_PORT_B_DATA             EQU     $A1
BLUERAM_PORT_A_DIRECTION        EQU     $A2
BLUERAM_PORT_B_DIRECTION        EQU     $A3
BLUERAM_PORT_A_BIT6             EQU     $86
BLUERAM_PORT_B_BIT0_CLEAR       EQU     $88
BLUERAM_PORT_B_BIT5_CLEAR       EQU     $8D
BLUERAM_PORT_B_BIT0_SET         EQU     $98
BLUERAM_PORT_B_BIT5_SET         EQU     $9D

; Expanded-memory allocation used by BRB 1.1.
PROGRAM_BASE                     EQU     $6000
DEFAULT_PROGRAM_LIMIT            EQU     $6C1E
TAPINS                           EQU     $6C20   ; 300-baud ring-buffer insert pointer
TAPEXT                           EQU     $6C21   ; 300-baud ring-buffer extract pointer
TAPBUF                           EQU     $6C22   ; 48-byte 300-baud input ring buffer
RANDOM_SEED                      EQU     $6C52
KEYBOARD_BUFFER_POINTERS         EQU     $6C56
KEYBOARD_BUFFER                  EQU     $6C58
LAST_KEY                         EQU     $6C80
HALT_FLAG                        EQU     $6C81
PROGRAM_END_PLUS_2               EQU     $6C82
CURSOR_ENABLE                    EQU     $6C84
KEYBOARD_SCAN_TIMER              EQU     $6C85
PRINT_NOTE_TIMER                 EQU     $6C86
PRINT_NOTE_MASTER_OSC            EQU     $6C88
PRINT_NOTE_VALUE                 EQU     $6C89
PRINT_NOTE_ACCIDENTAL            EQU     $6C8A
WINDOW_POINTER                   EQU     $6C8B
LINE_MATH_WORK                   EQU     $6C8D
LINE_GRAPHICS_WORK               EQU     $6C91
LINE_EDIT_STATE                  EQU     $6C93
EDPTR                            EQU     $6C94   ; line-editor buffer pointer
CIRCLE_WORK                      EQU     $6C96   ; three-word CIRCLE workspace, $6C96-$6C9B
NLLNLN                           EQU     $6C9C   ; automatic-line-number conversion work word
NLLNCT                           EQU     $6C9E   ; automatic-line-number digit count
NLLNZS                           EQU     $6C9F   ; automatic-line-number zero-suppression state
PREVIOUS_LINE_NUMBER             EQU     $6CA0
LARGE_FONT_DESCRIPTOR            EQU     $6CA2
KEY_DEBOUNCE_TRACKER             EQU     $6CA9
ONE_LETTER_VARIABLES             EQU     $6CAA
DEVVAR                           EQU     $6CDE   ; two-letter device-variable block
TWO_LETTER_VARIABLES             EQU     DEVVAR
DEVCL0                           EQU     $6CDE   ; BC: background color
DEVCL1                           EQU     $6CE0   ; FA: foreground color A
DEVCL2                           EQU     $6CE2   ; FB: foreground color B
DEVCL3                           EQU     $6CE4   ; FC: foreground color C
DEVGRFW                          EQU     $6CE6   ; XR: graphics-window right; block start
DEVGRXR                          EQU     DEVGRFW
DEVGRXL                          EQU     $6CE8   ; XL: graphics-window left
DEVGRYT                          EQU     $6CEA   ; YT: graphics-window top
DEVGRYB                          EQU     $6CEC   ; YB: graphics-window bottom
DEVTEM                           EQU     $6CEE   ; NT low byte: note interval
BRBMODE                          EQU     $6CEF   ; NT high byte: Blue RAM mode flags
VDMX                             EQU     $6CF0   ; CX: current screen X coordinate
VDMY                             EQU     $6CF2   ; CY: current screen Y coordinate
DEVCCOL                          EQU     $6CF4   ; CC: character color mode
DEVLCHR                          EQU     $6CF6   ; LC: last character printed
DEVCFNT                          EQU     $6CF8   ; CF: character-font descriptor
DEVCWIN                          EQU     $6CFA   ; CR: text-window right; block start
DEVCHWR                          EQU     DEVCWIN
DEVCHWL                          EQU     $6CFC   ; CL: text-window left
DEVCHWT                          EQU     $6CFE   ; CT: text-window top
DEVCHWB                          EQU     $6D00   ; CB: text-window bottom
DEVNBAS                          EQU     $6D02   ; NB: numeric output base
OLDXY                            EQU     $6D04   ; XY: saved vector-draw coordinates
REMAIN                           EQU     $6D06   ; RM: last division remainder
INTERPRETER_ARGUMENTS            EQU     $6D08
CHMODE                           EQU     $6D1A   ; I/O channel: 0 K/V, 1 T/V, 2 K/T, 6 K/P
CURRNT                           EQU     $6D1B   ; current program-line pointer
STKGOS                           EQU     $6D1D   ; GOSUB stack pointer
STKINP                           EQU     $6D1F   ; INPUT stack pointer
VARNXT                           EQU     STKINP  ; NEXT variable pointer
LOPVAR                           EQU     $6D21   ; FOR variable address
LOPINC                           EQU     $6D23   ; FOR STEP value
LOPLMT                           EQU     $6D25   ; FOR TO limit
LOPLN                            EQU     $6D27   ; FOR line pointer
LOPPT                            EQU     $6D29   ; FOR text pointer
LINE_BUFFER                      EQU     $6D2C
USER_OP_VECTOR                   EQU     $6DCC
USER_BACKGROUND_VECTOR           EQU     $6DCF
USER_RESET_VECTOR                EQU     $6DD2
USER_RST3_VECTOR                 EQU     $6DD5
USER_OUTPUT_TRAP_VECTOR          EQU     $6DD8
STKLMT                           EQU     $6DEC   ; lower limit checked before loop-state pushes
STACKP                           EQU     $6FFC   ; initialized Z80 stack pointer
PROGRAM_START_POINTER            EQU     $6FFC
PROGRAM_LIMIT_POINTER            EQU     $6FFE

; BRBMODE bit assignments from the upper byte of the NT system variable.
BRBMODE_RAW_CONTROL_BIT          EQU     0
BRBMODE_PRINTER_RAW_TOKEN_BIT    EQU     1
BRBMODE_USER_OUTPUT_TRAP_BIT     EQU     2
BRBMODE_PRINTER_ENABLE_BIT       EQU     3
BRBMODE_SCREEN_SUPPRESS_BIT      EQU     4
BRBMODE_USER_BACKGROUND_BIT      EQU     5
BRBMODE_BACKGROUND_SOUND_BIT     EQU     6
BRBMODE_FULL_KEYBOARD_BIT        EQU     7

        LIST
        ORG     $2000


; ============================================================================
; CARTRIDGE ENTRY AND INITIALIZATION
; ============================================================================

CARTRIDGE_ENTRY:
        JP BRB_COLD_START                       ; $2000  C3 97 3B
; Rotate HL left B times, preserving a wrapped high bit in bit 0. The
; right-arrow arithmetic operator enters here for a negative shift count.
ROTLEFT:
        ADD HL,HL                               ; $2003  29
        JR NC,ROTOK                             ; $2004  30 01
        INC L                                   ; $2006  2C
ROTOK:
        DJNZ ROTLEFT                            ; $2007  10 FA
        JP L2636                                ; $2009  C3 36 26
        NOP                                     ; $200C  00

USER_RST3_TRAMPOLINE:
        JP USER_RST3_VECTOR                     ; $200D  C3 D5 6D
CARTRIDGE_SERVICE_VECTORS:
        DW      TAPEINT                         ; 300-baud tape/light-pen interrupt
        DW      TBIINT                          ; vertical-screen interpreter interrupt

; Cold initialization: RAM test/clear, program bounds, vectors, colors, and interpreter state.
BRB_INITIALIZE:
        DI                                      ; $2014  F3
        LD SP,STACKP                            ; $2015  31 FC 6F
        IN A,($0014)                            ; $2018  DB 14
        BIT $04,A                               ; $201A  CB 67
        JP NZ,USER_RESET_VECTOR                 ; $201C  C2 D2 6D
        AND A                                   ; $201F  A7
        JR NZ,L2087                             ; $2020  20 65
        OUT ($00C0),A                           ; $2022  D3 C0
        LD HL,$4000                             ; $2024  21 00 40
L2027:
        LD (HL),A                               ; $2027  77
        INC HL                                  ; $2028  23
        BIT $04,H                               ; $2029  CB 64
        JR Z,L2027                              ; $202B  28 FA
        LD HL,$6000                             ; $202D  21 00 60
L2030:
        LD (HL),A                               ; $2030  77
        INC HL                                  ; $2031  23
        BIT $04,H                               ; $2032  CB 64
        JR Z,L2030                              ; $2034  28 FA
        LD HL,$6000                             ; $2036  21 00 60
        LD (PROGRAM_START_POINTER),HL           ; $2039  22 FC 6F
        LD HL,DEFAULT_PROGRAM_LIMIT             ; $203C  21 1E 6C
        LD (PROGRAM_LIMIT_POINTER),HL           ; $203F  22 FE 6F
        OUT ($000C),A                           ; $2042  D3 0C
        LD ($0FFF),A                            ; $2044  32 FF 0F
        SYSTEM $00                              ; $2047  FF 00
INITIALIZATION_INTPC_PROGRAM:
        DB      $17,$CA,$2C,$08                 ; DO SETOUT: height, border, interrupts
        DB      $15                             ; DO EMUSIC: silence sound
        DB      $7B,$47                         ; DO SETB: initial note oscillator
        DW      PRINT_NOTE_MASTER_OSC
        DB      $5F                             ; DO MOVE: default device variables
        DW      DEVVAR,$0026,DEFAULT_DEVICE_VALUES
        DB      $5F                             ; DO MOVE: large-font descriptor
        DW      LARGE_FONT_DESCRIPTOR,$0005,LARGE_FONT_INITIAL_DATA
        DB      $7D                             ; DO SETW: initial window pointer
        DW      DEVGRFW,WINDOW_POINTER
        DB      $02                             ; XINTC: leave macro interpreter

INITIALIZATION_CONTINUE:
        LD HL,($020B)                           ; $2066  2A 0B 02
        LD ($6CA7),HL                           ; $2069  22 A7 6C
        LD HL,$4A50                             ; $206C  21 50 4A
        LD (RANDOM_SEED),HL                     ; $206F  22 52 6C
        LD HL,$4B50                             ; $2072  21 50 4B
        LD ($6C54),HL                           ; $2075  22 54 6C
        CALL L34BC                              ; $2078  CD BC 34
        LD HL,(PROGRAM_START_POINTER)           ; $207B  2A FC 6F
        LD (HL),$FF                             ; $207E  36 FF
        INC HL                                  ; $2080  23
        LD (HL),$FF                             ; $2081  36 FF
        INC HL                                  ; $2083  23
        LD (PROGRAM_END_PLUS_2),HL              ; $2084  22 82 6C
L2087:
        LD A,$FF                                ; $2087  3E FF
        CALL L2156                              ; $2089  CD 56 21
        LD DE,$20AD                             ; $208C  11 AD 20
        CALL L3AA7                              ; $208F  CD A7 3A
        JP L21B5                                ; $2092  C3 B5 21
L2095:
        CALL L2156                              ; $2095  CD 56 21
L2098:
        CALL L3427                              ; $2098  CD 27 34
        XOR A                                   ; $209B  AF
L209C:
        LD (HALT_FLAG),A                        ; $209C  32 81 6C
L209F:
        CALL HOOK_NOOP_0                        ; $209F  CD 9E 3B
        CALL PRINT_CR                           ; $20A2  CD 65 39
        JP CMD_STOP                             ; $20A5  C3 C0 21
LARGE_FONT_INITIAL_DATA:
        DB      $20,$05,$07,$06,$08             ; base, width, height, bytes/row, rows
SIGN_ON_TEXT:
        DB      $20,$42,$4C,$55,$45,$20,$52,$41,$4D,$20
        DB      $42,$41,$53,$49,$43,$20,$31,$2E,$31,$0D ; ' BLUE RAM BASIC 1.1', CR

; Vertical-screen interrupt: keyboard timer, music timer, color registers,
; background hook, and keyboard service.
TBIINT:
        PUSH AF                                 ; $20C1  F5
        PUSH BC                                 ; $20C2  C5
        PUSH DE                                 ; $20C3  D5
        PUSH HL                                 ; $20C4  E5
        LD HL,$6C85                             ; $20C5  21 85 6C
        LD A,(HL)                               ; $20C8  7E
        AND A                                   ; $20C9  A7
        JR Z,TBIN0                              ; $20CA  28 01
        DEC (HL)                                ; $20CC  35
; Process the print-note timer and load pending sound parameters.
TBIN0:
        INC HL                                  ; $20CD  23
        LD A,(HL)                               ; $20CE  7E
        AND A                                   ; $20CF  A7
        JR Z,L20DA                              ; $20D0  28 08
        DEC (HL)                                ; $20D2  35
        JR NZ,L20F4                             ; $20D3  20 1F
        XOR A                                   ; $20D5  AF
        OUT ($0011),A                           ; $20D6  D3 11
        JR L20F2                                ; $20D8  18 18
L20DA:
        INC HL                                  ; $20DA  23
        OR (HL)                                 ; $20DB  B6
        JR Z,L20F4                              ; $20DC  28 16
        DEC HL                                  ; $20DE  2B
        LD (HL),A                               ; $20DF  77
        INC HL                                  ; $20E0  23
        LD (HL),$00                             ; $20E1  36 00
        INC HL                                  ; $20E3  23
        LD A,(HL)                               ; $20E4  7E
        OUT ($0010),A                           ; $20E5  D3 10
        LD (HL),$47                             ; $20E7  36 47
        INC HL                                  ; $20E9  23
        LD A,(HL)                               ; $20EA  7E
        OUT ($0011),A                           ; $20EB  D3 11
        AND A                                   ; $20ED  A7
        JR Z,L20F4                              ; $20EE  28 04
        LD A,$0F                                ; $20F0  3E 0F
L20F2:
        OUT ($0016),A                           ; $20F2  D3 16
L20F4:
        LD A,(DEVCL0)                           ; $20F4  3A DE 6C
        OUT ($0004),A                           ; $20F7  D3 04
        LD A,(DEVCL1)                           ; $20F9  3A E0 6C
        OUT ($0005),A                           ; $20FC  D3 05
        LD A,(DEVCL2)                           ; $20FE  3A E2 6C
        OUT ($0006),A                           ; $2101  D3 06
        LD A,(DEVCL3)                           ; $2103  3A E4 6C
        OUT ($0007),A                           ; $2106  D3 07
        CALL HOOK_BACKGROUND_SERVICE            ; $2108  CD A1 3B
        POP HL                                  ; $210B  E1
        POP DE                                  ; $210C  D1
        POP BC                                  ; $210D  C1
        JR L2146                                ; $210E  18 36
; 300-baud cassette input in the Astrocade light-pen interrupt slot.
TAPEINT:
        PUSH AF                                 ; $2110  F5
        EXX                                     ; $2111  D9
        IN A,($0012)                            ; $2112  DB 12
        RRA                                     ; $2114  1F
        LD A,C                                  ; $2115  79
        RRA                                     ; $2116  1F
        LD C,A                                  ; $2117  4F
        LD A,B                                  ; $2118  78
        AND A                                   ; $2119  A7
        JP M,L2127                              ; $211A  FA 27 21
        JR NZ,L2130                             ; $211D  20 11
        BIT $07,C                               ; $211F  CB 79
        JR NZ,L2142                             ; $2121  20 1F
        LD B,$08                                ; $2123  06 08
        JR L2142                                ; $2125  18 1B
L2127:
        INC B                                   ; $2127  04
        BIT $07,C                               ; $2128  CB 79
        JR NZ,L2142                             ; $212A  20 16
        LD B,$FC                                ; $212C  06 FC
        JR L2142                                ; $212E  18 12
L2130:
        DJNZ L2142                              ; $2130  10 10
        LD HL,(TAPINS)                          ; $2132  2A 20 6C
        LD A,L                                  ; $2135  7D
        CALL L2149                              ; $2136  CD 49 21
        CP H                                    ; $2139  BC
        JR Z,L2142                              ; $213A  28 06
        LD (TAPINS),A                           ; $213C  32 20 6C
        LD H,$6C                                ; $213F  26 6C
        LD (HL),C                               ; $2141  71
L2142:
        EXX                                     ; $2142  D9
        CALL HOOK_NOOP_1                        ; $2143  CD A4 3B
L2146:
        POP AF                                  ; $2146  F1
        EI                                      ; $2147  FB
        RET                                     ; $2148  C9
L2149:
        INC A                                   ; $2149  3C
        CP $52                                  ; $214A  FE 52
        RET NZ                                  ; $214C  C0
        LD A,$22                                ; $214D  3E 22
        RET                                     ; $214F  C9
CMD_COLON_RETURN:
        CALL L2156                              ; $2150  CD 56 21
        JP FINISH_STATEMENT                     ; $2153  C3 60 24
L2156:
        IN A,($0012)                            ; $2156  DB 12
        AND $02                                 ; $2158  E6 02
        JR NZ,L2156                             ; $215A  20 FA
        LD (CHMODE),A                           ; $215C  32 1A 6D
        JR INITIALIZE_INTERPRETER_STATE         ; $215F  18 03
        NOP                                     ; $2161  00
        NOP                                     ; $2162  00
        NOP                                     ; $2163  00
INITIALIZE_INTERPRETER_STATE:
        DI                                      ; $2164  F3
        IM $02                                  ; $2165  ED 5E
        LD A,$20                                ; $2167  3E 20
        LD I,A                                  ; $2169  ED 47
        LD A,$08                                ; $216B  3E 08
        OUT ($000E),A                           ; $216D  D3 0E
        LD A,$C8                                ; $216F  3E C8
        OUT ($000F),A                           ; $2171  D3 0F
        LD A,$12                                ; $2173  3E 12
        OUT ($000D),A                           ; $2175  D3 0D
        EI                                      ; $2177  FB
        RET                                     ; $2178  C9
L2179:
        DI                                      ; $2179  F3
        LD HL,$2222                             ; $217A  21 22 22
        LD (TAPINS),HL                          ; $217D  22 20 6C
        EXX                                     ; $2180  D9
        XOR A                                   ; $2181  AF
        LD (DEVTEM),A                           ; $2182  32 EE 6C
        INC A                                   ; $2185  3C
        LD (CHMODE),A                           ; $2186  32 1A 6D
        LD B,$FC                                ; $2189  06 FC
        EXX                                     ; $218B  D9
        LD A,$18                                ; $218C  3E 18
        OUT ($000E),A                           ; $218E  D3 0E
        EI                                      ; $2190  FB
        RET                                     ; $2191  C9
L2192:
        LD A,H                                  ; $2192  7C
        LD C,L                                  ; $2193  4D
        LD B,$10                                ; $2194  06 10
        LD HL,$00                               ; $2196  21 00 00
L2199:
        SLA C                                   ; $2199  CB 21
        RLA                                     ; $219B  17
        ADC HL,HL                               ; $219C  ED 6A
        INC C                                   ; $219E  0C
        SBC HL,DE                               ; $219F  ED 52
        JR NC,L21A5                             ; $21A1  30 02
        DEC C                                   ; $21A3  0D
        ADD HL,DE                               ; $21A4  19
L21A5:
        DJNZ L2199                              ; $21A5  10 F2
        LD B,A                                  ; $21A7  47
        RET                                     ; $21A8  C9
L21A9:
        LD B,A                                  ; $21A9  47
        LD A,H                                  ; $21AA  7C
        OR L                                    ; $21AB  B5
        JP Z,L2636                              ; $21AC  CA 36 26
        CALL L29B4                              ; $21AF  CD B4 29
        JP L29BE                                ; $21B2  C3 BE 29
L21B5:
        LD A,$25                                ; $21B5  3E 25
        LD (VDMY),A                             ; $21B7  32 F2 6C
        CALL FN_SMALL_FONT                      ; $21BA  CD CA 32
        LD (DEVCFNT),HL                         ; $21BD  22 F8 6C
; STOP statement. Return control to the immediate-mode command loop.
CMD_STOP:
        CALL HOOK_NOOP_2                        ; $21C0  CD A7 3B
L21C3:
        LD SP,STACKP                            ; $21C3  31 FC 6F
        LD HL,$21CD                             ; $21C6  21 CD 21
        LD (CURRNT),HL                          ; $21C9  22 1B 6D
        LD HL,$00                               ; $21CC  21 00 00
        LD (LOPVAR),HL                          ; $21CF  22 21 6D
        LD (STKGOS),HL                          ; $21D2  22 1D 6D
L21D5:
        LD A,$3E                                ; $21D5  3E 3E
        CALL L2288                              ; $21D7  CD 88 22
        PUSH DE                                 ; $21DA  D5
        LD DE,$6D2C                             ; $21DB  11 2C 6D
        LD A,(DE)                               ; $21DE  1A
        CP $3E                                  ; $21DF  FE 3E
        JR NZ,L21E4                             ; $21E1  20 01
        INC DE                                  ; $21E3  13
L21E4:
        CALL TSTNUM                             ; $21E4  CD 50 3A
        CALL IGNORE_SPACES                      ; $21E7  CD 36 3A
        LD A,H                                  ; $21EA  7C
        OR L                                    ; $21EB  B5
        POP BC                                  ; $21EC  C1
        JP Z,HOOK_EXECUTE_STATEMENT             ; $21ED  CA B3 3B
L21F0:
        LD (PREVIOUS_LINE_NUMBER),HL            ; $21F0  22 A0 6C
        DEC DE                                  ; $21F3  1B
        LD A,H                                  ; $21F4  7C
        LD (DE),A                               ; $21F5  12
        DEC DE                                  ; $21F6  1B
        LD A,L                                  ; $21F7  7D
        LD (DE),A                               ; $21F8  12
        PUSH BC                                 ; $21F9  C5
        PUSH DE                                 ; $21FA  D5
        LD A,C                                  ; $21FB  79
        SUB E                                   ; $21FC  93
        PUSH AF                                 ; $21FD  F5
        CALL L223C                              ; $21FE  CD 3C 22
        PUSH DE                                 ; $2201  D5
        JR NZ,L2214                             ; $2202  20 10
        PUSH DE                                 ; $2204  D5
        CALL L2259                              ; $2205  CD 59 22
        POP BC                                  ; $2208  C1
        LD HL,(PROGRAM_END_PLUS_2)              ; $2209  2A 82 6C
        CALL L233D                              ; $220C  CD 3D 23
        LD H,B                                  ; $220F  60
        LD L,C                                  ; $2210  69
        CALL L2378                              ; $2211  CD 78 23
L2214:
        POP BC                                  ; $2214  C1
        LD HL,(PROGRAM_END_PLUS_2)              ; $2215  2A 82 6C
        POP AF                                  ; $2218  F1
        PUSH HL                                 ; $2219  E5
        CP $03                                  ; $221A  FE 03
        JR Z,L21C3                              ; $221C  28 A5
L221E:
        ADD A,L                                 ; $221E  85
        LD E,A                                  ; $221F  5F
        LD A,$00                                ; $2220  3E 00
        ADC A,H                                 ; $2222  8C
        LD D,A                                  ; $2223  57
        LD HL,(PROGRAM_LIMIT_POINTER)           ; $2224  2A FE 6F
        EX DE,HL                                ; $2227  EB
        CALL COMPARE_HL_DE                      ; $2228  CD 2A 3A
        JP NC,L3B89                             ; $222B  D2 89 3B
        CALL L2354                              ; $222E  CD 54 23
        POP DE                                  ; $2231  D1
        CALL MOVE_PROGRAM_DOWN                  ; $2232  CD 47 23
        POP DE                                  ; $2235  D1
        POP HL                                  ; $2236  E1
        CALL L233D                              ; $2237  CD 3D 23
        JR L21D5                                ; $223A  18 99
L223C:
        CALL HOOK_NOOP_3                        ; $223C  CD B0 3B
        LD A,H                                  ; $223F  7C
        OR A                                    ; $2240  B7
        JP M,ERROR_HOW                          ; $2241  FA 90 3B
        LD DE,(PROGRAM_START_POINTER)           ; $2244  ED 5B FC 6F
L2248:
        INC DE                                  ; $2248  13
        LD A,(DE)                               ; $2249  1A
        LD C,A                                  ; $224A  4F
        DEC DE                                  ; $224B  1B
        ADD A,A                                 ; $224C  87
        RET C                                   ; $224D  D8
        LD A,(DE)                               ; $224E  1A
        SUB L                                   ; $224F  95
        LD B,A                                  ; $2250  47
        INC DE                                  ; $2251  13
        LD A,C                                  ; $2252  79
        SBC A,H                                 ; $2253  9C
        JR C,L225A                              ; $2254  38 04
        DEC DE                                  ; $2256  1B
        OR B                                    ; $2257  B0
        RET                                     ; $2258  C9
L2259:
        INC DE                                  ; $2259  13
L225A:
        INC DE                                  ; $225A  13
L225B:
        LD A,(DE)                               ; $225B  1A
        CP $0D                                  ; $225C  FE 0D
        JR NZ,L225A                             ; $225E  20 FA
        INC DE                                  ; $2260  13
        JR L2248                                ; $2261  18 E5
L2263:
        LD A,(LINE_EDIT_STATE)                  ; $2263  3A 93 6C
        AND A                                   ; $2266  A7
        JR Z,L227D                              ; $2267  28 14
        LD DE,$6D2C                             ; $2269  11 2C 6D
        CALL TSTNUM                             ; $226C  CD 50 3A
        CALL L223C                              ; $226F  CD 3C 22
        LD A,$3F                                ; $2272  3E 3F
        RET NZ                                  ; $2274  C0
        INC DE                                  ; $2275  13
        CALL L2282                              ; $2276  CD 82 22
        XOR A                                   ; $2279  AF
        LD (LINE_EDIT_STATE),A                  ; $227A  32 93 6C
L227D:
        LD DE,(EDPTR)                           ; $227D  ED 5B 94 6C
        LD A,(DE)                               ; $2281  1A
L2282:
        INC DE                                  ; $2282  13
        LD (EDPTR),DE                           ; $2283  ED 53 94 6C
        RET                                     ; $2287  C9
L2288:
        LD DE,$6D2C                             ; $2288  11 2C 6D
        LD (LINE_EDIT_STATE),A                  ; $228B  32 93 6C
L228E:
        CALL HOOK_OUTPUT_CHARACTER              ; $228E  CD C8 3B
L2291:
        PUSH BC                                 ; $2291  C5
        PUSH HL                                 ; $2292  E5
        PUSH DE                                 ; $2293  D5
L2294:
        LD HL,NLLNCT                            ; $2294  21 9E 6C
        LD A,(HL)                               ; $2297  7E
        AND A                                   ; $2298  A7
        JR Z,L22D3                              ; $2299  28 38
        DEC (HL)                                ; $229B  35
        CP $05                                  ; $229C  FE 05
        JR NZ,L22AC                             ; $229E  20 0C
        LD HL,(PREVIOUS_LINE_NUMBER)            ; $22A0  2A A0 6C
        LD DE,$0A                               ; $22A3  11 0A 00
        ADD HL,DE                               ; $22A6  19
        RES $07,H                               ; $22A7  CB BC
        LD (NLLNLN),HL                          ; $22A9  22 9C 6C
L22AC:
        SYSTEM $5B                              ; $22AC  FF 5B  INDEXW, inline table
DECIMAL_TABLE_INLINE_POINTER:
        DW      DECIMAL_CONVERSION_RETURN       ; inline INDEXW table base

        LD HL,(NLLNLN)                          ; $22B0  2A 9C 6C
        LD B,$00                                ; $22B3  06 00
GET_LINE_CONTINUE:
        AND A                                   ; $22B5  A7
        SBC HL,DE                               ; $22B6  ED 52
        JP M,L22BE                              ; $22B8  FA BE 22
        INC B                                   ; $22BB  04
        JR GET_LINE_CONTINUE                    ; $22BC  18 F7
L22BE:
        ADD HL,DE                               ; $22BE  19
        LD (NLLNLN),HL                          ; $22BF  22 9C 6C
        LD HL,NLLNZS                            ; $22C2  21 9F 6C
        LD A,B                                  ; $22C5  78
        AND A                                   ; $22C6  A7
        JR NZ,L22CE                             ; $22C7  20 05
        LD A,(HL)                               ; $22C9  7E
        AND A                                   ; $22CA  A7
        JR Z,L2294                              ; $22CB  28 C7
        XOR A                                   ; $22CD  AF
L22CE:
        ADD A,$30                               ; $22CE  C6 30
        LD (HL),A                               ; $22D0  77
        JR GET_LINE_ACCEPT_CHARACTER            ; $22D1  18 11
L22D3:
        CALL L3418                              ; $22D3  CD 18 34
        CALL HOOK_KEYBOARD_CHARACTER            ; $22D6  CD CB 3B
        CALL L3427                              ; $22D9  CD 27 34
        POP DE                                  ; $22DC  D1
        LD (DE),A                               ; $22DD  12
        PUSH DE                                 ; $22DE  D5
        CP $66                                  ; $22DF  FE 66
        CALL Z,L2263                            ; $22E1  CC 63 22
GET_LINE_ACCEPT_CHARACTER:
        POP DE                                  ; $22E4  D1
        POP HL                                  ; $22E5  E1
        POP BC                                  ; $22E6  C1
GET_LINE_STORE_CHARACTER:
        LD (DE),A                               ; $22E7  12
        CP $1F                                  ; $22E8  FE 1F
        JR NZ,L2321                             ; $22EA  20 35
        LD A,E                                  ; $22EC  7B
        PUSH HL                                 ; $22ED  E5
        LD HL,$6D2C                             ; $22EE  21 2C 6D
        CP L                                    ; $22F1  BD
        POP HL                                  ; $22F2  E1
        JR Z,L2291                              ; $22F3  28 9C
        DEC DE                                  ; $22F5  1B
        LD A,(DE)                               ; $22F6  1A
        CP $68                                  ; $22F7  FE 68
        JR NC,TOKEN_INPUT                       ; $22F9  30 07
        CALL HOOK_PRINT_NOTE                    ; $22FB  CD CE 3B
        LD A,$1F                                ; $22FE  3E 1F
        JR L228E                                ; $2300  18 8C
TOKEN_INPUT:
        PUSH DE                                 ; $2302  D5
        CALL L330E                              ; $2303  CD 0E 33
TOKEN_ERASE:
        LD A,(HL)                               ; $2306  7E
        PUSH HL                                 ; $2307  E5
        AND $7F                                 ; $2308  E6 7F
        CALL HOOK_PRINT_NOTE                    ; $230A  CD CE 3B
        LD A,$1F                                ; $230D  3E 1F
        CALL L332C                              ; $230F  CD 2C 33
        POP HL                                  ; $2312  E1
        LD A,(HL)                               ; $2313  7E
        INC HL                                  ; $2314  23
        RLCA                                    ; $2315  07
        JR NC,TOKEN_ERASE                       ; $2316  30 EE
        LD A,$1F                                ; $2318  3E 1F
        CALL HOOK_OUTPUT_CHARACTER              ; $231A  CD C8 3B
        POP DE                                  ; $231D  D1
L231E:
        JP L2291                                ; $231E  C3 91 22
L2321:
        CP $0D                                  ; $2321  FE 0D
        JP Z,L2334                              ; $2323  CA 34 23
        LD A,E                                  ; $2326  7B
        PUSH HL                                 ; $2327  E5
        LD HL,$6DCC                             ; $2328  21 CC 6D
        CP L                                    ; $232B  BD
        POP HL                                  ; $232C  E1
        JR Z,L231E                              ; $232D  28 EF
        LD A,(DE)                               ; $232F  1A
        INC DE                                  ; $2330  13
        JP L228E                                ; $2331  C3 8E 22
L2334:
        INC DE                                  ; $2334  13
        INC DE                                  ; $2335  13
        LD A,$FF                                ; $2336  3E FF
        LD (DE),A                               ; $2338  12
        DEC DE                                  ; $2339  1B
        JP PRINT_CR                             ; $233A  C3 65 39
L233D:
        CALL COMPARE_HL_DE                      ; $233D  CD 2A 3A
        RET Z                                   ; $2340  C8
        LD A,(DE)                               ; $2341  1A
        LD (BC),A                               ; $2342  02
        INC DE                                  ; $2343  13
        INC BC                                  ; $2344  03
        JR L233D                                ; $2345  18 F6
MOVE_PROGRAM_DOWN:
        LD A,B                                  ; $2347  78
        SUB D                                   ; $2348  92
        JR NZ,L234E                             ; $2349  20 03
        LD A,C                                  ; $234B  79
        SUB E                                   ; $234C  93
        RET Z                                   ; $234D  C8
L234E:
        DEC DE                                  ; $234E  1B
        DEC HL                                  ; $234F  2B
        LD A,(DE)                               ; $2350  1A
        LD (HL),A                               ; $2351  77
        JR MOVE_PROGRAM_DOWN                    ; $2352  18 F3
L2354:
        PUSH BC                                 ; $2354  C5
        PUSH DE                                 ; $2355  D5
        PUSH HL                                 ; $2356  E5
        EX DE,HL                                ; $2357  EB
        LD HL,(PROGRAM_LIMIT_POINTER)           ; $2358  2A FE 6F
        AND A                                   ; $235B  A7
        SBC HL,DE                               ; $235C  ED 52
        LD C,L                                  ; $235E  4D
        LD B,H                                  ; $235F  44
        LD HL,(PROGRAM_END_PLUS_2)              ; $2360  2A 82 6C
        AND A                                   ; $2363  A7
        SBC HL,DE                               ; $2364  ED 52
        LD DE,(PROGRAM_LIMIT_POINTER)           ; $2366  ED 5B FE 6F
        ADD HL,DE                               ; $236A  19
        LD A,B                                  ; $236B  78
        OR C                                    ; $236C  B1
        JR Z,L2371                              ; $236D  28 02
        LDDR                                    ; $236F  ED B8
L2371:
        POP HL                                  ; $2371  E1
        LD (PROGRAM_END_PLUS_2),HL              ; $2372  22 82 6C
        POP DE                                  ; $2375  D1
        POP BC                                  ; $2376  C1
        RET                                     ; $2377  C9
L2378:
        PUSH BC                                 ; $2378  C5
        PUSH DE                                 ; $2379  D5
        PUSH HL                                 ; $237A  E5
        EX DE,HL                                ; $237B  EB
        LD BC,(PROGRAM_END_PLUS_2)              ; $237C  ED 4B 82 6C
        LD HL,(PROGRAM_LIMIT_POINTER)           ; $2380  2A FE 6F
        AND A                                   ; $2383  A7
        SBC HL,BC                               ; $2384  ED 42
        LD C,L                                  ; $2386  4D
        LD B,H                                  ; $2387  44
        LD HL,(PROGRAM_END_PLUS_2)              ; $2388  2A 82 6C
        LD A,B                                  ; $238B  78
        OR C                                    ; $238C  B1
        JR Z,L2391                              ; $238D  28 02
        LDIR                                    ; $238F  ED B0
L2391:
        POP HL                                  ; $2391  E1
        LD (PROGRAM_END_PLUS_2),HL              ; $2392  22 82 6C
        POP DE                                  ; $2395  D1
DECIMAL_CONVERSION_RETURN:
        POP BC                                  ; $2396  C1
        RET                                     ; $2397  C9

; ============================================================================
; TOKEN DISPATCH AND STATEMENT PARSER
; ============================================================================

DECIMAL_PLACE_VALUES:
        DW      1,10,100,1000,10000

DIRECT_TOKEN_DISPATCH:
        DW      CMD_LIST                        ; $68 CMD_LIST
        DW      CMD_CLEAR                       ; $69 CMD_CLEAR
        DW      CMD_RUN                         ; $6A CMD_RUN
        DW      CMD_NEXT                        ; $6B CMD_NEXT
        DW      CMD_LINE                        ; $6C CMD_LINE
        DW      CMD_IF                          ; $6D CMD_IF
        DW      CMD_GOTO                        ; $6E CMD_GOTO
        DW      CMD_GOSUB                       ; $6F CMD_GOSUB
        DW      CMD_RETURN                      ; $70 CMD_RETURN
        DW      CMD_BOX                         ; $71 CMD_BOX
        DW      CMD_FOR                         ; $72 CMD_FOR
        DW      CMD_INPUT                       ; $73 CMD_INPUT
        DW      CMD_PRINT                       ; $74 CMD_PRINT
        DW      ERROR_WHAT                      ; $75 ERROR_WHAT
        DW      ERROR_WHAT                      ; $76 ERROR_WHAT
        DW      ERROR_WHAT                      ; $77 ERROR_WHAT
        DW      CMD_DATA                        ; $78 CMD_DATA
        DW      CMD_CIRCLE                      ; $79 CMD_CIRCLE
        DW      CMD_POINT                       ; $7A CMD_POINT
        DW      CMD_DEFAULT                     ; $7B CMD_DEFAULT
        DW      CMD_SHOW                        ; $7C CMD_SHOW
        DW      CMD_SNAP                        ; $7D CMD_SNAP
        DW      CMD_ZERO                        ; $7E CMD_ZERO
        DW      CMD_SCROLL                      ; $7F CMD_SCROLL

; Dispatch a tokenized command directly or select the ordered statement-keyword table.
EXECUTE_STATEMENT:
        CALL IGNORE_SPACES                      ; $23D2  CD 36 3A
        PUSH DE                                 ; $23D5  D5
        CP $68                                  ; $23D6  FE 68
        JR C,L23ED                              ; $23D8  38 13
        CP $80                                  ; $23DA  FE 80
        JR NC,L23ED                             ; $23DC  30 0F
        RLCA                                    ; $23DE  07
        LD E,A                                  ; $23DF  5F
        LD D,$00                                ; $23E0  16 00
        LD HL,$22D2                             ; $23E2  21 D2 22
        ADD HL,DE                               ; $23E5  19
        LD E,(HL)                               ; $23E6  5E
        INC HL                                  ; $23E7  23
        LD D,(HL)                               ; $23E8  56
        EX DE,HL                                ; $23E9  EB
        POP DE                                  ; $23EA  D1
        INC DE                                  ; $23EB  13
        JP (HL)                                 ; $23EC  E9
L23ED:
        CALL L285A                              ; $23ED  CD 5A 28
        JR C,L23FE                              ; $23F0  38 0C
        TSTC $3D,L23FE                          ; $23F2  CD 3D 3A 3D 07  test '='
        POP BC                                  ; $23F7  C1
        CALL L2844                              ; $23F8  CD 44 28
        JP FINISH_STATEMENT                     ; $23FB  C3 60 24
L23FE:
        POP DE                                  ; $23FE  D1
        LD HL,$2477                             ; $23FF  21 77 24
; Search the selected keyword table in stored order; each entry ends with a high-bit-marked byte and a dispatch word.
MATCH_KEYWORD:
        CALL IGNORE_SPACES                      ; $2402  CD 36 3A
L2405:
        PUSH DE                                 ; $2405  D5
L2406:
        LD A,(DE)                               ; $2406  1A
        CP $2E                                  ; $2407  FE 2E
        JR Z,ACCEPT_DOTTED_PREFIX               ; $2409  28 27
        BIT $07,(HL)                            ; $240B  CB 7E
        JR NZ,L2425                             ; $240D  20 16
        CP (HL)                                 ; $240F  BE
        JR NZ,L2416                             ; $2410  20 04
        INC HL                                  ; $2412  23
        INC DE                                  ; $2413  13
        JR L2406                                ; $2414  18 F0
L2416:
        INC HL                                  ; $2416  23
        BIT $07,(HL)                            ; $2417  CB 7E
        JR Z,L2416                              ; $2419  28 FB
L241B:
        INC HL                                  ; $241B  23
        INC HL                                  ; $241C  23
        INC HL                                  ; $241D  23
        LD A,(HL)                               ; $241E  7E
        POP DE                                  ; $241F  D1
        INC A                                   ; $2420  3C
        JR Z,L242C                              ; $2421  28 09
        JR L2405                                ; $2423  18 E0
L2425:
        INC DE                                  ; $2425  13
        OR $80                                  ; $2426  F6 80
        CP (HL)                                 ; $2428  BE
        JR NZ,L241B                             ; $2429  20 F0
L242B:
        POP AF                                  ; $242B  F1
L242C:
        INC HL                                  ; $242C  23
        LD A,(HL)                               ; $242D  7E
        INC HL                                  ; $242E  23
        LD H,(HL)                               ; $242F  66
        LD L,A                                  ; $2430  6F
        JP (HL)                                 ; $2431  E9
; Accept a dotted prefix by advancing to the current entry's final byte, then dispatch through its address.
ACCEPT_DOTTED_PREFIX:
        INC DE                                  ; $2432  13
L2433:
        BIT $07,(HL)                            ; $2433  CB 7E
        JR NZ,L242B                             ; $2435  20 F4
        INC HL                                  ; $2437  23
        JR L2433                                ; $2438  18 F9
CMD_RUN:
        LD DE,(PROGRAM_START_POINTER)           ; $243A  ED 5B FC 6F
L243E:
        LD HL,$00                               ; $243E  21 00 00
        CALL L2248                              ; $2441  CD 48 22
        JP C,L21C3                              ; $2444  DA C3 21
L2447:
        LD (CURRNT),DE                          ; $2447  ED 53 1B 6D
        CALL L3810                              ; $244B  CD 10 38
        JR NZ,L2458                             ; $244E  20 08
        PUSH DE                                 ; $2450  D5
        CALL L3B31                              ; $2451  CD 31 3B
        CALL L3AA7                              ; $2454  CD A7 3A
        POP DE                                  ; $2457  D1
L2458:
        INC DE                                  ; $2458  13
        INC DE                                  ; $2459  13
L245A:
        CALL L3810                              ; $245A  CD 10 38
        JP HOOK_EXECUTE_STATEMENT               ; $245D  C3 B3 3B
FINISH_STATEMENT:
        CALL HOOK_FINISH_STATEMENT              ; $2460  CD B6 3B
        JP ERROR_WHAT                           ; $2463  C3 53 3B
L2466:
        TSTC $3B,L246E                          ; $2466  CD 3D 3A 3B 03  test ';'
        POP AF                                  ; $246B  F1
        JR L245A                                ; $246C  18 EC
L246E:
        TSTC $0D,L2476                          ; $246E  CD 3D 3A 0D 03  test $0D
        POP AF                                  ; $2473  F1
        JR L243E                                ; $2474  18 C8
L2476:
        RET                                     ; $2476  C9
STATEMENT_KEYWORD_TABLE:
        DB      $AE                             ; $2477  .
        DW      CMD_COMMENT
        DB      $54,$D6                         ; $247A  TV
        DW      CMD_TV
        DB      $4D,$D5                         ; $247E  MU
        DW      CMD_MU
        DB      $A6                             ; $2482  &
        DW      CMD_OUTPUT_PORT
        DB      $42,$59,$54,$C5                 ; $2485  BYTE
        DW      CMD_BYTE
        DB      $4C,$49,$53,$D4                 ; $248B  LIST
        DW      CMD_LIST
        DB      $43,$4C,$45,$41,$D2             ; $2491  CLEAR
        DW      CMD_CLEAR
        DB      $52,$55,$CE                     ; $2498  RUN
        DW      CMD_RUN
        DB      $4E,$45,$58,$D4                 ; $249D  NEXT
        DW      CMD_NEXT
        DB      $4C,$49,$4E,$C5                 ; $24A3  LINE
        DW      CMD_LINE
        DB      $49,$C6                         ; $24A9  IF
        DW      CMD_IF
        DB      $47,$4F,$54,$CF                 ; $24AD  GOTO
        DW      CMD_GOTO
        DB      $47,$4F,$53,$55,$C2             ; $24B3  GOSUB
        DW      CMD_GOSUB
        DB      $52,$45,$54,$55,$52,$CE         ; $24BA  RETURN
        DW      CMD_RETURN
        DB      $42,$4F,$D8                     ; $24C2  BOX
        DW      CMD_BOX
        DB      $46,$4F,$D2                     ; $24C7  FOR
        DW      CMD_FOR
        DB      $49,$4E,$50,$55,$D4             ; $24CC  INPUT
        DW      CMD_INPUT
        DB      $50,$52,$49,$4E,$D4             ; $24D3  PRINT
        DW      CMD_PRINT
        DB      $43,$41,$4C,$CC                 ; $24DA  CALL
        DW      CMD_CALL
        DB      $43,$49,$52,$43,$4C,$C5         ; $24E0  CIRCLE
        DW      CMD_CIRCLE
        DB      $50,$4F,$49,$4E,$D4             ; $24E8  POINT
        DW      CMD_POINT
        DB      $53,$4E,$41,$D0                 ; $24EF  SNAP
        DW      CMD_SNAP
        DB      $53,$48,$4F,$D7                 ; $24F5  SHOW
        DW      CMD_SHOW
        DB      $53,$43,$52,$4F,$4C,$CC         ; $24FB  SCROLL
        DW      CMD_SCROLL
        DB      $44,$41,$54,$C1                 ; $2503  DATA
        DW      CMD_DATA
        DB      $A4                             ; $2509  $
        DW      CMD_DOLLAR
        DB      $3A,$E8                         ; $250C  :<LIST token>
        DW      CMD_COLON_LIST
        DB      $3A,$4C,$49,$53,$D4             ; $2510  :LIST
        DW      CMD_COLON_LIST
        DB      $3A,$F4                         ; $2517  :<PRINT token>
        DW      CMD_COLON_PRINT
        DB      $3A,$50,$52,$49,$4E,$D4         ; $251B  :PRINT
        DW      CMD_COLON_PRINT
        DB      $3A,$F3                         ; $2523  :<INPUT token>
        DW      CMD_COLON_INPUT
        DB      $3A,$49,$4E,$50,$55,$D4         ; $2527  :INPUT
        DW      CMD_COLON_INPUT
        DB      $3A,$F0                         ; $252F  :<RETURN token>
        DW      CMD_COLON_RETURN
        DB      $3A,$52,$45,$54,$55,$52,$CE     ; $2533  :RETURN
        DW      CMD_COLON_RETURN
        DB      $3A,$EA                         ; $253C  :<RUN token>
        DW      CMD_COLON_RUN
        DB      $3A,$52,$55,$CE                 ; $2540  :RUN
        DW      CMD_COLON_RUN
        DB      $2A,$F4                         ; $2546  *<PRINT token>
        DW      CMD_STAR_PRINT
        DB      $2A,$50,$52,$49,$4E,$D4         ; $254A  *PRINT
        DW      CMD_STAR_PRINT
        DB      $53,$54,$4F,$D0                 ; $2552  STOP
        DW      CMD_STOP
        DB      $5A,$45,$52,$CF                 ; $2558  ZERO
        DW      CMD_ZERO
        DB      $44,$45,$46,$41,$55,$4C,$D4     ; $255E  DEFAULT
        DW      CMD_DEFAULT
        DB      $52,$50,$CC                     ; $2567  RPL
        DW      CMD_REPLACE
        DB      $50,$4C,$41,$D9                 ; $256C  PLAY
        DW      CMD_PLAY
        DB      $4F,$D0                         ; $2572  OP
        DW      USER_OP_VECTOR
        DB      $FF                             ; $2576  <FF>
        DW      LASTTOK


; ============================================================================
; EXPRESSION EVALUATOR
; ============================================================================

REL_GE:
        CALL COMPARE_RELATION                   ; $2579  CD A2 25
        RET C                                   ; $257C  D8
        LD L,A                                  ; $257D  6F
        RET                                     ; $257E  C9
REL_NOT_EQUAL:
        CALL COMPARE_RELATION                   ; $257F  CD A2 25
        RET Z                                   ; $2582  C8
        LD L,A                                  ; $2583  6F
        RET                                     ; $2584  C9
REL_GREATER:
        CALL COMPARE_RELATION                   ; $2585  CD A2 25
        RET Z                                   ; $2588  C8
        RET C                                   ; $2589  D8
        LD L,A                                  ; $258A  6F
        RET                                     ; $258B  C9
REL_LE:
        CALL COMPARE_RELATION                   ; $258C  CD A2 25
        LD L,A                                  ; $258F  6F
        RET Z                                   ; $2590  C8
        RET C                                   ; $2591  D8
        LD L,H                                  ; $2592  6C
        RET                                     ; $2593  C9
REL_EQUAL:
        CALL COMPARE_RELATION                   ; $2594  CD A2 25
        RET NZ                                  ; $2597  C0
        LD L,A                                  ; $2598  6F
        RET                                     ; $2599  C9
REL_LESS:
        CALL COMPARE_RELATION                   ; $259A  CD A2 25
        RET NC                                  ; $259D  D0
        LD L,A                                  ; $259E  6F
        RET                                     ; $259F  C9
REL_NONE:
        POP HL                                  ; $25A0  E1
        RET                                     ; $25A1  C9
COMPARE_RELATION:
        LD A,C                                  ; $25A2  79
        POP HL                                  ; $25A3  E1
        POP BC                                  ; $25A4  C1
        PUSH HL                                 ; $25A5  E5
        PUSH BC                                 ; $25A6  C5
        LD C,A                                  ; $25A7  4F
        CALL L25B7                              ; $25A8  CD B7 25
        EX DE,HL                                ; $25AB  EB
        EX (SP),HL                              ; $25AC  E3
        CALL COMPARE_SIGNED_HL_DE               ; $25AD  CD 24 3A
        POP DE                                  ; $25B0  D1
        LD HL,$00                               ; $25B1  21 00 00
        LD A,$01                                ; $25B4  3E 01
        RET                                     ; $25B6  C9
L25B7:
        CALL L25E2                              ; $25B7  CD E2 25
L25BA:
        CALL L25F4                              ; $25BA  CD F4 25
        CALL L25D5                              ; $25BD  CD D5 25
        RET NZ                                  ; $25C0  C0
        PUSH HL                                 ; $25C1  E5
        PUSH AF                                 ; $25C2  F5
        CALL L25F1                              ; $25C3  CD F1 25
        POP AF                                  ; $25C6  F1
        CALL C,L2E0E                            ; $25C7  DC 0E 2E
        EX DE,HL                                ; $25CA  EB
        EX (SP),HL                              ; $25CB  E3
        XOR A                                   ; $25CC  AF
        ADC HL,DE                               ; $25CD  ED 5A
        POP DE                                  ; $25CF  D1
        JP PE,ERROR_HOW                         ; $25D0  EA 90 3B
        JR L25BA                                ; $25D3  18 E5
L25D5:
        CALL IGNORE_SPACES                      ; $25D5  CD 36 3A
        CP $2B                                  ; $25D8  FE 2B
        JR Z,L25E0                              ; $25DA  28 04
        CP $2D                                  ; $25DC  FE 2D
        RET NZ                                  ; $25DE  C0
        SCF                                     ; $25DF  37
L25E0:
        INC DE                                  ; $25E0  13
        RET                                     ; $25E1  C9
L25E2:
        CALL L25D5                              ; $25E2  CD D5 25
        PUSH AF                                 ; $25E5  F5
        CALL DISPATCH_EXPRESSION_FUNCTION       ; $25E6  CD 5A 26
        POP AF                                  ; $25E9  F1
        RET NZ                                  ; $25EA  C0
        CALL C,L2E0E                            ; $25EB  DC 0E 2E
        RET                                     ; $25EE  C9
        CP $3A                                  ; $25EF  FE 3A
L25F1:
        CALL DISPATCH_EXPRESSION_FUNCTION       ; $25F1  CD 5A 26
L25F4:
        CALL IGNORE_SPACES                      ; $25F4  CD 36 3A
        SUB $5E                                 ; $25F7  D6 5E
        RET C                                   ; $25F9  D8
        CP $06                                  ; $25FA  FE 06
        RET NC                                  ; $25FC  D0
        INC DE                                  ; $25FD  13
        PUSH HL                                 ; $25FE  E5
        PUSH AF                                 ; $25FF  F5
        CALL L25E2                              ; $2600  CD E2 25
        POP AF                                  ; $2603  F1
        EX DE,HL                                ; $2604  EB
        EX (SP),HL                              ; $2605  E3
        EX DE,HL                                ; $2606  EB
        CP $04                                  ; $2607  FE 04
        JR C,L2652                              ; $2609  38 47
        PUSH AF                                 ; $260B  F5
        LD B,A                                  ; $260C  47
        CALL L29B4                              ; $260D  CD B4 29
        EX DE,HL                                ; $2610  EB
        CALL L29B4                              ; $2611  CD B4 29
        POP AF                                  ; $2614  F1
        PUSH BC                                 ; $2615  C5
        JR NZ,L263D                             ; $2616  20 25
        LD B,H                                  ; $2618  44
        LD C,L                                  ; $2619  4D
        LD HL,$00                               ; $261A  21 00 00
L261D:
        SRL B                                   ; $261D  CB 38
        RR C                                    ; $261F  CB 19
        JR NC,L2629                             ; $2621  30 06
        AND A                                   ; $2623  A7
        ADC HL,DE                               ; $2624  ED 5A
        JP PE,L2639                             ; $2626  EA 39 26
L2629:
        EX DE,HL                                ; $2629  EB
        ADD HL,HL                               ; $262A  29
        EX DE,HL                                ; $262B  EB
        LD A,B                                  ; $262C  78
        OR C                                    ; $262D  B1
        JR NZ,L261D                             ; $262E  20 ED
        POP BC                                  ; $2630  C1
L2631:
        BIT $07,B                               ; $2631  CB 78
        CALL NZ,L29B7                           ; $2633  C4 B7 29
L2636:
        POP DE                                  ; $2636  D1
        JR L25F4                                ; $2637  18 BB
L2639:
        POP BC                                  ; $2639  C1
        JP L3B91                                ; $263A  C3 91 3B
L263D:
        LD A,D                                  ; $263D  7A
        OR E                                    ; $263E  B3
        JR Z,L2639                              ; $263F  28 F8
        CALL L299F                              ; $2641  CD 9F 29
        PUSH BC                                 ; $2644  C5
        POP DE                                  ; $2645  D1
        POP BC                                  ; $2646  C1
        BIT $07,B                               ; $2647  CB 78
        CALL NZ,L3EFA                           ; $2649  C4 FA 3E
        LD (REMAIN),HL                          ; $264C  22 06 6D
        EX DE,HL                                ; $264F  EB
        JR L2631                                ; $2650  18 DF
L2652:
        XOR $03                                 ; $2652  EE 03
        JP Z,L21A9                              ; $2654  CA A9 21
        JP L29A2                                ; $2657  C3 A2 29
; Select the expression-function table, then reuse the general keyword matcher.
DISPATCH_EXPRESSION_FUNCTION:
        LD HL,$2694                             ; $265A  21 94 26
        JP MATCH_KEYWORD                        ; $265D  C3 02 24
EXPRESSION_NOT_FUNCTION:
        CALL L285A                              ; $2660  CD 5A 28
        JR C,PARSE_QUOTED_CHARACTER             ; $2663  38 0A
        EX DE,HL                                ; $2665  EB
        LD A,(DE)                               ; $2666  1A
        PUSH AF                                 ; $2667  F5
        INC DE                                  ; $2668  13
        LD A,(DE)                               ; $2669  1A
        EX DE,HL                                ; $266A  EB
        LD H,A                                  ; $266B  67
        POP AF                                  ; $266C  F1
        LD L,A                                  ; $266D  6F
        RET                                     ; $266E  C9
PARSE_QUOTED_CHARACTER:
        CALL TSTNUM                             ; $266F  CD 50 3A
        LD A,B                                  ; $2672  78
        OR A                                    ; $2673  B7
        RET NZ                                  ; $2674  C0
        TSTC $22,L2683                          ; $2675  CD 3D 3A 22 09  test '"'
        LD A,(DE)                               ; $267A  1A
        LD L,A                                  ; $267B  6F
        INC DE                                  ; $267C  13
        TSTC $22,L2691                          ; $267D  CD 3D 3A 22 0F  test '"'
        RET                                     ; $2682  C9
L2683:
        TSTC $28,L2691                          ; $2683  CD 3D 3A 28 09  test '('
        CALL HOOK_EVALUATE_EXPRESSION           ; $2688  CD BF 3B
        TSTC $29,L2691                          ; $268B  CD 3D 3A 29 01  test ')'
        RET                                     ; $2690  C9
L2691:
        JP ERROR_WHAT                           ; $2691  C3 53 3B
EXPRESSION_FUNCTION_TABLE:
        DB      $F6                             ; $2694  <RND token>
        DW      FN_RANDOM
        DB      $4B,$CE                         ; $2697  KN
        DW      FN_KNOB
        DB      $54,$D2                         ; $269B  TR
        DW      FN_TRIGGER
        DB      $4A,$D8                         ; $269F  JX
        DW      FN_JOYSTICK_X
        DB      $4A,$D9                         ; $26A3  JY
        DW      FN_JOYSTICK_Y
        DB      $4B,$D0                         ; $26A7  KP
        DW      FN_KEYPAD
        DB      $50,$D8                         ; $26AB  PX
        DW      FN_PIXEL_COLOR
        DB      $A6                             ; $26AF  &
        DW      FN_IO_PORT
        DB      $41,$42,$D3                     ; $26B2  ABS
        DW      FN_ABS
        DB      $53,$DA                         ; $26B7  SZ
        DW      FN_SIZE
        DB      $42,$59,$54,$C5                 ; $26BB  BYTE
        DW      FN_BYTE
        DB      $4C,$41,$52,$47,$C5             ; $26C1  LARGE
        DW      FN_LARGE_FONT
        DB      $53,$4D,$41,$4C,$CC             ; $26C8  SMALL
        DW      FN_SMALL_FONT
        DB      $52,$4E,$C4                     ; $26CF  RND
        DW      FN_RANDOM
        DB      $DF                             ; $26D4  _
        DW      BACKARRO
        DB      $FF                             ; $26D7  <FF>
        DW      HOOK_EXPRESSION_NOT_FUNCTION

RELATIONAL_OPERATOR_TABLE:
        DB      $3E,$BD                         ; $26DA  >=
        DW      REL_GE
        DB      $A3                             ; $26DE  #
        DW      REL_NOT_EQUAL
        DB      $BE                             ; $26E1  >
        DW      REL_GREATER
        DB      $BD                             ; $26E4  =
        DW      REL_EQUAL
        DB      $3C,$BD                         ; $26E7  <=
        DW      REL_LE
        DB      $BC                             ; $26EB  <
        DW      REL_LESS
        DB      $FF                             ; $26EE  <FF>
        DW      REL_NONE

DEFAULT_DEVICE_VALUES:
        DW      $00EF                           ; BC
        DW      $00A5                           ; FA
        DW      $005B                           ; FB
        DW      $00E9                           ; FC
        DW      $0050                           ; XR
        DW      $FFB1                           ; XL
        DW      $0033                           ; YT
        DW      $FFD0                           ; YB
        DW      $0003                           ; NT
        DW      $FFB1                           ; CX
        DW      $0033                           ; CY
        DW      $0007                           ; CC
        DW      $0000                           ; LC
        DW      LARGE_FONT_DESCRIPTOR           ; CF
        DW      $0050                           ; CR
        DW      $FFB1                           ; CL
        DW      $0033                           ; CT
        DW      $FFD0                           ; CB
        DW      $000A                           ; NB
        DW      $0000                           ; XY
        DW      $0000                           ; RM

TWO_LETTER_VARIABLE_TABLE:
        DB      $12,$4D,$18,$59,$0E,$42,$03,$42,$03,$54,$03,$4C,$03,$52,$03,$46 ; $271B  .M.Y.B.B.T.L.R.F
        DB      $0C,$43,$03,$43,$03,$59,$03,$58,$0E,$54,$19,$42,$19,$54,$18,$4C ; $272B  .C.C.Y.X.T.B.T.L
        DB      $18,$52,$06,$43,$06,$42,$06,$41,$02,$43                         ; $273B  .R.C.B.A.C


; ============================================================================
; BASIC COMMANDS AND FUNCTIONS
; ============================================================================

CMD_DEFAULT:
        PUSH DE                                 ; $2745  D5
        LD HL,$26F1                             ; $2746  21 F1 26
        LD DE,DEVVAR                            ; $2749  11 DE 6C
        LD BC,$2A                               ; $274C  01 2A 00
        LDIR                                    ; $274F  ED B0
        POP DE                                  ; $2751  D1
        JP FINISH_STATEMENT                     ; $2752  C3 60 24
CMD_ZERO:
        LD HL,$6CAA                             ; $2755  21 AA 6C
        LD B,$34                                ; $2758  06 34
        XOR A                                   ; $275A  AF
L275B:
        LD (HL),A                               ; $275B  77
        INC HL                                  ; $275C  23
        DJNZ L275B                              ; $275D  10 FC
        JP FINISH_STATEMENT                     ; $275F  C3 60 24
FN_BYTE:
        TSTC $28,L27A9                          ; $2762  CD 3D 3A 28 42  test '('
        CALL HOOK_EVALUATE_EXPRESSION           ; $2767  CD BF 3B
        PUSH HL                                 ; $276A  E5
        TSTC $2C,L27A9                          ; $276B  CD 3D 3A 2C 39  test ','
        CALL HOOK_EVALUATE_EXPRESSION           ; $2770  CD BF 3B
        TSTC $29,L27A9                          ; $2773  CD 3D 3A 29 31  test ')'
        LD A,L                                  ; $2778  7D
        POP HL                                  ; $2779  E1
        AND $01                                 ; $277A  E6 01
        JR Z,L277F                              ; $277C  28 01
        LD L,H                                  ; $277E  6C
L277F:
        LD H,$00                                ; $277F  26 00
        RET                                     ; $2781  C9
CMD_BYTE:
        TSTC $28,L27A9                          ; $2782  CD 3D 3A 28 22  test '('
        CALL PARSE_VARIABLE_ADDRESS             ; $2787  CD 53 28
        PUSH HL                                 ; $278A  E5
        TSTC $2C,L27A9                          ; $278B  CD 3D 3A 2C 19  test ','
        CALL HOOK_EVALUATE_EXPRESSION           ; $2790  CD BF 3B
        PUSH HL                                 ; $2793  E5
        TSTC $29,L27A9                          ; $2794  CD 3D 3A 29 10  test ')'
        TSTC $3D,L27A9                          ; $2799  CD 3D 3A 3D 0B  test '='
        CALL HOOK_EVALUATE_EXPRESSION           ; $279E  CD BF 3B
        LD A,L                                  ; $27A1  7D
        POP BC                                  ; $27A2  C1
        POP HL                                  ; $27A3  E1
        ADD HL,BC                               ; $27A4  09
        LD (HL),A                               ; $27A5  77
        JP FINISH_STATEMENT                     ; $27A6  C3 60 24
L27A9:
        JP ERROR_WHAT                           ; $27A9  C3 53 3B
L27AC:
        CALL PARSE_VARIABLE_ADDRESS             ; $27AC  CD 53 28
L27AF:
        LD A,(DE)                               ; $27AF  1A
        CALL L3A30                              ; $27B0  CD 30 3A
        JR Z,L27C7                              ; $27B3  28 12
        TSTC $2C,L27E7                          ; $27B5  CD 3D 3A 2C 2D  test ','
        PUSH HL                                 ; $27BA  E5
        CALL HOOK_EVALUATE_EXPRESSION           ; $27BB  CD BF 3B
        EX DE,HL                                ; $27BE  EB
        EX (SP),HL                              ; $27BF  E3
        LD (HL),E                               ; $27C0  73
        INC HL                                  ; $27C1  23
        LD (HL),D                               ; $27C2  72
        INC HL                                  ; $27C3  23
        POP DE                                  ; $27C4  D1
        JR L27AF                                ; $27C5  18 E8
L27C7:
        RET                                     ; $27C7  C9
        NOP                                     ; $27C8  00
        NOP                                     ; $27C9  00
; Back-arrow expression function: return the address of the following variable.
BACKARRO:
        PUSH BC                                 ; $27CA  C5
        CALL PARSE_VARIABLE_ADDRESS             ; $27CB  CD 53 28
        POP BC                                  ; $27CE  C1
        RET                                     ; $27CF  C9
CMD_OUTPUT_PORT:
        CALL L2683                              ; $27D0  CD 83 26
        TSTC $3D,L27E7                          ; $27D3  CD 3D 3A 3D 0F  test '='
        PUSH HL                                 ; $27D8  E5
        CALL HOOK_EVALUATE_EXPRESSION           ; $27D9  CD BF 3B
        LD A,L                                  ; $27DC  7D
        POP HL                                  ; $27DD  E1
        PUSH BC                                 ; $27DE  C5
        LD B,H                                  ; $27DF  44
        LD C,L                                  ; $27E0  4D
        OUT (C),A                               ; $27E1  ED 79
        POP BC                                  ; $27E3  C1
        JP FINISH_STATEMENT                     ; $27E4  C3 60 24
L27E7:
        JP ERROR_WHAT                           ; $27E7  C3 53 3B
FN_IO_PORT:
        CALL L2683                              ; $27EA  CD 83 26
        PUSH BC                                 ; $27ED  C5
        LD B,H                                  ; $27EE  44
        LD C,L                                  ; $27EF  4D
        IN A,(C)                                ; $27F0  ED 78
        LD L,A                                  ; $27F2  6F
        LD H,$00                                ; $27F3  26 00
        POP BC                                  ; $27F5  C1
        RET                                     ; $27F6  C9
; CALL statement: evaluate an address and transfer control to user machine language.
CMD_CALL:
        LD HL,$27E4                             ; $27F7  21 E4 27
        PUSH HL                                 ; $27FA  E5
        CALL HOOK_EVALUATE_EXPRESSION           ; $27FB  CD BF 3B
        JP (HL)                                 ; $27FE  E9
FN_KNOB:
        LD A,$1B                                ; $27FF  3E 1B
        CALL L282D                              ; $2801  CD 2D 28
        CPL                                     ; $2804  2F
        SUB $80                                 ; $2805  D6 80
        LD L,A                                  ; $2807  6F
        JP KNOBEXT                              ; $2808  C3 98 29
FN_TRIGGER:
        CALL L282B                              ; $280B  CD 2B 28
        AND $10                                 ; $280E  E6 10
        RET Z                                   ; $2810  C8
        INC L                                   ; $2811  2C
        RET                                     ; $2812  C9
FN_JOYSTICK_X:
        CALL L282B                              ; $2813  CD 2B 28
        RRCA                                    ; $2816  0F
        RRCA                                    ; $2817  0F
        RRCA                                    ; $2818  0F
        JR C,L2829                              ; $2819  38 0E
        RRCA                                    ; $281B  0F
        JR C,L2825                              ; $281C  38 07
        RET                                     ; $281E  C9
FN_JOYSTICK_Y:
        CALL L282B                              ; $281F  CD 2B 28
        RRCA                                    ; $2822  0F
        JR NC,L2827                             ; $2823  30 02
L2825:
        INC HL                                  ; $2825  23
        RET                                     ; $2826  C9
L2827:
        RRCA                                    ; $2827  0F
        RET NC                                  ; $2828  D0
L2829:
        DEC HL                                  ; $2829  2B
        RET                                     ; $282A  C9
L282B:
        LD A,$0F                                ; $282B  3E 0F
L282D:
        PUSH BC                                 ; $282D  C5
        PUSH AF                                 ; $282E  F5
        CALL L2683                              ; $282F  CD 83 26
        POP AF                                  ; $2832  F1
        ADD A,L                                 ; $2833  85
        LD C,A                                  ; $2834  4F
        IN A,(C)                                ; $2835  ED 78
        POP BC                                  ; $2837  C1
        LD HL,$00                               ; $2838  21 00 00
        RET                                     ; $283B  C9
L283C:
        CALL PARSE_VARIABLE_ADDRESS             ; $283C  CD 53 28
        TSTC $3D,L2857                          ; $283F  CD 3D 3A 3D 13  test '='
L2844:
        PUSH HL                                 ; $2844  E5
        CALL HOOK_EVALUATE_EXPRESSION           ; $2845  CD BF 3B
        LD B,H                                  ; $2848  44
        LD C,L                                  ; $2849  4D
        POP HL                                  ; $284A  E1
        PUSH AF                                 ; $284B  F5
        LD A,C                                  ; $284C  79
        LD (HL),A                               ; $284D  77
        INC HL                                  ; $284E  23
        LD A,B                                  ; $284F  78
        LD (HL),A                               ; $2850  77
        POP AF                                  ; $2851  F1
        RET                                     ; $2852  C9
PARSE_VARIABLE_ADDRESS:
        CALL L285A                              ; $2853  CD 5A 28
        RET NC                                  ; $2856  D0
L2857:
        JP ERROR_WHAT                           ; $2857  C3 53 3B
L285A:
        CALL L3CD8                              ; $285A  CD D8 3C
        CP $25                                  ; $285D  FE 25
        JR Z,L2882                              ; $285F  28 21
        SUB $40                                 ; $2861  D6 40
        RET C                                   ; $2863  D8
        JR NZ,L2888                             ; $2864  20 22
        INC DE                                  ; $2866  13
        CALL L2683                              ; $2867  CD 83 26
        ADD HL,HL                               ; $286A  29
        JP C,ERROR_HOW                          ; $286B  DA 90 3B
        PUSH DE                                 ; $286E  D5
        EX DE,HL                                ; $286F  EB
        CALL FN_SIZE                            ; $2870  CD 8B 29
        CALL COMPARE_HL_DE                      ; $2873  CD 2A 3A
        JP C,L3B8A                              ; $2876  DA 8A 3B
        LD HL,(PROGRAM_END_PLUS_2)              ; $2879  2A 82 6C
        ADD HL,DE                               ; $287C  19
        POP DE                                  ; $287D  D1
        AND A                                   ; $287E  A7
        RET                                     ; $287F  C9
        DB      $00,$01                                                         ; $2880

L2882:
        INC DE                                  ; $2882  13
        CALL L2683                              ; $2883  CD 83 26
        XOR A                                   ; $2886  AF
        RET                                     ; $2887  C9
L2888:
        CALL HOOK_NOOP_4                        ; $2888  CD C2 3B
        CP $1B                                  ; $288B  FE 1B
        CCF                                     ; $288D  3F
        RET C                                   ; $288E  D8
        INC DE                                  ; $288F  13
        LD L,A                                  ; $2890  6F
        LD A,(DE)                               ; $2891  1A
        CP $41                                  ; $2892  FE 41
        JR C,L28BC                              ; $2894  38 26
        CP $5B                                  ; $2896  FE 5B
        JR NC,L28BC                             ; $2898  30 22
        PUSH BC                                 ; $289A  C5
        PUSH DE                                 ; $289B  D5
        LD H,A                                  ; $289C  67
        LD B,$15                                ; $289D  06 15
        LD DE,$271B                             ; $289F  11 1B 27
L28A2:
        LD A,(DE)                               ; $28A2  1A
        INC DE                                  ; $28A3  13
        CP L                                    ; $28A4  BD
        LD A,(DE)                               ; $28A5  1A
        INC DE                                  ; $28A6  13
        JR NZ,L28B4                             ; $28A7  20 0B
        CP H                                    ; $28A9  BC
        JR NZ,L28B4                             ; $28AA  20 08
        LD A,B                                  ; $28AC  78
        ADD A,$1A                               ; $28AD  C6 1A
        LD L,A                                  ; $28AF  6F
        POP DE                                  ; $28B0  D1
        INC DE                                  ; $28B1  13
        JR L28BB                                ; $28B2  18 07
L28B4:
        DJNZ L28A2                              ; $28B4  10 EC
        POP DE                                  ; $28B6  D1
        POP BC                                  ; $28B7  C1
        DEC DE                                  ; $28B8  1B
        SCF                                     ; $28B9  37
        RET                                     ; $28BA  C9
L28BB:
        POP BC                                  ; $28BB  C1
L28BC:
        LD A,L                                  ; $28BC  7D
        LD HL,$6CA8                             ; $28BD  21 A8 6C
        RLCA                                    ; $28C0  07
        ADD A,L                                 ; $28C1  85
        LD L,A                                  ; $28C2  6F
        LD A,$00                                ; $28C3  3E 00
        ADC A,H                                 ; $28C5  8C
        LD H,A                                  ; $28C6  67
        AND A                                   ; $28C7  A7
        RET                                     ; $28C8  C9
CMD_DOLLAR:
        CALL IGNORE_SPACES                      ; $28C9  CD 36 3A
        INC DE                                  ; $28CC  13
        PUSH AF                                 ; $28CD  F5
        CALL PARSE_VARIABLE_ADDRESS             ; $28CE  CD 53 28
        PUSH DE                                 ; $28D1  D5
        LD DE,$6D08                             ; $28D2  11 08 6D
        CALL L292C                              ; $28D5  CD 2C 29
        POP DE                                  ; $28D8  D1
        TSTC $2C,L2913                          ; $28D9  CD 3D 3A 2C 35  test ','
        CALL PARSE_VARIABLE_ADDRESS             ; $28DE  CD 53 28
        POP AF                                  ; $28E1  F1
        PUSH DE                                 ; $28E2  D5
        LD DE,$6D11                             ; $28E3  11 11 6D
        PUSH AF                                 ; $28E6  F5
        CALL L292C                              ; $28E7  CD 2C 29
        LD DE,$6D08                             ; $28EA  11 08 6D
        POP AF                                  ; $28ED  F1
        LD B,$09                                ; $28EE  06 09
        CALL L2916                              ; $28F0  CD 16 29
        POP DE                                  ; $28F3  D1
        TSTC $2C,L2913                          ; $28F4  CD 3D 3A 2C 1A  test ','
        CALL PARSE_VARIABLE_ADDRESS             ; $28F9  CD 53 28
        PUSH DE                                 ; $28FC  D5
        LD DE,$6D08                             ; $28FD  11 08 6D
        LD BC,$1200                             ; $2900  01 00 12
L2903:
        EX DE,HL                                ; $2903  EB
        SYSTEM $56                              ; $2904  FF 56
        ADD A,$30                               ; $2906  C6 30
        EX DE,HL                                ; $2908  EB
        LD (HL),A                               ; $2909  77
        INC HL                                  ; $290A  23
        INC HL                                  ; $290B  23
        INC C                                   ; $290C  0C
        DJNZ L2903                              ; $290D  10 F4
        POP DE                                  ; $290F  D1
        JP FINISH_STATEMENT                     ; $2910  C3 60 24
L2913:
        JP ERROR_WHAT                           ; $2913  C3 53 3B
L2916:
        CP $62                                  ; $2916  FE 62
        JR NC,L2924                             ; $2918  30 0A
        CP $2D                                  ; $291A  FE 2D
        JR Z,L2921                              ; $291C  28 03
        SYSTEM $62                              ; $291E  FF 62
        RET                                     ; $2920  C9
L2921:
        SYSTEM $64                              ; $2921  FF 64
        RET                                     ; $2923  C9
L2924:
        JR NZ,L2929                             ; $2924  20 03
        SYSTEM $66                              ; $2926  FF 66
        RET                                     ; $2928  C9
L2929:
        SYSTEM $68                              ; $2929  FF 68
        RET                                     ; $292B  C9
L292C:
        EX DE,HL                                ; $292C  EB
        LD BC,$1200                             ; $292D  01 00 12
L2930:
        LD A,(DE)                               ; $2930  1A
        SYSTEM $58                              ; $2931  FF 58
        INC C                                   ; $2933  0C
        INC DE                                  ; $2934  13
        INC DE                                  ; $2935  13
        DJNZ L2930                              ; $2936  10 F8
        RET                                     ; $2938  C9
; RND function. Advance the seed, divide by the requested range, and return remainder plus one.
FN_RANDOM:
        CALL L2683                              ; $2939  CD 83 26
        LD A,H                                  ; $293C  7C
        OR A                                    ; $293D  B7
        JP M,ERROR_HOW                          ; $293E  FA 90 3B
        OR L                                    ; $2941  B5
        JP Z,ERROR_HOW                          ; $2942  CA 90 3B
        PUSH BC                                 ; $2945  C5
        PUSH DE                                 ; $2946  D5
        PUSH HL                                 ; $2947  E5
        CALL L2953                              ; $2948  CD 53 29
        POP DE                                  ; $294B  D1
        CALL L299F                              ; $294C  CD 9F 29
        POP DE                                  ; $294F  D1
        POP BC                                  ; $2950  C1
        INC HL                                  ; $2951  23
        RET                                     ; $2952  C9
L2953:
        LD BC,(RANDOM_SEED)                     ; $2953  ED 4B 52 6C
        LD HL,$1321                             ; $2957  21 21 13
        ADD HL,BC                               ; $295A  09
        PUSH HL                                 ; $295B  E5
        LD HL,$2776                             ; $295C  21 76 27
        ADC HL,BC                               ; $295F  ED 4A
        LD DE,($6C54)                           ; $2961  ED 5B 54 6C
        ADD HL,DE                               ; $2965  19
        EX (SP),HL                              ; $2966  E3
        ADD HL,BC                               ; $2967  09
        EX (SP),HL                              ; $2968  E3
        ADC HL,DE                               ; $2969  ED 5A
        EX (SP),HL                              ; $296B  E3
        ADD HL,BC                               ; $296C  09
        EX (SP),HL                              ; $296D  E3
        ADC HL,DE                               ; $296E  ED 5A
        EX (SP),HL                              ; $2970  E3
        LD D,E                                  ; $2971  53
        LD E,B                                  ; $2972  58
        LD B,C                                  ; $2973  41
        LD C,$00                                ; $2974  0E 00
        ADD HL,BC                               ; $2976  09
        LD (RANDOM_SEED),HL                     ; $2977  22 52 6C
        EX (SP),HL                              ; $297A  E3
        ADC HL,DE                               ; $297B  ED 5A
        LD ($6C54),HL                           ; $297D  22 54 6C
        POP DE                                  ; $2980  D1
        RET                                     ; $2981  C9
FN_ABS:
        CALL L2683                              ; $2982  CD 83 26
        DEC DE                                  ; $2985  1B
        CALL L29B4                              ; $2986  CD B4 29
        INC DE                                  ; $2989  13
        RET                                     ; $298A  C9
FN_SIZE:
        LD HL,(PROGRAM_END_PLUS_2)              ; $298B  2A 82 6C
        PUSH DE                                 ; $298E  D5
        EX DE,HL                                ; $298F  EB
        LD HL,(PROGRAM_LIMIT_POINTER)           ; $2990  2A FE 6F
        AND A                                   ; $2993  A7
        SBC HL,DE                               ; $2994  ED 52
        POP DE                                  ; $2996  D1
        RET                                     ; $2997  C9
; Sign-extend the centered KN result in L to the word returned in HL.
KNOBEXT:
        LD H,$00                                ; $2998  26 00
        LD A,L                                  ; $299A  7D
        AND A                                   ; $299B  A7
        RET P                                   ; $299C  F0
        DEC H                                   ; $299D  25
        RET                                     ; $299E  C9
L299F:
        JP L2192                                ; $299F  C3 92 21
L29A2:
        LD B,A                                  ; $29A2  47
        PUSH BC                                 ; $29A3  C5
        LD A,H                                  ; $29A4  7C
        CALL L2E83                              ; $29A5  CD 83 2E
        LD H,A                                  ; $29A8  67
        POP BC                                  ; $29A9  C1
        LD A,L                                  ; $29AA  7D
        LD D,E                                  ; $29AB  53
        CALL L2E83                              ; $29AC  CD 83 2E
        LD L,A                                  ; $29AF  6F
        NOP                                     ; $29B0  00
L29B1:
        JP L2636                                ; $29B1  C3 36 26
L29B4:
        LD A,H                                  ; $29B4  7C
        OR A                                    ; $29B5  B7
        RET P                                   ; $29B6  F0
L29B7:
        LD A,B                                  ; $29B7  78
        XOR $80                                 ; $29B8  EE 80
        LD B,A                                  ; $29BA  47
        JP L2E0E                                ; $29BB  C3 0E 2E
L29BE:
        LD B,L                                  ; $29BE  45
        EX DE,HL                                ; $29BF  EB
        JP M,ROTLEFT                            ; $29C0  FA 03 20
L29C3:
        LD A,H                                  ; $29C3  7C
        RLA                                     ; $29C4  17
        CALL L2E07                              ; $29C5  CD 07 2E
        DJNZ L29C3                              ; $29C8  10 F9
        JR L29B1                                ; $29CA  18 E5
CMD_GOTO:
        CALL L3EE1                              ; $29CC  CD E1 3E
        PUSH DE                                 ; $29CF  D5
        CALL L223C                              ; $29D0  CD 3C 22
        JP NZ,L3B91                             ; $29D3  C2 91 3B
        POP AF                                  ; $29D6  F1
        JP L2447                                ; $29D7  C3 47 24
CMD_LIST:
        LD HL,$00                               ; $29DA  21 00 00
        CALL IGNORE_SPACES                      ; $29DD  CD 36 3A
        CALL L3A30                              ; $29E0  CD 30 3A
        JR Z,L29EC                              ; $29E3  28 07
        CP $2C                                  ; $29E5  FE 2C
        JR Z,L29EC                              ; $29E7  28 03
        CALL HOOK_EVALUATE_EXPRESSION           ; $29E9  CD BF 3B
L29EC:
        PUSH HL                                 ; $29EC  E5
        LD HL,$FFFF                             ; $29ED  21 FF FF
        TSTC $2C,L29F8                          ; $29F0  CD 3D 3A 2C 03  test ','
        CALL HOOK_EVALUATE_EXPRESSION           ; $29F5  CD BF 3B
L29F8:
        PUSH DE                                 ; $29F8  D5
        POP IY                                  ; $29F9  FD E1
        EX (SP),HL                              ; $29FB  E3
        CALL L223C                              ; $29FC  CD 3C 22
L29FF:
        JR C,L2A16                              ; $29FF  38 15
        EX (SP),HL                              ; $2A01  E3
        LD A,H                                  ; $2A02  7C
        OR L                                    ; $2A03  B5
        JR Z,L2A16                              ; $2A04  28 10
        DEC HL                                  ; $2A06  2B
        EX (SP),HL                              ; $2A07  E3
        CALL L3B31                              ; $2A08  CD 31 3B
        CALL L3AA7                              ; $2A0B  CD A7 3A
        CALL L3810                              ; $2A0E  CD 10 38
        CALL L2248                              ; $2A11  CD 48 22
        JR L29FF                                ; $2A14  18 E9
L2A16:
        PUSH IY                                 ; $2A16  FD E5
        POP DE                                  ; $2A18  D1
        JP FINISH_STATEMENT                     ; $2A19  C3 60 24
; PRINT statement and item-list processing.
CMD_PRINT:
        LD C,$08                                ; $2A1C  0E 08
        TSTC $3B,L2A29                          ; $2A1E  CD 3D 3A 3B 06  test ';'
        CALL PRINT_CR                           ; $2A23  CD 65 39
        JP L245A                                ; $2A26  C3 5A 24
L2A29:
        TSTC $0D,L2A50                          ; $2A29  CD 3D 3A 0D 22  test $0D
        CALL PRINT_CR                           ; $2A2E  CD 65 39
        JP L243E                                ; $2A31  C3 3E 24
L2A34:
        TSTC $23,L2A46                          ; $2A34  CD 3D 3A 23 0D  test '#'
        CALL HOOK_EVALUATE_EXPRESSION           ; $2A39  CD BF 3B
        LD A,$C0                                ; $2A3C  3E C0
        AND L                                   ; $2A3E  A5
        OR H                                    ; $2A3F  B4
        JP NZ,ERROR_HOW                         ; $2A40  C2 90 3B
        LD C,L                                  ; $2A43  4D
        JR L2A4B                                ; $2A44  18 05
L2A46:
        CALL L3AB5                              ; $2A46  CD B5 3A
        JR L2A67                                ; $2A49  18 1C
L2A4B:
        TSTC $2C,L2A61                          ; $2A4B  CD 3D 3A 2C 11  test ','
L2A50:
        TSTC $2C,L2A5C                          ; $2A50  CD 3D 3A 2C 07  test ','
        LD A,$20                                ; $2A55  3E 20
        CALL HOOK_OUTPUT_CHARACTER              ; $2A57  CD C8 3B
        JR L2A50                                ; $2A5A  18 F4
L2A5C:
        CALL HOOK_FINISH_STATEMENT              ; $2A5C  CD B6 3B
        JR L2A34                                ; $2A5F  18 D3
L2A61:
        CALL PRINT_CR                           ; $2A61  CD 65 39
        JP FINISH_STATEMENT                     ; $2A64  C3 60 24
L2A67:
        CALL HOOK_EVALUATE_EXPRESSION           ; $2A67  CD BF 3B
        PUSH BC                                 ; $2A6A  C5
        CALL L3ADC                              ; $2A6B  CD DC 3A
        POP BC                                  ; $2A6E  C1
        JR L2A4B                                ; $2A6F  18 DA
CMD_GOSUB:
        CALL L2C1F                              ; $2A71  CD 1F 2C
        CALL L3EE1                              ; $2A74  CD E1 3E
        PUSH DE                                 ; $2A77  D5
        CALL L223C                              ; $2A78  CD 3C 22
        JP NZ,L3B91                             ; $2A7B  C2 91 3B
        LD HL,(CURRNT)                          ; $2A7E  2A 1B 6D
        PUSH HL                                 ; $2A81  E5
        LD HL,(STKGOS)                          ; $2A82  2A 1D 6D
        PUSH HL                                 ; $2A85  E5
        LD HL,$00                               ; $2A86  21 00 00
        LD (LOPVAR),HL                          ; $2A89  22 21 6D
        ADD HL,SP                               ; $2A8C  39
        LD (STKGOS),HL                          ; $2A8D  22 1D 6D
        JP L2447                                ; $2A90  C3 47 24
CMD_RETURN:
        LD HL,(STKGOS)                          ; $2A93  2A 1D 6D
        LD A,H                                  ; $2A96  7C
        OR L                                    ; $2A97  B5
        JP Z,ERROR_WHAT                         ; $2A98  CA 53 3B
        LD SP,HL                                ; $2A9B  F9
        POP HL                                  ; $2A9C  E1
        LD (STKGOS),HL                          ; $2A9D  22 1D 6D
        POP HL                                  ; $2AA0  E1
        LD (CURRNT),HL                          ; $2AA1  22 1B 6D
        POP DE                                  ; $2AA4  D1
        CALL L2C04                              ; $2AA5  CD 04 2C
        JP FINISH_STATEMENT                     ; $2AA8  C3 60 24
; FOR statement setup, including TO, optional STEP, saved line, and text pointer.
CMD_FOR:
        CALL L2C1F                              ; $2AAB  CD 1F 2C
        CALL L283C                              ; $2AAE  CD 3C 28
        DEC HL                                  ; $2AB1  2B
        LD (LOPVAR),HL                          ; $2AB2  22 21 6D
        LD HL,$2B0C                             ; $2AB5  21 0C 2B
        JP MATCH_KEYWORD                        ; $2AB8  C3 02 24
FOR_TO_CLAUSE:
        CALL HOOK_EVALUATE_EXPRESSION           ; $2ABB  CD BF 3B
        LD (LOPLMT),HL                          ; $2ABE  22 25 6D
        LD HL,$2B16                             ; $2AC1  21 16 2B
        JP MATCH_KEYWORD                        ; $2AC4  C3 02 24
FOR_STEP_CLAUSE:
        CALL HOOK_EVALUATE_EXPRESSION           ; $2AC7  CD BF 3B
        JR L2ACF                                ; $2ACA  18 03
FOR_DEFAULT_STEP:
        LD HL,$01                               ; $2ACC  21 01 00
L2ACF:
        LD (LOPINC),HL                          ; $2ACF  22 23 6D
        LD HL,(CURRNT)                          ; $2AD2  2A 1B 6D
        LD (LOPLN),HL                           ; $2AD5  22 27 6D
        EX DE,HL                                ; $2AD8  EB
        LD (LOPPT),HL                           ; $2AD9  22 29 6D
        LD BC,$0A                               ; $2ADC  01 0A 00
        LD HL,(LOPVAR)                          ; $2ADF  2A 21 6D
        EX DE,HL                                ; $2AE2  EB
        LD H,B                                  ; $2AE3  60
        LD L,B                                  ; $2AE4  68
        ADD HL,SP                               ; $2AE5  39
        JR L2AE9                                ; $2AE6  18 01
L2AE8:
        ADD HL,BC                               ; $2AE8  09
L2AE9:
        LD A,(HL)                               ; $2AE9  7E
        INC HL                                  ; $2AEA  23
        OR (HL)                                 ; $2AEB  B6
        JR Z,L2B05                              ; $2AEC  28 17
        LD A,(HL)                               ; $2AEE  7E
        DEC HL                                  ; $2AEF  2B
        CP D                                    ; $2AF0  BA
        JR NZ,L2AE8                             ; $2AF1  20 F5
        LD A,(HL)                               ; $2AF3  7E
        XOR E                                   ; $2AF4  AB
        JR NZ,L2AE8                             ; $2AF5  20 F1
        EX DE,HL                                ; $2AF7  EB
        LD H,A                                  ; $2AF8  67
        LD L,A                                  ; $2AF9  6F
        ADD HL,SP                               ; $2AFA  39
        LD B,H                                  ; $2AFB  44
        LD C,L                                  ; $2AFC  4D
        LD HL,$0A                               ; $2AFD  21 0A 00
        ADD HL,DE                               ; $2B00  19
        CALL HOOK_MOVE_PROGRAM_DOWN             ; $2B01  CD AA 3B
        LD SP,HL                                ; $2B04  F9
L2B05:
        LD HL,(LOPPT)                           ; $2B05  2A 29 6D
        EX DE,HL                                ; $2B08  EB
        JP FINISH_STATEMENT                     ; $2B09  C3 60 24
FOR_CLAUSE_TABLE:
        DB      $F7
        DW      FOR_TO_CLAUSE              ; tokenized TO
        DB      $54,$CF
        DW      FOR_TO_CLAUSE              ; text TO
        DB      $FF
        DW      ERROR_WHAT
        DB      $F5
        DW      FOR_STEP_CLAUSE            ; tokenized STEP
        DB      $53,$54,$45,$D0
        DW      FOR_STEP_CLAUSE            ; text STEP
        DB      $FF
        DW      FOR_DEFAULT_STEP

; NEXT statement. Update the loop variable, test the limit, and restore the loop position.
CMD_NEXT:
        CALL L285A                              ; $2B22  CD 5A 28
        JP C,ERROR_WHAT                         ; $2B25  DA 53 3B
        LD (VARNXT),HL                          ; $2B28  22 1F 6D
L2B2B:
        PUSH DE                                 ; $2B2B  D5
        EX DE,HL                                ; $2B2C  EB
        LD HL,(LOPVAR)                          ; $2B2D  2A 21 6D
        LD A,H                                  ; $2B30  7C
        OR L                                    ; $2B31  B5
        JP Z,L3B54                              ; $2B32  CA 54 3B
        CALL COMPARE_HL_DE                      ; $2B35  CD 2A 3A
        JR Z,L2B43                              ; $2B38  28 09
        POP DE                                  ; $2B3A  D1
        CALL L2C04                              ; $2B3B  CD 04 2C
        LD HL,(VARNXT)                          ; $2B3E  2A 1F 6D
        JR L2B2B                                ; $2B41  18 E8
L2B43:
        EX DE,HL                                ; $2B43  EB
        LD A,(DE)                               ; $2B44  1A
        LD L,A                                  ; $2B45  6F
        INC DE                                  ; $2B46  13
        LD A,(DE)                               ; $2B47  1A
        LD H,A                                  ; $2B48  67
        EX DE,HL                                ; $2B49  EB
        LD HL,(LOPINC)                          ; $2B4A  2A 23 6D
        PUSH HL                                 ; $2B4D  E5
        LD A,H                                  ; $2B4E  7C
        XOR D                                   ; $2B4F  AA
        LD A,D                                  ; $2B50  7A
        ADD HL,DE                               ; $2B51  19
        JP M,L2B59                              ; $2B52  FA 59 2B
        XOR H                                   ; $2B55  AC
        JP M,L2B7E                              ; $2B56  FA 7E 2B
L2B59:
        EX DE,HL                                ; $2B59  EB
        LD HL,(LOPVAR)                          ; $2B5A  2A 21 6D
        LD A,E                                  ; $2B5D  7B
        LD (HL),A                               ; $2B5E  77
        INC HL                                  ; $2B5F  23
        LD A,D                                  ; $2B60  7A
        LD (HL),A                               ; $2B61  77
        LD HL,(LOPLMT)                          ; $2B62  2A 25 6D
        POP AF                                  ; $2B65  F1
        OR A                                    ; $2B66  B7
        JP P,L2B6B                              ; $2B67  F2 6B 2B
        EX DE,HL                                ; $2B6A  EB
L2B6B:
        CALL COMPARE_SIGNED_HL_DE               ; $2B6B  CD 24 3A
        POP DE                                  ; $2B6E  D1
        JR C,L2B80                              ; $2B6F  38 0F
        LD HL,(LOPLN)                           ; $2B71  2A 27 6D
        LD (CURRNT),HL                          ; $2B74  22 1B 6D
        LD HL,(LOPPT)                           ; $2B77  2A 29 6D
        EX DE,HL                                ; $2B7A  EB
        JP FINISH_STATEMENT                     ; $2B7B  C3 60 24
L2B7E:
        POP HL                                  ; $2B7E  E1
        POP DE                                  ; $2B7F  D1
L2B80:
        CALL L2C04                              ; $2B80  CD 04 2C
        JP FINISH_STATEMENT                     ; $2B83  C3 60 24
; Period comment statement. Skip the remainder of the current program line.
CMD_COMMENT:
        LD HL,$00                               ; $2B86  21 00 00
        JR L2B8E                                ; $2B89  18 03
CMD_IF:
        CALL HOOK_EVALUATE_EXPRESSION           ; $2B8B  CD BF 3B
L2B8E:
        LD A,H                                  ; $2B8E  7C
        OR L                                    ; $2B8F  B5
        JP NZ,L245A                             ; $2B90  C2 5A 24
        CALL L225B                              ; $2B93  CD 5B 22
        JP NC,L2447                             ; $2B96  D2 47 24
        JP L21C3                                ; $2B99  C3 C3 21
L2B9C:
        LD HL,(STKINP)                          ; $2B9C  2A 1F 6D
        LD SP,HL                                ; $2B9F  F9
        POP HL                                  ; $2BA0  E1
        LD (CURRNT),HL                          ; $2BA1  22 1B 6D
        POP DE                                  ; $2BA4  D1
        POP DE                                  ; $2BA5  D1
CMD_INPUT:
        PUSH DE                                 ; $2BA6  D5
        CALL L3AB5                              ; $2BA7  CD B5 3A
        JR L2BD1                                ; $2BAA  18 25
        CALL L285A                              ; $2BAC  CD 5A 28
        JR C,L2BC6                              ; $2BAF  38 15
L2BB1:
        CALL L2BE1                              ; $2BB1  CD E1 2B
        LD DE,$6D2C                             ; $2BB4  11 2C 6D
        CALL HOOK_EVALUATE_EXPRESSION           ; $2BB7  CD BF 3B
        POP DE                                  ; $2BBA  D1
        EX DE,HL                                ; $2BBB  EB
        LD A,E                                  ; $2BBC  7B
        LD (HL),A                               ; $2BBD  77
        INC HL                                  ; $2BBE  23
        LD A,D                                  ; $2BBF  7A
        LD (HL),A                               ; $2BC0  77
        POP HL                                  ; $2BC1  E1
        LD (CURRNT),HL                          ; $2BC2  22 1B 6D
        POP DE                                  ; $2BC5  D1
L2BC6:
        POP AF                                  ; $2BC6  F1
        TSTC $2C,L2BCE                          ; $2BC7  CD 3D 3A 2C 02  test ','
        JR CMD_INPUT                            ; $2BCC  18 D8
L2BCE:
        JP FINISH_STATEMENT                     ; $2BCE  C3 60 24
L2BD1:
        PUSH DE                                 ; $2BD1  D5
        CALL L285A                              ; $2BD2  CD 5A 28
        JR NC,INPUT_ASSIGN_VALUE                ; $2BD5  30 03
        JP ERROR_WHAT                           ; $2BD7  C3 53 3B
INPUT_ASSIGN_VALUE:
        LD B,E                                  ; $2BDA  43
        POP DE                                  ; $2BDB  D1
        CALL L3AD2                              ; $2BDC  CD D2 3A
        JR L2BB1                                ; $2BDF  18 D0
L2BE1:
        POP BC                                  ; $2BE1  C1
        PUSH DE                                 ; $2BE2  D5
        EX DE,HL                                ; $2BE3  EB
        LD HL,(CURRNT)                          ; $2BE4  2A 1B 6D
        PUSH HL                                 ; $2BE7  E5
        LD HL,$2BA6                             ; $2BE8  21 A6 2B
        LD (CURRNT),HL                          ; $2BEB  22 1B 6D
        LD HL,$00                               ; $2BEE  21 00 00
        ADD HL,SP                               ; $2BF1  39
        LD (STKINP),HL                          ; $2BF2  22 1F 6D
        PUSH DE                                 ; $2BF5  D5
        PUSH BC                                 ; $2BF6  C5
        LD A,$20                                ; $2BF7  3E 20
        JP L2288                                ; $2BF9  C3 88 22
L2BFC:
        LD A,(DE)                               ; $2BFC  1A
        CP $0D                                  ; $2BFD  FE 0D
        JR Z,L2BCE                              ; $2BFF  28 CD
        JP ERROR_WHAT                           ; $2C01  C3 53 3B
L2C04:
        POP BC                                  ; $2C04  C1
        POP HL                                  ; $2C05  E1
        LD (LOPVAR),HL                          ; $2C06  22 21 6D
        LD A,H                                  ; $2C09  7C
        OR L                                    ; $2C0A  B5
        JR Z,L2C1D                              ; $2C0B  28 10
        POP HL                                  ; $2C0D  E1
        LD (LOPINC),HL                          ; $2C0E  22 23 6D
        POP HL                                  ; $2C11  E1
        LD (LOPLMT),HL                          ; $2C12  22 25 6D
        POP HL                                  ; $2C15  E1
        LD (LOPLN),HL                           ; $2C16  22 27 6D
        POP HL                                  ; $2C19  E1
        LD (LOPPT),HL                           ; $2C1A  22 29 6D
L2C1D:
        PUSH BC                                 ; $2C1D  C5
        RET                                     ; $2C1E  C9
L2C1F:
        LD HL,$6DEC                             ; $2C1F  21 EC 6D
        POP BC                                  ; $2C22  C1
        AND A                                   ; $2C23  A7
        SBC HL,SP                               ; $2C24  ED 72
        JP NC,L3B89                             ; $2C26  D2 89 3B
        LD HL,(LOPVAR)                          ; $2C29  2A 21 6D
        LD A,H                                  ; $2C2C  7C
        OR L                                    ; $2C2D  B5
        JR Z,PURET                              ; $2C2E  28 13
        LD HL,(LOPPT)                           ; $2C30  2A 29 6D
        PUSH HL                                 ; $2C33  E5
        LD HL,(LOPLN)                           ; $2C34  2A 27 6D
        PUSH HL                                 ; $2C37  E5
        LD HL,(LOPLMT)                          ; $2C38  2A 25 6D
        PUSH HL                                 ; $2C3B  E5
        LD HL,(LOPINC)                          ; $2C3C  2A 23 6D
        PUSH HL                                 ; $2C3F  E5
        LD HL,(LOPVAR)                          ; $2C40  2A 21 6D
; Restore the FOR state to the Z80 stack and return to the caller.
PURET:
        PUSH HL                                 ; $2C43  E5
        PUSH BC                                 ; $2C44  C5
        RET                                     ; $2C45  C9

; ============================================================================
; GRAPHICS COMMANDS
; ============================================================================

; Read the two-bit color number of the pixel at the requested coordinate.
FN_PIXEL_COLOR:
        TSTC $28,L2C8F                          ; $2C46  CD 3D 3A 28 44  test '('
        PUSH BC                                 ; $2C4B  C5
        CALL HOOK_EVALUATE_EXPRESSION           ; $2C4C  CD BF 3B
        PUSH HL                                 ; $2C4F  E5
        TSTC $2C,L2C8F                          ; $2C50  CD 3D 3A 2C 3A  test ','
        CALL HOOK_EVALUATE_EXPRESSION           ; $2C55  CD BF 3B
        TSTC $29,L2C8F                          ; $2C58  CD 3D 3A 29 32  test ')'
        POP BC                                  ; $2C5D  C1
        PUSH DE                                 ; $2C5E  D5
        LD D,L                                  ; $2C5F  55
        LD E,C                                  ; $2C60  59
        CALL L2C6A                              ; $2C61  CD 6A 2C
        LD L,A                                  ; $2C64  6F
        LD H,$00                                ; $2C65  26 00
        POP DE                                  ; $2C67  D1
        POP BC                                  ; $2C68  C1
        RET                                     ; $2C69  C9
L2C6A:
        CALL L3211                              ; $2C6A  CD 11 32
        LD B,A                                  ; $2C6D  47
        LD A,$04                                ; $2C6E  3E 04
        RET C                                   ; $2C70  D8
        INC B                                   ; $2C71  04
        LD A,(HL)                               ; $2C72  7E
L2C73:
        RLCA                                    ; $2C73  07
        RLCA                                    ; $2C74  07
        DJNZ L2C73                              ; $2C75  10 FC
        AND $03                                 ; $2C77  E6 03
        RET                                     ; $2C79  C9
L2C7A:
        PUSH HL                                 ; $2C7A  E5
        PUSH AF                                 ; $2C7B  F5
        CALL HOOK_EVALUATE_EXPRESSION           ; $2C7C  CD BF 3B
        POP AF                                  ; $2C7F  F1
        PUSH AF                                 ; $2C80  F5
        DEC A                                   ; $2C81  3D
        JR Z,L2C89                              ; $2C82  28 05
        TSTC $2C,L2C8F                          ; $2C84  CD 3D 3A 2C 06  test ','
L2C89:
        POP AF                                  ; $2C89  F1
        EX (SP),HL                              ; $2C8A  E3
        DEC A                                   ; $2C8B  3D
        JR NZ,L2C7A                             ; $2C8C  20 EC
        JP (HL)                                 ; $2C8E  E9
L2C8F:
        JP ERROR_WHAT                           ; $2C8F  C3 53 3B
; POINT statement. Normalize arguments and draw a one-pixel graphics primitive.
CMD_POINT:
        LD A,$03                                ; $2C92  3E 03
        LD HL,$2C9A                             ; $2C94  21 9A 2C
        JP L2C7A                                ; $2C97  C3 7A 2C
        POP HL                                  ; $2C9A  E1
        LD A,L                                  ; $2C9B  7D
        POP HL                                  ; $2C9C  E1
        POP BC                                  ; $2C9D  C1
        PUSH DE                                 ; $2C9E  D5
        LD D,L                                  ; $2C9F  55
        LD E,C                                  ; $2CA0  59
        CALL DRAW_POINT_CORE                    ; $2CA1  CD A8 2C
        POP DE                                  ; $2CA4  D1
        JP FINISH_STATEMENT                     ; $2CA5  C3 60 24
DRAW_POINT_CORE:
        BIT $02,A                               ; $2CA8  CB 57
        JR NZ,L2CCB                             ; $2CAA  20 1F
        RLCA                                    ; $2CAC  07
        RLCA                                    ; $2CAD  07
        AND $FC                                 ; $2CAE  E6 FC
        OUT ($0019),A                           ; $2CB0  D3 19
        BIT $05,A                               ; $2CB2  CB 6F
        JR NZ,L2CBE                             ; $2CB4  20 08
        CALL L3211                              ; $2CB6  CD 11 32
        RET C                                   ; $2CB9  D8
        OR $28                                  ; $2CBA  F6 28
        JR L2CC4                                ; $2CBC  18 06
L2CBE:
        CALL L3211                              ; $2CBE  CD 11 32
        RET C                                   ; $2CC1  D8
        OR $18                                  ; $2CC2  F6 18
L2CC4:
        OUT ($000C),A                           ; $2CC4  D3 0C
        RES $06,H                               ; $2CC6  CB B4
        LD (HL),$80                             ; $2CC8  36 80
        RET                                     ; $2CCA  C9
L2CCB:
        BIT $03,A                               ; $2CCB  CB 5F
        JR NZ,L2CF8                             ; $2CCD  20 29
        PUSH BC                                 ; $2CCF  C5
L2CD0:
        OUT ($0019),A                           ; $2CD0  D3 19
        LD A,$08                                ; $2CD2  3E 08
        OUT ($000C),A                           ; $2CD4  D3 0C
        LD ($0FFF),A                            ; $2CD6  32 FF 0F
        LD A,($4FFF)                            ; $2CD9  3A FF 4F
        LD B,A                                  ; $2CDC  47
        CALL L3211                              ; $2CDD  CD 11 32
        JR C,L2CF6                              ; $2CE0  38 14
        OR $08                                  ; $2CE2  F6 08
        OUT ($000C),A                           ; $2CE4  D3 0C
        LD A,$8C                                ; $2CE6  3E 8C
        OUT ($0019),A                           ; $2CE8  D3 19
        LD ($0FFF),A                            ; $2CEA  32 FF 0F
        LD A,($4FFF)                            ; $2CED  3A FF 4F
        LD C,A                                  ; $2CF0  4F
        LD A,B                                  ; $2CF1  78
        XOR (HL)                                ; $2CF2  AE
        AND C                                   ; $2CF3  A1
        XOR (HL)                                ; $2CF4  AE
        LD (HL),A                               ; $2CF5  77
L2CF6:
        POP BC                                  ; $2CF6  C1
        RET                                     ; $2CF7  C9
L2CF8:
        PUSH BC                                 ; $2CF8  C5
        AND $03                                 ; $2CF9  E6 03
        LD C,A                                  ; $2CFB  4F
        CALL L2C6A                              ; $2CFC  CD 6A 2C
        CP C                                    ; $2CFF  B9
        JR NC,L2CF6                             ; $2D00  30 F4
        LD A,C                                  ; $2D02  79
        JR L2CD0                                ; $2D03  18 CB
; CIRCLE statement. Midpoint-style symmetric circle rasterization using the selected draw mode.
CMD_CIRCLE:
        LD A,$04                                ; $2D05  3E 04
        LD HL,$2D0D                             ; $2D07  21 0D 2D
        JP L2C7A                                ; $2D0A  C3 7A 2C
        PUSH IY                                 ; $2D0D  FD E5
        LD IY,$00                               ; $2D0F  FD 21 00 00
        ADD IY,SP                               ; $2D13  FD 39
        PUSH DE                                 ; $2D15  D5
        LD HL,$01                               ; $2D16  21 01 00
        LD (CIRCLE_WORK),HL                     ; $2D19  22 96 6C
        DEC HL                                  ; $2D1C  2B
        LD E,(IY+$04)                           ; $2D1D  FD 5E 04
        LD D,(IY+$05)                           ; $2D20  FD 56 05
        PUSH DE                                 ; $2D23  D5
        DEC DE                                  ; $2D24  1B
        CALL L2DDD                              ; $2D25  CD DD 2D
        EX DE,HL                                ; $2D28  EB
        CALL L2E0E                              ; $2D29  CD 0E 2E
        EX DE,HL                                ; $2D2C  EB
        CALL L2DDD                              ; $2D2D  CD DD 2D
        POP HL                                  ; $2D30  E1
        ADD HL,HL                               ; $2D31  29
        DEC HL                                  ; $2D32  2B
        LD (CIRCLE_WORK+2),HL                   ; $2D33  22 98 6C
        DEC HL                                  ; $2D36  2B
        LD (CIRCLE_WORK+4),HL                   ; $2D37  22 9A 6C
L2D3A:
        LD HL,(CIRCLE_WORK+4)                   ; $2D3A  2A 9A 6C
        ADD HL,HL                               ; $2D3D  29
        BIT $07,H                               ; $2D3E  CB 7C
        JR NZ,L2D5E                             ; $2D40  20 1C
        LD DE,(CIRCLE_WORK+2)                   ; $2D42  ED 5B 98 6C
        AND A                                   ; $2D46  A7
        SBC HL,DE                               ; $2D47  ED 52
        BIT $07,H                               ; $2D49  CB 7C
        JR NZ,L2D76                             ; $2D4B  20 29
        LD HL,(CIRCLE_WORK)                     ; $2D4D  2A 96 6C
        INC HL                                  ; $2D50  23
        INC HL                                  ; $2D51  23
        LD (CIRCLE_WORK),HL                     ; $2D52  22 96 6C
        EX DE,HL                                ; $2D55  EB
        LD HL,(CIRCLE_WORK+4)                   ; $2D56  2A 9A 6C
        AND A                                   ; $2D59  A7
        SBC HL,DE                               ; $2D5A  ED 52
        JR L2D8F                                ; $2D5C  18 31
L2D5E:
        LD DE,(CIRCLE_WORK)                     ; $2D5E  ED 5B 96 6C
        ADD HL,DE                               ; $2D62  19
        BIT $07,H                               ; $2D63  CB 7C
        JR Z,L2D76                              ; $2D65  28 0F
        LD HL,(CIRCLE_WORK+2)                   ; $2D67  2A 98 6C
        DEC HL                                  ; $2D6A  2B
        DEC HL                                  ; $2D6B  2B
        LD (CIRCLE_WORK+2),HL                   ; $2D6C  22 98 6C
        EX DE,HL                                ; $2D6F  EB
        LD HL,(CIRCLE_WORK+4)                   ; $2D70  2A 9A 6C
        ADD HL,DE                               ; $2D73  19
        JR L2D8F                                ; $2D74  18 19
L2D76:
        LD HL,(CIRCLE_WORK)                     ; $2D76  2A 96 6C
        INC HL                                  ; $2D79  23
        INC HL                                  ; $2D7A  23
        LD (CIRCLE_WORK),HL                     ; $2D7B  22 96 6C
        EX DE,HL                                ; $2D7E  EB
        LD HL,(CIRCLE_WORK+2)                   ; $2D7F  2A 98 6C
        DEC HL                                  ; $2D82  2B
        DEC HL                                  ; $2D83  2B
        LD (CIRCLE_WORK+2),HL                   ; $2D84  22 98 6C
        LD BC,(CIRCLE_WORK+4)                   ; $2D87  ED 4B 9A 6C
        ADD HL,BC                               ; $2D8B  09
        AND A                                   ; $2D8C  A7
        SBC HL,DE                               ; $2D8D  ED 52
L2D8F:
        LD (CIRCLE_WORK+4),HL                   ; $2D8F  22 9A 6C
        LD HL,(CIRCLE_WORK+2)                   ; $2D92  2A 98 6C
        DEC HL                                  ; $2D95  2B
        DEC HL                                  ; $2D96  2B
        BIT $07,H                               ; $2D97  CB 7C
        JR Z,L2DB7                              ; $2D99  28 1C
        LD DE,$00                               ; $2D9B  11 00 00
        LD L,(IY+$04)                           ; $2D9E  FD 6E 04
        LD H,(IY+$05)                           ; $2DA1  FD 66 05
        CALL L2DDD                              ; $2DA4  CD DD 2D
        CALL L2E0E                              ; $2DA7  CD 0E 2E
        CALL L2DDD                              ; $2DAA  CD DD 2D
        POP DE                                  ; $2DAD  D1
        POP IY                                  ; $2DAE  FD E1
        POP HL                                  ; $2DB0  E1
        POP HL                                  ; $2DB1  E1
        POP HL                                  ; $2DB2  E1
        POP HL                                  ; $2DB3  E1
        JP FINISH_STATEMENT                     ; $2DB4  C3 60 24
L2DB7:
        LD HL,(CIRCLE_WORK+2)                   ; $2DB7  2A 98 6C
        CALL L2E06                              ; $2DBA  CD 06 2E
        PUSH HL                                 ; $2DBD  E5
        EX DE,HL                                ; $2DBE  EB
        LD HL,(CIRCLE_WORK)                     ; $2DBF  2A 96 6C
        CALL L2E06                              ; $2DC2  CD 06 2E
        CALL L2DDD                              ; $2DC5  CD DD 2D
        EX DE,HL                                ; $2DC8  EB
        CALL L2E0E                              ; $2DC9  CD 0E 2E
        EX DE,HL                                ; $2DCC  EB
        CALL L2DDD                              ; $2DCD  CD DD 2D
        CALL L2E0E                              ; $2DD0  CD 0E 2E
        CALL L2DDD                              ; $2DD3  CD DD 2D
        POP DE                                  ; $2DD6  D1
        CALL L2DDD                              ; $2DD7  CD DD 2D
        JP L2D3A                                ; $2DDA  C3 3A 2D
L2DDD:
        PUSH HL                                 ; $2DDD  E5
        PUSH DE                                 ; $2DDE  D5
        LD C,(IY+$08)                           ; $2DDF  FD 4E 08
        LD B,(IY+$09)                           ; $2DE2  FD 46 09
        ADD HL,BC                               ; $2DE5  09
        LD A,L                                  ; $2DE6  7D
        RLCA                                    ; $2DE7  07
        LD A,H                                  ; $2DE8  7C
        ADC A,$00                               ; $2DE9  CE 00
        JR NZ,L2E03                             ; $2DEB  20 16
        EX DE,HL                                ; $2DED  EB
        LD C,(IY+$06)                           ; $2DEE  FD 4E 06
        LD B,(IY+$07)                           ; $2DF1  FD 46 07
        ADD HL,BC                               ; $2DF4  09
        LD A,L                                  ; $2DF5  7D
        RLCA                                    ; $2DF6  07
        LD A,H                                  ; $2DF7  7C
        ADC A,$00                               ; $2DF8  CE 00
        JR NZ,L2E03                             ; $2DFA  20 07
        LD D,L                                  ; $2DFC  55
        LD A,(IY+$02)                           ; $2DFD  FD 7E 02
        CALL DRAW_POINT_CORE                    ; $2E00  CD A8 2C
L2E03:
        POP DE                                  ; $2E03  D1
        POP HL                                  ; $2E04  E1
        RET                                     ; $2E05  C9
L2E06:
        AND A                                   ; $2E06  A7
L2E07:
        LD A,H                                  ; $2E07  7C
        RRA                                     ; $2E08  1F
        LD H,A                                  ; $2E09  67
        LD A,L                                  ; $2E0A  7D
        RRA                                     ; $2E0B  1F
        LD L,A                                  ; $2E0C  6F
        RET                                     ; $2E0D  C9
L2E0E:
        LD A,H                                  ; $2E0E  7C
        CPL                                     ; $2E0F  2F
        LD H,A                                  ; $2E10  67
        LD A,L                                  ; $2E11  7D
        CPL                                     ; $2E12  2F
        LD L,A                                  ; $2E13  6F
        INC HL                                  ; $2E14  23
        RET                                     ; $2E15  C9
; SCROLL statement. Validate a window and invoke the screen-window scroll path.
CMD_SCROLL:
        CALL L2E1C                              ; $2E16  CD 1C 2E
        JP FINISH_STATEMENT                     ; $2E19  C3 60 24
L2E1C:
        LD A,$05                                ; $2E1C  3E 05
        LD HL,$2E24                             ; $2E1E  21 24 2E
        JP L2C7A                                ; $2E21  C3 7A 2C
L2E24:
        PUSH IY                                 ; $2E24  FD E5
        LD IY,$00                               ; $2E26  FD 21 00 00
        ADD IY,SP                               ; $2E2A  FD 39
        PUSH DE                                 ; $2E2C  D5
        CALL L3074                              ; $2E2D  CD 74 30
        JR C,L2E80                              ; $2E30  38 4E
        LD A,(IY+$06)                           ; $2E32  FD 7E 06
        ADD A,$03                               ; $2E35  C6 03
        RRCA                                    ; $2E37  0F
        RRCA                                    ; $2E38  0F
        AND $3F                                 ; $2E39  E6 3F
        LD C,A                                  ; $2E3B  4F
        LD A,(IY+$02)                           ; $2E3C  FD 7E 02
        AND A                                   ; $2E3F  A7
        JR Z,L2E80                              ; $2E40  28 3E
        LD DE,$FFD8                             ; $2E42  11 D8 FF
        LD B,(IY+$04)                           ; $2E45  FD 46 04
        LD A,(IY+$08)                           ; $2E48  FD 7E 08
        JP M,L2E53                              ; $2E4B  FA 53 2E
        LD DE,$28                               ; $2E4E  11 28 00
        ADD A,B                                 ; $2E51  80
        DEC A                                   ; $2E52  3D
L2E53:
        DEC B                                   ; $2E53  05
        JR Z,L2E80                              ; $2E54  28 2A
        PUSH DE                                 ; $2E56  D5
        LD D,A                                  ; $2E57  57
        LD E,(IY+$0A)                           ; $2E58  FD 5E 0A
        CALL L3236                              ; $2E5B  CD 36 32
        POP DE                                  ; $2E5E  D1
        LD A,(IY+$02)                           ; $2E5F  FD 7E 02
        CALL ABSOLUTE_DELTA                     ; $2E62  CD 0C 32
L2E65:
        PUSH BC                                 ; $2E65  C5
        PUSH HL                                 ; $2E66  E5
L2E67:
        PUSH BC                                 ; $2E67  C5
        PUSH DE                                 ; $2E68  D5
        LD B,$00                                ; $2E69  06 00
        EX DE,HL                                ; $2E6B  EB
        ADD HL,DE                               ; $2E6C  19
        PUSH HL                                 ; $2E6D  E5
        LDIR                                    ; $2E6E  ED B0
        POP HL                                  ; $2E70  E1
        POP DE                                  ; $2E71  D1
        POP BC                                  ; $2E72  C1
        DJNZ L2E67                              ; $2E73  10 F2
L2E75:
        LD (HL),$00                             ; $2E75  36 00
        INC HL                                  ; $2E77  23
        DEC C                                   ; $2E78  0D
        JR NZ,L2E75                             ; $2E79  20 FA
        POP HL                                  ; $2E7B  E1
        POP BC                                  ; $2E7C  C1
        DEC A                                   ; $2E7D  3D
        JR NZ,L2E65                             ; $2E7E  20 E5
L2E80:
        JP L303E                                ; $2E80  C3 3E 30
L2E83:
        DJNZ L2E86                              ; $2E83  10 01
        OR D                                    ; $2E85  B2
L2E86:
        JP L2FAB                                ; $2E86  C3 AB 2F
; SNAP statement. Copy a packed multicolor screen rectangle into caller-supplied memory.
CMD_SNAP:
        LD A,$04                                ; $2E89  3E 04
        LD HL,$2E91                             ; $2E8B  21 91 2E
        JP L2C7A                                ; $2E8E  C3 7A 2C
        TSTC $2C,L2F05                          ; $2E91  CD 3D 3A 2C 6F  test ','
        CALL PARSE_VARIABLE_ADDRESS             ; $2E96  CD 53 28
        PUSH HL                                 ; $2E99  E5
        PUSH IY                                 ; $2E9A  FD E5
        LD IY,$00                               ; $2E9C  FD 21 00 00
        ADD IY,SP                               ; $2EA0  FD 39
        PUSH DE                                 ; $2EA2  D5
        CALL L3074                              ; $2EA3  CD 74 30
        JR C,L2F24                              ; $2EA6  38 7C
        PUSH IX                                 ; $2EA8  DD E5
        LD A,(IY+$06)                           ; $2EAA  FD 7E 06
        LD L,(IY+$02)                           ; $2EAD  FD 6E 02
        LD H,(IY+$03)                           ; $2EB0  FD 66 03
        LD (HL),A                               ; $2EB3  77
        INC HL                                  ; $2EB4  23
        LD (HL),$00                             ; $2EB5  36 00
        INC HL                                  ; $2EB7  23
        ADD A,$03                               ; $2EB8  C6 03
        RRCA                                    ; $2EBA  0F
        RRCA                                    ; $2EBB  0F
        AND $3F                                 ; $2EBC  E6 3F
        LD E,A                                  ; $2EBE  5F
        LD D,(IY+$04)                           ; $2EBF  FD 56 04
        LD (HL),D                               ; $2EC2  72
        INC HL                                  ; $2EC3  23
        LD (HL),$00                             ; $2EC4  36 00
        INC HL                                  ; $2EC6  23
        PUSH HL                                 ; $2EC7  E5
        POP IX                                  ; $2EC8  DD E1
        PUSH DE                                 ; $2ECA  D5
        LD E,(IY+$0A)                           ; $2ECB  FD 5E 0A
        LD A,(IY+$08)                           ; $2ECE  FD 7E 08
        ADD A,D                                 ; $2ED1  82
        DEC A                                   ; $2ED2  3D
        LD D,A                                  ; $2ED3  57
        CALL L3236                              ; $2ED4  CD 36 32
        PUSH HL                                 ; $2ED7  E5
        POP IY                                  ; $2ED8  FD E1
        LD C,A                                  ; $2EDA  4F
        POP DE                                  ; $2EDB  D1
        JR Z,L2F08                              ; $2EDC  28 2A
L2EDE:
        PUSH DE                                 ; $2EDE  D5
        PUSH IY                                 ; $2EDF  FD E5
        LD H,(IY)                               ; $2EE1  FD 66 00
L2EE4:
        INC IY                                  ; $2EE4  FD 23
        LD D,(IY)                               ; $2EE6  FD 56 00
        LD L,D                                  ; $2EE9  6A
        LD B,C                                  ; $2EEA  41
L2EEB:
        ADD HL,HL                               ; $2EEB  29
        ADD HL,HL                               ; $2EEC  29
        DJNZ L2EEB                              ; $2EED  10 FC
        LD (IX),H                               ; $2EEF  DD 74 00
        LD H,D                                  ; $2EF2  62
        INC IX                                  ; $2EF3  DD 23
        DEC E                                   ; $2EF5  1D
        JR NZ,L2EE4                             ; $2EF6  20 EC
        POP IY                                  ; $2EF8  FD E1
        LD DE,$28                               ; $2EFA  11 28 00
        ADD IY,DE                               ; $2EFD  FD 19
        POP DE                                  ; $2EFF  D1
        DEC D                                   ; $2F00  15
        JR NZ,L2EDE                             ; $2F01  20 DB
        JR L2F22                                ; $2F03  18 1D
L2F05:
        JP ERROR_WHAT                           ; $2F05  C3 53 3B
L2F08:
        LD BC,$28                               ; $2F08  01 28 00
L2F0B:
        LD A,E                                  ; $2F0B  7B
        PUSH IY                                 ; $2F0C  FD E5
L2F0E:
        LD L,(IY)                               ; $2F0E  FD 6E 00
        LD (IX),L                               ; $2F11  DD 75 00
        INC IX                                  ; $2F14  DD 23
        INC IY                                  ; $2F16  FD 23
        DEC A                                   ; $2F18  3D
        JR NZ,L2F0E                             ; $2F19  20 F3
        POP IY                                  ; $2F1B  FD E1
        ADD IY,BC                               ; $2F1D  FD 09
        DEC D                                   ; $2F1F  15
        JR NZ,L2F0B                             ; $2F20  20 E9
L2F22:
        POP IX                                  ; $2F22  DD E1
L2F24:
        POP DE                                  ; $2F24  D1
        POP IY                                  ; $2F25  FD E1
        POP HL                                  ; $2F27  E1
        POP HL                                  ; $2F28  E1
        POP HL                                  ; $2F29  E1
        POP HL                                  ; $2F2A  E1
        POP HL                                  ; $2F2B  E1
        JP FINISH_STATEMENT                     ; $2F2C  C3 60 24
; SHOW statement. Restore a SNAP buffer using overlay, OR, XOR, or blank mode.
CMD_SHOW:
        LD A,$03                                ; $2F2F  3E 03
        LD HL,$2F37                             ; $2F31  21 37 2F
        JP L2C7A                                ; $2F34  C3 7A 2C
        TSTC $2C,L2F41                          ; $2F37  CD 3D 3A 2C 05  test ','
        CALL PARSE_VARIABLE_ADDRESS             ; $2F3C  CD 53 28
        JR L2F44                                ; $2F3F  18 03
L2F41:
        JP ERROR_WHAT                           ; $2F41  C3 53 3B
L2F44:
        POP BC                                  ; $2F44  C1
        LD A,C                                  ; $2F45  79
        LD B,$00                                ; $2F46  06 00
        LD C,(HL)                               ; $2F48  4E
        PUSH BC                                 ; $2F49  C5
        INC HL                                  ; $2F4A  23
        INC HL                                  ; $2F4B  23
        LD C,(HL)                               ; $2F4C  4E
        PUSH BC                                 ; $2F4D  C5
        PUSH DE                                 ; $2F4E  D5
        PUSH IY                                 ; $2F4F  FD E5
        LD IY,$00                               ; $2F51  FD 21 00 00
        ADD IY,SP                               ; $2F55  FD 39
        PUSH DE                                 ; $2F57  D5
        PUSH HL                                 ; $2F58  E5
        PUSH AF                                 ; $2F59  F5
        PUSH HL                                 ; $2F5A  E5
        CALL L3074                              ; $2F5B  CD 74 30
        POP HL                                  ; $2F5E  E1
        JR C,L2FA6                              ; $2F5F  38 45
        LD A,(IY+$04)                           ; $2F61  FD 7E 04
        CP (HL)                                 ; $2F64  BE
        JR NZ,L2FA6                             ; $2F65  20 3F
        LD B,A                                  ; $2F67  47
        DEC HL                                  ; $2F68  2B
        DEC HL                                  ; $2F69  2B
        LD A,(IY+$06)                           ; $2F6A  FD 7E 06
        CP (HL)                                 ; $2F6D  BE
        JR NZ,L2FA6                             ; $2F6E  20 36
        ADD A,$03                               ; $2F70  C6 03
        RRCA                                    ; $2F72  0F
        RRCA                                    ; $2F73  0F
        AND $3F                                 ; $2F74  E6 3F
        LD C,A                                  ; $2F76  4F
        LD A,(IY+$08)                           ; $2F77  FD 7E 08
        ADD A,B                                 ; $2F7A  80
        DEC A                                   ; $2F7B  3D
        LD D,A                                  ; $2F7C  57
        LD E,(IY+$0A)                           ; $2F7D  FD 5E 0A
        CALL L3236                              ; $2F80  CD 36 32
        LD D,A                                  ; $2F83  57
        POP AF                                  ; $2F84  F1
        RLCA                                    ; $2F85  07
        RLCA                                    ; $2F86  07
        RLCA                                    ; $2F87  07
        RLCA                                    ; $2F88  07
        AND $70                                 ; $2F89  E6 70
        OR D                                    ; $2F8B  B2
        OUT ($000C),A                           ; $2F8C  D3 0C
        RES $06,H                               ; $2F8E  CB B4
        POP DE                                  ; $2F90  D1
        INC DE                                  ; $2F91  13
        INC DE                                  ; $2F92  13
        EX DE,HL                                ; $2F93  EB
L2F94:
        XOR A                                   ; $2F94  AF
        PUSH BC                                 ; $2F95  C5
        PUSH DE                                 ; $2F96  D5
        LD B,A                                  ; $2F97  47
        LDIR                                    ; $2F98  ED B0
        LD (DE),A                               ; $2F9A  12
        POP DE                                  ; $2F9B  D1
        EX DE,HL                                ; $2F9C  EB
        LD C,$28                                ; $2F9D  0E 28
        ADD HL,BC                               ; $2F9F  09
        EX DE,HL                                ; $2FA0  EB
        POP BC                                  ; $2FA1  C1
        DJNZ L2F94                              ; $2FA2  10 F0
        JR L2FA8                                ; $2FA4  18 02
L2FA6:
        POP AF                                  ; $2FA6  F1
        POP AF                                  ; $2FA7  F1
L2FA8:
        JP L2F24                                ; $2FA8  C3 24 2F
L2FAB:
        DJNZ L2FAE                              ; $2FAB  10 01
        XOR D                                   ; $2FAD  AA
L2FAE:
        DJNZ L2FB1                              ; $2FAE  10 01
        AND D                                   ; $2FB0  A2
L2FB1:
        RET                                     ; $2FB1  C9
        DB      $00                                                             ; $2FB2

CMD_BOX:
        CALL L2FB9                              ; $2FB3  CD B9 2F
        JP FINISH_STATEMENT                     ; $2FB6  C3 60 24
L2FB9:
        LD A,$05                                ; $2FB9  3E 05
        LD HL,$2FC1                             ; $2FBB  21 C1 2F
        JP L2C7A                                ; $2FBE  C3 7A 2C
L2FC1:
        PUSH IY                                 ; $2FC1  FD E5
        LD IY,$00                               ; $2FC3  FD 21 00 00
        ADD IY,SP                               ; $2FC7  FD 39
        PUSH DE                                 ; $2FC9  D5
        CALL L3074                              ; $2FCA  CD 74 30
        JR C,L303E                              ; $2FCD  38 6F
        LD C,(IY+$02)                           ; $2FCF  FD 4E 02
        LD A,C                                  ; $2FD2  79
        AND A                                   ; $2FD3  A7
        JR Z,L303E                              ; $2FD4  28 68
        AND $04                                 ; $2FD6  E6 04
        LD ($6C92),A                            ; $2FD8  32 92 6C
        LD A,C                                  ; $2FDB  79
        AND $03                                 ; $2FDC  E6 03
        LD C,A                                  ; $2FDE  4F
        LD B,$00                                ; $2FDF  06 00
        LD HL,TBLOF55X                          ; $2FE1  21 8D 31
        ADD HL,BC                               ; $2FE4  09
        LD A,(HL)                               ; $2FE5  7E
        LD (LINE_GRAPHICS_WORK),A               ; $2FE6  32 91 6C
        LD E,(IY+$06)                           ; $2FE9  FD 5E 06
L2FEC:
        LD A,E                                  ; $2FEC  7B
        AND A                                   ; $2FED  A7
        JR Z,L303E                              ; $2FEE  28 4E
        LD A,(IY+$0A)                           ; $2FF0  FD 7E 0A
        AND $03                                 ; $2FF3  E6 03
        CP $01                                  ; $2FF5  FE 01
        JR NZ,L3007                             ; $2FF7  20 0E
        LD A,E                                  ; $2FF9  7B
        CP $04                                  ; $2FFA  FE 04
        JR C,L3032                              ; $2FFC  38 34
        LD C,$FF                                ; $2FFE  0E FF
        CALL L3047                              ; $3000  CD 47 30
        LD D,$04                                ; $3003  16 04
        JR L3026                                ; $3005  18 1F
L3007:
        DEC A                                   ; $3007  3D
        AND $03                                 ; $3008  E6 03
        LD C,A                                  ; $300A  4F
        LD A,$04                                ; $300B  3E 04
        SUB C                                   ; $300D  91
        CP E                                    ; $300E  BB
        JR C,L3012                              ; $300F  38 01
        LD A,E                                  ; $3011  7B
L3012:
        LD B,A                                  ; $3012  47
        LD D,A                                  ; $3013  57
        XOR A                                   ; $3014  AF
L3015:
        RRCA                                    ; $3015  0F
        RRCA                                    ; $3016  0F
        OR $C0                                  ; $3017  F6 C0
        DJNZ L3015                              ; $3019  10 FA
        LD B,C                                  ; $301B  41
L301C:
        RRCA                                    ; $301C  0F
        RRCA                                    ; $301D  0F
        AND $3F                                 ; $301E  E6 3F
        DJNZ L301C                              ; $3020  10 FA
        LD C,A                                  ; $3022  4F
        CALL L3047                              ; $3023  CD 47 30
L3026:
        LD A,D                                  ; $3026  7A
        ADD A,(IY+$0A)                          ; $3027  FD 86 0A
        LD (IY+$0A),A                           ; $302A  FD 77 0A
        LD A,E                                  ; $302D  7B
        SUB D                                   ; $302E  92
        LD E,A                                  ; $302F  5F
        JR L2FEC                                ; $3030  18 BA
L3032:
        LD B,A                                  ; $3032  47
        XOR A                                   ; $3033  AF
L3034:
        RRCA                                    ; $3034  0F
        RRCA                                    ; $3035  0F
        OR $C0                                  ; $3036  F6 C0
        DJNZ L3034                              ; $3038  10 FA
        LD C,A                                  ; $303A  4F
        CALL L3047                              ; $303B  CD 47 30
L303E:
        POP DE                                  ; $303E  D1
        POP IY                                  ; $303F  FD E1
        POP HL                                  ; $3041  E1
        POP HL                                  ; $3042  E1
        POP HL                                  ; $3043  E1
        POP HL                                  ; $3044  E1
        POP HL                                  ; $3045  E1
        RET                                     ; $3046  C9
L3047:
        PUSH DE                                 ; $3047  D5
        LD D,(IY+$08)                           ; $3048  FD 56 08
        LD E,(IY+$0A)                           ; $304B  FD 5E 0A
        CALL L3236                              ; $304E  CD 36 32
        LD DE,$FFD8                             ; $3051  11 D8 FF
        LD B,(IY+$04)                           ; $3054  FD 46 04
        LD A,($6C92)                            ; $3057  3A 92 6C
        AND A                                   ; $305A  A7
        JR NZ,L3068                             ; $305B  20 0B
L305D:
        LD A,(LINE_GRAPHICS_WORK)               ; $305D  3A 91 6C
        AND C                                   ; $3060  A1
        XOR (HL)                                ; $3061  AE
        LD (HL),A                               ; $3062  77
        ADD HL,DE                               ; $3063  19
        DJNZ L305D                              ; $3064  10 F7
        POP DE                                  ; $3066  D1
        RET                                     ; $3067  C9
L3068:
        LD A,(LINE_GRAPHICS_WORK)               ; $3068  3A 91 6C
        XOR (HL)                                ; $306B  AE
        AND C                                   ; $306C  A1
        XOR (HL)                                ; $306D  AE
        LD (HL),A                               ; $306E  77
        ADD HL,DE                               ; $306F  19
        DJNZ L3068                              ; $3070  10 F6
        POP DE                                  ; $3072  D1
        RET                                     ; $3073  C9
L3074:
        LD HL,(WINDOW_POINTER)                  ; $3074  2A 8B 6C
        CALL L308E                              ; $3077  CD 8E 30
        RET C                                   ; $307A  D8
        PUSH IY                                 ; $307B  FD E5
        DEC IY                                  ; $307D  FD 2B
        DEC IY                                  ; $307F  FD 2B
        LD HL,(WINDOW_POINTER)                  ; $3081  2A 8B 6C
        INC HL                                  ; $3084  23
        INC HL                                  ; $3085  23
        INC HL                                  ; $3086  23
        INC HL                                  ; $3087  23
        CALL L308E                              ; $3088  CD 8E 30
        POP IY                                  ; $308B  FD E1
        RET                                     ; $308D  C9
L308E:
        LD E,(HL)                               ; $308E  5E
        INC HL                                  ; $308F  23
        LD D,(HL)                               ; $3090  56
        INC HL                                  ; $3091  23
        LD C,(HL)                               ; $3092  4E
        INC HL                                  ; $3093  23
        LD B,(HL)                               ; $3094  46
        PUSH BC                                 ; $3095  C5
        LD L,(IY+$0A)                           ; $3096  FD 6E 0A
        LD H,(IY+$0B)                           ; $3099  FD 66 0B
        LD C,(IY+$06)                           ; $309C  FD 4E 06
        LD B,(IY+$07)                           ; $309F  FD 46 07
        CALL L311D                              ; $30A2  CD 1D 31
        JR Z,L311A                              ; $30A5  28 73
        DEC BC                                  ; $30A7  0B
        CALL L312D                              ; $30A8  CD 2D 31
        AND A                                   ; $30AB  A7
        SBC HL,BC                               ; $30AC  ED 42
        LD (IY+$0A),L                           ; $30AE  FD 75 0A
        LD (IY+$0B),H                           ; $30B1  FD 74 0B
        EX DE,HL                                ; $30B4  EB
        CALL L3135                              ; $30B5  CD 35 31
        JR C,L311A                              ; $30B8  38 60
        EX (SP),HL                              ; $30BA  E3
        CALL L3135                              ; $30BB  CD 35 31
        JR C,L30DF                              ; $30BE  38 1F
        PUSH HL                                 ; $30C0  E5
        EX DE,HL                                ; $30C1  EB
        AND A                                   ; $30C2  A7
        SBC HL,DE                               ; $30C3  ED 52
        EX DE,HL                                ; $30C5  EB
        LD L,(IY+$06)                           ; $30C6  FD 6E 06
        LD H,(IY+$07)                           ; $30C9  FD 66 07
        ADD HL,DE                               ; $30CC  19
        LD (IY+$06),L                           ; $30CD  FD 75 06
        LD (IY+$07),H                           ; $30D0  FD 74 07
        CALL L3126                              ; $30D3  CD 26 31
        JR Z,L3119                              ; $30D6  28 41
        POP HL                                  ; $30D8  E1
        LD (IY+$0A),L                           ; $30D9  FD 75 0A
        LD (IY+$0B),H                           ; $30DC  FD 74 0B
L30DF:
        EX DE,HL                                ; $30DF  EB
        LD L,(IY+$0A)                           ; $30E0  FD 6E 0A
        LD H,(IY+$0B)                           ; $30E3  FD 66 0B
        LD C,(IY+$06)                           ; $30E6  FD 4E 06
        LD B,(IY+$07)                           ; $30E9  FD 46 07
        CALL L311D                              ; $30EC  CD 1D 31
        JR Z,L311A                              ; $30EF  28 29
        DEC BC                                  ; $30F1  0B
        ADD HL,BC                               ; $30F2  09
        EX DE,HL                                ; $30F3  EB
        CALL L3135                              ; $30F4  CD 35 31
        POP HL                                  ; $30F7  E1
        JR Z,L3117                              ; $30F8  28 1D
        JR NC,L311B                             ; $30FA  30 1F
        CALL L3135                              ; $30FC  CD 35 31
        JR NC,L3117                             ; $30FF  30 16
        AND A                                   ; $3101  A7
        SBC HL,DE                               ; $3102  ED 52
        EX DE,HL                                ; $3104  EB
        LD L,(IY+$06)                           ; $3105  FD 6E 06
        LD H,(IY+$07)                           ; $3108  FD 66 07
        ADD HL,DE                               ; $310B  19
        LD (IY+$06),L                           ; $310C  FD 75 06
        LD (IY+$07),H                           ; $310F  FD 74 07
        CALL L3126                              ; $3112  CD 26 31
        JR Z,L311B                              ; $3115  28 04
L3117:
        AND A                                   ; $3117  A7
        RET                                     ; $3118  C9
L3119:
        POP HL                                  ; $3119  E1
L311A:
        POP HL                                  ; $311A  E1
L311B:
        SCF                                     ; $311B  37
        RET                                     ; $311C  C9
L311D:
        LD A,B                                  ; $311D  78
        AND A                                   ; $311E  A7
        JP M,L3124                              ; $311F  FA 24 31
        OR C                                    ; $3122  B1
        RET                                     ; $3123  C9
L3124:
        XOR A                                   ; $3124  AF
        RET                                     ; $3125  C9
L3126:
        LD A,H                                  ; $3126  7C
        AND A                                   ; $3127  A7
        JP M,L3124                              ; $3128  FA 24 31
        OR L                                    ; $312B  B5
        RET                                     ; $312C  C9
L312D:
        AND A                                   ; $312D  A7
        LD A,B                                  ; $312E  78
        RRA                                     ; $312F  1F
        LD B,A                                  ; $3130  47
        LD A,C                                  ; $3131  79
        RRA                                     ; $3132  1F
        LD C,A                                  ; $3133  4F
        RET                                     ; $3134  C9
L3135:
        LD A,H                                  ; $3135  7C
        XOR D                                   ; $3136  AA
        JP P,L3140                              ; $3137  F2 40 31
        EX DE,HL                                ; $313A  EB
        CALL L3140                              ; $313B  CD 40 31
        EX DE,HL                                ; $313E  EB
        RET                                     ; $313F  C9
L3140:
        LD A,H                                  ; $3140  7C
        CP D                                    ; $3141  BA
        RET NZ                                  ; $3142  C0
        LD A,L                                  ; $3143  7D
        CP E                                    ; $3144  BB
        RET                                     ; $3145  C9

; ============================================================================
; SCREEN, VECTOR, TEXT, AND FONT SUPPORT
; ============================================================================

; CLEAR statement. Clear the screen and return to the statement finisher.
CMD_CLEAR:
        CALL HOOK_NOOP_5                        ; $3146  CD C5 3B
        PUSH DE                                 ; $3149  D5
        LD HL,$4000                             ; $314A  21 00 40
        LD (HL),L                               ; $314D  75
        LD DE,$4001                             ; $314E  11 01 40
        LD BC,$0FFF                             ; $3151  01 FF 0F
        LDIR                                    ; $3154  ED B0
        CALL L34BC                              ; $3156  CD BC 34
        POP DE                                  ; $3159  D1
        JP FINISH_STATEMENT                     ; $315A  C3 60 24
; LINE statement. Build the vector control block and run the signed coordinate stepper.
CMD_LINE:
        LD A,$03                                ; $315D  3E 03
        LD HL,$3165                             ; $315F  21 65 31
        JP L2C7A                                ; $3162  C3 7A 2C
        PUSH IY                                 ; $3165  FD E5
        LD IY,$00                               ; $3167  FD 21 00 00
        ADD IY,SP                               ; $316B  FD 39
        PUSH DE                                 ; $316D  D5
        LD DE,(OLDXY)                           ; $316E  ED 5B 04 6D
        LD H,(IY+$04)                           ; $3172  FD 66 04
        LD L,(IY+$06)                           ; $3175  FD 6E 06
        LD (OLDXY),HL                           ; $3178  22 04 6D
        LD A,(IY+$02)                           ; $317B  FD 7E 02
        AND A                                   ; $317E  A7
        JR Z,L3184                              ; $317F  28 03
        CALL VECTOR_DRAW_CORE                   ; $3181  CD 91 31
L3184:
        POP DE                                  ; $3184  D1
        POP IY                                  ; $3185  FD E1
        POP HL                                  ; $3187  E1
        POP HL                                  ; $3188  E1
        POP HL                                  ; $3189  E1
        JP FINISH_STATEMENT                     ; $318A  C3 60 24
; Solid two-bit color bytes used by BOX.
TBLOF55X:
        DB      $00,$55,$AA,$FF                                                 ; $318D  .U

VECTOR_DRAW_CORE:
        PUSH DE                                 ; $3191  D5
        LD B,L                                  ; $3192  45
        LD C,E                                  ; $3193  4B
        CALL CALCULATE_VECTOR_DELTA             ; $3194  CD E3 31
        LD E,B                                  ; $3197  58
        LD L,C                                  ; $3198  69
        LD B,H                                  ; $3199  44
        LD C,D                                  ; $319A  4A
        CALL CALCULATE_VECTOR_DELTA             ; $319B  CD E3 31
        LD H,C                                  ; $319E  61
        LD D,B                                  ; $319F  50
        LD (LINE_MATH_WORK),HL                  ; $31A0  22 8D 6C
        LD C,$00                                ; $31A3  0E 00
        LD A,D                                  ; $31A5  7A
        CP E                                    ; $31A6  BB
        JR C,VECTOR_AXIS_SETUP                  ; $31A7  38 03
        LD D,E                                  ; $31A9  53
        LD E,A                                  ; $31AA  5F
        INC C                                   ; $31AB  0C
VECTOR_AXIS_SETUP:
        LD A,D                                  ; $31AC  7A
        SRL A                                   ; $31AD  CB 3F
        LD B,A                                  ; $31AF  47
        EX DE,HL                                ; $31B0  EB
        LD ($6C8F),HL                           ; $31B1  22 8F 6C
        POP DE                                  ; $31B4  D1
        LD A,L                                  ; $31B5  7D
        INC A                                   ; $31B6  3C
L31B7:
        PUSH AF                                 ; $31B7  F5
        LD A,(IY+$02)                           ; $31B8  FD 7E 02
        CALL DRAW_POINT_CORE                    ; $31BB  CD A8 2C
        LD HL,($6C8F)                           ; $31BE  2A 8F 6C
        LD A,B                                  ; $31C1  78
        ADD A,H                                 ; $31C2  84
        CP L                                    ; $31C3  BD
        JR C,L31D3                              ; $31C4  38 0D
        SUB L                                   ; $31C6  95
        LD B,A                                  ; $31C7  47
        LD HL,(LINE_MATH_WORK)                  ; $31C8  2A 8D 6C
        LD A,D                                  ; $31CB  7A
        ADD A,H                                 ; $31CC  84
        LD D,A                                  ; $31CD  57
VECTOR_STEP_COORDINATE:
        LD A,E                                  ; $31CE  7B
        ADD A,L                                 ; $31CF  85
        LD E,A                                  ; $31D0  5F
        JR L31DE                                ; $31D1  18 0B
L31D3:
        LD B,A                                  ; $31D3  47
        LD HL,(LINE_MATH_WORK)                  ; $31D4  2A 8D 6C
        LD A,C                                  ; $31D7  79
        RRCA                                    ; $31D8  0F
        JR NC,VECTOR_STEP_COORDINATE            ; $31D9  30 F3
        LD A,D                                  ; $31DB  7A
        ADD A,H                                 ; $31DC  84
        LD D,A                                  ; $31DD  57
L31DE:
        POP AF                                  ; $31DE  F1
        DEC A                                   ; $31DF  3D
        JR NZ,L31B7                             ; $31E0  20 D5
        RET                                     ; $31E2  C9
CALCULATE_VECTOR_DELTA:
        PUSH HL                                 ; $31E3  E5
        PUSH DE                                 ; $31E4  D5
        LD L,C                                  ; $31E5  69
        CALL L3205                              ; $31E6  CD 05 32
        EX DE,HL                                ; $31E9  EB
        LD L,B                                  ; $31EA  68
        CALL L3205                              ; $31EB  CD 05 32
        XOR A                                   ; $31EE  AF
        SBC HL,DE                               ; $31EF  ED 52
        OR H                                    ; $31F1  B4
        JR Z,L31FB                              ; $31F2  28 07
        LD C,A                                  ; $31F4  4F
        LD A,L                                  ; $31F5  7D
        CPL                                     ; $31F6  2F
        INC A                                   ; $31F7  3C
        LD B,A                                  ; $31F8  47
        JR L3202                                ; $31F9  18 07
L31FB:
        OR L                                    ; $31FB  B5
        JR Z,L3200                              ; $31FC  28 02
        LD A,$01                                ; $31FE  3E 01
L3200:
        LD B,L                                  ; $3200  45
        LD C,A                                  ; $3201  4F
L3202:
        POP DE                                  ; $3202  D1
        POP HL                                  ; $3203  E1
        RET                                     ; $3204  C9
L3205:
        LD H,$00                                ; $3205  26 00
        LD A,L                                  ; $3207  7D
        AND A                                   ; $3208  A7
        RET P                                   ; $3209  F0
        DEC H                                   ; $320A  25
        RET                                     ; $320B  C9
ABSOLUTE_DELTA:
        AND A                                   ; $320C  A7
        RET P                                   ; $320D  F0
        CPL                                     ; $320E  2F
        INC A                                   ; $320F  3C
        RET                                     ; $3210  C9
L3211:
        LD HL,(WINDOW_POINTER)                  ; $3211  2A 8B 6C
        LD A,E                                  ; $3214  7B
        CALL L3259                              ; $3215  CD 59 32
        INC HL                                  ; $3218  23
        INC HL                                  ; $3219  23
        JR Z,L3223                              ; $321A  28 07
        JR NC,L3234                             ; $321C  30 16
        CALL L3259                              ; $321E  CD 59 32
        JR C,L3234                              ; $3221  38 11
L3223:
        INC HL                                  ; $3223  23
        INC HL                                  ; $3224  23
        LD A,D                                  ; $3225  7A
        CALL L3259                              ; $3226  CD 59 32
        JR Z,L3236                              ; $3229  28 0B
        JR NC,L3234                             ; $322B  30 07
        INC HL                                  ; $322D  23
        INC HL                                  ; $322E  23
        CALL L3259                              ; $322F  CD 59 32
        JR NC,L3236                             ; $3232  30 02
L3234:
        SCF                                     ; $3234  37
        RET                                     ; $3235  C9
L3236:
        PUSH BC                                 ; $3236  C5
        LD A,D                                  ; $3237  7A
        CPL                                     ; $3238  2F
        ADD A,$34                               ; $3239  C6 34
        LD L,A                                  ; $323B  6F
        LD H,$00                                ; $323C  26 00
        ADD HL,HL                               ; $323E  29
        ADD HL,HL                               ; $323F  29
        ADD HL,HL                               ; $3240  29
        LD B,H                                  ; $3241  44
        LD C,L                                  ; $3242  4D
        ADD HL,HL                               ; $3243  29
        ADD HL,HL                               ; $3244  29
        ADD HL,BC                               ; $3245  09
        LD A,E                                  ; $3246  7B
        ADD A,$4F                               ; $3247  C6 4F
        RRCA                                    ; $3249  0F
        RRCA                                    ; $324A  0F
        AND $3F                                 ; $324B  E6 3F
        LD C,A                                  ; $324D  4F
        LD B,$00                                ; $324E  06 00
        ADD HL,BC                               ; $3250  09
        SET $06,H                               ; $3251  CB F4
        LD A,E                                  ; $3253  7B
        DEC A                                   ; $3254  3D
        AND $03                                 ; $3255  E6 03
        POP BC                                  ; $3257  C1
        RET                                     ; $3258  C9
L3259:
        XOR (HL)                                ; $3259  AE
        JP M,L3260                              ; $325A  FA 60 32
        XOR (HL)                                ; $325D  AE
        CP (HL)                                 ; $325E  BE
        RET                                     ; $325F  C9
L3260:
        XOR (HL)                                ; $3260  AE
        CP (HL)                                 ; $3261  BE
        CCF                                     ; $3262  3F
        RET                                     ; $3263  C9
TOKEN_TEXT_TABLE:
        DB      $4C,$49,$53,$D4,$43,$4C,$45,$41,$D2,$52,$55,$CE,$4E,$45,$58,$D4 ; $3264  LIS.CLEA.RU.NEX
        DB      $4C,$49,$4E,$C5,$49,$C6,$47,$4F,$54,$CF,$47,$4F,$53,$55,$C2,$52 ; $3274  LIN.I.GOT.GOSU.R
        DB      $45,$54,$55,$52,$CE,$42,$4F,$D8,$46,$4F,$D2,$49,$4E,$50,$55,$D4 ; $3284  ETUR.BO.FO.INPU
        DB      $50,$52,$49,$4E,$D4,$53,$54,$45,$D0,$52,$4E,$C4,$54,$CF,$44,$41 ; $3294  PRIN.STE.RN.T.DA
        DB      $54,$C1,$43,$49,$52,$43,$4C,$C5,$50,$4F,$49,$4E,$D4,$44,$45,$46 ; $32A4  T.CIRCL.POIN.DEF
        DB      $41,$55,$4C,$D4,$53,$48,$4F,$D7,$53,$4E,$41,$D0,$5A,$45,$52,$CF ; $32B4  AUL.SHO.SNA.ZER
        DB      $53,$43,$52,$4F,$4C,$CC                                         ; $32C4  SCROL

FN_SMALL_FONT:
        LD HL,$331C                             ; $32CA  21 1C 33
        RET                                     ; $32CD  C9
FN_LARGE_FONT:
        LD HL,$6CA2                             ; $32CE  21 A2 6C
        RET                                     ; $32D1  C9
CMD_TV:
        TSTC $3D,L32E1                          ; $32D2  CD 3D 3A 3D 0A  test '='
        CALL HOOK_EVALUATE_EXPRESSION           ; $32D7  CD BF 3B
        LD A,L                                  ; $32DA  7D
        CALL HOOK_OUTPUT_CHARACTER              ; $32DB  CD C8 3B
        JP FINISH_STATEMENT                     ; $32DE  C3 60 24
L32E1:
        JP ERROR_WHAT                           ; $32E1  C3 53 3B
        LD A,$0D                                ; $32E4  3E 0D
; Route one character through 300-baud output, update LC, and draw it via VDM.
OUTPUT:
        PUSH HL                                 ; $32E6  E5
        PUSH DE                                 ; $32E7  D5
        PUSH BC                                 ; $32E8  C5
        PUSH AF                                 ; $32E9  F5
        LD D,A                                  ; $32EA  57
        CALL L39EA                              ; $32EB  CD EA 39
        LD A,D                                  ; $32EE  7A
        LD (DEVLCHR),A                          ; $32EF  32 F6 6C
        CALL L332C                              ; $32F2  CD 2C 33
        POP AF                                  ; $32F5  F1
        POP BC                                  ; $32F6  C1
        POP DE                                  ; $32F7  D1
        POP HL                                  ; $32F8  E1
        RET                                     ; $32F9  C9
PRINT_TOKEN_CHARACTERS:
        CALL L330E                              ; $32FA  CD 0E 33
L32FD:
        LD A,(HL)                               ; $32FD  7E
        AND $7F                                 ; $32FE  E6 7F
        PUSH HL                                 ; $3300  E5
        CALL PROUTCH                            ; $3301  CD 81 3E
        POP HL                                  ; $3304  E1
        LD A,(HL)                               ; $3305  7E
        INC HL                                  ; $3306  23
        RLCA                                    ; $3307  07
        JR NC,L32FD                             ; $3308  30 F3
        JP PRINT_SPACE                          ; $330A  C3 6A 39
        DB      $01                                                             ; $330D

L330E:
        LD HL,$3264                             ; $330E  21 64 32
        SUB $68                                 ; $3311  D6 68
L3313:
        RET Z                                   ; $3313  C8
PRINT_TOKEN_LOOP:
        BIT $07,(HL)                            ; $3314  CB 7E
        INC HL                                  ; $3316  23
        JR Z,PRINT_TOKEN_LOOP                   ; $3317  28 FB
        DEC A                                   ; $3319  3D
        JR L3313                                ; $331A  18 F7
SMALL_FONT_DESCRIPTOR:
        DB      $20,$03,$05,$04,$06             ; base, width, height, bytes/row, rows
        DW      SMALL_FONT_BITMAPS

OUTPUT_CHARACTER_CORE:
        LD L,A                                  ; $3323  6F
        LD A,(CHMODE)                           ; $3324  3A 1A 6D
        CP $06                                  ; $3327  FE 06
        LD A,L                                  ; $3329  7D
        JR Z,OUTPUT                             ; $332A  28 BA
L332C:
        PUSH IX                                 ; $332C  DD E5
        PUSH IY                                 ; $332E  FD E5
        LD HL,(WINDOW_POINTER)                  ; $3330  2A 8B 6C
        PUSH HL                                 ; $3333  E5
        CALL L3E8C                              ; $3334  CD 8C 3E
        LD (WINDOW_POINTER),HL                  ; $3337  22 8B 6C
        LD IY,VDMX                              ; $333A  FD 21 F0 6C
        LD IX,(DEVCFNT)                         ; $333E  DD 2A F8 6C
        CP $0D                                  ; $3342  FE 0D
        JR NZ,L3351                             ; $3344  20 0B
        CALL L34E1                              ; $3346  CD E1 34
        CALL L34F7                              ; $3349  CD F7 34
        CALL L35B0                              ; $334C  CD B0 35
        JR L33A4                                ; $334F  18 53
L3351:
        CP $1F                                  ; $3351  FE 1F
        JR NZ,L3361                             ; $3353  20 0C
        LD A,$08                                ; $3355  3E 08
        CALL L332C                              ; $3357  CD 2C 33
        LD A,$20                                ; $335A  3E 20
        CALL L332C                              ; $335C  CD 2C 33
        LD A,$08                                ; $335F  3E 08
L3361:
        CP $08                                  ; $3361  FE 08
        JR NZ,L3375                             ; $3363  20 10
        CALL L347A                              ; $3365  CD 7A 34
        CALL L3570                              ; $3368  CD 70 35
        JR NC,L33A4                             ; $336B  30 37
        CALL L348F                              ; $336D  CD 8F 34
        CALL L34A2                              ; $3370  CD A2 34
        JR L33A4                                ; $3373  18 2F
L3375:
        CP $68                                  ; $3375  FE 68
        JR C,L3382                              ; $3377  38 09
        CP $80                                  ; $3379  FE 80
        JR NC,L3386                             ; $337B  30 09
        CALL PRINT_TOKEN_CHARACTERS             ; $337D  CD FA 32
        JR L33A4                                ; $3380  18 22
L3382:
        CP $20                                  ; $3382  FE 20
        JR NC,L3388                             ; $3384  30 02
L3386:
        LD A,$3F                                ; $3386  3E 3F
L3388:
        CALL HOOK_PRINT_NOTE                    ; $3388  CD CE 3B
        PUSH AF                                 ; $338B  F5
        CALL L3570                              ; $338C  CD 70 35
        JR NC,L339A                             ; $338F  30 09
        CALL L34E1                              ; $3391  CD E1 34
        CALL L3528                              ; $3394  CD 28 35
        CALL L35B0                              ; $3397  CD B0 35
L339A:
        CALL L34F7                              ; $339A  CD F7 34
        POP AF                                  ; $339D  F1
        CALL L33AD                              ; $339E  CD AD 33
        CALL L359D                              ; $33A1  CD 9D 35
L33A4:
        POP HL                                  ; $33A4  E1
        LD (WINDOW_POINTER),HL                  ; $33A5  22 8B 6C
        POP IY                                  ; $33A8  FD E1
        POP IX                                  ; $33AA  DD E1
        RET                                     ; $33AC  C9
L33AD:
        PUSH AF                                 ; $33AD  F5
        LD A,$04                                ; $33AE  3E 04
        BIT $02,(IY+$04)                        ; $33B0  FD CB 04 56
        CALL NZ,L345C                           ; $33B4  C4 5C 34
        POP AF                                  ; $33B7  F1
        SUB (IX)                                ; $33B8  DD 96 00
        LD E,A                                  ; $33BB  5F
        LD A,(IY+$04)                           ; $33BC  FD 7E 04
        RLCA                                    ; $33BF  07
        RLCA                                    ; $33C0  07
        OUT ($0019),A                           ; $33C1  D3 19
        LD D,$00                                ; $33C3  16 00
        LD A,(IX+$01)                           ; $33C5  DD 7E 01
        ADD A,$07                               ; $33C8  C6 07
        RRCA                                    ; $33CA  0F
        RRCA                                    ; $33CB  0F
        RRCA                                    ; $33CC  0F
        AND $1F                                 ; $33CD  E6 1F
        LD B,A                                  ; $33CF  47
        LD C,(IX+$02)                           ; $33D0  DD 4E 02
        LD L,(IX+$05)                           ; $33D3  DD 6E 05
        LD H,(IX+$06)                           ; $33D6  DD 66 06
        PUSH BC                                 ; $33D9  C5
L33DA:
        PUSH BC                                 ; $33DA  C5
L33DB:
        ADD HL,DE                               ; $33DB  19
        DJNZ L33DB                              ; $33DC  10 FD
        POP BC                                  ; $33DE  C1
        DEC C                                   ; $33DF  0D
        JR NZ,L33DA                             ; $33E0  20 F8
        PUSH HL                                 ; $33E2  E5
        LD A,(IX+$01)                           ; $33E3  DD 7E 01
        CALL L35D5                              ; $33E6  CD D5 35
        ADD A,(IY)                              ; $33E9  FD 86 00
        LD E,A                                  ; $33EC  5F
        LD A,(IX+$02)                           ; $33ED  DD 7E 02
        CALL L35DC                              ; $33F0  CD DC 35
        ADD A,(IY+$02)                          ; $33F3  FD 86 02
        LD D,A                                  ; $33F6  57
        CALL L3236                              ; $33F7  CD 36 32
        OR $28                                  ; $33FA  F6 28
        OUT ($000C),A                           ; $33FC  D3 0C
        RES $06,H                               ; $33FE  CB B4
        POP DE                                  ; $3400  D1
        POP BC                                  ; $3401  C1
L3402:
        PUSH BC                                 ; $3402  C5
        PUSH HL                                 ; $3403  E5
L3404:
        LD A,(DE)                               ; $3404  1A
        INC DE                                  ; $3405  13
        LD (HL),A                               ; $3406  77
        INC HL                                  ; $3407  23
        LD (HL),A                               ; $3408  77
        INC HL                                  ; $3409  23
        DJNZ L3404                              ; $340A  10 F8
        LD (HL),B                               ; $340C  70
        INC HL                                  ; $340D  23
        LD (HL),B                               ; $340E  70
        POP HL                                  ; $340F  E1
        LD C,$28                                ; $3410  0E 28
        ADD HL,BC                               ; $3412  09
        POP BC                                  ; $3413  C1
        DEC C                                   ; $3414  0D
        JR NZ,L3402                             ; $3415  20 EB
        RET                                     ; $3417  C9
L3418:
        PUSH AF                                 ; $3418  F5
        LD A,(CURSOR_ENABLE)                    ; $3419  3A 84 6C
        AND A                                   ; $341C  A7
        CALL Z,L3433                            ; $341D  CC 33 34
        LD A,$04                                ; $3420  3E 04
L3422:
        LD (CURSOR_ENABLE),A                    ; $3422  32 84 6C
        POP AF                                  ; $3425  F1
        RET                                     ; $3426  C9
L3427:
        PUSH AF                                 ; $3427  F5
        LD A,(CURSOR_ENABLE)                    ; $3428  3A 84 6C
        AND A                                   ; $342B  A7
        CALL NZ,L3433                           ; $342C  C4 33 34
        XOR A                                   ; $342F  AF
        JP L3422                                ; $3430  C3 22 34
L3433:
        XOR $07                                 ; $3433  EE 07
        PUSH IX                                 ; $3435  DD E5
        PUSH IY                                 ; $3437  FD E5
        LD HL,(WINDOW_POINTER)                  ; $3439  2A 8B 6C
        PUSH HL                                 ; $343C  E5
        LD HL,DEVCWIN                           ; $343D  21 FA 6C
        LD (WINDOW_POINTER),HL                  ; $3440  22 8B 6C
        LD IY,VDMX                              ; $3443  FD 21 F0 6C
        LD IX,(DEVCFNT)                         ; $3447  DD 2A F8 6C
        LD L,A                                  ; $344B  6F
        LD A,(DEVCCOL)                          ; $344C  3A F4 6C
        AND L                                   ; $344F  A5
        CALL L345C                              ; $3450  CD 5C 34
        POP HL                                  ; $3453  E1
        LD (WINDOW_POINTER),HL                  ; $3454  22 8B 6C
        POP IY                                  ; $3457  FD E1
        POP IX                                  ; $3459  DD E1
        RET                                     ; $345B  C9
L345C:
        LD E,(IY)                               ; $345C  FD 5E 00
        LD D,(IY+$01)                           ; $345F  FD 56 01
        LD L,(IY+$02)                           ; $3462  FD 6E 02
        LD H,(IY+$03)                           ; $3465  FD 66 03
        PUSH DE                                 ; $3468  D5
        PUSH HL                                 ; $3469  E5
        LD E,(IX+$03)                           ; $346A  DD 5E 03
        LD D,$00                                ; $346D  16 00
        LD L,(IX+$02)                           ; $346F  DD 6E 02
        LD H,D                                  ; $3472  62
        PUSH DE                                 ; $3473  D5
        PUSH HL                                 ; $3474  E5
        LD L,A                                  ; $3475  6F
        PUSH HL                                 ; $3476  E5
        JP L2FC1                                ; $3477  C3 C1 2F
L347A:
        LD L,(IY)                               ; $347A  FD 6E 00
        LD H,(IY+$01)                           ; $347D  FD 66 01
        LD E,(IX+$03)                           ; $3480  DD 5E 03
        LD D,$00                                ; $3483  16 00
        AND A                                   ; $3485  A7
        SBC HL,DE                               ; $3486  ED 52
        LD (IY),L                               ; $3488  FD 75 00
        LD (IY+$01),H                           ; $348B  FD 74 01
        RET                                     ; $348E  C9
L348F:
        LD L,(IY+$02)                           ; $348F  FD 6E 02
        LD H,(IY+$03)                           ; $3492  FD 66 03
        LD E,(IX+$04)                           ; $3495  DD 5E 04
        LD D,$00                                ; $3498  16 00
        ADD HL,DE                               ; $349A  19
        LD (IY+$02),L                           ; $349B  FD 75 02
        LD (IY+$03),H                           ; $349E  FD 74 03
        RET                                     ; $34A1  C9
L34A2:
        CALL L34E1                              ; $34A2  CD E1 34
L34A5:
        LD L,(IY)                               ; $34A5  FD 6E 00
        LD H,(IY+$01)                           ; $34A8  FD 66 01
        PUSH HL                                 ; $34AB  E5
        CALL L359D                              ; $34AC  CD 9D 35
        CALL L3570                              ; $34AF  CD 70 35
        POP HL                                  ; $34B2  E1
        JR NC,L34A5                             ; $34B3  30 F0
        LD (IY),L                               ; $34B5  FD 75 00
        LD (IY+$01),H                           ; $34B8  FD 74 01
        RET                                     ; $34BB  C9
L34BC:
        PUSH IX                                 ; $34BC  DD E5
        PUSH IY                                 ; $34BE  FD E5
        LD HL,(WINDOW_POINTER)                  ; $34C0  2A 8B 6C
        PUSH HL                                 ; $34C3  E5
        LD HL,DEVCWIN                           ; $34C4  21 FA 6C
        LD (WINDOW_POINTER),HL                  ; $34C7  22 8B 6C
        LD IY,VDMX                              ; $34CA  FD 21 F0 6C
        LD IX,(DEVCFNT)                         ; $34CE  DD 2A F8 6C
        CALL L34E1                              ; $34D2  CD E1 34
        CALL L3540                              ; $34D5  CD 40 35
        POP HL                                  ; $34D8  E1
        LD (WINDOW_POINTER),HL                  ; $34D9  22 8B 6C
        POP IY                                  ; $34DC  FD E1
        POP IX                                  ; $34DE  DD E1
        RET                                     ; $34E0  C9
L34E1:
        LD A,(IX+$01)                           ; $34E1  DD 7E 01
        DEC A                                   ; $34E4  3D
        CALL L35DC                              ; $34E5  CD DC 35
        LD L,A                                  ; $34E8  6F
        LD H,$00                                ; $34E9  26 00
        CALL WINDOW_TABLE_LOOKUP                ; $34EB  CD C5 35
VECTOR_WINDOW_INLINE_02:
        DB      $02                             ; offset consumed by WINDOW_TABLE_LOOKUP

        ADD HL,DE                               ; $34EF  19
        LD (IY),L                               ; $34F0  FD 75 00
        LD (IY+$01),H                           ; $34F3  FD 74 01
        RET                                     ; $34F6  C9
L34F7:
        CALL L3528                              ; $34F7  CD 28 35
        CALL L3558                              ; $34FA  CD 58 35
        RET NC                                  ; $34FD  D0
        CALL L3540                              ; $34FE  CD 40 35
L3501:
        LD L,(IY+$02)                           ; $3501  FD 6E 02
        LD H,(IY+$03)                           ; $3504  FD 66 03
        PUSH HL                                 ; $3507  E5
        CALL L35B0                              ; $3508  CD B0 35
        CALL L3558                              ; $350B  CD 58 35
        POP HL                                  ; $350E  E1
        JR NC,L3501                             ; $350F  30 F0
        LD (IY+$02),L                           ; $3511  FD 75 02
        LD (IY+$03),H                           ; $3514  FD 74 03
        LD C,(IX+$04)                           ; $3517  DD 4E 04
        LD B,$00                                ; $351A  06 00
        LD HL,$00                               ; $351C  21 00 00
        PUSH HL                                 ; $351F  E5
        PUSH HL                                 ; $3520  E5
        INC H                                   ; $3521  24
        PUSH HL                                 ; $3522  E5
        PUSH HL                                 ; $3523  E5
        PUSH BC                                 ; $3524  C5
        JP L2E24                                ; $3525  C3 24 2E
L3528:
        LD A,(IX+$02)                           ; $3528  DD 7E 02
        CALL L35DC                              ; $352B  CD DC 35
        LD E,A                                  ; $352E  5F
        LD D,$00                                ; $352F  16 00
        LD L,(IY+$02)                           ; $3531  FD 6E 02
        LD H,(IY+$03)                           ; $3534  FD 66 03
        ADD HL,DE                               ; $3537  19
        CALL WINDOW_TABLE_LOOKUP                ; $3538  CD C5 35
VECTOR_WINDOW_INLINE_04_A:
        DB      $04                             ; offset consumed by WINDOW_TABLE_LOOKUP

        CALL L3135                              ; $353C  CD 35 31
        RET C                                   ; $353F  D8
L3540:
        CALL WINDOW_TABLE_LOOKUP                ; $3540  CD C5 35
VECTOR_WINDOW_INLINE_04_B:
        DB      $04                             ; offset consumed by WINDOW_TABLE_LOOKUP

        EX DE,HL                                ; $3544  EB
        LD A,(IX+$02)                           ; $3545  DD 7E 02
        CALL L35DC                              ; $3548  CD DC 35
        LD E,A                                  ; $354B  5F
        LD D,$00                                ; $354C  16 00
        AND A                                   ; $354E  A7
        SBC HL,DE                               ; $354F  ED 52
        LD (IY+$02),L                           ; $3551  FD 75 02
        LD (IY+$03),H                           ; $3554  FD 74 03
        RET                                     ; $3557  C9
L3558:
        LD A,(IX+$02)                           ; $3558  DD 7E 02
        CALL L35D5                              ; $355B  CD D5 35
        LD E,A                                  ; $355E  5F
        LD D,$FF                                ; $355F  16 FF
        LD L,(IY+$02)                           ; $3561  FD 6E 02
        LD H,(IY+$03)                           ; $3564  FD 66 03
        ADD HL,DE                               ; $3567  19
        CALL WINDOW_TABLE_LOOKUP                ; $3568  CD C5 35
VECTOR_WINDOW_INLINE_06:
        DB      $06                             ; offset consumed by WINDOW_TABLE_LOOKUP

        CALL L3135                              ; $356C  CD 35 31
        RET                                     ; $356F  C9
L3570:
        LD L,(IY)                               ; $3570  FD 6E 00
        LD H,(IY+$01)                           ; $3573  FD 66 01
        LD A,(IX+$01)                           ; $3576  DD 7E 01
        CALL L35DC                              ; $3579  CD DC 35
        LD E,A                                  ; $357C  5F
        LD D,$00                                ; $357D  16 00
        PUSH HL                                 ; $357F  E5
        ADD HL,DE                               ; $3580  19
        CALL WINDOW_TABLE_LOOKUP                ; $3581  CD C5 35
VECTOR_WINDOW_INLINE_00:
        DB      $00                             ; offset consumed by WINDOW_TABLE_LOOKUP

        EX DE,HL                                ; $3585  EB
        CALL L3135                              ; $3586  CD 35 31
        POP HL                                  ; $3589  E1
        RET C                                   ; $358A  D8
        LD A,(IX+$01)                           ; $358B  DD 7E 01
        CALL L35D5                              ; $358E  CD D5 35
        LD E,A                                  ; $3591  5F
        LD D,$FF                                ; $3592  16 FF
        ADD HL,DE                               ; $3594  19
        CALL WINDOW_TABLE_LOOKUP                ; $3595  CD C5 35
VECTOR_WINDOW_INLINE_02_B:
        DB      $02                             ; offset consumed by WINDOW_TABLE_LOOKUP

        CALL L3135                              ; $3599  CD 35 31
        RET                                     ; $359C  C9
L359D:
        LD E,(IX+$03)                           ; $359D  DD 5E 03
        LD D,$00                                ; $35A0  16 00
        LD L,(IY)                               ; $35A2  FD 6E 00
        LD H,(IY+$01)                           ; $35A5  FD 66 01
        ADD HL,DE                               ; $35A8  19
        LD (IY),L                               ; $35A9  FD 75 00
        LD (IY+$01),H                           ; $35AC  FD 74 01
        RET                                     ; $35AF  C9
L35B0:
        LD E,(IX+$04)                           ; $35B0  DD 5E 04
        LD D,$00                                ; $35B3  16 00
        LD L,(IY+$02)                           ; $35B5  FD 6E 02
        LD H,(IY+$03)                           ; $35B8  FD 66 03
        AND A                                   ; $35BB  A7
        SBC HL,DE                               ; $35BC  ED 52
        LD (IY+$02),L                           ; $35BE  FD 75 02
        LD (IY+$03),H                           ; $35C1  FD 74 03
        RET                                     ; $35C4  C9
WINDOW_TABLE_LOOKUP:
        EX (SP),HL                              ; $35C5  E3
        LD E,(HL)                               ; $35C6  5E
        INC HL                                  ; $35C7  23
        EX (SP),HL                              ; $35C8  E3
        LD D,$00                                ; $35C9  16 00
        PUSH HL                                 ; $35CB  E5
        LD HL,(WINDOW_POINTER)                  ; $35CC  2A 8B 6C
        ADD HL,DE                               ; $35CF  19
        LD E,(HL)                               ; $35D0  5E
        INC HL                                  ; $35D1  23
        LD D,(HL)                               ; $35D2  56
        POP HL                                  ; $35D3  E1
        RET                                     ; $35D4  C9
L35D5:
        DEC A                                   ; $35D5  3D
        RRCA                                    ; $35D6  0F
        AND $7F                                 ; $35D7  E6 7F
        CPL                                     ; $35D9  2F
        INC A                                   ; $35DA  3C
        RET                                     ; $35DB  C9
L35DC:
        RRCA                                    ; $35DC  0F
        AND $7F                                 ; $35DD  E6 7F
        RET                                     ; $35DF  C9
SMALL_FONT_BITMAPS:
        DB      $00,$00,$00,$00,$00,$40,$40,$40,$00,$40,$A0,$A0,$00,$00,$00,$A0 ; $35E0  .....@@@.@
        DB      $E0,$A0,$E0,$A0,$60,$C0,$E0,$60,$C0,$A0,$20,$40,$80,$A0,$40,$A0 ; $35F0  ....`..`.. @..@
        DB      $40,$A0,$C0,$40,$40,$00,$00,$00,$40,$80,$80,$80,$40,$40,$20,$20 ; $3600  @..@@...@...@@  
        DB      $20,$40,$00,$E0,$E0,$E0,$00,$00,$40,$E0,$40,$00,$00,$00,$00,$40 ; $3610   @......@.@....@
        DB      $80,$00,$00,$E0,$00,$00,$00,$00,$00,$00,$40,$20,$20,$40,$80,$80 ; $3620  ..........@  @
        DB      $40,$A0,$A0,$A0,$40,$40,$C0,$40,$40,$E0,$C0,$20,$40,$80,$E0,$E0 ; $3630  @...@@.@@.. @
        DB      $20,$60,$20,$E0,$A0,$A0,$E0,$20,$20,$C0,$80,$C0,$20,$C0,$40,$80 ; $3640   ` ....  ... .@
        DB      $E0,$A0,$E0,$E0,$20,$20,$20,$20,$E0,$A0,$40,$A0,$E0,$E0,$A0,$E0 ; $3650  ....    ..@
        DB      $20,$40,$00,$40,$00,$40,$00,$00,$40,$00,$40,$80,$20,$40,$80,$40 ; $3660   @.@.@..@.@. @.@
        DB      $20,$00,$E0,$00,$E0,$00,$80,$40,$20,$40,$80,$E0,$20,$40,$00,$40 ; $3670   ......@ @.. @.@
        DB      $60,$A0,$E0,$80,$60,$40,$A0,$E0,$A0,$A0,$C0,$A0,$C0,$A0,$C0,$60 ; $3680  `...`@.........`
        DB      $80,$80,$80,$60,$C0,$A0,$A0,$A0,$C0,$E0,$80,$C0,$80,$E0,$E0,$80 ; $3690  ...`
        DB      $C0,$80,$80,$E0,$80,$A0,$A0,$E0,$A0,$A0,$E0,$A0,$A0,$E0,$40,$40 ; $36A0  ..............@@
        DB      $40,$E0,$20,$20,$20,$A0,$40,$A0,$A0,$C0,$A0,$A0,$80,$80,$80,$80 ; $36B0  @.   .@
        DB      $E0,$A0,$E0,$A0,$A0,$A0,$A0,$E0,$E0,$E0,$A0,$E0,$A0,$A0,$A0,$E0 ; $36C0
        DB      $C0,$A0,$C0,$80,$80,$E0,$A0,$A0,$C0,$20,$C0,$A0,$C0,$A0,$A0,$E0 ; $36D0  ......... 
        DB      $80,$E0,$20,$E0,$E0,$40,$40,$40,$40,$A0,$A0,$A0,$A0,$E0,$A0,$A0 ; $36E0  .. ..@@@@
        DB      $A0,$40,$40,$A0,$A0,$A0,$E0,$A0,$A0,$A0,$40,$A0,$A0,$A0,$A0,$40 ; $36F0  .@@.......@....@
        DB      $40,$40,$E0,$20,$40,$80,$E0,$C0,$80,$80,$80,$C0,$80,$80,$40,$20 ; $3700  @@. @.........@ 
        DB      $20,$60,$20,$20,$20,$60,$40,$E0,$40,$40,$40,$20,$40,$E0,$40,$20 ; $3710   `   `@.@@@ @.@ 
        DB      $40,$40,$40,$E0,$40,$80,$40,$E0,$40,$80,$00,$A0,$40,$A0,$00,$40 ; $3720  @@@.@.@.@...@..@
        DB      $00,$E0,$00,$40                                                 ; $3730  ...@


; ============================================================================
; KEYPAD, KEYBOARD, AND PRINT-NOTE SUPPORT
; ============================================================================

; KP function. Return the next keypad/keyboard character through the common input path.
FN_KEYPAD:
        PUSH BC                                 ; $3734  C5
        PUSH DE                                 ; $3735  D5
        CALL HOOK_KEYBOARD_CHARACTER            ; $3736  CD CB 3B
        POP DE                                  ; $3739  D1
; Return the KP result as an unsigned word in HL.
FN_KP_RETURN:
        POP BC                                  ; $373A  C1
        LD L,A                                  ; $373B  6F
        LD H,$00                                ; $373C  26 00
        RET                                     ; $373E  C9
L373F:
        LD A,(CHMODE)                           ; $373F  3A 1A 6D
        DEC A                                   ; $3742  3D
        JR NZ,L3766                             ; $3743  20 21
        CALL L3837                              ; $3745  CD 37 38
        JP NZ,L2095                             ; $3748  C2 95 20
        LD A,(HALT_FLAG)                        ; $374B  3A 81 6C
        AND A                                   ; $374E  A7
        JP NZ,L2095                             ; $374F  C2 95 20
        LD HL,(TAPINS)                          ; $3752  2A 20 6C
        LD A,H                                  ; $3755  7C
        CP L                                    ; $3756  BD
        JR Z,L373F                              ; $3757  28 E6
        LD HL,TAPBUF                            ; $3759  21 22 6C
        LD L,A                                  ; $375C  6F
        LD C,(HL)                               ; $375D  4E
        CALL L2149                              ; $375E  CD 49 21
        LD (TAPEXT),A                           ; $3761  32 21 6C
        LD A,C                                  ; $3764  79
        RET                                     ; $3765  C9
L3766:
        CALL L3837                              ; $3766  CD 37 38
        JR NZ,L3766                             ; $3769  20 FB
        LD HL,$6C85                             ; $376B  21 85 6C
        LD (HL),$06                             ; $376E  36 06
L3770:
        LD A,(HL)                               ; $3770  7E
        AND A                                   ; $3771  A7
        JR NZ,L3770                             ; $3772  20 FC
        LD A,(DEVCL0)                           ; $3774  3A DE 6C
        PUSH AF                                 ; $3777  F5
        LD HL,$386D                             ; $3778  21 6D 38
L377B:
        PUSH HL                                 ; $377B  E5
        LD A,(HALT_FLAG)                        ; $377C  3A 81 6C
        AND A                                   ; $377F  A7
        JP NZ,L2098                             ; $3780  C2 98 20
        LD HL,$38C0                             ; $3783  21 C0 38
        LD DE,$FFEB                             ; $3786  11 EB FF
        LD BC,$0414                             ; $3789  01 14 04
; Scan the four keypad columns for a shift key.
GETK2:
        IN A,(C)                                ; $378C  ED 78
        AND $20                                 ; $378E  E6 20
        JR NZ,L3799                             ; $3790  20 07
        ADD HL,DE                               ; $3792  19
        INC C                                   ; $3793  0C
        DJNZ GETK2                              ; $3794  10 F6
        POP HL                                  ; $3796  E1
        JR L37A8                                ; $3797  18 0F
L3799:
        POP DE                                  ; $3799  D1
        LD A,(DEVCL0)                           ; $379A  3A DE 6C
        CP (HL)                                 ; $379D  BE
        JR Z,L37A7                              ; $379E  28 07
        LD A,(HL)                               ; $37A0  7E
        LD (DEVCL0),A                           ; $37A1  32 DE 6C
        CALL L37FA                              ; $37A4  CD FA 37
L37A7:
        INC HL                                  ; $37A7  23
L37A8:
        PUSH HL                                 ; $37A8  E5
        LD HL,(KEYBOARD_BUFFER_POINTERS)        ; $37A9  2A 56 6C
        LD A,H                                  ; $37AC  7C
        CP L                                    ; $37AD  BD
        JR Z,GETK5                              ; $37AE  28 16
        LD E,H                                  ; $37B0  5C
        LD D,$00                                ; $37B1  16 00
        LD HL,$6C58                             ; $37B3  21 58 6C
        ADD HL,DE                               ; $37B6  19
        LD D,(HL)                               ; $37B7  56
        CALL L3867                              ; $37B8  CD 67 38
        LD ($6C57),A                            ; $37BB  32 57 6C
        POP AF                                  ; $37BE  F1
        POP AF                                  ; $37BF  F1
        LD (DEVCL0),A                           ; $37C0  32 DE 6C
        LD A,D                                  ; $37C3  7A
        JR L37EE                                ; $37C4  18 28
; Scan the keypad for a normal key when the keyboard ring buffer is empty.
GETK5:
        POP HL                                  ; $37C6  E1
        CALL L3837                              ; $37C7  CD 37 38
        JR Z,L377B                              ; $37CA  28 AF
        DEC A                                   ; $37CC  3D
        LD C,A                                  ; $37CD  4F
        LD B,$00                                ; $37CE  06 00
        ADD HL,BC                               ; $37D0  09
        POP AF                                  ; $37D1  F1
        LD (DEVCL0),A                           ; $37D2  32 DE 6C
        LD A,(HL)                               ; $37D5  7E
        AND A                                   ; $37D6  A7
        JR Z,INIJMP                             ; $37D7  28 58
        CP $01                                  ; $37D9  FE 01
        JP Z,L373F                              ; $37DB  CA 3F 37
        PUSH AF                                 ; $37DE  F5
        CP $67                                  ; $37DF  FE 67
        JR NC,L37ED                             ; $37E1  30 0A
        SYSTEM $5D                              ; $37E3  FF 5D  INDEXB, inline table
KEYPAD_INDEX_INLINE_POINTER:
        LD D,A                                  ; $37E5  57
        ADD HL,SP                               ; $37E6  39
        INC A                                   ; $37E7  3C
        JR NZ,L37ED                             ; $37E8  20 03
        CALL L37FA                              ; $37EA  CD FA 37
L37ED:
        POP AF                                  ; $37ED  F1
L37EE:
        CP $67                                  ; $37EE  FE 67
        RET NZ                                  ; $37F0  C0
        LD HL,$05                               ; $37F1  21 05 00
        LD (NLLNCT),HL                          ; $37F4  22 9E 6C
        LD A,$0D                                ; $37F7  3E 0D
        RET                                     ; $37F9  C9
L37FA:
        LD A,($6C87)                            ; $37FA  3A 87 6C
        AND A                                   ; $37FD  A7
        JR NZ,L37FA                             ; $37FE  20 FA
        LD A,$FD                                ; $3800  3E FD
        LD (PRINT_NOTE_VALUE),A                 ; $3802  32 89 6C
        LD A,(DEVTEM)                           ; $3805  3A EE 6C
        AND A                                   ; $3808  A7
        RET Z                                   ; $3809  C8
        LD A,$01                                ; $380A  3E 01
        LD ($6C87),A                            ; $380C  32 87 6C
        RET                                     ; $380F  C9
L3810:
        CALL HOOK_NOOP_6                        ; $3810  CD D4 3B
        PUSH BC                                 ; $3813  C5
        PUSH DE                                 ; $3814  D5
        LD A,(HALT_FLAG)                        ; $3815  3A 81 6C
        AND A                                   ; $3818  A7
        JP NZ,L2098                             ; $3819  C2 98 20
        CALL L3837                              ; $381C  CD 37 38
        SUB $02                                 ; $381F  D6 02
        JR Z,FREEZE_KEYBOARD_INPUT              ; $3821  28 07
        DEC A                                   ; $3823  3D
        JR Z,INIJMP                             ; $3824  28 0B
        CP $01                                  ; $3826  FE 01
        JR L3834                                ; $3828  18 0A
FREEZE_KEYBOARD_INPUT:
        CALL L3837                              ; $382A  CD 37 38
        JR Z,FREEZE_KEYBOARD_INPUT              ; $382D  28 FB
        CP $03                                  ; $382F  FE 03
; Restart the interpreter when the preceding keypad test set Z.
INIJMP:
        JP Z,L2098                              ; $3831  CA 98 20
L3834:
        POP DE                                  ; $3834  D1
        POP BC                                  ; $3835  C1
        RET                                     ; $3836  C9
L3837:
        LD BC,$0414                             ; $3837  01 14 04
        LD DE,$6CA9                             ; $383A  11 A9 6C
        PUSH BC                                 ; $383D  C5
        PUSH DE                                 ; $383E  D5
        PUSH HL                                 ; $383F  E5
        CALL L2953                              ; $3840  CD 53 29
        POP HL                                  ; $3843  E1
        POP DE                                  ; $3844  D1
        POP BC                                  ; $3845  C1
KEYPAD_SCAN_COLUMN:
        IN A,(C)                                ; $3846  ED 78
        AND $1F                                 ; $3848  E6 1F
        JR NZ,KEYPAD_SCAN_KEY                   ; $384A  20 06
        INC C                                   ; $384C  0C
        DJNZ KEYPAD_SCAN_COLUMN                 ; $384D  10 F7
        XOR A                                   ; $384F  AF
        LD (DE),A                               ; $3850  12
        RET                                     ; $3851  C9
KEYPAD_SCAN_KEY:
        DEC B                                   ; $3852  05
        LD C,$00                                ; $3853  0E 00
KEYPAD_SCAN_NEXT:
        RRCA                                    ; $3855  0F
        JR C,KEYPAD_SCAN_DONE                   ; $3856  38 03
        INC C                                   ; $3858  0C
        JR KEYPAD_SCAN_NEXT                     ; $3859  18 FA
KEYPAD_SCAN_DONE:
        LD A,C                                  ; $385B  79
        RLCA                                    ; $385C  07
        RLCA                                    ; $385D  07
        OR B                                    ; $385E  B0
        INC A                                   ; $385F  3C
        LD B,A                                  ; $3860  47
        LD A,(DE)                               ; $3861  1A
        XOR B                                   ; $3862  A8
        LD A,B                                  ; $3863  78
        RET Z                                   ; $3864  C8
        LD (DE),A                               ; $3865  12
        RET                                     ; $3866  C9
L3867:
        INC A                                   ; $3867  3C
        CP $28                                  ; $3868  FE 28
        RET NZ                                  ; $386A  C0
        XOR A                                   ; $386B  AF
        RET                                     ; $386C  C9
KEYPAD_CHARACTER_TABLES:
        DB      $0D,$66,$00,$63,$37,$38,$39,$62,$34,$35,$36,$2D,$31,$32,$33,$2B ; $386D  .f.c789b456-123+
        DB      $20,$30,$1F,$3D,$A7,$0D,$01,$00,$01,$41,$44,$47,$4A,$4D,$50,$53 ; $387D   0.=.....ADGJMPS
        DB      $56,$59,$5F,$5E,$26,$24,$3C,$28,$23,$5F,$0D,$2F,$00,$5B,$42,$45 ; $388D  VY_^&$<(#_./.[BE
        DB      $48,$4B,$4E,$51,$54,$57,$5A,$27,$2E,$40,$2C,$22,$3B,$25,$0F,$0D ; $389D  HKNQTWZ'.@,";%
        DB      $5C,$00,$5D,$43,$46,$49,$4C,$4F,$52,$55,$58,$21,$61,$60,$2A,$3F ; $38AD  \.]CFILORUX!a`*?
        DB      $3E,$29,$3A,$77,$67,$66,$6A,$68,$72,$77,$75,$6B,$6F,$70,$76,$6D ; $38BD  >):wgfjhrwukopvm
        DB      $69,$6C,$71,$6E,$66,$73,$01,$74                                 ; $38CD  ilqnfs.t

CMD_MU:
        TSTC $3D,L38E4                          ; $38D5  CD 3D 3A 3D 0A  test '='
        CALL HOOK_EVALUATE_EXPRESSION           ; $38DA  CD BF 3B
        LD A,L                                  ; $38DD  7D
        CALL HOOK_PRINT_NOTE                    ; $38DE  CD CE 3B
        JP FINISH_STATEMENT                     ; $38E1  C3 60 24
L38E4:
        JP ERROR_WHAT                           ; $38E4  C3 53 3B
; Generate the optional key-click/PRINT note using NT and the note state variables.
PRINT_NOTE:
        PUSH HL                                 ; $38E7  E5
        PUSH DE                                 ; $38E8  D5
        PUSH AF                                 ; $38E9  F5
        LD H,A                                  ; $38EA  67
L38EB:
        LD A,($6C87)                            ; $38EB  3A 87 6C
        AND A                                   ; $38EE  A7
        JR NZ,L38EB                             ; $38EF  20 FA
        LD A,H                                  ; $38F1  7C
        CP $63                                  ; $38F2  FE 63
        JR Z,L3924                              ; $38F4  28 2E
        CP $62                                  ; $38F6  FE 62
        JR Z,L392B                              ; $38F8  28 31
        CP $2B                                  ; $38FA  FE 2B
        JR Z,L392F                              ; $38FC  28 31
        CP $2D                                  ; $38FE  FE 2D
        JR Z,SET_NOTE_ACCIDENTAL_2              ; $3900  28 30
        CP $30                                  ; $3902  FE 30
        JR Z,L3936                              ; $3904  28 30
        LD HL,$3957                             ; $3906  21 57 39
L3909:
        SYSTEM $5C                              ; $3909  FF 5C  INDEXB
        INC A                                   ; $390B  3C
        JR Z,L391C                              ; $390C  28 0E
        INC A                                   ; $390E  3C
        JR Z,L3942                              ; $390F  28 31
        DEC A                                   ; $3911  3D
        DEC A                                   ; $3912  3D
        LD (PRINT_NOTE_VALUE),A                 ; $3913  32 89 6C
        LD A,(DEVTEM)                           ; $3916  3A EE 6C
        LD ($6C87),A                            ; $3919  32 87 6C
L391C:
        XOR A                                   ; $391C  AF
L391D:
        LD (PRINT_NOTE_ACCIDENTAL),A            ; $391D  32 8A 6C
PRINT_NOTE_DONE:
        POP AF                                  ; $3920  F1
        POP DE                                  ; $3921  D1
        POP HL                                  ; $3922  E1
        RET                                     ; $3923  C9
L3924:
        LD A,$8F                                ; $3924  3E 8F
L3926:
        LD (PRINT_NOTE_MASTER_OSC),A            ; $3926  32 88 6C
        JR PRINT_NOTE_DONE                      ; $3929  18 F5
L392B:
        LD A,$23                                ; $392B  3E 23
        JR L3926                                ; $392D  18 F7
L392F:
        LD A,$01                                ; $392F  3E 01
DUAL_ENTRY_NOTE_OPCODE:
        DB      $11                             ; LD DE,$023E opcode on fall-through

SET_NOTE_ACCIDENTAL_2:
        LD A,$02                                ; $3932  3E 02
        JR L391D                                ; $3934  18 E7
L3936:
        LD HL,$6C86                             ; $3936  21 86 6C
        LD A,(DEVTEM)                           ; $3939  3A EE 6C
        DI                                      ; $393C  F3
        ADD A,(HL)                              ; $393D  86
        LD (HL),A                               ; $393E  77
        EI                                      ; $393F  FB
        JR PRINT_NOTE_DONE                      ; $3940  18 DE
L3942:
        LD A,(PRINT_NOTE_ACCIDENTAL)            ; $3942  3A 8A 6C
        SYSTEM $5B                              ; $3945  FF 5B  INDEXW, inline table
PRINT_NOTE_INLINE_POINTER:
        DW      PRINT_NOTE_DISPATCH_TABLE       ; inline INDEXW table base

        EX DE,HL                                ; $3949  EB
        POP AF                                  ; $394A  F1
        PUSH AF                                 ; $394B  F5
        SUB $31                                 ; $394C  D6 31
        JR L3909                                ; $394E  18 B9
PRINT_NOTE_DISPATCH_TABLE:
        DB      $5D,$39,$6F,$39,$56,$39,$64,$59,$4F,$4A,$42,$3B,$34,$5E,$54,$4A ; $3950  ]9o9V9dYOJB;4^TJ
        DB      $46,$3E,$37,$31,$FF                                             ; $3960  F>71

PRINT_CR:
        LD A,$0D                                ; $3965  3E 0D
        JP HOOK_OUTPUT_CHARACTER                ; $3967  C3 C8 3B
PRINT_SPACE:
        LD A,$20                                ; $396A  3E 20
        JP PROUTCH                              ; $396C  C3 81 3E
NUMBER_AND_NOTE_TABLES:
        DB      $59,$4F,$46,$42,$3B,$34,$2E,$FF,$FF,$E1,$D4,$C8,$BD,$B2,$A8,$9F ; $396F  YOFB;4
        DB      $96,$8D,$85,$FF,$77,$FF,$6A,$64,$FF,$FE,$FE,$FE,$FE,$FE,$FE,$FE ; $397F  ....w.jd
        DB      $2E,$2C,$29,$27,$25,$22,$20,$1F,$1D,$1B,$1A,$18,$17,$15,$14,$13 ; $398F  .,)'%" 
        DB      $12,$11,$10,$0F,$0E,$0D,$0B,$0A,$09,$08,$07,$06,$05,$04,$03,$02 ; $399F
        DB      $01,$64,$5E,$59,$54,$4F,$4A,$46,$42,$3E,$FF,$FF                 ; $39AF  .d^YTOJFB>

L39BB:
        CALL L2179                              ; $39BB  CD 79 21
        JP FINISH_STATEMENT                     ; $39BE  C3 60 24
L39C1:
        CALL L2179                              ; $39C1  CD 79 21
L39C4:
        CALL HOOK_KEYBOARD_CHARACTER            ; $39C4  CD CB 3B
        CALL HOOK_OUTPUT_CHARACTER              ; $39C7  CD C8 3B
        JR L39C4                                ; $39CA  18 F8
CMD_STAR_PRINT:
        LD A,$06                                ; $39CC  3E 06
DUAL_ENTRY_TAPE_OPCODE:
        DB      $01                             ; LD BC,$023E opcode on fall-through

SET_TAPE_STATUS_2:
        LD A,$02                                ; $39CF  3E 02
        LD (CHMODE),A                           ; $39D1  32 1A 6D
        JP FINISH_STATEMENT                     ; $39D4  C3 60 24
CMD_COLON_RUN:
        CALL L2179                              ; $39D7  CD 79 21
        LD HL,$4000                             ; $39DA  21 00 40
        PUSH HL                                 ; $39DD  E5
L39DE:
        PUSH HL                                 ; $39DE  E5
        CALL HOOK_KEYBOARD_CHARACTER            ; $39DF  CD CB 3B
        POP HL                                  ; $39E2  E1
        LD (HL),A                               ; $39E3  77
        INC HL                                  ; $39E4  23
        BIT $07,L                               ; $39E5  CB 7D
        JR Z,L39DE                              ; $39E7  28 F5
        RET                                     ; $39E9  C9
L39EA:
        LD A,(CHMODE)                           ; $39EA  3A 1A 6D
        CP $06                                  ; $39ED  FE 06
        JR Z,L3A1E                              ; $39EF  28 2D
        AND $02                                 ; $39F1  E6 02
        RET Z                                   ; $39F3  C8
L39F4:
        LD C,D                                  ; $39F4  4A
        RLC C                                   ; $39F5  CB 01
L39F7:
        IN A,($0012)                            ; $39F7  DB 12
        AND $02                                 ; $39F9  E6 02
        JR Z,L39F7                              ; $39FB  28 FA
        LD B,$0A                                ; $39FD  06 0A
L39FF:
        LD A,$C0                                ; $39FF  3E C0
L3A01:
        DEC A                                   ; $3A01  3D
        JR NZ,L3A01                             ; $3A02  20 FD
        DEC B                                   ; $3A04  05
        RET Z                                   ; $3A05  C8
        IN A,($0012)                            ; $3A06  DB 12
        LD E,A                                  ; $3A08  5F
L3A09:
        IN A,($0012)                            ; $3A09  DB 12
        XOR E                                   ; $3A0B  AB
        AND $02                                 ; $3A0C  E6 02
        JR Z,L3A09                              ; $3A0E  28 F9
        LD A,E                                  ; $3A10  7B
        XOR C                                   ; $3A11  A9
        AND $02                                 ; $3A12  E6 02
        JR Z,L3A18                              ; $3A14  28 02
        IN A,($0012)                            ; $3A16  DB 12
L3A18:
        SET $01,C                               ; $3A18  CB C9
        RRC C                                   ; $3A1A  CB 09
        JR L39FF                                ; $3A1C  18 E1
L3A1E:
        LD A,D                                  ; $3A1E  7A
        CP $68                                  ; $3A1F  FE 68
        JR C,L39F4                              ; $3A21  38 D1
        RET                                     ; $3A23  C9

; ============================================================================
; COMMON INTERPRETER SERVICES AND ERROR PATHS
; ============================================================================

COMPARE_SIGNED_HL_DE:
        LD A,H                                  ; $3A24  7C
        XOR D                                   ; $3A25  AA
        JP P,COMPARE_HL_DE                      ; $3A26  F2 2A 3A
        EX DE,HL                                ; $3A29  EB
COMPARE_HL_DE:
        LD A,H                                  ; $3A2A  7C
        CP D                                    ; $3A2B  BA
        RET NZ                                  ; $3A2C  C0
        LD A,L                                  ; $3A2D  7D
        CP E                                    ; $3A2E  BB
        RET                                     ; $3A2F  C9
L3A30:
        CP $3B                                  ; $3A30  FE 3B
        RET Z                                   ; $3A32  C8
L3A33:
        CP $0D                                  ; $3A33  FE 0D
        RET                                     ; $3A35  C9
IGNORE_SPACES:
        LD A,(DE)                               ; $3A36  1A
        CP $20                                  ; $3A37  FE 20
        RET NZ                                  ; $3A39  C0
        INC DE                                  ; $3A3A  13
        JR IGNORE_SPACES                        ; $3A3B  18 F9
; Inline character-test service used by TSTC. On mismatch, apply the signed inline branch bias.
TEST_CHARACTER:
        EX (SP),HL                              ; $3A3D  E3
        CALL IGNORE_SPACES                      ; $3A3E  CD 36 3A
        CP (HL)                                 ; $3A41  BE
        INC HL                                  ; $3A42  23
        JR Z,TC1                                ; $3A43  28 07
        PUSH BC                                 ; $3A45  C5
        LD C,(HL)                               ; $3A46  4E
        LD B,$00                                ; $3A47  06 00
        ADD HL,BC                               ; $3A49  09
        POP BC                                  ; $3A4A  C1
        DEC DE                                  ; $3A4B  1B
; Successful TSTC return: consume the matched character and inline operands.
TC1:
        INC DE                                  ; $3A4C  13
        INC HL                                  ; $3A4D  23
        EX (SP),HL                              ; $3A4E  E3
        RET                                     ; $3A4F  C9
; Parse a hexadecimal or decimal number from the text pointer in DE.
TSTNUM:
        LD HL,$00                               ; $3A50  21 00 00
        LD B,H                                  ; $3A53  44
        TSTC $21,PARSE_DECIMAL_DIGIT            ; $3A54  CD 3D 3A 21 28  test '!'
L3A59:
        LD A,(DE)                               ; $3A59  1A
        CP $30                                  ; $3A5A  FE 30
        RET C                                   ; $3A5C  D8
PARSE_HEX_DIGIT:
        CP $47                                  ; $3A5D  FE 47
        RET NC                                  ; $3A5F  D0
        CP $3A                                  ; $3A60  FE 3A
        JR C,L3A69                              ; $3A62  38 05
        SUB $37                                 ; $3A64  D6 37
        CP $0A                                  ; $3A66  FE 0A
        RET C                                   ; $3A68  D8
L3A69:
        AND $0F                                 ; $3A69  E6 0F
        PUSH AF                                 ; $3A6B  F5
        LD A,H                                  ; $3A6C  7C
        AND $F0                                 ; $3A6D  E6 F0
        JP NZ,ERROR_HOW                         ; $3A6F  C2 90 3B
        POP AF                                  ; $3A72  F1
        INC B                                   ; $3A73  04
        ADD HL,HL                               ; $3A74  29
        ADD HL,HL                               ; $3A75  29
        ADD HL,HL                               ; $3A76  29
        ADD HL,HL                               ; $3A77  29
        ADD A,L                                 ; $3A78  85
        LD L,A                                  ; $3A79  6F
        LD A,$00                                ; $3A7A  3E 00
        ADC A,H                                 ; $3A7C  8C
        LD H,A                                  ; $3A7D  67
        INC DE                                  ; $3A7E  13
        JR L3A59                                ; $3A7F  18 D8
PARSE_DECIMAL_DIGIT:
        CP $30                                  ; $3A81  FE 30
        RET C                                   ; $3A83  D8
        CP $3A                                  ; $3A84  FE 3A
        RET NC                                  ; $3A86  D0
        LD A,$F0                                ; $3A87  3E F0
        AND H                                   ; $3A89  A4
        JP NZ,ERROR_HOW                         ; $3A8A  C2 90 3B
        INC B                                   ; $3A8D  04
        PUSH BC                                 ; $3A8E  C5
        LD B,H                                  ; $3A8F  44
        LD C,L                                  ; $3A90  4D
        ADD HL,HL                               ; $3A91  29
        ADD HL,HL                               ; $3A92  29
        ADD HL,BC                               ; $3A93  09
        ADD HL,HL                               ; $3A94  29
        LD A,(DE)                               ; $3A95  1A
        INC DE                                  ; $3A96  13
        AND $0F                                 ; $3A97  E6 0F
        ADD A,L                                 ; $3A99  85
        LD L,A                                  ; $3A9A  6F
        LD A,$00                                ; $3A9B  3E 00
        ADC A,H                                 ; $3A9D  8C
        LD H,A                                  ; $3A9E  67
        POP BC                                  ; $3A9F  C1
        LD A,(DE)                               ; $3AA0  1A
        JP P,PARSE_DECIMAL_DIGIT                ; $3AA1  F2 81 3A
        JP ERROR_HOW                            ; $3AA4  C3 90 3B
L3AA7:
        SUB A                                   ; $3AA7  97
L3AA8:
        LD B,A                                  ; $3AA8  47
L3AA9:
        LD A,(DE)                               ; $3AA9  1A
        INC DE                                  ; $3AAA  13
        CP B                                    ; $3AAB  B8
        RET Z                                   ; $3AAC  C8
        CALL HOOK_OUTPUT_CHARACTER              ; $3AAD  CD C8 3B
        CP $0D                                  ; $3AB0  FE 0D
        JR NZ,L3AA9                             ; $3AB2  20 F5
        RET                                     ; $3AB4  C9
L3AB5:
        TSTC $22,L3AC8                          ; $3AB5  CD 3D 3A 22 0E  test '"'
        LD A,$22                                ; $3ABA  3E 22
; Output a quoted string using the delimiter in A.
QT1:
        CALL L3AA8                              ; $3ABC  CD A8 3A
        CP $0D                                  ; $3ABF  FE 0D
        POP HL                                  ; $3AC1  E1
        JP Z,L243E                              ; $3AC2  CA 3E 24
        INC HL                                  ; $3AC5  23
        INC HL                                  ; $3AC6  23
        JP (HL)                                 ; $3AC7  E9
L3AC8:
        TSTC $27,L3AD1                          ; $3AC8  CD 3D 3A 27 04  test "'"
        LD A,$27                                ; $3ACD  3E 27
        JR QT1                                  ; $3ACF  18 EB
L3AD1:
        RET                                     ; $3AD1  C9
L3AD2:
        LD A,E                                  ; $3AD2  7B
        CP B                                    ; $3AD3  B8
        RET Z                                   ; $3AD4  C8
        LD A,(DE)                               ; $3AD5  1A
        CALL HOOK_OUTPUT_CHARACTER              ; $3AD6  CD C8 3B
        INC DE                                  ; $3AD9  13
        JR L3AD2                                ; $3ADA  18 F6
L3ADC:
        PUSH DE                                 ; $3ADC  D5
        LD DE,$FF                               ; $3ADD  11 FF 00
        PUSH DE                                 ; $3AE0  D5
        LD A,(DEVNBAS)                          ; $3AE1  3A 02 6D
        AND $3F                                 ; $3AE4  E6 3F
        LD E,A                                  ; $3AE6  5F
        CP $10                                  ; $3AE7  FE 10
        LD D,$00                                ; $3AE9  16 00
        LD B,$00                                ; $3AEB  06 00
        JR Z,L3AFA                              ; $3AED  28 0B
PRINT_NUMBER:
        LD B,$00                                ; $3AEF  06 00
        CALL L29B4                              ; $3AF1  CD B4 29
        JP P,L3AFA                              ; $3AF4  F2 FA 3A
        LD B,$2D                                ; $3AF7  06 2D
        DEC C                                   ; $3AF9  0D
L3AFA:
        DEC C                                   ; $3AFA  0D
        PUSH BC                                 ; $3AFB  C5
L3AFC:
        CALL L299F                              ; $3AFC  CD 9F 29
        LD A,B                                  ; $3AFF  78
        OR C                                    ; $3B00  B1
        JP Z,L3B0B                              ; $3B01  CA 0B 3B
        EX (SP),HL                              ; $3B04  E3
        DEC L                                   ; $3B05  2D
        PUSH HL                                 ; $3B06  E5
        LD H,B                                  ; $3B07  60
        LD L,C                                  ; $3B08  69
        JR L3AFC                                ; $3B09  18 F1
L3B0B:
        POP BC                                  ; $3B0B  C1
L3B0C:
        DEC C                                   ; $3B0C  0D
        LD A,C                                  ; $3B0D  79
        OR A                                    ; $3B0E  B7
        JP M,L3B19                              ; $3B0F  FA 19 3B
        LD A,$20                                ; $3B12  3E 20
        CALL HOOK_OUTPUT_CHARACTER              ; $3B14  CD C8 3B
        JR L3B0C                                ; $3B17  18 F3
L3B19:
        LD A,B                                  ; $3B19  78
        OR A                                    ; $3B1A  B7
        CALL NZ,HOOK_OUTPUT_CHARACTER           ; $3B1B  C4 C8 3B
        LD E,L                                  ; $3B1E  5D
L3B1F:
        LD A,E                                  ; $3B1F  7B
        CP $FF                                  ; $3B20  FE FF
        POP DE                                  ; $3B22  D1
        RET Z                                   ; $3B23  C8
        ADD A,$30                               ; $3B24  C6 30
        CP $3A                                  ; $3B26  FE 3A
        JR C,L3B2C                              ; $3B28  38 02
        ADD A,$07                               ; $3B2A  C6 07
L3B2C:
        CALL HOOK_OUTPUT_CHARACTER              ; $3B2C  CD C8 3B
        JR L3B1F                                ; $3B2F  18 EE
L3B31:
        LD A,(DE)                               ; $3B31  1A
        LD L,A                                  ; $3B32  6F
        INC DE                                  ; $3B33  13
        LD A,(DE)                               ; $3B34  1A
        LD H,A                                  ; $3B35  67
        INC DE                                  ; $3B36  13
        LD C,$04                                ; $3B37  0E 04
        CALL L3ADC                              ; $3B39  CD DC 3A
        LD A,$20                                ; $3B3C  3E 20
        CALL HOOK_OUTPUT_CHARACTER              ; $3B3E  CD C8 3B
        RET                                     ; $3B41  C9
TEXT_WHAT:
        LD D,A                                  ; $3B42  57
        LD C,B                                  ; $3B43  48
        LD B,C                                  ; $3B44  41
        LD D,H                                  ; $3B45  54
        CCF                                     ; $3B46  3F
        DEC C                                   ; $3B47  0D
TEXT_HOW:
        LD C,B                                  ; $3B48  48
        LD C,A                                  ; $3B49  4F
        LD D,A                                  ; $3B4A  57
        CCF                                     ; $3B4B  3F
        DEC C                                   ; $3B4C  0D
TEXT_SORRY:
        LD D,E                                  ; $3B4D  53
        LD C,A                                  ; $3B4E  4F
        LD D,D                                  ; $3B4F  52
        LD D,D                                  ; $3B50  52
        LD E,C                                  ; $3B51  59
        DEC C                                   ; $3B52  0D
ERROR_WHAT:
        PUSH DE                                 ; $3B53  D5
L3B54:
        LD DE,$3B42                             ; $3B54  11 42 3B
        JP PRINT_ERROR_TEXT                     ; $3B57  C3 D1 3B
L3B5A:
        CALL PRINT_CR                           ; $3B5A  CD 65 39
        CALL L3AA7                              ; $3B5D  CD A7 3A
        LD HL,(CURRNT)                          ; $3B60  2A 1B 6D
        PUSH HL                                 ; $3B63  E5
        EX DE,HL                                ; $3B64  EB
        LD A,(DE)                               ; $3B65  1A
        LD H,A                                  ; $3B66  67
        INC DE                                  ; $3B67  13
        LD A,(DE)                               ; $3B68  1A
        OR H                                    ; $3B69  B4
        EX DE,HL                                ; $3B6A  EB
        POP DE                                  ; $3B6B  D1
        JP Z,CMD_STOP                           ; $3B6C  CA C0 21
        EX DE,HL                                ; $3B6F  EB
        LD A,(DE)                               ; $3B70  1A
        EX DE,HL                                ; $3B71  EB
        OR A                                    ; $3B72  B7
        JP M,L2B9C                              ; $3B73  FA 9C 2B
        CALL L3B31                              ; $3B76  CD 31 3B
        POP BC                                  ; $3B79  C1
        LD B,C                                  ; $3B7A  41
        CALL L3AD2                              ; $3B7B  CD D2 3A
        LD A,$3F                                ; $3B7E  3E 3F
        CALL HOOK_OUTPUT_CHARACTER              ; $3B80  CD C8 3B
        CALL L3AA7                              ; $3B83  CD A7 3A
        JP CMD_STOP                             ; $3B86  C3 C0 21
L3B89:
        PUSH DE                                 ; $3B89  D5
L3B8A:
        LD DE,$3B4D                             ; $3B8A  11 4D 3B
        JP PRINT_ERROR_TEXT                     ; $3B8D  C3 D1 3B
ERROR_HOW:
        PUSH DE                                 ; $3B90  D5
L3B91:
        LD DE,$3B48                             ; $3B91  11 48 3B
        JP PRINT_ERROR_TEXT                     ; $3B94  C3 D1 3B
BRB_COLD_START:
        JP BRB_INITIALIZE                       ; $3B97  C3 14 20
DEFAULT_PROGRAM_BOUNDS:
        DW      PROGRAM_BASE,DEFAULT_PROGRAM_LIMIT

HOOK_NOOP_0:
        RET                                     ; $3B9E  C9
        DB      $00,$00                                                         ; $3B9F

HOOK_BACKGROUND_SERVICE:
        JP L3E65                                ; $3BA1  C3 65 3E
HOOK_NOOP_1:
        RET                                     ; $3BA4  C9
        DB      $00,$00                                                         ; $3BA5

HOOK_NOOP_2:
        RET                                     ; $3BA7  C9
        DB      $00,$00                                                         ; $3BA8

HOOK_MOVE_PROGRAM_DOWN:
        JP MOVE_PROGRAM_DOWN                    ; $3BAA  C3 47 23
HOOK_MOVE_PROGRAM_UP:
        JP L233D                                ; $3BAD  C3 3D 23
HOOK_NOOP_3:
        RET                                     ; $3BB0  C9
        DB      $00,$00                                                         ; $3BB1

HOOK_EXECUTE_STATEMENT:
        JP EXECUTE_STATEMENT                    ; $3BB3  C3 D2 23
HOOK_FINISH_STATEMENT:
        JP L2466                                ; $3BB6  C3 66 24
; Extension hook reached after the statement-keyword table is exhausted.
LASTTOK:
        JP L2BFC                                ; $3BB9  C3 FC 2B
HOOK_EXPRESSION_NOT_FUNCTION:
        JP EXPRESSION_NOT_FUNCTION              ; $3BBC  C3 60 26
HOOK_EVALUATE_EXPRESSION:
        JP L3CCE                                ; $3BBF  C3 CE 3C
HOOK_NOOP_4:
        RET                                     ; $3BC2  C9
        DB      $00,$00                                                         ; $3BC3

HOOK_NOOP_5:
        RET                                     ; $3BC5  C9
        DB      $00,$00                                                         ; $3BC6

HOOK_OUTPUT_CHARACTER:
        JP OUTPUT_TOKEN_OR_CHARACTER            ; $3BC8  C3 70 3E
HOOK_KEYBOARD_CHARACTER:
        JP KEYBOARD_GET_CHARACTER               ; $3BCB  C3 CC 3F
HOOK_PRINT_NOTE:
        JP PRINT_NOTE                           ; $3BCE  C3 E7 38
PRINT_ERROR_TEXT:
        JP L3B5A                                ; $3BD1  C3 5A 3B
HOOK_NOOP_6:
        RET                                     ; $3BD4  C9
        DB      $00,$00                                                         ; $3BD5

POLL_EXTERNAL_KEYBOARD:
        IN A,($00E1)                            ; $3BD7  DB E1
        AND $02                                 ; $3BD9  E6 02
        RET Z                                   ; $3BDB  C8
        IN A,($00E0)                            ; $3BDC  DB E0
; Normalize input from either keyboard path and translate control characters.
KEYBD1:
        AND $7F                                 ; $3BDE  E6 7F
        CP $20                                  ; $3BE0  FE 20
        JR NC,ADDKEYB                           ; $3BE2  30 10
        CALL SKIPCTRL                           ; $3BE4  CD 3C 3E
        LD HL,$3C09                             ; $3BE7  21 09 3C
        ADD HL,BC                               ; $3BEA  09
        LD A,(HL)                               ; $3BEB  7E
        AND A                                   ; $3BEC  A7
        JR NZ,ADDKEYB                           ; $3BED  20 05
        INC A                                   ; $3BEF  3C
        LD (HALT_FLAG),A                        ; $3BF0  32 81 6C
        RET                                     ; $3BF3  C9
; Add the byte in A to the keyboard ring buffer unless the buffer is full.
ADDKEYB:
        LD E,A                                  ; $3BF4  5F
        LD HL,(KEYBOARD_BUFFER_POINTERS)        ; $3BF5  2A 56 6C
        LD A,L                                  ; $3BF8  7D
        CALL L3867                              ; $3BF9  CD 67 38
        CP H                                    ; $3BFC  BC
        RET Z                                   ; $3BFD  C8
        LD (KEYBOARD_BUFFER_POINTERS),A         ; $3BFE  32 56 6C
        LD H,$00                                ; $3C01  26 00
        LD BC,$6C58                             ; $3C03  01 58 6C
        ADD HL,BC                               ; $3C06  09
        LD (HL),E                               ; $3C07  73
        RET                                     ; $3C08  C9
CONTROL_KEY_TOKEN_TABLE:
        DB      $00                             ; Ctrl-@     -> set HALT flag
        DB      $76                             ; Ctrl-A     -> RND
        DB      $71                             ; Ctrl-B     -> BOX
        DB      $69                             ; Ctrl-C     -> CLEAR
        DB      $78                             ; Ctrl-D     -> DATA
        DB      $66                             ; Ctrl-E     -> pause/edit key
        DB      $72                             ; Ctrl-F     -> FOR
        DB      $6F                             ; Ctrl-G     -> GOSUB
        DB      $1F                             ; Ctrl-H     -> rubout
        DB      $73                             ; Ctrl-I     -> INPUT
        DB      $67                             ; Ctrl-J     -> automatic line number (+10)
        DB      $6D                             ; Ctrl-K     -> IF
        DB      $68                             ; Ctrl-L     -> LIST
        DB      $0D                             ; Ctrl-M     -> carriage return
        DB      $6B                             ; Ctrl-N     -> NEXT
        DB      $79                             ; Ctrl-O     -> CIRCLE
        DB      $74                             ; Ctrl-P     -> PRINT
        DB      $7D                             ; Ctrl-Q     -> SNAP
        DB      $70                             ; Ctrl-R     -> RETURN
        DB      $75                             ; Ctrl-S     -> STEP
        DB      $77                             ; Ctrl-T     -> TO
        DB      $7A                             ; Ctrl-U     -> POINT
        DB      $7B                             ; Ctrl-V     -> DEFAULT
        DB      $7C                             ; Ctrl-W     -> SHOW
        DB      $6A                             ; Ctrl-X     -> RUN
        DB      $7F                             ; Ctrl-Y     -> SCROLL
        DB      $7E                             ; Ctrl-Z     -> ZERO
        DB      $00                             ; Ctrl-[     -> set HALT flag
        DB      $6C                             ; Ctrl-\     -> LINE
        DB      $67                             ; Ctrl-]     -> automatic line number (+10)
        DB      $62                             ; Ctrl-^     -> multiply character
        DB      $1F                             ; Ctrl-_     -> rubout


; ============================================================================
; EDITOR, TAPE, SOUND, DATA, AND KEYBOARD EXTENSIONS
; ============================================================================

; RPL statement. Replace text in a line or renumber and resequence the line.
CMD_REPLACE:
        CALL HOOK_EVALUATE_EXPRESSION           ; $3C29  CD BF 3B
        CALL IGNORE_SPACES                      ; $3C2C  CD 36 3A
        CP $0D                                  ; $3C2F  FE 0D
        JP Z,FINISH_STATEMENT                   ; $3C31  CA 60 24
        PUSH DE                                 ; $3C34  D5
        CALL L223C                              ; $3C35  CD 3C 22
        JP NZ,L3B91                             ; $3C38  C2 91 3B
        POP HL                                  ; $3C3B  E1
        LD A,(HL)                               ; $3C3C  7E
        INC HL                                  ; $3C3D  23
        CP (HL)                                 ; $3C3E  BE
        JR NZ,L3C87                             ; $3C3F  20 46
        CP $0D                                  ; $3C41  FE 0D
        EX DE,HL                                ; $3C43  EB
        JR Z,RPL_EMPTY_SEARCH_PATH              ; $3C44  28 09
        PUSH HL                                 ; $3C46  E5
        XOR A                                   ; $3C47  AF
        INC DE                                  ; $3C48  13
        CALL HOOK_EVALUATE_EXPRESSION           ; $3C49  CD BF 3B
        LD A,H                                  ; $3C4C  7C
        OR L                                    ; $3C4D  B5
DUAL_ENTRY_RPL_OPCODE:
        DB      $CA                             ; JP Z,ERROR_HOW opcode on fall-through

RPL_EMPTY_SEARCH_PATH:
        SUB B                                   ; $3C4F  90
        DEC SP                                  ; $3C50  3B
        XOR A                                   ; $3C51  AF
        POP DE                                  ; $3C52  D1
        PUSH HL                                 ; $3C53  E5
        SBC HL,HL                               ; $3C54  ED 62
        PUSH DE                                 ; $3C56  D5
        CALL L2259                              ; $3C57  CD 59 22
        POP HL                                  ; $3C5A  E1
        EX DE,HL                                ; $3C5B  EB
        LD BC,$6D2C                             ; $3C5C  01 2C 6D
        PUSH DE                                 ; $3C5F  D5
        CALL L233D                              ; $3C60  CD 3D 23
        POP DE                                  ; $3C63  D1
        PUSH BC                                 ; $3C64  C5
        SBC HL,HL                               ; $3C65  ED 62
        CALL L3C77                              ; $3C67  CD 77 3C
        PUSH BC                                 ; $3C6A  C5
        POP HL                                  ; $3C6B  E1
        LD (PROGRAM_END_PLUS_2),HL              ; $3C6C  22 82 6C
        POP BC                                  ; $3C6F  C1
        POP HL                                  ; $3C70  E1
        LD DE,$6D2E                             ; $3C71  11 2E 6D
        JP L21F0                                ; $3C74  C3 F0 21
L3C77:
        PUSH DE                                 ; $3C77  D5
        CALL L2259                              ; $3C78  CD 59 22
        POP BC                                  ; $3C7B  C1
L3C7C:
        LD HL,(PROGRAM_END_PLUS_2)              ; $3C7C  2A 82 6C
        CALL L233D                              ; $3C7F  CD 3D 23
        LD (PROGRAM_END_PLUS_2),BC              ; $3C82  ED 43 82 6C
        RET                                     ; $3C86  C9
L3C87:
        CP $0D                                  ; $3C87  FE 0D
        JR Z,DUAL_ENTRY_RPL_OPCODE              ; $3C89  28 C3
        LD C,A                                  ; $3C8B  4F
        INC DE                                  ; $3C8C  13
L3C8D:
        PUSH HL                                 ; $3C8D  E5
        INC DE                                  ; $3C8E  13
        PUSH DE                                 ; $3C8F  D5
L3C90:
        LD A,(HL)                               ; $3C90  7E
        CP C                                    ; $3C91  B9
        CALL NZ,L3A33                           ; $3C92  C4 33 3A
        JR Z,L3CA5                              ; $3C95  28 0E
        LD A,(DE)                               ; $3C97  1A
        CP $0D                                  ; $3C98  FE 0D
        JR Z,DUAL_ENTRY_RPL_OPCODE              ; $3C9A  28 B2
        CP (HL)                                 ; $3C9C  BE
        INC HL                                  ; $3C9D  23
        INC DE                                  ; $3C9E  13
        JR Z,L3C90                              ; $3C9F  28 EF
        POP DE                                  ; $3CA1  D1
        POP HL                                  ; $3CA2  E1
        JR L3C8D                                ; $3CA3  18 E8
L3CA5:
        POP BC                                  ; $3CA5  C1
        EX (SP),HL                              ; $3CA6  E3
        PUSH BC                                 ; $3CA7  C5
        CALL L3C7C                              ; $3CA8  CD 7C 3C
        POP DE                                  ; $3CAB  D1
        POP HL                                  ; $3CAC  E1
        LD A,(HL)                               ; $3CAD  7E
        CP $0D                                  ; $3CAE  FE 0D
L3CB0:
        JP Z,L21C3                              ; $3CB0  CA C3 21
        PUSH HL                                 ; $3CB3  E5
        XOR A                                   ; $3CB4  AF
L3CB5:
        INC HL                                  ; $3CB5  23
        PUSH AF                                 ; $3CB6  F5
        LD A,(HL)                               ; $3CB7  7E
        CP $0D                                  ; $3CB8  FE 0D
        JR Z,L3CC0                              ; $3CBA  28 04
        POP AF                                  ; $3CBC  F1
        INC A                                   ; $3CBD  3C
        JR L3CB5                                ; $3CBE  18 F5
L3CC0:
        POP AF                                  ; $3CC0  F1
        JR Z,L3CB0                              ; $3CC1  28 ED
        EX (SP),HL                              ; $3CC3  E3
        INC HL                                  ; $3CC4  23
        PUSH HL                                 ; $3CC5  E5
        PUSH BC                                 ; $3CC6  C5
        PUSH BC                                 ; $3CC7  C5
        POP HL                                  ; $3CC8  E1
        PUSH DE                                 ; $3CC9  D5
        POP BC                                  ; $3CCA  C1
        JP L221E                                ; $3CCB  C3 1E 22
L3CCE:
        CALL L25B7                              ; $3CCE  CD B7 25
        PUSH HL                                 ; $3CD1  E5
        LD HL,$26DA                             ; $3CD2  21 DA 26
        JP MATCH_KEYWORD                        ; $3CD5  C3 02 24
L3CD8:
        CALL IGNORE_SPACES                      ; $3CD8  CD 36 3A
        CP $3E                                  ; $3CDB  FE 3E
        RET NZ                                  ; $3CDD  C0
        POP HL                                  ; $3CDE  E1
        INC DE                                  ; $3CDF  13
        CALL HOOK_EXPRESSION_NOT_FUNCTION       ; $3CE0  CD BC 3B
        PUSH DE                                 ; $3CE3  D5
        PUSH BC                                 ; $3CE4  C5
        CALL L223C                              ; $3CE5  CD 3C 22
        POP BC                                  ; $3CE8  C1
        POP HL                                  ; $3CE9  E1
        EX DE,HL                                ; $3CEA  EB
        INC HL                                  ; $3CEB  23
        INC HL                                  ; $3CEC  23
        JP NZ,ERROR_HOW                         ; $3CED  C2 90 3B
        EX (SP),HL                              ; $3CF0  E3
        LD A,L                                  ; $3CF1  7D
        CP $63                                  ; $3CF2  FE 63
        JR Z,L3CF9                              ; $3CF4  28 03
        XOR A                                   ; $3CF6  AF
        EX (SP),HL                              ; $3CF7  E3
        RET                                     ; $3CF8  C9
L3CF9:
        POP HL                                  ; $3CF9  E1
        RET                                     ; $3CFA  C9
; Write one half-cycle of a zero bit.
WRZERO:
        LD A,$11                                ; $3CFB  3E 11
        JR L3D01                                ; $3CFD  18 02
; Write one half-cycle of a one bit.
WRONE:
        LD A,$24                                ; $3CFF  3E 24
L3D01:
        OUT (BLUERAM_PORT_B_BIT0_SET),A         ; $3D01  D3 98
L3D03:
        DEC A                                   ; $3D03  3D
        JR NZ,L3D03                             ; $3D04  20 FD
        OUT (BLUERAM_PORT_B_BIT0_CLEAR),A       ; $3D06  D3 88
        RET                                     ; $3D08  C9
; Write the 2000-baud leader. BC and A are destroyed.
LEADER:
        LD B,$0F                                ; $3D09  06 0F
L3D0B:
        LD A,$20                                ; $3D0B  3E 20
; Common leader/trailer loop; BC selects the number of one-bit pulses.
LEADER1:
        DEC A                                   ; $3D0D  3D
        JR NZ,LEADER1                           ; $3D0E  20 FD
        NOP                                     ; $3D10  00
        CALL WRONE                              ; $3D11  CD FF 3C
        DEC BC                                  ; $3D14  0B
        LD A,B                                  ; $3D15  78
        OR C                                    ; $3D16  B1
        JR NZ,L3D0B                             ; $3D17  20 F2
        LD A,$1A                                ; $3D19  3E 1A
L3D1B:
        DEC A                                   ; $3D1B  3D
        JR NZ,L3D1B                             ; $3D1C  20 FD
        RET                                     ; $3D1E  C9
; Write the byte in A and update the checksum in B.
OUTBYT:
        LD C,A                                  ; $3D1F  4F
        ADD A,B                                 ; $3D20  80
        LD B,$03                                ; $3D21  06 03
L3D23:
        DJNZ L3D23                              ; $3D23  10 FE
        LD B,A                                  ; $3D25  47
        PUSH BC                                 ; $3D26  C5
        CALL WRZERO                             ; $3D27  CD FB 3C
        LD A,$0E                                ; $3D2A  3E 0E
        LD B,$08                                ; $3D2C  06 08
L3D2E:
        DEC A                                   ; $3D2E  3D
TAPE_WRITE_DELAY_LOOP:
        JR NZ,L3D2E                             ; $3D2F  20 FD
L3D31:
        SCF                                     ; $3D31  37
        RR C                                    ; $3D32  CB 19
        JR C,TAPE_WRITE_ONE                     ; $3D34  38 09
        CALL WRZERO                             ; $3D36  CD FB 3C
        LD A,$0C                                ; $3D39  3E 0C
        JR TAPE_WRITE_NEXT_BIT                  ; $3D3B  18 00
TAPE_WRITE_NEXT_BIT:
        JR L3D44                                ; $3D3D  18 05
TAPE_WRITE_ONE:
        CALL WRONE                              ; $3D3F  CD FF 3C
        LD A,$20                                ; $3D42  3E 20
L3D44:
        DEC A                                   ; $3D44  3D
        JR NZ,L3D44                             ; $3D45  20 FD
        DJNZ L3D31                              ; $3D47  10 E8
        POP BC                                  ; $3D49  C1
        CALL WRONE                              ; $3D4A  CD FF 3C
        LD A,$17                                ; $3D4D  3E 17
        JR L3D1B                                ; $3D4F  18 CA
; Measure the next cassette pulse; CARRY distinguishes short and long pulses.
INBIT:
        IN A,($0015)                            ; $3D51  DB 15
        RRCA                                    ; $3D53  0F
        JP C,L209F                              ; $3D54  DA 9F 20
        IN A,(BLUERAM_PORT_B_DATA)              ; $3D57  DB A1
        XOR E                                   ; $3D59  AB
        RRCA                                    ; $3D5A  0F
        JR NC,INBIT                             ; $3D5B  30 F4
        LD A,$17                                ; $3D5D  3E 17
L3D5F:
        DEC A                                   ; $3D5F  3D
        JR NZ,L3D5F                             ; $3D60  20 FD
        IN A,(BLUERAM_PORT_B_DATA)              ; $3D62  DB A1
        AND $01                                 ; $3D64  E6 01
        CP E                                    ; $3D66  BB
        LD E,A                                  ; $3D67  5F
        RET Z                                   ; $3D68  C8
        SCF                                     ; $3D69  37
        RET                                     ; $3D6A  C9
; Read one cassette byte. Z indicates timeout; D accumulates the checksum.
INCHAR:
        IN A,(BLUERAM_PORT_B_DATA)              ; $3D6B  DB A1
        AND $01                                 ; $3D6D  E6 01
        LD E,A                                  ; $3D6F  5F
        LD BC,$0810                             ; $3D70  01 10 08
INCHAR_WAIT_START:
        CALL INBIT                              ; $3D73  CD 51 3D
        JR NC,INCHAR_GET_BITS                   ; $3D76  30 04
        DEC C                                   ; $3D78  0D
        JR NZ,INCHAR_WAIT_START                 ; $3D79  20 F8
        RET                                     ; $3D7B  C9
INCHAR_GET_BITS:
        CALL INBIT                              ; $3D7C  CD 51 3D
        CALL C,INBIT                            ; $3D7F  DC 51 3D
        RR C                                    ; $3D82  CB 19
        DJNZ INCHAR_GET_BITS                    ; $3D84  10 F6
        LD A,C                                  ; $3D86  79
        ADD A,D                                 ; $3D87  82
        LD D,A                                  ; $3D88  57
        DEC B                                   ; $3D89  05
        LD A,C                                  ; $3D8A  79
        RET                                     ; $3D8B  C9
; Parse the optional address and 300-baud selector used by :INPUT, :LIST,
; and :PRINT.
COLONS:
        CALL IGNORE_SPACES                      ; $3D8C  CD 36 3A
        CALL L3A30                              ; $3D8F  CD 30 3A
        JR Z,L3D9F                              ; $3D92  28 0B
        CALL L285A                              ; $3D94  CD 5A 28
        JR C,L3DA4                              ; $3D97  38 0B
        OR $01                                  ; $3D99  F6 01
L3D9B:
        DI                                      ; $3D9B  F3
        SYSTEM $15                              ; $3D9C  FF 15
        RET                                     ; $3D9E  C9
L3D9F:
        LD HL,(PROGRAM_START_POINTER)           ; $3D9F  2A FC 6F
        JR L3D9B                                ; $3DA2  18 F7
L3DA4:
        CALL HOOK_EVALUATE_EXPRESSION           ; $3DA4  CD BF 3B
        DEC H                                   ; $3DA7  25
        JR NZ,L3DAD                             ; $3DA8  20 03
        LD A,L                                  ; $3DAA  7D
        CP $2C                                  ; $3DAB  FE 2C
L3DAD:
        JP NZ,ERROR_HOW                         ; $3DAD  C2 90 3B
        TSTC $2C,L3DB5                          ; $3DB0  CD 3D 3A 2C 00  test ','
L3DB5:
        SCF                                     ; $3DB5  37
        RET                                     ; $3DB6  C9
; Wait for the $A5 cassette sentinel byte.
SENWAI:
        CALL INCHAR                             ; $3DB7  CD 6B 3D
        JR Z,SENWAI                             ; $3DBA  28 FB
        CP $A5                                  ; $3DBC  FE A5
        JR NZ,SENWAI                            ; $3DBE  20 F7
        LD D,A                                  ; $3DC0  57
        RET                                     ; $3DC1  C9
CMD_COLON_INPUT:
        CALL COLONS                             ; $3DC2  CD 8C 3D
        JP C,L39BB                              ; $3DC5  DA BB 39
        PUSH DE                                 ; $3DC8  D5
        CALL SENWAI                             ; $3DC9  CD B7 3D
TAPE_INPUT_BLOCK_LOOP:
        CALL INCHAR                             ; $3DCC  CD 6B 3D
        JR Z,TAPE_INPUT_FINISH                  ; $3DCF  28 04
        LD (HL),A                               ; $3DD1  77
        INC HL                                  ; $3DD2  23
        JR TAPE_INPUT_BLOCK_LOOP                ; $3DD3  18 F7
TAPE_INPUT_FINISH:
        RET M                                   ; $3DD5  F8
        INC D                                   ; $3DD6  14
        JR Z,TAPE_COMMAND_FINISH_JUMP           ; $3DD7  28 05
        LD A,$3F                                ; $3DD9  3E 3F
        CALL HOOK_OUTPUT_CHARACTER              ; $3DDB  CD C8 3B
TAPE_COMMAND_FINISH_JUMP:
        JR TAPE_COMMAND_FINISH                  ; $3DDE  18 50
CMD_COLON_LIST:
        CALL COLONS                             ; $3DE0  CD 8C 3D
        JP C,L39C1                              ; $3DE3  DA C1 39
        PUSH DE                                 ; $3DE6  D5
        CALL SENWAI                             ; $3DE7  CD B7 3D
TAPE_VERIFY_BLOCK_LOOP:
        CALL INCHAR                             ; $3DEA  CD 6B 3D
        JR NZ,TAPE_VERIFY_BLOCK_LOOP            ; $3DED  20 FB
        JR TAPE_INPUT_FINISH                    ; $3DEF  18 E4
CMD_COLON_PRINT:
        CALL COLONS                             ; $3DF1  CD 8C 3D
        JP C,SET_TAPE_STATUS_2                  ; $3DF4  DA CF 39
        JR Z,DUMP_PROGRAM_STRING_MEMORY         ; $3DF7  28 3C
        PUSH HL                                 ; $3DF9  E5
        LD A,(DE)                               ; $3DFA  1A
        CP $2C                                  ; $3DFB  FE 2C
        EI                                      ; $3DFD  FB
        JR NZ,L3DAD                             ; $3DFE  20 AD
        INC DE                                  ; $3E00  13
        CALL HOOK_EVALUATE_EXPRESSION           ; $3E01  CD BF 3B
        DI                                      ; $3E04  F3
        SYSTEM $15                              ; $3E05  FF 15
        ADD HL,HL                               ; $3E07  29     word count to byte count
        EX DE,HL                                ; $3E08  EB
        EX (SP),HL                              ; $3E09  E3
        EX DE,HL                                ; $3E0A  EB
DMP2TAPE:
        LD A,$01                                ; $3E0B  3E 01
        OUT (BLUERAM_PORT_B_DIRECTION),A        ; $3E0D  D3 A3
        CALL LEADER                             ; $3E0F  CD 09 3D
        LD A,$A5                                ; $3E12  3E A5
        CALL OUTBYT                             ; $3E14  CD 1F 3D
OUTPUT_BLOCK_LOOP:
        LD A,(DE)                               ; $3E17  1A
        CALL OUTBYT                             ; $3E18  CD 1F 3D
        INC DE                                  ; $3E1B  13
        DEC HL                                  ; $3E1C  2B
        LD A,H                                  ; $3E1D  7C
        OR L                                    ; $3E1E  B5
        JR NZ,OUTPUT_BLOCK_LOOP                 ; $3E1F  20 F6
        LD A,B                                  ; $3E21  78
        CPL                                     ; $3E22  2F
        CALL OUTBYT                             ; $3E23  CD 1F 3D
        LD B,$02                                ; $3E26  06 02
        LD A,$06                                ; $3E28  3E 06
        CALL LEADER1                            ; $3E2A  CD 0D 3D
        XOR A                                   ; $3E2D  AF
        OUT (BLUERAM_PORT_B_DIRECTION),A        ; $3E2E  D3 A3
TAPE_COMMAND_FINISH:
        POP DE                                  ; $3E30  D1
        EI                                      ; $3E31  FB
L3E32:
        JP FINISH_STATEMENT                     ; $3E32  C3 60 24
DUMP_PROGRAM_STRING_MEMORY:
        PUSH DE                                 ; $3E35  D5
        EX DE,HL                                ; $3E36  EB
        LD HL,$0D08                             ; $3E37  21 08 0D
        JR DMP2TAPE                             ; $3E3A  18 CF
; Select translated control-key mode or bypass the table in raw-control mode.
SKIPCTRL:
        LD C,A                                  ; $3E3C  4F
        LD B,$00                                ; $3E3D  06 00
        LD HL,BRBMODE                           ; $3E3F  21 EF 6C
        BIT BRBMODE_RAW_CONTROL_BIT,(HL)        ; $3E42  CB 46
        RET Z                                   ; $3E44  C8
        JP RAWCTRL                              ; $3E45  C3 C0 3F
; PLAY statement. Start a background Astrocade sound string.
CMD_PLAY:
        CALL IGNORE_SPACES                      ; $3E48  CD 36 3A
        CALL L285A                              ; $3E4B  CD 5A 28
        JR NC,L3E54                             ; $3E4E  30 04
        SYSTEM $15                              ; $3E50  FF 15
        JR L3E32                                ; $3E52  18 DE
L3E54:
        PUSH HL                                 ; $3E54  E5
        LD HL,BRBMODE                           ; $3E55  21 EF 6C
        SET BRBMODE_BACKGROUND_SOUND_BIT,(HL)   ; $3E58  CB F6
        POP HL                                  ; $3E5A  E1
        LD A,$C0                                ; $3E5B  3E C0
        LD IX,(PROGRAM_LIMIT_POINTER)           ; $3E5D  DD 2A FE 6F
        SYSTEM $12                              ; $3E61  FF 12  BMUSIC
        JR L3E32                                ; $3E63  18 CD
L3E65:
        LD A,(BRBMODE)                          ; $3E65  3A EF 6C
        BIT BRBMODE_USER_BACKGROUND_BIT,A       ; $3E68  CB 6F
        CALL NZ,USER_BACKGROUND_VECTOR          ; $3E6A  C4 CF 6D
        JP L3FD9                                ; $3E6D  C3 D9 3F
OUTPUT_TOKEN_OR_CHARACTER:
        CP $68                                  ; $3E70  FE 68
        PUSH HL                                 ; $3E72  E5
        CALL L3EEF                              ; $3E73  CD EF 3E
        JR C,L3E7A                              ; $3E76  38 02
        BIT BRBMODE_PRINTER_RAW_TOKEN_BIT,(HL)  ; $3E78  CB 4E
L3E7A:
        CALL NZ,PRTOUT                          ; $3E7A  C4 9D 3E
        POP HL                                  ; $3E7D  E1
        JP OUTPUT                               ; $3E7E  C3 E6 32
; Send a character to the printer when selected, then continue to VDM output.
PROUTCH:
        LD HL,BRBMODE                           ; $3E81  21 EF 6C
        BIT BRBMODE_PRINTER_RAW_TOKEN_BIT,(HL)  ; $3E84  CB 4E
        CALL Z,PRTOUT                           ; $3E86  CC 9D 3E
        JP OUTPUT_CHARACTER_CORE                ; $3E89  C3 23 33
L3E8C:
        LD HL,BRBMODE                           ; $3E8C  21 EF 6C
        BIT BRBMODE_SCREEN_SUPPRESS_BIT,(HL)    ; $3E8F  CB 66
        LD HL,DEVCWIN                           ; $3E91  21 FA 6C
        RET Z                                   ; $3E94  C8
        CP $68                                  ; $3E95  FE 68
        CALL L3EF2                              ; $3E97  CD F2 3E
        RET NC                                  ; $3E9A  D0
        JR L3EF7                                ; $3E9B  18 5A
; Output one character through the Blue RAM parallel-printer interface.
PRTOUT:
        PUSH AF                                 ; $3E9D  F5
        BIT BRBMODE_PRINTER_ENABLE_BIT,(HL)     ; $3E9E  CB 5E
        JR Z,L3ED4                              ; $3EA0  28 32
        DI                                      ; $3EA2  F3
        LD A,$20                                ; $3EA3  3E 20
        OUT (BLUERAM_PORT_B_DATA),A             ; $3EA5  D3 A1
        OUT (BLUERAM_PORT_B_DIRECTION),A        ; $3EA7  D3 A3
L3EA9:
        IN A,(BLUERAM_PORT_B_DATA)              ; $3EA9  DB A1
        CP $C0                                  ; $3EAB  FE C0
        JR NC,L3EC6                             ; $3EAD  30 17
        RLCA                                    ; $3EAF  07
        JR NC,L3EBE                             ; $3EB0  30 0C
        LD A,$FF                                ; $3EB2  3E FF
        OUT (BLUERAM_PORT_A_DIRECTION),A        ; $3EB4  D3 A2
        POP AF                                  ; $3EB6  F1
        PUSH AF                                 ; $3EB7  F5
        OUT (BLUERAM_PORT_A_DATA),A             ; $3EB8  D3 A0
        OUT (BLUERAM_PORT_B_BIT5_CLEAR),A       ; $3EBA  D3 8D
        OUT (BLUERAM_PORT_B_BIT5_SET),A         ; $3EBC  D3 9D
L3EBE:
        XOR A                                   ; $3EBE  AF
        OUT (BLUERAM_PORT_A_DIRECTION),A        ; $3EBF  D3 A2
        OUT (BLUERAM_PORT_B_DIRECTION),A        ; $3EC1  D3 A3
        EI                                      ; $3EC3  FB
        JR L3ED4                                ; $3EC4  18 0E
L3EC6:
        IN A,($0015)                            ; $3EC6  DB 15
        RLCA                                    ; $3EC8  07
        JR NC,L3EA9                             ; $3EC9  30 DE
        XOR A                                   ; $3ECB  AF
        OUT (BLUERAM_PORT_A_DIRECTION),A        ; $3ECC  D3 A2
        OUT (BLUERAM_PORT_B_DIRECTION),A        ; $3ECE  D3 A3
        EI                                      ; $3ED0  FB
        JP L209C                                ; $3ED1  C3 9C 20
L3ED4:
        BIT BRBMODE_USER_OUTPUT_TRAP_BIT,(HL)   ; $3ED4  CB 56
        CALL NZ,USER_OUTPUT_TRAP_VECTOR         ; $3ED6  C4 D8 6D
        POP AF                                  ; $3ED9  F1
        RET                                     ; $3EDA  C9
; DATA statement. Assign successive values beginning at the supplied variable/address.
CMD_DATA:
        CALL L27AC                              ; $3EDB  CD AC 27
        JP FINISH_STATEMENT                     ; $3EDE  C3 60 24
L3EE1:
        CALL HOOK_EVALUATE_EXPRESSION           ; $3EE1  CD BF 3B
        LD A,(DE)                               ; $3EE4  1A
        CP $2C                                  ; $3EE5  FE 2C
        RET NZ                                  ; $3EE7  C0
        INC DE                                  ; $3EE8  13
        PUSH HL                                 ; $3EE9  E5
        CALL L27AC                              ; $3EEA  CD AC 27
        POP HL                                  ; $3EED  E1
        RET                                     ; $3EEE  C9
L3EEF:
        LD HL,BRBMODE                           ; $3EEF  21 EF 6C
L3EF2:
        RET C                                   ; $3EF2  D8
        AND A                                   ; $3EF3  A7
        RET P                                   ; $3EF4  F0
        SCF                                     ; $3EF5  37
        RET                                     ; $3EF6  C9
L3EF7:
        POP HL                                  ; $3EF7  E1
        JR JPTOVDMDON                           ; $3EF8  18 06
L3EFA:
        CALL L29B7                              ; $3EFA  CD B7 29
        SET $07,B                               ; $3EFD  CB F8
        RET                                     ; $3EFF  C9
; Complete VDM output and restore the graphics-window state.
JPTOVDMDON:
        JP L33A4                                ; $3F00  C3 A4 33
        DB      $FF,$FF,$FF                                                     ; $3F03

L3F06:
        OR B                                    ; $3F06  B0
        LD A,$00                                ; $3F07  3E 00
        JP Z,KEYBOARD_INSERT_CHARACTER          ; $3F09  CA 8B 3F
        JP L3FAC                                ; $3F0C  C3 AC 3F
; Full Blue RAM keyboard scan entry. Tape-input mode returns without scanning.
FKBSCAN:
        LD HL,$4FF7                             ; $3F0F  21 F7 4F
        LD E,(HL)                               ; $3F12  5E
        LD A,(CHMODE)                           ; $3F13  3A 1A 6D
        DEC A                                   ; $3F16  3D
        RET Z                                   ; $3F17  C8
; Scan the 8x8 matrix, apply modifiers and repeat state, and generate a byte.
        LD A,$3F                                ; $3F18  3E 3F
        OUT (BLUERAM_PORT_A_DIRECTION),A        ; $3F1A  D3 A2
        LD BC,$3D00                             ; $3F1C  01 00 3D
        LD D,C                                  ; $3F1F  51
L3F20:
        LD A,B                                  ; $3F20  78
L3F21:
        DEC A                                   ; $3F21  3D
        OUT (BLUERAM_PORT_A_DATA),A             ; $3F22  D3 A0
        IN A,(BLUERAM_PORT_A_BIT6)              ; $3F24  DB 86
        OR A                                    ; $3F26  B7
        JR Z,KEYBOARD_KEY_PRESSED               ; $3F27  28 11
L3F29:
        DJNZ L3F20                              ; $3F29  10 F5
L3F2B:
        XOR A                                   ; $3F2B  AF
        OUT (BLUERAM_PORT_A_DIRECTION),A        ; $3F2C  D3 A2
        BIT $06,C                               ; $3F2E  CB 71
        JR NZ,KEYBOARD_KEY_FOUND                ; $3F30  20 2D
        LD E,A                                  ; $3F32  5F
        BIT $00,D                               ; $3F33  CB 42
        JR NZ,KEYBOARD_INSERT_CHARACTER         ; $3F35  20 54
        INC E                                   ; $3F37  1C
        JR L3FAC                                ; $3F38  18 72
KEYBOARD_KEY_PRESSED:
        LD A,$38                                ; $3F3A  3E 38
        SUB B                                   ; $3F3C  90
        JP P,KEYBOARD_REGULAR_KEY               ; $3F3D  F2 51 3F
        NEG                                     ; $3F40  ED 44
        LD B,A                                  ; $3F42  47
        LD A,$80                                ; $3F43  3E 80
L3F45:
        RLCA                                    ; $3F45  07
        DJNZ L3F45                              ; $3F46  10 FD
        OR D                                    ; $3F48  B2
        LD D,A                                  ; $3F49  57
        IN A,(BLUERAM_PORT_A_DATA)              ; $3F4A  DB A0
        AND $3F                                 ; $3F4C  E6 3F
        LD B,A                                  ; $3F4E  47
        JR L3F21                                ; $3F4F  18 D0
KEYBOARD_REGULAR_KEY:
        BIT $06,C                               ; $3F51  CB 71
        JR NZ,L3F5C                             ; $3F53  20 07
        IN A,(BLUERAM_PORT_A_DATA)              ; $3F55  DB A0
        OR $40                                  ; $3F57  F6 40
        LD C,A                                  ; $3F59  4F
        JR L3F29                                ; $3F5A  18 CD
L3F5C:
        LD E,A                                  ; $3F5C  5F
        JR L3F2B                                ; $3F5D  18 CC
KEYBOARD_KEY_FOUND:
        BIT $00,D                               ; $3F5F  CB 42
        JR NZ,L3F06                             ; $3F61  20 A3
        OR E                                    ; $3F63  B3
        JR NZ,L3FA8                             ; $3F64  20 42
        DEC A                                   ; $3F66  3D
        BIT $03,D                               ; $3F67  CB 5A
        JR Z,KEYBOARD_MAKE_ASCII                ; $3F69  28 02
L3F6B:
        LD A,$06                                ; $3F6B  3E 06
KEYBOARD_MAKE_ASCII:
        LD E,A                                  ; $3F6D  5F
        LD A,C                                  ; $3F6E  79
        SUB $10                                 ; $3F6F  D6 10
        CP $60                                  ; $3F71  FE 60
        JR NC,L3FB6                             ; $3F73  30 41
        CP $3C                                  ; $3F75  FE 3C
        JR C,L3F7F                              ; $3F77  38 06
        CP $40                                  ; $3F79  FE 40
        JR NC,L3F96                             ; $3F7B  30 19
        SUB $10                                 ; $3F7D  D6 10
L3F7F:
        BIT $01,D                               ; $3F7F  CB 4A
        JR Z,L3F85                              ; $3F81  28 02
        XOR $10                                 ; $3F83  EE 10
L3F85:
        BIT $04,D                               ; $3F85  CB 62
        JR Z,KEYBOARD_INSERT_CHARACTER          ; $3F87  28 02
        XOR $40                                 ; $3F89  EE 40
KEYBOARD_INSERT_CHARACTER:
        CALL L3F91                              ; $3F8B  CD 91 3F
        JP KEYBD1                               ; $3F8E  C3 DE 3B
L3F91:
        LD HL,$4FF7                             ; $3F91  21 F7 4F
        LD (HL),E                               ; $3F94  73
        RET                                     ; $3F95  C9
L3F96:
        BIT $02,D                               ; $3F96  CB 52
        JR NZ,L3FA2                             ; $3F98  20 08
        BIT $01,D                               ; $3F9A  CB 4A
        JR NZ,L3F85                             ; $3F9C  20 E7
L3F9E:
        ADD A,$20                               ; $3F9E  C6 20
        JR L3F85                                ; $3FA0  18 E3
L3FA2:
        BIT $01,D                               ; $3FA2  CB 4A
        JR Z,L3F85                              ; $3FA4  28 DF
        JR L3F9E                                ; $3FA6  18 F6
L3FA8:
        INC A                                   ; $3FA8  3C
        JR Z,L3FB0                              ; $3FA9  28 05
        DEC E                                   ; $3FAB  1D
L3FAC:
        JP L3F91                                ; $3FAC  C3 91 3F
        NOP                                     ; $3FAF  00
L3FB0:
        BIT $03,D                               ; $3FB0  CB 5A
        JR Z,L3FAC                              ; $3FB2  28 F8
        JR L3F6B                                ; $3FB4  18 B5
L3FB6:
        SUB $60                                 ; $3FB6  D6 60
        LD HL,$3FC4                             ; $3FB8  21 C4 3F
        ADD A,L                                 ; $3FBB  85
        LD L,A                                  ; $3FBC  6F
        LD A,(HL)                               ; $3FBD  7E
        JR KEYBOARD_INSERT_CHARACTER            ; $3FBE  18 CB
; Raw-control mode bypasses CONTROL_KEY_TOKEN_TABLE and inserts A unchanged.
RAWCTRL:
        POP HL                                  ; $3FC0  E1
        JP ADDKEYB                              ; $3FC1  C3 F4 3B
KEYBOARD_CONTROL_CODE_TABLE:
        DB      $20,$09,$0A,$0E,$0F,$0D,$1B,$1F                                 ; $3FC4   

KEYBOARD_GET_CHARACTER:
        LD HL,BRBMODE                           ; $3FCC  21 EF 6C
        SET BRBMODE_FULL_KEYBOARD_BIT,(HL)      ; $3FCF  CB FE
        PUSH HL                                 ; $3FD1  E5
        CALL L373F                              ; $3FD2  CD 3F 37
        POP HL                                  ; $3FD5  E1
        RES BRBMODE_FULL_KEYBOARD_BIT,(HL)      ; $3FD6  CB BE
        RET                                     ; $3FD8  C9
L3FD9:
        LD A,$3F                                ; $3FD9  3E 3F
        OUT (BLUERAM_PORT_A_DIRECTION),A        ; $3FDB  D3 A2
        LD A,$36                                ; $3FDD  3E 36
        OUT (BLUERAM_PORT_A_DATA),A             ; $3FDF  D3 A0
        IN A,(BLUERAM_PORT_A_BIT6)              ; $3FE1  DB 86
        LD B,A                                  ; $3FE3  47
        LD A,$38                                ; $3FE4  3E 38
        OUT (BLUERAM_PORT_A_DATA),A             ; $3FE6  D3 A0
        IN A,(BLUERAM_PORT_A_BIT6)              ; $3FE8  DB 86
        XOR B                                   ; $3FEA  A8
        OUT (BLUERAM_PORT_A_DIRECTION),A        ; $3FEB  D3 A2
        LD HL,BRBMODE                           ; $3FED  21 EF 6C
        OR (HL)                                 ; $3FF0  B6
        PUSH HL                                 ; $3FF1  E5
        CALL M,FKBSCAN                          ; $3FF2  FC 0F 3F
        POP HL                                  ; $3FF5  E1
        BIT BRBMODE_BACKGROUND_SOUND_BIT,(HL)   ; $3FF6  CB 76
        PUSH HL                                 ; $3FF8  E5
        CALL NZ,$04A0                           ; $3FF9  C4 A0 04
        POP HL                                  ; $3FFC  E1
        RET                                     ; $3FFD  C9
ROM_PADDING:
        DB      $00,$00                                                         ; $3FFE


ROM_END:
        END     CARTRIDGE_ENTRY
