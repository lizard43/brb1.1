; Reverse Source of the file "VIPERsoft BASIC (1981).bin"
; (C)1981 Alternative Engineering as an AutoRUN carttidge.
;
; Based on Hot Rod Bally BASIC by J. Fenton,
; based on Bally BASIC (C)JULY 1978 BALLY MFG
; BASED ON PALO ALTO TINY BASIC BY LICHEN WANG
;
; CPU Type: Z80 - Bally/Astrocade Home Computer Unit
;
; Created with dZ80 2.0 - first 5 columns shifted up
; using script "BALLYHVG.LUA" (by Richard C. Degler)
;
; Re-assembles correctly with: zmac -i -m VIPERS-1.ASM
;
; Dis-assembled and commented by: Richard C. Degler
; started on Tuesday, 13 of October 2009 at 01:10 AM
;
; Some routine names from a spreadsheet by Ken Lill.
; Additional comments from other sources mixed in,
; mostly from Jay Fenton's listing for "astrobas.asm"
;

; note: 24 (Large font) characters for 8 lines of text
; or 40 (Small 3x5 font) characters for 16 lines of text
; in FOUR selectable Colors for Character AND its Frame.
;
; Starts as Cartridge at $2000, but moves 8K block to $6000.
; Requires 4K EXTENDED Memory start with $8000 - $8FFF, as:
; ScratchPad at $8000 ~ $83FF, and TEXT area at $8400 ~ $8FFF.
; Program and @() area automatically extends up to max. $FFFF
; depending on additional extended memory provided by the user.
;

        NOLIST

        INCLUDE "HVGLIB.H"      ; HOME VIDEO GAME LIBRARY
;
; MACROS
TOKEN   MACRO   TINDX, TGOTO
        DB      TINDX
        DEFF    TGOTO
        ENDM

ITEM    MACRO   STRANG, JUMPTO  ; Quoted Character
        DB      'STRANG'
        DEFF    JUMPTO
        ENDM

DEFF    MACRO   WORDY           ; Jump table entry
        DB      (WORDY >> 8) | $80
        DB      WORDY & $FF
        ENDM

TSTC    MACRO   CAT, DOG
        CALL    L7A3D           ; TSTCH
        DB      'CAT'           ; Char. to check
        DB      (DOG - $)-1     ; Jump bias if no match
        ENDM

TSTCC   MACRO   CAT1, DOG1
        CALL    L7A3D           ; TSTCH
        DB      CAT1            ; Byte to check
        DB      (DOG1 - $)-1    ; Jump bias if no match
        ENDM

;           Defines
HLTPORT EQU     $15             ; KEY1 column with HALT on it
;
CR      EQU     $0D
RUBOUT  EQU     $1F             ; aka BACKSPace
COMMA   EQU     $2C
EDKEY   EQU     $66             ; [as in Astro Basic]
NLLN    EQU     $67
;
;        Equates and Label names

; NORMEM  EQU     $4000   ; start of screen RAM memory [som]

; 8K RAM MEMory for ViperSoft BASIC program - make Read-ONLY to protect it ??
BASMEM  EQU     $6000   ; start of V.S.BASic program MEMory
; !! this is in RAM so it can be changed !!
TXT     EQU     $7B9A   ; (word) start of TeXT area [sot] pointer (preset to $8400)
ENDTXT  EQU     $7B9C   ; (word) start search for END of TXT (defaulted to EXTMEM)

; !!! Normal program area shared with @( ) string !!! default for ViperSoft Basic
EXTMEM  EQU     $8000   ; start of EXTended MEMory [sox] in TXT (was TEXT) area
DFTLMT  EQU     EXTMEM + $0C00 ; DeFault Text area LiMiT [eox] stored in ENDTXT
;
BOTSCR  EQU     EXTMEM  ; (5 bytes) BOTtom of SCRatchpad for CLOCK BCDs and Flag
; ??  EQU     $8005   ; (27 bytes) wasted ??
TAPINS  EQU     $8020   ; (byte) 300 baud TAPe INSert pointer
TAPEXT  EQU     $8021   ; (byte) 300 baud TAPe EXTract pointer
TAPBUF  EQU     $8022   ; (48 bytes) 300 baud TAPe input ring BUFfer
RNDLOW  EQU     $8052   ; (word) RaNDom polynomial shift register LO Word
RNDHIW  EQU     $8054   ; (word) RaNDom polynomial shift register HI Word
KEYBIN  EQU     $8056   ; (byte) KEYboard Buffer INsert pointer or (word) INdex for both
KEYBEX  EQU     $8057   ; (byte) KEYboard Buffer EXtract pointer
KEYBUF  EQU     $8058   ; (40 bytes) KEYboard input ring BUFfer
; OLDKEY  EQU     $8080   ; (byte) Last key from keyboard
HALTFLG EQU     $8081   ; (byte) HALT FLaG. Any non-zero value halts program
TXTUNF  EQU     $8082   ; (word) Current end of program + 4 [eop] pointer
CURSOR  EQU     $8084   ; (byte) 0 = Cursor disabled, else enabled indicator
KEYTMR  EQU     $8085   ; (byte) KEYboard scan TiMeR
MUZTMR  EQU     $8086   ; (byte) MUSic TiMeR (downcounts 60 times per Second)
NEWTMR  EQU     $8087   ; (byte) NEW note TiMeR for next note (Duration in 1/60ths)
MUZMO   EQU     $8088   ; (byte) MUSic Master Oscillator setting (preset to 71)
MUZTON  EQU     $8089   ; (byte) MUSic TONe value
SHARPF  EQU     $808A   ; (byte) music note SHARP/Flat indicator
GRFXPTR EQU     $808B   ; (word) Current GRAPHICS/text window PoinTeR (preset to DEVGRFW)
INCRO   EQU     $808D   ; (word) coordinate INCRements for Vector Draw
MNMX    EQU     $808F   ; (word) MiN/MaX Deltas for Vector Draw
PIXVAL  EQU     $8091   ; (byte) PIXel VALue TO DRAW WITH
GRFCTL  EQU     $8092   ; (byte) GRaFics ConTroL for LINE command
EDFLG   EQU     $8093   ; (byte) Line Iput Buffer EDit FLaG
EDPTR   EQU     $8094   ; (word) Line Iput Buffer EDit PoinTeR
; ??   EQU     $8096           ; through $809B  Variables for the CIRCLE command
NLLNLN  EQU     $809C   ; (word) Auto line number stuff (GO+10) flag
NLLNCT  EQU     $809E   ; (byte) Auto line number digit CounTer
NLLNZS  EQU     $809F   ; (byte) Auto line number Zero Suppress (if 0)
OLDLN   EQU     $80A0   ; (word) OLD (previous) Line Number
ALTFON  EQU     $80A2   ; 7 byte ALTernate FONt descriptor
KEYTRK  EQU     $80A9   ; (byte) KEYboard debounce TRacKer
; fixed VARIABLE locations (two bytes each) zeroed by Z.ero
VARBGN  EQU     $80AA   ; One-letter VARiables BeGiN (A through Z)
; initialized and copied from INIDEV at L66F1 through L671A by DE.fault
DEVVAR  EQU     $80DE   ; Two-letter DEVices VARiables thusly:
DEVCL0  EQU     DEVVAR  ; BC = Background Color (default 253) [last DEVLST entry]
DEVCL1  EQU     $80E0   ; FA = Foreground color A (default 165 GREEN)
DEVCL2  EQU     $80E2   ; FB = Foreground color B (default 91 RED)
DEVCL3  EQU     $80E4   ; FC = Foreground color C (default 8 LIGHT BLUE)
DEVGRFW EQU     $80E6   ; GRaphics Window block location, saved in GRFXPTR
; DEVGRXR EQU     DEVGRFW ; XR = GRaphics window X Right
; DEVGRXL EQU     $80E8   ; XL = GRaphics window X Left
; DEVGRYT EQU     $80EA   ; YT = GRaphics window Y Top
; DEVGRYB EQU     $80EC   ; YB = GRaphics window Y Bottom
DEVTEM  EQU     $80EE   ; (byte only, see BRBMODE) NT = TEMpo Note Timer (default 2)
BRBMODE EQU  DEVTEM + 1 ; $80EF   ; (byte, new for BRB) control MODE Flags
VDMX    EQU     $80F0   ; CX = VDM X coordinate (default -77)
VDMY    EQU     $80F2   ; CY = VDM Y coordinate (default 40)
DEVCCOL EQU     $80F4   ; CC = Character COLor (default 7 for PLOP FC on BC)
DEVLCHR EQU     $80F6   ; LC = Last CHaRacter entered
DEVCFNT EQU     $80F8   ; CF = Character FoNT (must be valid Character Descriptor Block)
DEVCWIN EQU     $80FA   ; Character WINdow block location
; DEVCHWR EQU     DEVCWIN ; CR = CHaracter Window Right
; DEVCHWL EQU     $80FC   ; CL = CHaracter Window Left
; DEVCHWT EQU     $80FE   ; CT = CHaracter Window Top
; DEVCHWB EQU     $8100   ; CB = CHaracter Window Bottom
DEVNBAS EQU     $8102   ; NB = Number BASe (default 10 for Decimal)
OLDXY   EQU     $8104   ; XY = previoue coordinates from Vector Draw
REMAIN  EQU     $8106   ; RM = REMAINder from last divide [first entry in DEVLST]
; Note: SZ is a calculation of %(!81CE) minus %(!8082) and not a two-letter variable.

BCDN1   EQU     $8108   ; through 8110  Interpreter arguments (first 9)
BCDN2   EQU     $8111   ; through 8119  Interpreter arguments (second 9)
CHMODE  EQU     $811A   ; (byte) 300 baud tape status indicator
                        ; I/O flag 0 = <KBD in, VID out>
                                ; 1 = <TAP in, VID out>
                                ; 2 = <KBD in, TAP out>
                                ; 6 = <KBD in, PRT out>
; note: $811B through $812A are Current FOR/NEXT and GOSUB stack pointers
CURRNT  EQU     $811B   ; (word) CURReNT Line Number
STKGOS  EQU     $811D   ; (word) STacK for GOSub
STKINP  EQU     $811F   ; (word) STacK IteratioN Pointer ??, or
VARNXT  EQU     STKINP  ; (word) "NEXT" VRBL address
LOPVAR  EQU     $8121   ; (word) "FOR" VARiable address
LOPINC  EQU     $8123   ; (word) FOR "STEP" VRBL address
LOPLMT  EQU     $8125   ; (word) FOR "TO" VRBL address
LOPLN   EQU     $8127   ; (word) LOoP Line Number
LOPPT   EQU     $8129   ; (word) LOoP PoinTer

; SPACER  EQU     $812B   ; (byte) •• spacer ••

BUFFER  EQU     $812C   ; (word) line input BUFFER (160 Characters)
BUFEND  EQU     $81CC   ; (word) line input BUFfer END (plus one)

; ??  EQU     BUFEND  ; (2 bytes) not used
ENDRAM  EQU     $81CE   ; (word) TeXT END - 2 [eot] pointer [NEW for ViperSoft]
; ??      EQU     $81D0   ; through $81DD  •• spare ••
; ??      EQU     $81DE   ; (word) ?? PRinTer ringBUFFER INSert pointer ??
; ??      EQU     $81E0   ; (word) ?? PRinTer EXTract pointer ??
; ??      EQU     $81E2   ; (word) ?? ?? preset to $C24F ??
; ??      EQU     $81E3   ; (byte) ?? PRinTer ON/OFF flag ?? or downCOUNTer ??
; ??      EQU     $81E4   ; (Low ?? byte) ?? Last KEYBOARD Character processed
; KSTORE  EQU     $81E5   ; (High ?? byte) bit 7 and 0 ?? Old KEYBOARD Status
; ??      EQU     $81E6   ; (word) ?? PRinT BLOCK SIZE ??
; ??      EQU     $81EC   ; (160 bytes) start of PRinTer BUFFER ?? into $81DE AND $81E0 ??
STKLMT  EQU     $81EC   ; STacK LiMiT at bottom end of Z80 stack (528 bytes available)
STACKP  EQU     $83FF   ; initialized STACK Pointer (top of ScratchPad - 1)
; note: the @(x) array runs up from TXTUNF to DFTLMT and limit check is performed

; note: locations $8400 through $9FFF are BASIC program area for 16K BLUE RAM
; and $8400 through $DFFF are BASIC program area for 32K BLUE RAM (or equivalant)
;

        LIST

        ORG     BASMEM  ; starts as 8192, but moves itself to 24576

; ********************* Start of Z80 Source Code
; *** COLDSTRT: note: in use, this is at FIRSTC until Mover moves entire
; 8K block to $6000, then changes the target address and restarts at L6000
L2000:  JP      $2195           ; directly to ViperSoft BASIC Mover
; L6000:  JP      L7B97          ; to ViperSoft BASIC start vector

;
; ************ begin ViperSoft BASIC execution starting here
; *** START: Vectored to by ViperSoft COLDSTRT's JumP to L7B97 ***
L6003:  DI                      ; disable interrupts
; *** LDVARTBL: ?? LoaD some VARiables into what TaBLe ??
        XOR     A
        OUT     (INMOD),A       ; &(14) = 0 for NO Interrupts yet
        OUT     ($C0),A         ; &(192) = 0 for ?? Keyboard RESET ??
        OUT     (MAGIC),A       ; &(12) = 0 to clear MAGIC register
        LD      (WASTE),A       ; clear shifter to WASTER
; to Warm Boot and don't clear RAM if not needed
        LD      HL,(DEVCFNT)    ; check if Character Font is valid
        LD      DE,L731C        ; point at SMFNSZTB
        CALL    L7A2A           ; do COMP HL and DE
        JR      Z,L603E                 ; (+$25) if CF = SM.all already
        LD      DE,$80A2        ; point at ALTFON
        CALL    L7A2A           ; do COMP HL and DE again
        JR      Z,L603E                 ; (+$1d) if CF = L.arge already
; re-entry for "NEW" handler to clear and search for End of usable RAM provided
L6021:  DI                      ; else disable interrupts again for NEW
        LD      HL,(ENDTXT)     ; start at $8000 preset
        XOR     A
L6026:  LD      (HL),A          ; clear each byte and ...
        CPI                     ; check for non-NULL read back
        JR      Z,L6026                 ; (-$05) loop until wrong
        OR      H               ; wrapped around to $00xx ?
        JR      NZ,L602F                ; (+$01) no
        LD      L,A             ; set HL to $0000
L602F:  DEC     HL              ; HL - 1 for End of previous RAM slot
        LD      (ENDRAM),HL     ; save as END of availabile RAM at $81CE
;
        LD      HL,(TXT)        ; setup End of Program [eop] marker at [sot]
        INC     HL
        DEC     (HL)            ; write $FF00
        INC     HL
        INC     HL
        INC     HL
        LD      (TXTUNF),HL     ; save TeXT UNF [eop + 4] pointer
; WARMBOOT to here if MEMORY is configured
L603E:  LD      SP,STACKP       ; set Stack Pointer to $83FF in EXtended RAM
; *** COLSET1: ?? NO COLor SET here ??
        SYSTEM  INTPC           ; UPI INTerPret with Context create
        ;
        DO      FILL            ; UPI FILL memory with data (does 4K CLS:)
        DW      NORMEM          ; ... Memory Address = 16384 [som] at $4000
        DW      $1000           ; ... Byte Count = 4096
        DB      $00             ; ... Data = 0 to CLear SYSTEM RAM
        ;
        DO      SETOUT          ; UPI SET some OUTput ports
        DB      $CC             ; ... VERBL*2 = 204 (102 lines)
        DB      $2C             ; ... HORCB/4 = 44 (at pixel 176)
        DB      $08             ; ... INMOD = 8 (screen ints ONLY)
        ;
        DO      EMUSIC          ; UPI End playing MUSIC
        ;
        DO      SETB            ; UPI SET Byte to initialize MUSic Master Oscillator
        DB      OA2             ; ... Data = 71 ($47) for Prnt note osc set
        DW      MUZMO           ; ... Memory Address = 32904 ($8088)
        ;
                ; preset TWO-LETTER Variables to defaults
        DO      MOVE            ; UPI MOVE block transfer
        DW      DEVVAR          ; ... Destination Address = 32990 (first is BC)
        DW      $0026           ; ... Byte Count = 38 [also an LDIR of 42]
        DW      L66F1           ; ... Source Address = 26353 (INIDEV)
        ;
                ; copy L.arge Font Descriptor Block template into RAM
        DO      MOVE            ; UPI MOVE block transfer
        DW      ALTFON          ; ... Destination Address = 32930
        DW      $0005           ; ... Byte Count = 5 (starting at $80A2)
        DW      L60A8           ; ... Source Address = 24744
        ;
        ; Set Default graphics / text window pointer to XY Graphics window
        DO      SETW            ; UPI SET Word
        DW      DEVGRFW         ; ... Data Word = 32998 (var_XR at $80E6)
        DW      GRFXPTR         ; ... Memory Address = 32907 ($808B)
        ;
; preset 4-byte RaNDom polynomial shift register to "JF" + "ZM"
        DO      SETW            ; UPI SET Word as 1st rnd # seed for Jay Fenton,
        DW      $4A46           ; ... Data Word = 19014  'J','F' in ASCII dump
        DW      $8052           ; ... Memory Address = 32850 for RNDLOW  \ and ...
        ;
        DO      SETW            ; UPI SET Word as 2nd rnd # seed for Zsuzsanna Molnar
        DW      $5A4D           ; ... Data Word = 23117 for 'Z','M' in ASCII dump
        DW      $8054           ; ... Memory Address = 32852 for RNDHIW
        ;
        DO      SETB            ; UPI SET Byte to Disable Cursor
        DB      $00             ; ... Data = 0
        DW      $8084           ; ... Memory Address = 32900 for CURSOR
        ;
        DONT    XINTC           ; UPI eXit INTerpreter with Context
        ;
        LD      HL,(FNTSYS+FTPTL) ; copy LARGE FONT PATTERN address at $020B in DOPE vector
        LD      (ALTFON+FTPTL),HL ; into Alt Font Descriptor table at $80A7
;
        LD      BC,$207F        ; set B=32 for ??; C=127 for PRinTer Port ??
        LD      A,$03           ; 3 for ??
        OUT     (C),A
        LD      C,$FF           ; set C=255 for Port ??
        XOR     A               ; 0 for ??
        OUT     (C),A
        CALL    L74BC           ; do CURSORinCHaracterWindow
        LD      A,C             ; 255 for ??
        CALL    L6156           ; do INTRINIT (and reset Tape Buffer)
        LD      DE,L60AD        ; point to " VIPERSOFT BASIC   <cr>" text
        CALL    L7AA7           ; do PRNSTRG (NULL terminated)
        JR      L60A5                   ; (+$10) end of Boot

; ****** RINIT: to ReINITialize ***
L6095:
        CALL    L6156           ; do INTRINIT (and reset Tape Buffer)
L6098:  CALL    L7427           ; do CUROFF to turn CURsor OFF
        XOR     A
; *** UNHALTthenNLthenSTOP: since A is always 0 here ***
L609C:  LD      (HALTFLG),A     ; write to HALT flag. Any non-zero value halts program
; *** NLthenSTOP: Output a CR then Wait for User ***
L609F:  CALL    L7B9E           ; do Null Function vector
        CALL    L72E4           ; do OUTPUT a <CR> !! [NOT L7965 TV=<cr> !!]
L60A5:  JP      L61C0           ; to STOP to continue

; ********* L.arge CHARACTER FONT Descriptor Block template
; System Font compacted Character Size Table, Pattern Address taken from DOPE Vector ***
L60A8:
        DB      $20             ; FonT BASE character = 32 (Space)
        DB      $05             ; FonT X size character = 5 BITs
        DB      $07             ; FonT Y SIZe height in bits = 7
        DB      $06             ; FonT Frame X Size width = 6 [was 8]
        DB      $08             ; FonT Frame Y Size height = 8

; ****** title " VIPERSOFT BASIC   <cr>" text string ***
L60AD:
        DB      $20,'V','I','P','E','R','S','O','F','T'
        DB      $20,'B','A','S','I','C',$20,$20,$20,CR

; ********* TBIINT: do SCREEN INTERRUPT ROUTINE here ***
L60C1:
        PUSH    AF              ; store accumulator and flags
        PUSH    BC              ; store environment
        PUSH    DE
        PUSH    HL
        LD      HL,KEYTMR       ; point at KEYboard Scan TiMeR
        LD      A,(HL)          ; Deal with downcounter
        AND     A               ; already zero ?
        JR      Z,L60CD                 ; (+$01) skip
        DEC     (HL)            ; count KEYTMR down to zero
; *** TBIN0: has music timer counted down? ***
L60CD:  INC     HL              ; point at MUSic TiMeR (lo byte)
        LD      A,(HL)
        AND     A
        JR      Z,L60DA                 ; (+$08) to TBIN1 if already Zero
        DEC     (HL)            ; count MUZTMR down
        JR      NZ,L60F4                ; (+$1f) skip to TBIN3 if Not zero
        XOR     A
        OUT     (TONEA),A       ; write &(17) = 0 for Staccato
        JR      L60F2                   ; (+$18) to TBIN2 to set silence

; *** TBIN1: music timer is at zero - are new parameters ready? ***
L60DA:  INC     HL              ; point at NEW Note TiMeR for next note
        OR      (HL)
        JR      Z,L60F4                 ; (+$16) skip to TBIN3 if NEWTMR = Zero
        DEC     HL              ; back down to MUZTMR
        LD      (HL),A          ; set MUZTMR = NEWTMR
        INC     HL              ; back up to NEW Note TiMeR
        LD      (HL),$00        ; set NEWTMR = 0
        INC     HL              ; point at MUSic Master Oscillator setting
        LD      A,(HL)          ; read current MUZMO setting
        OUT     (TONMO),A       ; write to &(16) for TONe Master Oscillator
        LD      (HL),$47        ; 71 for default Octave A2
        INC     HL              ; point at MUSic TONe value setting
        LD      A,(HL)          ; read current MUZTON
        OUT     (TONEA),A       ; write &(17) = Note value
        AND     A               ; is there a note ?
        JR      Z,L60F4                 ; (+$04) no, TBIN3 to leave VOLume off
        LD      A,$0F           ; yes, play at full blast
; *** TBIN2: set VOLume of Tone A (and VOL B to 0) ***
L60F2:  OUT     (VOLAB),A       ; write &(22) = 0 or 15
; *** TBIN3: set color registers to values in parameter vars %1 through %4 ***
L60F4:  LD      A,(DEVCL0)
        OUT     (COL0L),A       ; write &(4) = Background Color
        LD      A,(DEVCL1)
        OUT     (COL1L),A       ; write &(5) = Forground color A
        LD      A,(DEVCL2)
        OUT     (COL2L),A       ; write &(6) = Forground color B
        LD      A,(DEVCL3)
        OUT     (COL3L),A       ; write &(7) = Forground color C
        CALL    L7BA1           ; do Clock, ViperSoft PRINTER then KEYBOARD scan
        POP     HL              ; restore environment
        POP     DE
        POP     BC
        JR      L6146                   ; (+$36) to LPIEX to POP AF, EI, and RETurn

; ****** LPINT: Light Pen (really 300 baud Cassette Tape read) INTERRUPT ROUTINE ***
L6110:
        PUSH    AF
        EXX                     ; get SACRED registers
        IN      A,(SW2)         ; Collect at least 4 1s to start
        RRA                     ; Then wait on a 0 (Start bit)
        LD      A,C             ; Collect 8 bits, then wait for
        RRA                     ;  another start bit.
        LD      C,A             ; Move old data to hi C
        LD      A,B
        AND     A
        JP      M,L6127         ; to LPI1 if collecting 4 1s
        JR      NZ,L6130                ; (+$11) to LPT2 if collecting data
        BIT     7,C             ; Else waiting on start bit
        JR      NZ,L6142                ; (+$1f) to FINISHIT unless start bit found
        LD      B,$08           ; Now collect 8 data bits
        JR      L6142                   ; (+$1b) to FINISHIT

; *** LPI1: on Collecting Ones ***
L6127:  INC     B               ; Increment 1 collector
        BIT     7,C
        JR      NZ,L6142                ; (+$16) to FINISHIT if a 1
        LD      B,$FC           ; Else reset collector
        JR      L6142                   ; (+$12) to FINISHIT

; *** LPI2: on Collecting Data ***
L6130:  DJNZ    L6142                   ; (+$10) FINISHIT unless 8 bits collected
        LD      HL,(TAPINS)     ; read TAPe INSert pointer
        LD      A,L
        CALL    L6149           ; do RAMPIT to adjust TAPe BUFfer
        CP      H
        JR      Z,L6142                 ; (+$06) FINISHIT if buffer is jammed; forget it!
        LD      (TAPINS),A      ; write to TAPe INSert pointer
        LD      H,TAPBUF >> 8   ; point back to $8000+TAPINS
        LD      (HL),C
; *** FINISHIT: to FINISH LPI and save SACRED registers ***
L6142:  EXX
        CALL    L7BA4           ; do Null Function vector
; *** LPIEX: exit INTERRUPT ROUTINE(s) here ***
L6146:  POP     AF
        EI
        RET

; ****** RAMPIT: Ramp pointer and reset to start of TAPe BUFfer if past end ***
L6149:
        INC     A
        CP      RNDLOW & $FF
        RET     NZ              ; if not to TAPBUF + 48 (or $30) yet
        LD      A,TAPBUF & $FF
        RET

; ****** COLONRET: to turn OFF 300 baud TAPE input (STOP reading data from Tape)
; *** Handle ":R." (Not just ":RE.") or <':' and RETURN_token> (no token) Command routine ***
L6150:
        CALL    L6156           ; do INTRINIT (and reset Tape Buffer)
        JP      L6460           ; to GETCHAR to Get Next Command

; ****** INTRINIT: reset Tape Buffer and INTerRupt INITialization routine ***
; loop here until ??
L6156:
        IN      A,(SW2)         ; read SWitch bank 2 for player 3 hand control
        AND     1 << CHDOWN     ; mask with $02 for DOWN (300 baud tape input ??)
        JR      NZ,L6156                ; (-$06) loop while DOWN is active
        LD      (CHMODE),A      ; clear 300 Baud tape indicator for <KBD in, VID out>
        LD      (DEVTEM),A      ; 0 to clear NT with
; *** INIT1: [not used]
        DI                      ; disable interrupts
        IM      2               ; setup Z-80 Interrupt Mode for BALLY standard
        LD      A,$61
        LD      I,A             ; I register and &(13) for INTERRUPT routine ...
        LD      A,$08
        OUT     (INMOD),A       ; &(14) = 8 for (screen ints ONLY) again
        LD      A,$C8
        OUT     (INLIN),A       ; &(15)= INterrupt LINe set to 200 (for 2*100)
        LD      A,$92
        OUT     (INFBK),A       ; ... with I, set INterrupt FeedBacK for L6192
        EI                      ; enable interrupts
        RET

; ****** RUNA: to Prepare for 300 baud ONLY Tape input [and turn off cursor ??] subroutine
; CINP300, CLST300, and COLONRUN call this subroutine to setup CHMODE for <TAP in, VID out> ***
L6177:  DI                      ; disable interrupts
        LD      HL,$2222        ; (TAPBUF & $FF) + ((TAPBUF & $FF) << 8)
        LD      (TAPINS),HL     ; sets both pointers to Start of Tape buffer
        EXX
        XOR     A
        LD      (DEVTEM),A      ; NT = 0 for No notes
        INC     A
        LD      (CHMODE),A      ; write a 1 to 300 baud tape status indicator for TAP in
        LD      B,$FC           ; preset B-Prime for Ones collector
        EXX
        LD      A,$18           ; for Screen AND un-masked LightPen Interrupts
        OUT     (INMOD),A
        EI                      ; enable interrupts
        RET

;
; ****** VECTOR to Light Pen INTerrupt [at I register with (INFBK & 11110000B)] routine address
; *** TAPEINT: from 300-baud TAPE interface INTerrupt ***
; L6190:
        DW      L6110

; ****** VECTOR to TinyBasicInterpreter INTerrupt [at I register with INFBK] routine address
; *** VERTINTR: from VERTical screen INTeRrupt at scanline $C8 ***
L6192:
        DW      L60C1

; L6193: not used ??
        DB      $08

;
; ************ begin ViperSoft BASIC Mover here ***
; L2195: *** START: Jumped to by COLDSTRT's JumP to $2195 [see note]
        LD      SP,$4FFF
        SYSSUK  MOVE            ; UPI MOVE block transfer
        DW      BASMEM          ; ... Destination Address = 24576
        DW      $2000           ; ... Byte Count = 8192
        DW      FIRSTC          ; ... Source Address = 8192
        ;
        DEC     DE              ; 6 bytes of garbage code ??
        SUB     L
        LD      H,C
        DEC     HL
        NOP
        NOP
        LD      HL,L7B97        ; change AutoStart to ViperSoft BASIC start vector
        LD      ($6001),HL
        JP      $6000           ; now moved to BASMEM RAM, restart Cartridge

; L21AF: as touched by ...
        DB      'L','E','R','0','Y',$20,'F','L','A','M','M',$00
; end of ViperSoft BASIC mover

; L61BB: ?? in RAM !!
        LD      B,$18
        ADD     HL,DE
        ADC     A,B
        NOP

; ****** STOP: to END program execution (entry to continue multiple jumps)
; *** Handle "ST." or "STOP" (no token) Command routine ***
L61C0:
        CALL    L7BA7           ; do Null Function vector
; ****** RSTART: to ReSTART ***
L61C3:
        LD      SP,STACKP       ; set Stack Pointer to $83FF in EXtended RAM again
        LD      HL,L61CC + 1    ; point at bogus Return Address XXST1 + 1 ??
        LD      (CURRNT),HL     ; write to CURReNT Line address
; *** XXST1: ?? for fake L61CD: NOP NOP ??
L61CC:  LD      HL,$0000        ; load with NULL pointer
        LD      (LOPVAR),HL     ; write to FOR/NEXT LOoP VARiable
        LD      (STKGOS),HL     ; and GOSUB stack to initialize them
; *** XXST2: to Get NEXT LINE ***
L61D5:  LD      A,'>'           ; 62 ($3E) ascii 'Greater Than' for Prompt
        CALL    L6288           ; do NEXTLINE to GET a LiNe
        PUSH    DE
        LD      DE,BUFFER       ; point at 160 character line BUFFER
        LD      A,(DE)
        CP      '>'             ; is it 62 ($3E) ascii 'Greater Than' for Prompt?
        JR      NZ,L61E4                ; (+$01) skip to XXST3 if not '>'
        INC     DE              ; ignore inital Prompt char
; *** XXST3: with DE = first valid CHARacter in BUFFER ***
L61E4:  CALL    L7A50           ; do TSTNUM to get possible line number
        CALL    L7A36           ; do SKIPSPC for next non-blank from (DE)
        LD      A,H             ; does Line start with a Line Number ?
        OR      L
        POP     BC              ; BC = end of line
        JP      Z,L7BB3         ; to Vector to FDCMDTKN for DIRECT Mode if no line #
; *** XXST4: for PROGRAM Mode with line #'s ***
L61F0:  LD      (OLDLN),HL      ; save Old (previous) Line Number
; Put BINARY Line Number in front of first significant character of line in input buffer
        DEC     DE
        LD      A,H
        LD      (DE),A
        DEC     DE
        LD      A,L
        LD      (DE),A
        PUSH    BC              ; store Line begin address
        PUSH    DE              ; store Line end address
        LD      A,C
        SUB     E
        PUSH    AF              ; store # bytes in line
        CALL    L623C           ; do FNDLN to find this line in SAVE area
        PUSH    DE              ; store address
        JR      NZ,L6214                ; (+$10) skip to XXST5 if not found
        PUSH    DE              ; Found, delete it then find next line
        CALL    L6259           ; do FNDNXT (DE + 2 then LooK for next CR)
        POP     BC              ; restore Start address of line to delete
        LD      HL,(TXTUNF)     ; read TeXT UNF [eop + 2] pointer
        CALL    L633D           ; do MVUP to MoVe a block UP to delete
        LD      H,B             ; save new Text End address
        LD      L,C
        CALL    L6378           ; do ?? [was just LD HL,(TXTUNF) ??]
; *** XXST5: with Old Line deleted (if it existed) ***
L6214:  POP     BC              ; restore address of where to insert
        LD      HL,(TXTUNF)     ; read TeXT UNF [eop + 2] pointer again
        POP     AF              ; restore Length of new line
        PUSH    HL              ; Save text last adrs.
        CP      $03             ; Length = 3, DELETE only
        JR      Z,L61C3                 ; (-$5b) to RSTART if just LN and CR
; *** XXST6: to do Insert of New Line ***
L621E:  ADD     A,L             ; Compute new text end
        LD      E,A             ;   to DE
        LD      A,$00
        ADC     A,H
        LD      D,A
        LD      HL,(ENDRAM)     ; read Last possible address [eor] at $81CE
        EX      DE,HL
        CALL    L7A2A           ; do COMP HL and DE
        JP      NC,L7B89        ; to StoreDEthenSAY_SORRY if no room
        CALL    L6354           ; do ERASEFND to Save new End of TeXT area
        POP     DE
        CALL    L6347           ; do MVDN to MoVe a block DowN
        POP     DE              ; restore New line start
        POP     HL              ; restore          end
        CALL    L633D           ; do MVUP to MoVe UP line to SAVE
        JR      L61D5                   ; (-$67) to XXST2 to Get next line

; ****** FNDLN: FiND a Line Number in TeXT area, moves DE to the Line Number and Flags NC and Z;
; if NOT found moves to Next higher Line and Flags NC and NZ; if No higher Line flags C and NZ ***
L623C:
        CALL    L7BB0           ; do Null Function vector
        LD      A,H
        OR      A               ; Check sign of HL
        JP      M,L7B90         ; to StoreDEthenASK_HOW? if HL is Negative
        LD      DE,(TXT)        ; read [sot] in $7B9A to init Text pointer
; *** BCKHERE: come BaCK HERE [was FNDLP:] to FiND Line looP ***
L6248:  INC     DE              ; is it EDT mark?
        LD      A,(DE)
        LD      C,A
        DEC     DE
        ADD     A,A
        RET     C               ; conditional return C,NZ if passed End
        LD      A,(DE)          ; we did not, get byte 1
        SUB     L               ; is this the line?
        LD      B,A             ; compare low order
        INC     DE              ; get byte 2
        LD      A,C             ; compare high order
        SBC     A,H
        JR      C,L625A                 ; (+$04) to LK4CR if not there yet
        DEC     DE              ; else we either found it,
        OR      B               ; or it is not there
        RET                     ; NC, Z: found, NC, NZ: not found

; *** FNDNXT: INCrement DE Twice and LooK FOR Carriage Return entry point ***
L6259:  INC     DE              ; FiND NeXT line
; ****** LK4CR: INCrement DE and LooK FOR Carriage Return routine ***
L625A:
        INC     DE              ; Just passed byte
; *** FNDSKP: faster FiND SKiP to LooK FOR Carriage Return entry point ***
L625B:  LD      A,(DE)
        CP      CR             ; Hit a 13 ($0D) Carriage Return yet?
        JR      NZ,L625A                ; (-$06) loop to LK4CR if no sir eee
        INC     DE              ; we found it, next address
        JR      L6248                   ; (-$1b) to BCKHERE to reenter Find Loop

; ****** GLED: Graphic Line EDitor (recall a character into A) routine ***
L6263:
        LD      A,(EDFLG)       ; read Line Buffer EDit FLaG
        AND     A               ; if zero
        JR      Z,L627D                 ; (+$14) to GLEDA if EDit FLaG is Zero
        LD      DE,BUFFER       ; point at 160 character line BUFFER
        CALL    L7A50           ; do TSTNUM to TeST for NUMber
        CALL    L623C           ; do FNDLN to FiND HL Line Number
        LD      A,'?'           ; 63 ($3F) ascii 'Question Mark'
        RET     NZ              ; conditional return if Line Not found
        INC     DE
        CALL    L6282           ; do GLEDB for Bump EDit PoinTeR
        XOR     A
        LD      (EDFLG),A       ; clear Line Buffer EDit FLaG
; *** GLEDA: to Read Line Buffer EDit PoinTeR ***
L627D:  LD      DE,(EDPTR)      ; read Line Buffer EDit PoinTeR
        LD      A,(DE)
; *** GLEDB: to Bump (and Set) Line Buffer EDit PoinTeR ***
L6282:  INC     DE
        LD      (EDPTR),DE      ; save Line Buffer EDit PoinTeR
        RET

; ****** NEXTLINE: (with A = Prompt) output A and GET a LiNe into Buffer routine ***
L6288:
        LD      DE,BUFFER       ; point at 160 character line BUFFER
        LD      (EDFLG),A       ; write SPACE or '>' to Line Buffer EDit FLaG
; *** GL1: to Prompt or Echo, loop here for each CHARacter ***
L628E:  CALL    L7BC8           ; do Vector to OUTPUT a character
; *** GL6: main Get a Line routine ***
L6291:  PUSH    BC              ; store environment
        PUSH    HL
        PUSH    DE
; *** GL6A: loop to return char from each line # digit ***
L6294:  LD      HL,NLLNCT       ; point to Auto line number digit CounTer
        LD      A,(HL)          ; sense flag
        AND     A
        JR      Z,L62D3                 ; (+$38) to GL6C if No more digits
        DEC     (HL)            ; count down for digit (5 to 1)
        CP      $05             ; first time thru?
        JR      NZ,L62AC                ; (+$0c) to GL6B if Not
        LD      HL,(OLDLN)      ; get OLD (previous) Line Number and Bump it
        LD      DE,$000A
        ADD     HL,DE           ; Add 10 to current line #
        RES     7,H             ; NO neg #'s
        LD      (NLLNLN),HL     ; write to Working RAM cell ??
; *** GL6B: Get TBLDIV + (A * 2) to DE to Compute Division Subtractor ***
L62AC:  SYSSUK  INDEXW          ; UPI INDEX Word by A (1 to 5)
        DW      L6398 - 2       ; ... Base Address = 9110 (TBLDIV - 2)
        ;
        LD      HL,(NLLNLN)     ; read Auto line number stuff
        LD      B,$00
; *** GL6E: to loop for integer Divide HL by DE (quotient in B) ***
L62B5:  AND     A               ; Clear Carry
        SBC     HL,DE
        JP      M,L62BE         ; to GL6F if result has gone NEGATIVE
        INC     B
        JR      L62B5                   ; (-$09) loop to GL6E

; *** GL6F: when Divide has UnderFLOWed ***
L62BE:  ADD     HL,DE           ; back to last Positive result
        LD      (NLLNLN),HL     ; write it to Auto line number stuff
        LD      HL,NLLNZS       ; point at NLLN ?? Zero Suppress flag
        LD      A,B             ; test quotient
        AND     A
        JR      NZ,L62CE                ; (+$05) skip to GL6G if non-zero
        LD      A,(HL)          ; quotient was zero (DE was greater than HL)
        AND     A               ; sense Zero Suppress flag set?
        JR      Z,L6294                 ; (-$39) to GL6A if Yes, jump back
        XOR     A               ;
; *** GL6G: to Display one more LN digit ***
L62CE:  ADD     A,'0'           ; 48 ($30) make into ASCII number
        LD      (HL),A          ; set Zero non-Suppress flag
        JR      L62E4                   ; (+$11) to GL6D to prepare to ECHO

; *** GL6C: "Nothin Fancy" to Get NORMAL CHARACTER from keyboard ***
L62D3:  CALL    L7418           ; do CURSE to Draw CURSor ON
        CALL    L7BCB           ; do Vector to CHKIO to read char
        CALL    L7427           ; do CUROFF to turn CURsor OFF
        POP     DE
        LD      (DE),A          ; stuff CHAR as delimiter
        PUSH    DE
        CP      EDKEY           ; is CHAR a 102 ($66) ascii 'PAUSE'?
        CALL    Z,L6263         ; do GLED if 'PAUSE' or <CTRL-E> pressed
; *** GL6D: to prepare to loop ***
L62E4:  POP     DE              ; restore environment
        POP     HL
        POP     BC
        LD      (DE),A          ; write CHARacter into position
        CP      RUBOUT          ; is CHAR 31 ($1F) ascii 'ERASE'?
        JR      NZ,L6321                ; (+$35) to GL4 if Not 'BackSpace'
        LD      A,E
        PUSH    HL
        LD      HL,BUFFER       ; point at 160 character line BUFFER
        CP      L               ; compare against BUFFER & $FF
        POP     HL
        JR      Z,L6291                 ; (-$64) to GL6 if at Beginning
        DEC     DE              ; else Erase it
        LD      A,(DE)
        CP      $68             ; is greater than or equal ascii 'LIST_token'?
        JR      NC,L6302                ; (+$07) to TOKIN if TOKEN to rub out
        CALL    L7BCE           ; do Vector to PNOTE
        LD      A,RUBOUT        ; set to Echo a 31 ($1F) ascii 'ERASE'
        JR      L628E                   ; (-$74) to GL1 to loop

; *** TOKIN: to erase entire TOKen IN DE [was GL7:] subroutine ***
L6302:  PUSH    DE
        CALL    L730E           ; do CONVTOK to Text String
; *** TOKR: TOKen delete Repeat loop ***
L6306:  LD      A,(HL)
        PUSH    HL
        AND     $7F             ; strip bit 7
        CALL    L7BCE           ; do Vector to PNOTE
        LD      A,RUBOUT        ; set to 31 ($1F) ascii 'ERASE'
        CALL    L732C           ; do VDM to output a 'BackSpace'
        POP     HL
        LD      A,(HL)
        INC     HL
        RLCA                    ; is it Final CHARacter flagged + $80 ?
        JR      NC,L6306                ; (-$12) to TOKER if Bit 7 set
        LD      A,RUBOUT        ; set to 31 ($1F) ascii 'ERASE' again
        CALL    L7BC8           ; do Vector to OUTPUT a 'BackSpace'
        POP     DE
; *** JPTOGL6: to JumP to GL6 ***
L631E:  JP      L6291           ; to GL6 to continue Get a Line

; *** GL4: to ENTER New CHARacter or End Of Line ***
L6321:  CP      CR              ; 13 ($0D) ascii 'Carriage Return'
        JP      Z,L6334         ; to GL5 if it was one
        LD      A,E
        PUSH    HL
        LD      HL,BUFEND       ; point at BUFfer END (plus one)
        CP      L               ; compare position against BUFEND & $FF
        POP     HL
        JR      Z,L631E                 ; (-$11) to JPTOGL6 if passed End of BUFFER
        LD      A,(DE)          ; read CHARacter to ECHO
        INC     DE
        JP      L628E           ; to GL1 to continue

; *** GL5: to Terminate Line and FINISH ***
L6334:  INC     DE
        INC     DE
        LD      A,$FF
        LD      (DE),A
        DEC     DE
        JP      L72E4           ; to OUTPUTCR [NOT L7965 TV=<cr> !!] and RETurn

; ****** MVUP: to MoVe a block UP starting at DE to start at BC until DE = HL routine ***
L633D:
        CALL    L7A2A           ; do COMP HL and DE
        RET     Z               ; conditional return if the same
        LD      A,(DE)          ; get one byte
        LD      (BC),A
        INC     DE              ; increase both pointers
        INC     BC
        JR      L633D                   ; (-$0a) to MVUP until done

; ****** MVDN:  to MoVe a block DowN starting at DE to start at HL until DE = BC routine ***
L6347:
        LD      A,B
        SUB     D               ; test if DE = BC
        JR      NZ,L634E                ; (+$03) to MD1 to Move if not done
        LD      A,C             ; maybe, other byte
        SUB     E
        RET     Z               ; conditional return if done
; *** MD1: to Move a byte Down ***
L634E:  DEC     DE              ; but first decrease both pointers
        DEC     HL
        LD      A,(DE)          ; and then do it
        LD      (HL),A
        JR      L6347                   ; (-$0d) to MVDN to Loop back

; ****** ERASEFND: to Save new text end [replaces a LD (TXTUNF),HL ??] routine ***
L6354:
        PUSH    BC
        PUSH    DE
        PUSH    HL
        EX      DE,HL
        LD      HL,(ENDRAM)     ; read current END of RAM [eor] at $81CE
        AND     A               ; clear Carry
        SBC     HL,DE           ; find Difference
        LD      C,L
        LD      B,H
        LD      HL,(TXTUNF)     ; read TeXT UNF [eop + 2] pointer
        AND     A
        SBC     HL,DE
        LD      DE,(ENDRAM)     ; read current [eor] at $81CE again
        ADD     HL,DE
        LD      A,B
        OR      C
        JR      Z,L6371                 ; (+$02) skip to ?? if Byte Count was Zero
        LDDR                    ; Move all back because ERASE was found
L6371:  POP     HL
        LD      (TXTUNF),HL     ; save new TeXT UNF [eop + 2] pointer
        POP     DE
        POP     BC
        RET

; ??: [replaces one LD HL,(TXTUNF) ??]
L6378:  PUSH    BC
        PUSH    DE
        PUSH    HL
        EX      DE,HL
        LD      BC,(TXTUNF)     ; read TeXT UNF [eop + 2] pointer
        LD      HL,(ENDRAM)     ; read current END of RAM [eor] at $81CE
        AND     A
        SBC     HL,BC
        LD      C,L
        LD      B,H
        LD      HL,(TXTUNF)     ; read TeXT UNF [eop + 2] pointer again
        LD      A,B
        OR      C
        JR      Z,L6391                 ; (+$02) skip to ?? if BC was Zero
        LDIR                    ; Insert SPACE
L6391:  POP     HL
        LD      (TXTUNF),HL     ; save TeXT UNF [eop + 2] pointer
        POP     DE
        POP     BC
        RET

; ********* TBLDIV: 10x & Char Index TABLEs ***
L6398:
        DW      $0001           ;     1
        DW      $000A           ;    10
        DW      $0064           ;   100
        DW      $03E8           ;  1000
        DW      $2710           ; 10000

; ****** TOKJT: TOKEN shown in decimal (and HEX) Command Jump Table
; *** to Handle Command routines in ASCII order from $68 through $7F ***
L63A2:
        DW      L69DA           ; 104 ($68) on LIST_token
        DW      L7146           ; 105 ($69) on CLEAR_token
        DW      L643A           ; 106 ($6A) on RUN_token
        DW      L6B22           ; 107 ($6B) on NEXT_token
        DW      L715D           ; 108 ($6C) on LINE_token
        DW      L6B8B           ; 109 ($6D) on IF_token
        DW      L69CC           ; 110 ($6E) on GOTO_token
        DW      L6A71           ; 111 ($6F) on GOSUB_token
        DW      L6A93           ; 112 ($70) on RETURN_token
        DW      L6FB3           ; 113 ($71) on BOX_token
        DW      L6AAB           ; 114 ($72) on FOR_token
        DW      L6BA6           ; 115 ($73) on INPUT_token
        DW      L6A1C           ; 116 ($74) on PRINT_token
        DW      L7B53           ; 117 ($75) on STEP_token, to StoreDEthenASK_WHAT?
        DW      L7B53           ; 118 ($76) on RND_token, to StoreDEthenASK_WHAT?
        DW      L7B53           ; 119 ($77) on TO_token, to StoreDEthenASK_WHAT?
        DW      L67AC           ; 120 ($78) on DATA_token [NOT L7EDB DATAVECT: !!]
        DW      L6D05           ; 121 ($79) on CIRCLE_token
        DW      L6C92           ; 122 ($7A) on POINT_token
        DW      L6745           ; 123 ($7B) on DEFAULT_token
        DW      L6F2F           ; 124 ($7C) on SHOW_token
        DW      L6E89           ; 125 ($7D) on SNAP_token
        DW      L6755           ; 126 ($7E) on ZERO_token
        DW      L6E16           ; 127 ($7F) on SCROLL_token

; ****** FDCMDTKN: FinD ComMand ToKeN [was EXEC0: Direct Execute] routine ***
L63D2:
        CALL    L7A36           ; do SKIPSPC to Read next Character
        PUSH    DE              ; store pointer
        CP      $68             ; is she a token?
        JR      C,L63ED                 ; (+$13) to NOTOKN if less than LIST_token
        CP      $80
        JR      NC,L63ED                ; (+$0f) to NOTOKN if greater than SCROLL_token
; Handle CMD token 104 to 127, lookup in table and jump to it
        RLCA                    ; token times TWO for words
        LD      E,A
        LD      D,$00
        LD      HL,L63A2 - $D0  ; point at $22D2 for TOKJT table - (104 x 2) offset
        ADD     HL,DE
        LD      E,(HL)          ; get JUMP to handler address
        INC     HL
        LD      D,(HL)
        EX      DE,HL
        POP     DE
        INC     DE              ; skip past token
        JP      (HL)            ; to proper Command Handler

; *** NOTOKN: if NOT a TOKeN, Handle an EQUALS [was EXEC0A: a Variable perhaps?] subroutine ***
L63ED:  CALL    L685A           ; do CHKSTRNG to test for Variable
        JR      C,L63FE                 ; (+$0c) to CHK4CMD if not a Variable
        TSTC    '=',L63FE       ; macroMATCHorSKIP (+$07) to CHK4CMD if Not LET
        POP     BC              ; throw out old pointer
        CALL    L6844           ; do SETV1 assignment
        JP      L6460           ; to GETCHAR to Get Next Command

; ****** CHK4CMD: to CHecK For ComManD (was EXEC0B: ) in Jump Table routine
; look for command or $FF (for End of Table) and jump to address following it ***
L63FE:
        POP     DE
        LD      HL,L6477        ; point at CoMmaND jump TaBLe
; *** EXEC: entry point for additional tables to check in ***
L6402:  CALL    L7A36           ; do SKIPSPC to Read next Character
; *** EX1: for each Command string to test against ***
L6405:  PUSH    DE              ; store Text pointer
; *** EX2: loop for each letter in string ***
L6406:  LD      A,(DE)
        CP      '.'             ; found a 46 ($2E) ascii 'PERIOD'?
        JR      Z,L6432                 ; (+$27) to TOKENEND if Abbreviated
        BIT     7,(HL)          ; look for last character in COMMAND
        JR      NZ,L6425                ; (+$16) to EX5 if found
        CP      (HL)            ; is letter a match
        JR      NZ,L6416                ; (+$04) to EX3 if mis-match
        INC     HL              ; set up to check Next letter
        INC     DE
        JR      L6406                   ; (-$10) loop to EX2

; *** EX3: to find Last letter in Wrong string ***
L6416:  INC     HL
        BIT     7,(HL)          ; check for last char in COMND
        JR      Z,L6416                 ; (-$05) loop to EX3 until found
; *** EX4: if Last letter failed match ***
L641B:  INC     HL              ; skip over Last letter
        INC     HL              ; skip over vector addr
        INC     HL
        LD      A,(HL)          ; look for $FF End of Table flag
        POP     DE              ; back to start of Command in Text
        INC     A
        JR      Z,L642C                 ; (+$09) to EX7 if Flag found
        JR      L6405                   ; (-$20) to EX1 for Next Command to check

; *** EX5: when Last letter of Command string needs to be checked ***
L6425:  INC     DE              ; set Bit 7 before compare
        OR      $80
        CP      (HL)
        JR      NZ,L641B                ; (-$10) to EX4 if not a match
; *** EX6: Found the matching string ***
L642B:  POP     AF              ; throw out old Text pointer
; *** EX7: (or keep old DE if NOT Found) read Command HANDLER Address ***
L642C:  INC     HL
        LD      A,(HL)          ; load HL with the Jump address from table
        INC     HL
        LD      H,(HL)
        LD      L,A
        JP      (HL)            ; execute command Handler

; ****** TOKENEND: to look for TOKEN END if abbreviated ***
L6432:
        INC     DE              ; assume '.' was a match with anything
; *** TOKENLP: loop to look for flagged CHARacter ***
L6433:  BIT     7,(HL)
        JR      NZ,L642B                ; (-$0c) to EX6 if End flag found
        INC     HL
        JR      L6433                   ; (-$07) to TOKENLP

; ****** RUN: to START program execution with optional BEGINNING Line Number
; *** Handle "R." or RUN_token Command routine ***
L643A:
        LD      DE,(TXT)        ; read current [sot] in $7B9A
; *** RUNX1: entry point for RUn NeXt One ***
L643E:  LD      HL,$0000        ; load with NULL pointer
        CALL    L6248           ; do BCKHERE for Find next line
        JP      C,L61C3         ; to RSTART if Passed end; quit
; *** RUNTSL: to RUN The goSub Line (NOT the SAME line, see CONTINUE below) ***
L6447:  LD      (CURRNT),DE     ; write to set CURReNT to Line address
        CALL    L7810           ; do WHATSU to check for PAUSE, HALT or LIST
        JR      NZ,L6458                ; (+$08) skip to ?? if none of those
        PUSH    DE              ; TRACE does Display to screen
        CALL    L7B31           ; do PRTLN to PRinT Line Number
        CALL    L7AA7           ; do PRNSTRG (NULL terminated)
        POP     DE
L6458:  INC     DE
        INC     DE
; *** CONTINUE: found a semi-colon (or IF passed) so CONTINUE (was RUNSML) RUN of SaMe Line ***
L645A:  CALL    L7810           ; do WHATSU to check for PAUSE or HALT
        JP      L7BB3           ; to Vector to FDCMDTKN for next command to RUN

; ****** GETCHAR: to GET the CHARacter at FINISH of COMMAND and ASK_WHAT? if Bad stub ***
L6460:
        CALL    L7BB6           ; do Vector to GetNextCommand
        JP      L7B53           ; to StoreDEthenASK_WHAT?

; ****** GetNextCommand: to GET NEXT COMMAND after FINish stub ***
L6466:
        TSTC    ';',L646E       ; macroMATCHorSKIP (+$03) to GNCMD1
        POP     AF
        JR      L645A                   ; (-$14) to CONTINUE the SaMe Line

; *** GNCMD1: wasn't a ';', check for Carriage Return ***
L646E:  TSTCC   CR,L6476        ; macroMATCHorSKIP (+$03) to BADCMD
        POP     AF              ; purge Return Address
        JR      L643E                   ; (-$38) to RUNX1 for next line

; *** BADCMD: wasn't a ';' or CR, so BAD CoManD exit ***
L6476:  RET                     ; on improper entry

; ********* CMNDTBL: CoMmaND jump TaBLe [combines TinyBasic's TOKTXT and TOKJT in one]
; Shows the equivalant TOKEN ($68 through $7F) which should be used instead of the text.
; Finds the first match if terminated by a '.' (period) ie. "B." looks like "BYTE" ***
L6477:
        DB      $2E + $80       ; (1 char) '.' period for REMarks
        DW      L6B86           ; to .PERIOD for COMments

        DB      'T'
        DB      'V' + $80       ; (2 chars) "TV" or "T."
        DW      L72D2           ; to TV= (with MUsic if NT(lo byte) > 0)

        DB      'M'
        DB      'U' + $80       ; (2 chars) "MU" or "M."
        DW      L78D5           ; to MU= to play MUsic (no echo to TV)

        DB      '&' + $80       ; (1 char) '&' ampersand for OUTport
        DW      L67D0           ; to AMPRSND1()= to write Out Port &(x)=

        DB      'B','Y','T'
        DB      'E' + $80       ; (text only) "BYTE" or "B." text
        DW      L6782           ; to BYTE1(,)= to set lo or hi BYTE

        DB      'L','I','S'
        DB      'T' + $80       ; ($68) "LIST" or "L."
        DW      L69DA           ; to LIST program Lines

        DB      'C','L','E','A'
        DB      'R' + $80       ; ($69) "CLEAR" or "C."
        DW      L7146           ; to CLEAR Screen

        DB      'R','U'
        DB      'N' + $80       ; ($6A) "RUN" or "R."
        DW      L643A           ; to RUN a Program

        DB      'N','E','X'
        DB      'T' + $80       ; ($6B) "NEXT" or "N."
        DW      L6B22           ; to NEXT matching Variable FOR

        DB      'L','I','N'
        DB      'E' + $80       ; ($6C) "LINE" or "LIN."
        DW      L715D           ; to LINE to Draw one

        DB      'I'
        DB      'F' + $80       ; ($6D) "IF" or "I."
        DW      L6B8B           ; to IF for Conditional continuation

        DB      'G','O','T'
        DB      'O' + $80       ; ($6E) GOTO" or "G."
        DW      L69CC           ; to GOTO to Run different Line

        DB      'G','O','S','U'
        DB      'B' + $80       ; ($6F) "GOSUB" or "GOS."
        DW      L6A71           ; to GOSUB to Run new Line until RETURN

        DB      'R','E','T','U','R'
        DB      'N' + $80       ; ($70) "RETURN" or "RE."
        DW      L6A93           ; to RETURN to old Line and continue

        DB      'B','O'
        DB      'X' + $80       ; ($71) "BOX" or "BO."
        DW      L6FB3           ; to BOX to Draw a Rectangle

        DB      'F','O'
        DB      'R' + $80       ; ($72) "FOR" or "F."
        DW      L6AAB           ; to FOR to start a loop by Variable

        DB      'I','N','P','U'
        DB      'T' + $80       ; ($73) "INPUT" or "IN."
        DW      L6BA6           ; to INPUT to Prompt for User Entry

        DB      'P','R','I','N'
        DB      'T' + $80       ; ($74) "PRINT" or "P."
        DW      L6A1C           ; to PRINT a STRING to Screen

        DB      'C','A','L'
        DB      'L' + $80       ; (text only) "CALL" or "CA."
        DW      L67F7           ; to CALL machine code until RETurn

        DB      'C','I','R','C','L'
        DB      'E' + $80       ; ($79) "CIRCLE" or "CI."
        DW      L6D05           ; to CIRCLE to Draw an Oval

        DB      'P','O','I','N'
        DB      'T' + $80       ; ($7A) "POINT" or "PO."
        DW      L6C92           ; to POINT to Draw a 1 x 1 BOX

        DB      'S','N','A'
        DB      'P' + $80       ; ($7C) "SNAP" or "S."
        DW      L6E89           ; to SNAP to Save a Screen area

        DB      'S','H','O'
        DB      'W' + $80       ; ($7D) "SHOW" or "SH."
        DW      L6F2F           ; to SHOW to Display a SNAPped area

        DB      'S','C','R','O','L'
        DB      'L' + $80       ; ($7F) "SCROLL" or "SC."
        DW      L6E16           ; to SCROLL an area of the Screen

        DB      'D','A','T'
        DB      'A' + $80       ; ($78) "DATA" or "D."
        DW      L67AC           ; to DATA to Fill variables with Data [NOT L7EDB DATAVECT: !!]

        DB      $24 + $80       ; ($24) '$' (dollar sign for BCD Math)
        DW      L68C9           ; to DOLLRSGN to invoke on-board CALCULATOR

        DB      ':'
        DB      $68 + $80       ; ($3A,$68) ':',LIST_token
        DW      L79C1           ; to CLST300 [NOT COLONLST] to Verify 300 baud tape
; shorter than
        DB      ':','L','I','S'
        DB      'T' + $80       ; ($3A and text) ":LIST" or ":L."
        DW      L79C1           ; to CLST300 [NOT COLONLST] to Verify 300 baud tape

        DB      ':'
        DB      $74 + $80       ; ($3A,$74) ':',PRINT_token
        DW      L79CF           ; to CPRT300 [NOT COLONPRT] to Write to 300 baud tape
; shorter than
        DB      ':','P','R','I','N'
        DB      'T' + $80       ; ($3A and text) ":PRINT" or ":P."
        DW      L79CF           ; to CPRT300 [NOT COLONPRT] to Write to 300 baud tape

        DB      ':'
        DB      $73 + $80       ; ($3A,$73) ':',INPUT_token
        DW      L79BB           ; to CINP300 [NOT COLONINP] to Read from 300 baud tape
; shorter than
        DB      ':','I','N','P','U'
        DB      'T' + $80       ; ($3A and text) ":INPUT" or ":I."
        DW      L79BB           ; to CINP300 [NOT COLONINP] to Read from 300 baud tape

        DB      ':'
        DB      $70 + $80       ; ($3A,$70) ':',RETURN_token
        DW      L6150           ; to COLONRET to Stop write to 300 baud tape
; shorter than
        DB      ':','R','E','T','U','R'
        DB      'N' + $80       ; ($3A and text) ":RETURN" or ":R."
        DW      L6150           ; to COLONRET to Stop write to 300 baud tape

        DB      ':'
        DB      $6A + $80       ; ($3A,$6A) ':',RUN_token
        DW      L79D7           ; to COLONRUN to Load 300 baud tape and Execute 128 bytes
; shorter than
        DB      ':','R','U'
        DB      'N' + $80       ; ($3A and 3 chars) ":RUN" or ":RU."
        DW      L79D7           ; to COLONRUN to Load 300 baud tape and Execute 128 bytes

        DB      '*'
        DB      $74 + $80       ; ($2A,$74) '*',PRINT_token
        DW      L79CC           ; to STARPRT to Start doing Write to Printer
; shorter than
        DB      '*','P','R','I','N'
        DB      'T' + $80       ; ($2A and text) "*PRINT" or "*P."
        DW      L79CC           ; to STARPRT to Start doing Write to Printer

        DB      'S','T','O'
        DB      'P' + $80       ; (text only) "STOP" or "ST."
        DW      L61C0           ; to STOP to Halt Program execution

        DB      'Z','E','R'
        DB      'O' + $80       ; ($7E) "ZERO" or "Z."
        DW      L6755           ; to ZERO to clear Variables from A through Z

        DB      'D','E','F','A','U','L'
        DB      'T' + $80       ; ($7B) "DEFAULT" or "DE."
        DW      L6745           ; to DEFAULT to reset Variables from BC thru RM

        DB      'N','E'
        DB      'W' + $80       ; (3 chars only) "NEW" ONLY [new for Vipersoft !!]
        DW      L6021           ; to NEW to clear Program and ALL Variables

        DB      $FF             ; end of table ***

; *** Location of ViperSoft TOKTXT Command table (was NOT a CoMmanD routine) ***
; L656D: [note: modify User Vector in RAM at L7BB9: to add User Commands !!] ***
        DW      L7F08           ; to Vector to VIPERTOK (ViperSoft Command TOKen tests)

; ****** EVALEXP: to EVALuate an EXPression Left-to-Right and Recursive routine
; note: <expr> is <expr1> [REL.OP <expr1> [...] optional] lowest Hierarchy
;      <expr1> is [+/-] <expr2> [+ or - <expr2> [...]]   mnemonic "Aunt Sally"
;      <expr2> is <expr3> [* or / <expr3> [...]]   "My Dear" is highest Hierarchy except for
;      <expr3> is <Variable> or @(<expr>); <FUNCtion> or FUNCtion(<expr>); (PARN) or just number ***
L656F:
        CALL    L65B7           ; do EVALEXP1 for 2nd <expr1>
        PUSH    HL              ; store <expr1> value
        LD      HL,L66DA        ; point at RELative OPerations MATHTOK Text Table
        JP      L6402           ; to EXEC to Search for a match, else AFTERMATH (POP HL; RET)

; ****** GRTREQU: return Math Relationship "GResTeR than or EQUal" between two Argumnets
; *** Handle ">=" (no token) MATH Symbol Evaluation routine ***
L6579:
        CALL    L65A2           ; do RELOPS to Compare to an <expr1>
        RET     C               ; No, conditional return HL = 0
        LD      L,A             ; Yes, return HL = 1
        RET

; ****** NMBRSGN: return Math Relationship "NOT EQUAL" between two Argumnets
; *** Handle '#' (no token) MATH Symbol Evaluation routine ***
L657F:
        CALL    L65A2           ; do RELOPS to Compare to an <expr1>
        RET     Z               ; False, conditional return HL = 0
        LD      L,A             ; True, HL = 1
        RET

; ****** GRTRTHAN: return Math Relationship "GReaTeR THAN" between two Argumnets
; *** Handle '>' (no token) MATH Symbol Evaluation routine ***
L6585:
        CALL    L65A2           ; do RELOPS to Compare to an <expr1>
        RET     Z               ; False, conditional return on Equal
        RET     C               ; or conditional return on Less than
        LD      L,A             ; True, return HL = 1
        RET

; ****** LESSEQU: return Math Relationship "LESS than or EQUal" between two Argumnets
; *** Handle "<=" (no token) MATH Symbol Evaluation routine ***
L658C:
        CALL    L65A2           ; do RELOPS to Compare to an <expr1>
        LD      L,A             ; Set HL = 1
L6590: ; ?? bad label ??
        RET     Z               ; Rel. True, conditional return on Equal
        RET     C               ; or conditional return on Less than
        LD      L,H             ; else False, set HL = 0
        RET

; ****** EQUALS: return Math Relationship "EQUALS" between two Argumnets
; *** Handle '=' (no token) MATH Symbol Evaluation routine ***
L6594:
        CALL    L65A2           ; do RELOPS to Compare to an <expr1>
        RET     NZ              ; False, conditional return HL = 0
        LD      L,A             ; else True, set HL = 1
        RET

; ****** LESSTHAN: return Math Relationship "LESS THAN" between two Argumnets
; *** Handle '<' (no token) MATH Symbol Evaluation routine ***
L659A:
        CALL    L65A2           ; do RELOPS to Compare to an <expr1>
        RET     NC              ; False, conditional return HL = 0
        LD      L,A             ; else True, set HL = 1
        RET

; *** AFTERMATH: from Last MATHTXT Evaluation table if MATH REL-OP Symbol Not found ***
L65A0:  POP     HL              ; restore Original <expr1> value
        RET

; *** RELOPS: all Handle REL.OP.'s use this to COMPARE to second <expr1> (No more REL.OPs) ***
L65A2:  LD      A,C
        POP     HL              ; unstore Return Address (reverse Top of Stack)
        POP     BC              ; restore First <expr1> value
        PUSH    HL              ; re-store Return Address
        PUSH    BC              ; re-store First <expr1> value
        LD      C,A
        CALL    L65B7           ; do EVALEXP1 for 2nd <expr1>
        EX      DE,HL           ; swap Text Pointer with Second <expr1>
        EX      (SP),HL         ; swap First <expr1> with Text Pointer
        CALL    L7A24           ; do CKHLDE to ChecK 1st with 2nd
        POP     DE              ; restore Text Pointer
        LD      HL,$0000        ; preload with NULL result
        LD      A,$01           ; preload with TRUE return
        RET

; ********* EVALEXP1: to EVALuate EXPression 1 (see note on EVALEXPR) ***
L65B7:
        TSTC    '-',L65C1       ; macroMATCHorSKIP (+$05) to XP12 if Not Minus
        LD      HL,$0000
        JR      L65E8                   ; (+$27) to XP17

; *** XP12: (for expr1 step 2) *** !! eats multiple '+'s !!
L65C1:  TSTC    '+',L65C6       ; macroMATCHorSKIP (+$00) to XP13 if Not Plus
; *** XP13: (for expr1 step 3) ***
L65C6:  CALL    L65F1           ; do EXPR2 to Get 2nd <expr2>
; *** XP14: (for expr1 step 4) ***
L65C9:  TSTC    '+',L65E3       ; macroMATCHorSKIP (+$15) to XP16 if Not Plus
        PUSH    HL
        CALL    L65F1           ; do EXPR2 to Get 2nd <expr2>
; *** XP15: loop here (for expr1 step 5) ***
L65D2:  EX      DE,HL
        EX      (SP),HL
        LD      A,H
        XOR     D
        LD      A,D
        ADD     HL,DE
        POP     DE
        JP      M,L65C9         ; to XP14 if ??
        XOR     H
        JP      P,L65C9         ; to XP14 if ??
        JP      L7B90           ; to StoreDEthenASK_HOW?

; *** XP16: (for expr1 step 6) ***
L65E3:  TSTC    '-',L6590       ; macroMATCHorSKIP (-$58) to ?? if Not Minus
; *** XP17: (for expr1 step 7) ***
L65E8:  PUSH    HL
        CALL    L65F1           ; do EXPR2 to Get 2nd <expr2>
        CALL    L69B7           ; do CHGSGN to CHanGe SiGN of HL
        JR      L65D2                   ; (-$1f) back to XP15

; ****** EXPR2: to Get 1st <expr3> ***
L65F1:
        CALL    L665A           ; do EXPR3 to find Function, Variable, Number or String Constant
; *** XP21: (for expr2 step 1) ***
L65F4:  TSTC    'b',L6622       ; macroMATCHorSKIP (+$29) to XP25 if Not MULtiply
; *** XP22: (for expr2 step 2) ***
L65F9:  PUSH    HL
        CALL    L665A           ; do EXPR3 to find Function, Variable, Number or String Constant
        LD      B,$00
        CALL    L69B4           ; do CHKSGN to CHecK SiGN of HL
        EX      (SP),HL
        CALL    L69B4           ; do CHKSGN to CHecK SiGN of HL
        EX      DE,HL
        EX      (SP),HL
        LD      A,H
        OR      A
        JR      Z,L6612                 ; (+$06) to XP23 if ??
        LD      A,D
        OR      D
        EX      DE,HL
        JP      NZ,L7B91        ; to ASK_HOW?thenSTOP
; *** XP23: (for expr2 step 3) ***
L6612:  LD      A,L
        LD      HL,$0000
        OR      A
        JR      Z,L664D                 ; (+$34) to XP26 if ??
; *** XP24: loop here (for expr2 step 4) ***
L6619:  ADD     HL,DE
        JP      C,L7B91         ; to ASK_HOW?thenSTOP
        DEC     A
        JR      NZ,L6619                ; (-$07) loop to XP24 if ??
        JR      L664D                   ; (+$2b) to XP26

; *** XP25: loop here (for expr2 step 5) ***
L6622:  TSTC    'c',L6690       ; macroMATCHorSKIP (+$69) to ?? if Not DIVide
        PUSH    HL
        CALL    L665A           ; do EXPR3 to find Function, Variable, Number or String Constant
        LD      B,$00
        CALL    L69B4           ; do CHKSGN to CHecK SiGN of HL
        EX      (SP),HL
        CALL    L69B4           ; do CHKSGN to CHecK SiGN of HL
        EX      DE,HL
        EX      (SP),HL
        EX      DE,HL
        LD      A,D
        OR      E
        JP      Z,L7B91         ; to ASK_HOW?thenSTOP
        PUSH    BC
        CALL    L699F           ; do DIVIDE HL by DE (results in BC)
        POP     DE
        PUSH    BC
        BIT     7,D
        CALL    NZ,L69B7        ; do CHGSGN to CHanGe SiGN of HL if ??
        LD      (REMAIN),HL     ; store as REMAINder
        POP     HL
        LD      B,D
        LD      C,E
; *** XP26: loop here (for expr2 step 6) ***
L664D:  POP     DE
        LD      A,H
        OR      A
        JP      M,L7B90         ; to StoreDEthenASK_HOW? if HL is Negative
        LD      A,B
        OR      A
        CALL    M,L69B7         ; do CHGSGN to CHanGe SiGN of HL if ??
        JR      L65F4                   ; (-$66) to XP21 to Look for more TERMS

; ****** EXPR3: Find FUNCTION in TAB3 (or Variable, Number or String Constant) routine ***
L665A:
        LD      HL,L6694        ; point at FUNCTXT table
        JP      L6402           ; to EXEC to Go do it, else Vector to NOTAF (or LASTFUNC table)

; *** NOTFUNC: After Last FUNCTXT Function test, is it a Variable? subroutine ***
L6660:  CALL    L685A           ; do CHKSTRNG to test for MEMORY location
        JR      C,L666F                 ; (+$0a) to QUOTED if Not a Variable
        EX      DE,HL           ; else Yes, a variable
        LD      A,(DE)
        PUSH    AF
        INC     DE
        LD      A,(DE)
        EX      DE,HL
        LD      H,A             ; get Variable value to HL
        POP     AF
        LD      L,A
        RET

; *** QUOTED: if Not a VARiaBLe ADDRess, is a Number or "CONSTANT" found? subroutine ***
L666F:  CALL    L7A50           ; do TSTNUM or is it a number?
        LD      A,B             ; # of digit
        OR      A
        RET     NZ              ; conditional return on OK, Number found
; is Single character Quoted CONSTANT found? (Must be terminated, Double-Quotes only)
        TSTCC   $22,L6683       ; macroMATCHorSKIP (+$09) on open quotes else to PARN
        LD      A,(DE)          ; Get "Constant"
        LD      L,A             ; failed TSTNUM set H to Zero
        INC     DE
        TSTCC   $22,L6691       ; macroMATCHorSKIP (+$0F) to JP_ASK_WHAT1 if No trailing
        RET

; ****** PARN: to Handle PAReNthesis (around an EXPression) subroutine ***
L6683:
        TSTC    '(',L6691       ; macroMATCHorSKIP (+$09) on open paren else JP_ASK_WHAT1
        CALL    L7BBF           ; do recursive Vector to EVALEXP
        TSTC    ')',L6691       ; macroMATCHorSKIP (+$01) on close paren else JP_ASK_WHAT1
L6690: ; ?? bad label ??
        RET

; *** JP_ASK_WHAT1: ***
L6691:  JP      L7B53           ; to StoreDEthenASK_WHAT?

; ********* FUNCTXT: Non-TOKEN (except for RND) FUNCTion Jump Table
; *** FUNCTION TEXT and JUMP Table ***
L6694:
        DB      $76 + $80       ; ($76) RND_token
        DW      L6939           ; to =RND() to return a RaNDom number

        DB      'K'
        DB      'N' + $80       ; (2 chars only) "KN" or "K."
        DW      L67FF           ; to =KN() to read KNob(x)

        DB      'T'
        DB      'R' + $80       ; (2 chars only) "TR" or "T."
        DW      L680B           ; to =TR() to read TRigger(x)

        DB      'J'
        DB      'X' + $80       ; (2 chars only) "JX" or "J."
        DW      L6813           ; to =JX() to read Joystick(x) X-axis

        DB      'J'
        DB      'Y' + $80       ; (2 chars only) "JY"
        DW      L681F           ; to =JY() to read Joystick(x) Y-axis

        DB      'K'
        DB      'P' + $80       ; (2 chars only) "KP"
        DW      L7734           ; to =KP to Wait for a KeyPress

        DB      'P'
        DB      'X' + $80       ; (2 chars only) "PX" or "P."
        DW      L6C46           ; to =PX() to return value of a PiXel

        DB      $26 + $80       ; (1 char only) '&' ampersand for INport
        DW      L67EA           ; to =AMPRSND2() to read In Port =&(x)

        DB      'A','B'
        DB      'S' + $80       ; (text only) "ABS" or "A."
        DW      L6982           ; to =ABS() to return an ABSolute value

        DB      'S'
        DB      'Z' + $80       ; (2 chars only) "SZ" or "S."
        DW      L698B           ; to =SZ to return program FREE SiZe

        DB      'B','Y','T'
        DB      'E' + $80       ; (text only) "BYTE" or "B."
        DW      L6762           ; to =BYTE2(,) to read lo or hi BYTE

        DB      'L','A','R','G'
        DB      'E' + $80       ; (text only) "LARGE" or "L."
        DW      L72CE           ; to =LARGE to return LARGE C.F.D.B.

        DB      'S','M','A','L'
        DB      'L' + $80       ; (text only) "SMALL" or "SM."
        DW      L72CA           ; to =SMALL to return SMALL C.F.D.B.

; use RND_token instead
        DB      'R','N'
        DB      'D' + $80       ; (text, see comment) "RND" or "R."
        DW      L6939           ; to =RND() to return a RaNDom number

        DB      $5F + $80       ; (1 char only) 'Left Arrow' to GET variable ADDRESS
        DW      L67CA           ; to =BACKARRO to get address pointed from

        DB      $FF             ; end of table ***

; *** Location of (Last FUNCTXT Function table or) NOT a FUNCtion routine
; L66D8: [modify User Vector in RAM at L7BBC to add User Functions !!] ***
        DW      L7BBC           ; address of Vector to LASTFUNC (LAST FUNCtion tests)

; ********* MATHTXT: MATH RELation OPeration TeXT Evaluation and JUMP Table
; *** Like the other TOKTXT tables, but More "RELATIVE" ***
L66DA:
        DB      '>'
        DB      '=' + $80       ; ($3E,$3D) ">=" or ">." Evaluation Symbol
        DW      L6579           ; to GRTREQU for (greater-than-or-equal)

        DB      '#' + $80       ; ($23) '#' Evaluation Symbol
        DW      L657F           ; to NMBRSGN for (not-equal)

        DB      '>' + $80       ; ($3E) '>' Evaluation Symbol
        DW      L6585           ; to GRTRTHAN for (greater-than)

        DB      '=' + $80       ; ($3D) '=' Evaluation Symbol
        DW      L6594           ; to EQUALS for (equals)

        DB      '<'
        DB      '=' + $80       ; ($3C,$3D) "<=" or "<." Evaluation Symbol
        DW      L658C           ; to LESSEQU for (less-than-or-equal)

        DB      '<' + $80       ; ($3C) '<' Evaluation Symbol
        DW      L659A           ; to LESSTHAN for (less-than)

        DB      $FF             ; end of table ***

; *** Location of (Last MATHTXT Evaluation table or) AFTERMATH routine ***
; L66EF:
        DW      L65A0           ; address of AFTERMATH (on math not found)

; ****** INITIAL VALUES FOR PARAMETER VECTOR
; *** INIDEV copied to DEVVAR table as 38 or 42 bytes ***
L66F1:
        DW      $0007           ; BC =   7   (Background Color is BRIGHT White)
        DW      $00A5           ; FA = 165   (Foreground Color #1 is Green)
        DW      $005B           ; FB =  91   (Foreground Color #2 is Red)
        DW      $0008           ; FC =   8   (Foreground Color #3 is DARK Blue)
        DW      $0050           ; XR =  80   (graphics X Right)
        DW      $FFB1           ; XL = -79   (graphics X Left)
        DW      $0033           ; YT =  51   (graphics Y Top)
        DW      $FFCE           ; YB = -50   (graphics Y Bottom)
        DW      $0000           ; NT =   0   (Note Timer)
        DW      $FFB1           ; CX = -79   (VDM X COORDINATE is Left)
        DW      $0033           ; CY =  51   (VDM Y COORDINATE is Top)
        DW      $0007           ; CC =   7   (Character is FC on BC)
        DW      $0000           ; LC =   0   (no Last Character)
        DW      L731C           ; CF = 29468 (SM.all Character Font)
        DW      $0050           ; CR =  80   (Character Right limit)
        DW      $FFB1           ; CL = -79   (Character Left limit)
        DW      $0033           ; CT =  51   (Character Top limit)
        DW      $FFCE           ; CB = -50   (Character Bottom limit)
        DW      $000A           ; NB =  10   (Decimal)
; last two only used when copied from LDIR in Handle DEFAULT_token Command
        DW      $0000           ; XY = 0     (OLDXY COORDINATE is center screen)
        DW      $0000           ; RM = 0     (no division, so no remainder)

; ****** DEVLST: DEVICE VARIABLE TABLE / Special 2-letter variables
; *** THIS TABLE IS IN INVERSE ORDER OF APPEARENCE IN MEMORY and
; has first character adjusted since CHKSTRNG already subtracted $40 ***
PARNUM  EQU     21              ; [was only 7 in bb]
L671B:
        DB      'R'-'@','M'     ; "RM" = ReMainder from last divide

        DB      'X'-'@','Y'     ; "XY" = Location from last draw

        DB      'N'-'@','B'     ; "NB" = Number Base (default = 10)

        DB      'C'-'@','B'     ; "CB" = Character window Bottom

        DB      'C'-'@','T'     ; "CT" = Character window Top

        DB      'C'-'@','L'     ; "CL" = Character window Left

        DB      'C'-'@','R'     ; "CR" = Character window Right

        DB      'C'-'@','F'     ; "CF" = Character Font (MUST be valid!)

        DB      'L'-'@','C'     ; "LC" = Last Character entered

        DB      'C'-'@','C'     ; "CC" = Character Colors

        DB      'C'-'@','Y'     ; "CY" = Character print Y

        DB      'C'-'@','X'     ; "CX" = Character print X

        DB      'N'-'@','T'     ; "NT" = Note Tempo

        DB      'Y'-'@','B'     ; "YB" = graphics Y Bottom

        DB      'Y'-'@','T'     ; "YT" = graphics Y Top

        DB      'X'-'@','L'     ; "XL" = graphics X Left

        DB      'X'-'@','R'     ; "XR" = graphics X Right

        DB      'F'-'@','C'     ; "FC" = Foreground color C

        DB      'F'-'@','B'     ; "FB" = Foreground color B

        DB      'F'-'@','A'     ; "FA" = Foreground color A

        DB      'B'-'@','C'     ; "BC" = Background Color

; ****** DEFAULT: to INITALIZE all 2-letter VARIABLES from BC to RM
; *** Handle "DE." or DEFAULT_token Command routine ***
L6745:
        PUSH    DE
        LD      HL,L66F1        ; point at INItial DEVice values at INIDEV
        LD      DE,DEVVAR       ; start at DEVCL0 ($6CDE)
        LD      BC,$002A        ; byte count = 42
        LDIR
        POP     DE
        JP      L6460           ; to GETCHAR to Get Next Command

; ****** ZERO: to CLEAR all VARIABLES from A to Z to zero
; *** Handle "Z." or ZERO_token Command routine, naturally ***
L6755:
        LD      HL,VARBGN       ; clear ALL single-letter variables from $6CAA
        LD      B,$34
        XOR     A
L675B:  LD      (HL),A
        INC     HL
        DJNZ    L675B                   ; (-$04) ... through $6CDD
        JP      L6460           ; to GETCHAR to Get Next Command

; ****** =BYTE2(,): to Read one BYTE(of a word, 0 for lo or 1 for hi byte)
; *** Handle "B." or "BYTE" (no token) Function routine ***
L6762:
        TSTC    '(',L67A9       ; macroMATCHorSKIP (+$42) on open paren else JP_ASK_WHAT2
        CALL    L7BBF           ; do Vector to EVALEXP <arg1> for Word
        PUSH    HL
        TSTCC   COMMA,L67A9     ; macroMATCHorSKIP (+$39) to JP_ASK_WHAT2
        CALL    L7BBF           ; do Vector to EVALEXP <arg2> for Byte 0 or 1
        TSTC    ')',L67A9       ; macroMATCHorSKIP (+$31) on close paren else JP_ASK_WHAT2
        LD      A,L
        POP     HL
        AND     $01             ; MODulo 2
        JR      Z,L677F                 ; (+$01) to BSKIP if <arg2> was Even
        LD      L,H             ; or shift <arg1> Upper BYTE Down if Odd
; *** BSKIP: result of 0 through 256 is in Lower BYTE by definition ***
L677F:  LD      H,$00
        RET

; ****** BYTE1(,)=: to Write one BYTE(of a word, 0 for lo or 1 for hi byte, etc...)
; *** Handle "B." or "BYTE" (no token) Command routine *** Can also do INDEXed WRITE ***
L6782:
        TSTC    '(',L67A9       ; macroMATCHorSKIP (+$22) on open paren else JP_ASK_WHAT2
        CALL    L6853           ; do ADDRESSorASK_WHAT? <arg1> for WRITEABLE Word
        PUSH    HL
        TSTCC   COMMA,L67A9     ; macroMATCHorSKIP (+$19) to JP_ASK_WHAT2
        CALL    L7BBF           ; do Vector to EVALEXP <arg2> for Byte 0 or 1 (on up)
        PUSH    HL
        TSTC    ')',L67A9       ; macroMATCHorSKIP (+$10) on close paren else JP_ASK_WHAT2
        TSTC    '=',L67A9       ; macroMATCHorSKIP (+$0B) to JP_ASK_WHAT2
        CALL    L7BBF           ; do Vector to EVALEXP <arg3> 0 through 256
        LD      A,L             ; save result
        POP     BC              ; also can be Byte OFFSET
        POP     HL              ; can also be BASE Address
        ADD     HL,BC
        LD      (HL),A          ; Indexed Write of Lower BYTE of <arg3>
        JP      L6460           ; to GETCHAR to Get Next Command

; *** JP_ASK_WHAT2: ***
L67A9:  JP      L7B53           ; to StoreDEthenASK_WHAT?

; ****** DATA: to WRITE a series of WORDS beginning at LOCATION until DATA runs out
; *** Handle "D." or DATA_token Command SUB-routine *** [now called by Handle DATAVECT routine]
; also called (by EVALEXPthenCHECKforCOMMA) to Write DATA for a GOTO or GOSUB [new for BRB] ***
L67AC:
        CALL    L6853           ; do ADDRESSorASK_WHAT?
; *** DATA1: loop for each DATA Entry ***
L67AF:  LD      A,(DE)
        CALL    L7A30           ; do ZONATNL check for end of list
        JR      Z,L67C7                 ; (+$12) to DATARET if on ';' or CR
        TSTCC   COMMA,L67E7     ; macroMATCHorSKIP (+$2D) to JP_ASK_WHAT3
        PUSH    HL
        CALL    L7BBF           ; do Vector to EVALEXP
        EX      DE,HL
        EX      (SP),HL
        LD      (HL),E
        INC     HL
        LD      (HL),D
        INC     HL
        POP     DE
        JR      L67AF                   ; (-$18) to DATA1 for more Data

; *** DATAEX: exits when done ***
L67C7:  JP      L6460           ; do GETCHAR to GetNextCommand

; *** BACKARRO: to Get address of VARiable following BACKARROw ***
L67CA:  PUSH    BC
        CALL    L6853           ; do ADDRESSorASK_WHAT?
        POP     BC
        RET

; ****** AMPRSND1()=: for AMPeRSaND &(x)= to Write to OUTport x
; *** Handle '&' (no token) Command routine ***
L67D0:
        CALL    L6683           ; do PARN to evaluate (EXPR)
        TSTC    '=',L67E7       ; macroMATCHorSKIP (+$0F) to JP_ASK_WHAT3
        PUSH    HL              ; store Port Number
        CALL    L7BBF           ; do Vector to EVALEXP
        LD      A,L             ; A = value to output
        POP     HL
        PUSH    BC
        LD      B,H             ; Hi byte for Upper Address
        LD      C,L             ; Lo byte for Port Number
        OUT     (C),A           ; write to OUTport(selected)
        POP     BC
; *** CLLRET: fake RETurn here for CLLRUTEEN when done ***
L67E4:  JP      L6460           ; to GETCHAR to Get Next Command

; *** JP_ASK_WHAT3: ***
L67E7:  JP      L7B53           ; to StoreDEthenASK_WHAT?

; ****** =AMPRSND2(): for AMPeRSaND =&(x) to Read INport x
; *** Handle "&" (no token) Function routine ***
L67EA:
        CALL    L6683           ; do PARN to evaluate (EXPR)
        PUSH    BC              ; store Port Number
        LD      B,H             ; Hi byte for Upper Address
        LD      C,L             ; Lo byte for Port Number
        IN      A,(C)           ; read INport(selected)
        LD      L,A
        LD      H,$00           ; extend to unsigned word
        POP     BC
        RET

; ****** CLLRUTEEN: [CALL was reserved] to CaLL a RoUTiNE
; *** Handle "CA." or "CALL" (no token) Command routine ***
L67F7:
        LD      HL,L67E4        ; fake CLLRET return to GETCHAR to Get Next Command
        PUSH    HL
        CALL    L7BBF           ; do Vector to EVALEXP
        JP      (HL)            ; and do it

; ****** =KN(): to Return KNob position of selected joystick
; *** Handle "KN" (no token) Function routine *** 0 clockwise, 255 counterclockwise ***
L67FF:
        LD      A,POT0 - 1      ; $1B for KNOB Port base
        CALL    L682D           ; do CHKRNG to get PARM 1 to 4 and read Knob into A
        CPL
        SUB     $80             ; -128 to center +/- range
        LD      L,A
        JP      L6998           ; to KNOBEXT to continue [instead of SGNEXT ??]

; ****** =TR(): to Return TRigger switch of selected joystick
; *** Handle "TR" (no token) Function routine *** 0 un-pulled, 1 pulled ***
L680B:
        CALL    L682B           ; do CHKRN1 to get PARM 1 to 4 and read it into A
        AND     00010000B       ; mask off $10 for TRIGGER
        RET     Z               ; conditional return if False
        INC     L               ; else True
        RET

; ****** =JX(): to Return Horizontal position of selected joystick
; *** Handle "JX" (no token) Function routine *** -1 Left, 0 centered, +1 Right ***
L6813:
        CALL    L682B           ; do CHKRN1 to get PARM 1 to 4 and read it into A
        RRCA                    ; Shift bit 2 into Carry
        RRCA
        RRCA
        JR      C,L6829                 ; (+$0e) to GETJY3 if Bit 2 was set (LEFT)
        RRCA
        JR      C,L6825                 ; (+$07) to GETJY1 if Bit 3 was set (RIGHT)
        RET

; ****** =JY(): to Return Vertical position of selected joystick
; *** Handle "JY" (no token) Function routine *** -1 Down, 0 centered, +1 Up ***
L681F:
        CALL    L682B           ; do CHKRN1 to get PARM 1 to 4 and read it into A
        RRCA                    ; Shift bit 0 into Carry
        JR      NC,L6827                ; (+$02) to GETJY2 if Bit 0 cleared (NOT UP)
; *** GETJY1: Handle UP or RIGHT ***
L6825:  INC     HL
        RET

; *** GETJY2: Handle CENTERED (or Down) ***
L6827:  RRCA
        RET     NC               ; conditional return if Bit 1 was cleared (NOT DOWN)
; *** GETJY3: Handle DOWN or LEFT ***
L6829:  DEC     HL
        RET

; *** CHKRN1: to CHKRNG (and read into A) for Joystick functions ***
L682B:  LD      A,SW0 - 1       ; 15 ($0F) for JOYSTICK Port base
; ****** CHKRNG: to get (EXPRession) 1 to 4 plus Base and read it [does NOT CHecK RaNGe !!] ***
L682D:
        PUSH    BC
        PUSH    AF
        CALL    L6683           ; do PARN to evaluate (EXPR)
        POP     AF
        ADD     A,L             ; add number 1 - 4 to Port base
        LD      C,A
        IN      A,(C)           ; read INport(selected)
        POP     BC
        LD      HL,$0000        ; preload with NULL
        RET

; ****** SETVAL: to SET a Memory location with the VALue given ***
L683C:
        CALL    L6853           ; do ADDRESSorASK_WHAT?
        TSTC    '=',L6857       ; macroMATCHorSKIP (+$13) to JP_ASK_WHAT4
; *** SETV1: set by HL with the Value given ***
L6844:  PUSH    HL              ; store address
        CALL    L7BBF           ; do Vector to EVALEXP
        LD      B,H
        LD      C,L             ; value now in BC
        POP     HL              ; restore address
        PUSH    AF
        LD      A,C
        LD      (HL),A          ; place two bytes into VaRiaBLe
        INC     HL
        LD      A,B
        LD      (HL),A
        POP     AF
        RET

; *** ADDRESS: if NOT a VARiaBLe, %(location), or @(array) then ASK_WHAT? ***
L6853:  CALL    L685A           ; do CHKSTRNG to test for Variable
        RET     NC              ; RETurn if a MEMORY location given
; *** JP_ASK_WHAT4: ***
L6857:  JP      L7B53           ; to StoreDEthenASK_WHAT?

; ****** CHKSTRNG: to CHecK STRiNG (and test for Variable) routine
; returns Z on %(EXPR) or @(EXPR), C on NOT an Address, NZ & NC on VARiable ***
L685A:
        CALL    L7A36           ; do SKIPSPC for next non-blank from (DE)
        CP      '%'             ; 37 ($25) ascii 'PERCENT'
        JR      Z,L6882                 ; (+$21) to PERCENT for PEEK-POKE Memory location
        SUB     '@'             ; 64 ($40) ascii 'Commercial AT'
        RET     C               ; RETurn CARRY if a Number or Other symbol
        JR      NZ,L6888                ; (+$22) if ALPHA or Token
        INC     DE              ; Handle AT(array) here
        CALL    L6683           ; do PARN to evaluate (EXPR)
        ADD     HL,HL           ; converteth to bytes
        JP      C,L7B90         ; to StoreDEthenASK_HOW? on absurd values
        PUSH    DE              ; save scan ptr
        EX      DE,HL
        CALL    L698B           ; do SZ to check for valid subscript
        CALL    L7A2A           ; do COMPare HL and DE
        JP      C,L7B8A         ; to SAY_SORRYthenSTOP for range err
        LD      HL,(TXTUNF)     ; read TeXT UNF [eop + 2] pointer
        INC     HL              ; make it [eop + 4]
        INC     HL
        ADD     HL,DE
        POP     DE
        AND     A               ; set flags off
        RET                     ; DE = INDEX Word, HL = Location of @(INDEX)

; *** PERCENT: does %(addr) PEEK-POKE MEMORY Location call here ***
L6882:  INC     DE
        CALL    L6683           ; do PARN to get address (EXPR)
        XOR     A               ; no CY sh!t
        RET

; *** ALPHAorTOKEN: and already shifted down to 1 through 63 ***
L6888:  CALL    L7BC2           ; do Null Function vector
        CP      $1B             ; 27 (for ascii 'Z' - 64)
        CCF                     ; invert CARRY flag
        RET     C               ; return C flag if was Greater than "A - Z"
        INC     DE              ; Check if next character is a letter, too
        LD      L,A             ; save the first alpha
        LD      A,(DE)
        CP      'A'             ; 65 ($41) is second one also alpha ?
        JR      C,L68BC                 ; (+$26) skip to DEVV4 if Less than 'A'
        CP      'Z' + 1         ; 91 ($5B) open square bracket on up
        JR      NC,L68BC                ; (+$22) skip to DEVV4 if Greater than 'Z'
        PUSH    BC
        PUSH    DE
        LD      H,A             ; second char to H
        LD      B,PARNUM        ; B = 21 ($15) definition for NUMber of PARameters
        LD      DE,L671B        ; DEVLST for reversed LiST of DEVice VARiable NAMES
; *** DEVV1: get each entry loop ***
L68A2:  LD      A,(DE)          ; find TWO-LETTER name in list
        INC     DE
        CP      L
        LD      A,(DE)
        INC     DE
        JR      NZ,L68B4                ; (+$0b) to DEVV2 to try again if FIRST letter wrong
        CP      H
        JR      NZ,L68B4                ; (+$08) to DEVV2 to try again if SECOND letter wrong
        LD      A,B             ; FOUND IT - move above "A - Z" Variables
        ADD     A,$1A           ; +26 for OFFSET to 27 through 47 ($1B through $2F)
        LD      L,A
        POP     DE
        INC     DE              ; Bump char ptr
        JR      L68BB                   ; (+$07) to DEVV3

; *** DEVV2: mismatch - loop back until out of PARameters to check ***
L68B4:  DJNZ    L68A2                   ; (-$14) to DEVV1 until Not possible
        POP     DE
        POP     BC
        DEC     DE              ; backup to char start
        SCF                     ; set CARRY for Not a Variable
        RET

; *** DEVV3: on TWO-Letter Variable ***
L68BB:  POP     BC
; *** DEVV4: on SINGLE-Letter Variable ***
L68BC:  LD      A,L             ; range from 1 through 26
        LD      HL,VARBGN - 2   ; point at 1-letter Variables
        RLCA                    ; A times 2 for words
        ADD     A,L             ; then HL + A
        LD      L,A
        LD      A,$00
        ADC     A,H
        LD      H,A
        AND     A               ; set flags to NZ and (hopefully) NC
        RET                     ; with HL = VAR

; ****** DOLLRSGN: for Calculator interface routine on DOLLaR SiGN
; *** Handle '$' ASCII $24 (no token) for BCD numbers Command routine
; Sign Overflow  Most Significant down to  .  Least Signigicant digit:
; @(17)  @(16)  @(15) through @(8)  implied decimal  @(7) through @(0)
; Sign is 0 for + or 8 for -, Overflow byte must be intialized to zero.
; $<OPsign><arg1>,<arg2>,<arg3> means <arg3>=<arg1>,<OPsign>,<arg2> ***
L68C9:
        CALL    L7A36           ; do SKIPSPC to Read next Character
        INC     DE
        PUSH    AF              ; save OPeration sign
        CALL    L6853           ; do ADDRESSorASK_WHAT? for <arg1>
        PUSH    DE
        LD      DE,BCDN1        ; point at first interpreter arguments (9 bytes)
        CALL    L692C           ; do BCDSET to insert <arg1>
        POP     DE
        TSTCC   COMMA,L6913     ; macroMATCHorSKIP (+$35) to JP_ASK_WHAT5
        CALL    L6853           ; do ADDRESSorASK_WHAT? for <arg2>
        POP     AF              ; Rearrange stack
        PUSH    DE
        LD      DE,BCDN2        ; point at second interpreter argument (9 bytes)
        PUSH    AF
        CALL    L692C           ; do BCDSET to insert <arg2>
        LD      DE,BCDN1        ; point at first interpreter arguments (9 bytes)
        POP     AF              ; regain OPeration sign
        LD      B,$09           ; for 18 digits
        CALL    L6916           ; do BCDDO the math
        POP     DE
        TSTCC   COMMA,L6913     ; macroMATCHorSKIP (+$1A) to JP_ASK_WHAT5
        CALL    L6853           ; do ADDRESSorASK_WHAT? for <arg3> VRBL storage adrs.
        PUSH    DE
        LD      DE,BCDN1        ; point at first interpreter arguments (9 bytes)
        LD      BC,$1200        ; for 18 digits
; *** DLOOP: to copy results into <arg3> ***
L6903:  EX      DE,HL
        SYSTEM  INDEXN          ; UPI INDEX Nibble by C
        ;
        ADD     A,$30           ; Convert BCD to ASCII
        EX      DE,HL
        LD      (HL),A          ; Save @ (HL)
        INC     HL
        INC     HL
        INC     C
        DJNZ    L6903                   ; (-$0c) to DLOOP
        POP     DE
        JP      L6460           ; to GETCHAR to Get Next Command

; *** JP_ASK_WHAT5: ***
L6913:  JP      L7B53           ; to StoreDEthenASK_WHAT?

; *** BCDDO: to BCD DO the math by OPeration sign in A ***
L6916:  CP      $62             ; 98 (ascii 'MULTIPLY Sign')
        JR      NC,L6924                ; (+$0a) to BCDX if Mult or Divide
        CP      '-'             ; 45 ($2D) ascii 'MINUS Sign'
        JR      Z,L6921                 ; (+$03) to BCDSB if a match
        SYSTEM  BCDADD          ; UPI BCD ADDition
        ;
        RET

; *** BCDSB: to BCD SuBtract ***
L6921:  SYSTEM  BCDSUB          ; UPI BCD SUBtraction
        ;
        RET

; *** BCDX: to BCD X or / ***
L6924:  JR      NZ,L6929                ; (+$03) to BCDDV if a match
        SYSTEM  BCDMUL          ; UPI BCD MULtiplication
        ;
        RET

; *** BCDDV: to BCD DiVide ***
L6929:  SYSTEM  BCDDIV          ; UPI BCD DIVision
        ;
        RET

; *** BCDSET: to insert an ARGument ***
L692C:  EX      DE,HL
        LD      BC,$1200        ; for 18 digits
; *** BCDLP: for each digit ***
L6930:  LD      A,(DE)          ; get BCD data from storage
        SYSTEM  STOREN          ; UPI STORE Nibble in A by C
        ;
        INC     C               ; next digit
        INC     DE              ; Next storage location
        INC     DE
        DJNZ    L6930                   ; (-$08) to BCDLP
        RET

; ****** =RND(): to Return a RaNDom number (from 0 to N-1) [RND(0) is NOT valid]
; *** Handle "RND" or RND_token Function routine *** also does a refresh ***
L6939:
        CALL    L6683           ; do PARN to evaluate (EXPR)
        LD      A,H
        OR      A
        JP      M,L7B90         ; to StoreDEthenASK_HOW? if NEGATIVE value
        OR      L
        JP      Z,L7B90         ; to StoreDEthenASK_HOW? if ZERO value, too
        PUSH    BC              ; store environment
        PUSH    DE
        PUSH    HL              ; store Range from HL
        CALL    L6953           ; do RNDNUM into HL
        POP     DE              ; restore Range into DE
        CALL    L699F           ; do DIVIDE HL by DE for RND(N) = MOD(M,N) + 1
        POP     DE              ; restore environment
        POP     BC
        INC     HL              ; and add 1 to result
        RET

; *** RNDNUM: for RaNDom NUMber (instead of using SYSTEM RANGED) refreshed at 60 Hz ***
L6953:  LD      BC,(RNDLOW)     ; read rnd # seed 1st WORD
        LD      HL,$1321        ; lo Increment Word
        ADD     HL,BC
        PUSH    HL              ; store lower Word
        LD      HL,$2776        ; hi Increment Word
        ADC     HL,BC
        LD      DE,(RNDHIW)     ; read rnd # seed 2nd WORD
        ADD     HL,DE           ; Randomize higher Word
        EX      (SP),HL         ; to lower Word
        ADD     HL,BC
        EX      (SP),HL         ; to higher Word
        ADC     HL,DE
        EX      (SP),HL         ; to lower Word
        ADD     HL,BC
        EX      (SP),HL         ; to higher Word
        ADC     HL,DE
        EX      (SP),HL         ; to lower Word
        LD      D,E             ; shift bytes up
        LD      E,B
        LD      B,C
        LD      C,$00
        ADD     HL,BC
        LD      (RNDLOW),HL     ; write to rnd # seed 1st WORD
        EX      (SP),HL         ; to higher Word
        ADC     HL,DE
        LD      (RNDHIW),HL     ; write to rnd # seed 2nd WORD
        POP     DE              ; restore lower Word incremented
        RET                     ; use HL for RND result

; ****** =ABS(): for ABSolute value of an (EXPRession)
; *** Handle "A." or "ABS" (no token) Function routine ***
L6982:
        CALL    L6683           ; do PARN to evaluate (EXPR)
        DEC     DE
        CALL    L69B4           ; do CHKSGN to CHecK SiGN of HL
        INC     DE
        RET

; ****** =SZ: to return free SiZe (in Bytes) available for @(array) usage
; *** Handle "SZ" (no token) Function routine ***
L698B:
        LD      HL,(TXTUNF)     ; read TeXT UNF [eop + 2] pointer in $8082
        PUSH    DE
        EX      DE,HL
        LD      HL,(ENDRAM)     ; read current END of RAM [eor] at $81CE
        AND     A               ; clear CARRY
        SBC     HL,DE           ; what's the difference?
        POP     DE
        RET

; *** KNOBEXT: used by KNOB to EXTend to a word (identical to SGNEXT ??) ***
L6998:  LD      H,$00
        LD      A,L
        AND     A
        RET     P               ; conditional return if Positive
        DEC     H               ; else change hi byte to $FF
        RET

; *** DIVIDE: routine to DIVIDE HL by DE (result in BC, remainder in HL) ***
L699F:  PUSH    HL              ; ?? old style ??
        LD      L,H
        LD      H,$00
        CALL    L69AA           ; do DV1 to L then fall thru with H for ??
        LD      B,C
        LD      A,L
        POP     HL
        LD      H,A
; *** DV1: for each ??
L69AA:  LD      C,$FF
; *** DV2: loop here to ??
L69AC:  INC     C
        AND     A
        SBC     HL,DE
        JR      NC,L69AC                ; (-$06) to DV2 until ??
        ADD     HL,DE
        RET

; ****** CHKSGN: to CHecK SiGN of HL routine (and CHGSGN if Negative) ***
L69B4:  LD      A,H
        OR      A
        RET     P               ; leave if Positive already
; ****** CHGSGN: to CHanGe SiGN of HL (also flip sign of B) routine ***
L69B7:  LD      A,H
        OR      L
        RET     Z               ; leave if ??
        LD      A,H
        PUSH    AF
        CPL
        LD      H,A
        LD      A,L
        CPL
        LD      L,A
        INC     HL
        POP     AF
        XOR     H
        JP      P,L7B90         ; to StoreDEthenASK_HOW? if ??
        LD      A,B
        XOR     $80
        LD      B,A
        RET

; ****** GOTO: to CONTINUE program execution at a DIFFERENT LINE
; *** Handle "G." or GOTO_token Command routine *** [with optional load DATA] ***
L69CC:
        CALL    L7BBF           ; do Vector to EVALEXP
        PUSH    DE              ; Save for error routine
        CALL    L623C           ; do FNDLN to Find target line
        JP      NZ,L7B91        ; to ASK_HOW?thenSTOP if No such line
        POP     AF              ; Clear stack
        JP      L6447           ; to RUNTSL to continue The Substitute Line

; ****** LIST: to DISPLAY the contents of program from an optional BEGINNING Line Number,
; *** Handle "L." or LIST_token Command routine *** with an optional Line Number COUNT ***
L69DA:
        LD      HL,$0000        ; Preset to list from beginning
        CALL    L7A36           ; do SKIPSPC to Read next Character
        CALL    L7A30           ; do ZONATNL check for end of command
        JR      Z,L69EC                 ; (+$07) to LS1 if on ';' or CR
        CP      COMMA           ; Leading 44 ($2C) ascii 'Comma' found?
        JR      Z,L69EC                 ; (+$03) skip to LS1 if only # lines specified
; Not from first, get Starting Line Number
        CALL    L7BBF           ; do Vector to EVALEXP to get First EXPRession
; *** LS1: save first expression ***
L69EC:  PUSH    HL              ; save Line Number for start
        LD      HL,$FFFF        ; load with -1 for Maximum number of lines
        TSTCC   COMMA,L69F8     ; macroMATCHorSKIP (+$03) skip to LS2
; Not all, get number of lines
        CALL    L7BBF           ; do Vector to EVALEXP to get Second EXPRession
; *** LS2: save second expression ***
L69F8:  PUSH    DE              ; store Text Pointer in IY
        POP     IY
        EX      (SP),HL         ; store Number of lines
        CALL    L623C           ; do FNDLN to FiND HL Line Number in TeXT
; *** LS3: Loop for each Line ***
L69FF:  JR      C,L6A16                 ; (+$15) to LSQUIT if No More Lines
        EX      (SP),HL         ; restore Number of lines
        LD      A,H
        OR      L
        JR      Z,L6A16                 ; (+$10) to LSQUIT if HL Counted down
        DEC     HL
        EX      (SP),HL         ; re-store Number of lines - 1
        CALL    L7B31           ; do PRTLN to PRinT Line Number
        CALL    L7AA7           ; do PRNSTRG (NULL terminated)
        CALL    L7810           ; do WHATSU to check for PAUSE or HALT
        CALL    L6248           ; do BCKHERE for Find next line
        JR      L69FF                   ; (-$17) loop to LS3

; *** LSQUIT: to exit ***
L6A16:  PUSH    IY              ; restore Text Pointer from IY
        POP     DE
        JP      L6460           ; to GETCHAR to Get Next Command

; ****** PRINT: to DISPLAY a STRING on the TV Screen (NOT a PRINTer!)
; *** Handle "P." or PRINT_token Command routine ***
L6A1C:
        LD      C,$08           ; default Number of Spaces
        TSTC    ';',L6A29       ; macroMATCHorSKIP (+$06) on semicolon else PR1
        CALL    L72E4           ; do OUTPUTCR [NOT TV=<cr> !!] if NULL List & ';'
        JP      L645A           ; to CONTINUE the SaMe Line

; *** PR1: Keep printing? ***
L6A29:  TSTCC   CR,L6A50        ; macroMATCHorSKIP (+$22) to PR6
        CALL    L72E4           ; do OUTPUTCR [NOT TV=<cr> !!] if NULL List
        JP      L643E           ; to RUNX1 to go to Next Line if possible

; *** PR2: Loop for each Item ***
L6A34:  TSTC    '#',L6A46       ; macroMATCHorSKIP (+$0D) to PR4 unless pound sign
        CALL    L7BBF           ; do Vector to EVALEXP for FORMAT Number of Spaces
        LD      A,11000000B     ; limit to just bits 0 through 5 (for 0 to 63)
        AND     L
        OR      H
        JP      NZ,L7B90        ; to StoreDEthenASK_HOW? if Out of range
        LD      C,L             ; and save it in C
        JR      L6A4B                   ; (+$05) to PR5 to look for more to print

; *** PR4: or is it a String? ***
L6A46:  CALL    L7AB5           ; do QTSTG and Handle a QuoTed STrinG (to PR5 if OK)
        JR      L6A67                   ; (+$1c) else to PR9, must be an EXPRession

; *** PR5: after Printing (or QTSTG printed), found a Comma? stub ***
L6A4B:  TSTCC   COMMA,L6A61     ; macroMATCHorSKIP (+$11) to PR8
; ****** PR6: are there any Commas?  Print a SPACE for each ***
L6A50:  TSTCC   COMMA,L6A5C     ; macroMATCHorSKIP (+$07) to PR7
        LD      A,' '           ; 32 ($20) ascii 'SPACE'
        CALL    L7BC8           ; do Vector to OUTPUT a SPace
        JR      L6A50                   ; (-$0c) to PR6 for any more

; *** PR7: in the List ***
L6A5C:  CALL    L7BB6           ; do Vector to GetNextCommand
        JR      L6A34                   ; (-$2d) to PR2 and the List continues

; *** PR8: when the List ends ***
L6A61:  CALL    L72E4           ; do OUTPUT a <CR> !! [NOT TV=<cr> !!]
        JP      L6460           ; to GETCHAR to Get Next Command

; *** PR9: to PRint EXPRession ***
L6A67:  CALL    L7BBF           ; do Vector to EVALEXP
        PUSH    BC
        CALL    L7ADC           ; do PRTNUM to PRinT NUMber in HL
        POP     BC
        JR      L6A4B                   ; (-$26) to PR5 Next value

; ****** GOSUB: to CONTINUE program at a DIFFERENT LINE until RETURN is encountered
; *** Handle "GOS." or GOSUB_token Command routine *** [with optional load DATA] ***
L6A71:
        CALL    L6C1F           ; do PUSHA to Save old "GOSUB" or "FOR" params
        CALL    L7BBF           ; do Vector to EVALEXP
        PUSH    DE              ; store Text pointer
        CALL    L623C           ; do FNDLN to Find target line
        JP      NZ,L7B91        ; to ASK_HOW?thenSTOP if Not there
        LD      HL,(CURRNT)     ; save old CURReNT Line address
        PUSH    HL
        LD      HL,(STKGOS)     ; and old STKGOS
        PUSH    HL
        LD      HL,$0000        ; load new ones with NULL pointer
        LD      (LOPVAR),HL     ; and load it up
        ADD     HL,SP
        LD      (STKGOS),HL     ; write to FOR/NEXT and GOSUB stack 2nd word
        JP      L6447           ; to RUNTSL to RUN that Line

; ****** RETURN: to RESUME program following original GOSUB (do NOT use without one)
; *** Handle "RE." or RETURN_token Command routine ***
L6A93:
        LD      HL,(STKGOS)     ; Old Stack Pointer
        LD      A,H             ; 0 means Not exist
        OR      L
        JP      Z,L7B53         ; to StoreDEthenASK_WHAT? if RETURN without GOSUB
        LD      SP,HL           ; else restore old Stack Pointer
        POP     HL
        LD      (STKGOS),HL     ; and the old STKGOS
        POP     HL
        LD      (CURRNT),HL     ; and the old CURReNT Line address
        POP     DE              ; restore Old Text pointer
        CALL    L6C04           ; do POPA level to restore old "FOR" or "GOSUB" params
        JP      L6460           ; to GETCHAR to Get Next Command

; ****** FOR: to START a LOOP by setting a VARIABLE to a BEGINNING value
; *** Handle "F." or FOR_token Command routine *** see also STEP, TO, and NEXT ***
L6AAB:
        CALL    L6C1F           ; do PUSHA to Save old "GOSUB" or "FOR" params
        CALL    L683C           ; do SETVAL to set the control Var.
        DEC     HL              ; HL is its address
        LD      (LOPVAR),HL     ; save that
        LD      HL,L6B0C        ; point at TOTOK token table
        JP      L6402           ; to EXEC to continue at TO, else ASK_WHAT?

; ****** TO: to set a TO value in a VARIABLE for ENDING value
; *** Handle "TO" or TO_token Command Routine *** see also FOR, STEP, and NEXT ***
L6ABB:
        CALL    L7BBF           ; do Vector to EVALEXP
        LD      (LOPLMT),HL     ; save that limit
        LD      HL,L6B16        ; point at STEPTOK token table
        JP      L6402           ; to EXEC to continue at STEP, else NOSTEP

; ****** STEP: to set a STEP increment value for a VARIABLE FOR loop
; *** Handle "S." or STEP_token Command Routine *** see also FOR, TO, and NEXT ***
L6AC7:
        CALL    L7BBF           ; do Vector to EVALEXP
        JR      L6ACF                   ; (+$03) to SETSTEP

; *** NOSTEP: from Last STEPTXT Command table failed stub ***
L6ACC:  LD      HL,$0001        ; preset step of 1
; ****** SETSTEP: to Set STEP value and Check for Previous Matching Loop subroutine ***
L6ACF:
        LD      (LOPINC),HL     ; save increment
        LD      HL,(CURRNT)     ; save CURReNT Line Number
        LD      (LOPLN),HL
        EX      DE,HL           ; and current Text Pointer
        LD      (LOPPT),HL
        LD      BC,$000A        ; 10 for quantum to dig into Stack
        LD      HL,(LOPVAR)     ; to find LOPVAR from last
        EX      DE,HL
        LD      H,B             ; Zero HL for ...
        LD      L,B
        ADD     HL,SP           ; Here is the Stack
        JR      L6AE9                   ; (+$01) to FR6 to Check OLD ones

; *** FR5: Loop for next Level ***
L6AE8:  ADD     HL,BC           ; each level is 10 deeper
; *** FR6: Check this Level against New LOOPVAR and DEACTIVATE any that match ***
L6AE9:  LD      A,(HL)          ; Get that Old LOPVAR
        INC     HL
        OR      (HL)
        JR      Z,L6B05                 ; (+$17) to FR7 if No more in it
        LD      A,(HL)
        DEC     HL
        CP      D               ; Same as this one?
        JR      NZ,L6AE8                ; (-$0b) to FR5 to Check next if Not
        LD      A,(HL)
        XOR     E               ; the other half too?
        JR      NZ,L6AE8                ; (-$0f) to FR5 to Check next if Not
        EX      DE,HL           ; Found one, Deactivate it
        LD      H,A
        LD      L,A
        ADD     HL,SP           ; Try to move SP
        LD      B,H
        LD      C,L
        LD      HL,$000A
        ADD     HL,DE
        CALL    L7BAA           ; do Vector to MVDN to Purge 10 words
        LD      SP,HL           ;  in the Stack.  Once is enough, so ...
; *** FR7: job done ***
L6B05:  LD      HL,(LOPPT)      ; restore DE
        EX      DE,HL
        JP      L6460           ; to GETCHAR to Get Next Command

; ********* TOTOK: for TO TOKEN and JUMP Command Table
; *** Like other TOKTXT tables but shortest ***
L6B0C:
        DB      $77 + $80       ; ($77) TO_token
        DW      L6ABB           ; to TO to set End value
; shorter than
        DB      'T'
        DB      'O' + $80       ; (2 chars) "TO" or "T."
        DW      L6ABB           ; to TO to set End value

        DB      $FF             ; end of table ***

; *** Location of (Last TOTOK Command table or) No TO found ***
; L6B14:
        DW      L7B53           ; address of StoreDEthenASK_WHAT?

; ********* STEPTOK: for STEP TOKEN and JUMP Command Table
; *** Like other TOKTXT tables but shorter ***
L6B16:
        DB      $75 + $80       ; ($75) TO_token
        DW      L6AC7           ; to STEP to set Increment value
; shorter than
        DB      'S','T','E'
        DB      'P' + $80       ; (text) "STEP" or "S."
        DW      L6AC7           ; to STEP to set Increment value

        DB      $FF             ; end of table ***

; *** Location of (Last STEPTOK Command table or) No STEP found ***
; L6B20:
          DW      L6ACC           ; address of NOSTEP text

; ****** NEXT: to ADD STEP to the VARIABLE and REPEAT LOOP if it is still less than the TO value
; *** Handle "N." or NEXT_token Command routine *** see also FOR, STEP, and TO ***
L6B22:
        CALL    L685A           ; do CHKSTRNG to test for Variable
        JP      C,L7B53         ; to StoreDEthenASK_WHAT? if No Variable given
        LD      (VARNXT),HL     ; Yes, save its address
; *** NX1: to PURGE all Levels that do NOT match Variable ***
L6B2B:  PUSH    DE              ; store Text pointer
        EX      DE,HL
        LD      HL,(LOPVAR)     ; get Variable in 'FOR'
        LD      A,H             ; 0 says never had one
        OR      L
        JP      Z,L7B54         ; to ASK_WHAT?thenSTOP if NEXT without FOR
        CALL    L7A2A           ; do COMP HL and DE to check them
        JR      Z,L6B43                 ; (+$09) to NX2 if OK they agree
        POP     DE              ; No agree, let's see
        CALL    L6C04           ; do POPA level to purge current loop
        LD      HL,(VARNXT)     ; and pop one level
        JR      L6B2B                   ; (-$18) to NX1 to Try again

; *** NX2: Come here when agreed ***
L6B43:  EX      DE,HL           ; DE = Variable address
        LD      A,(DE)          ; HL = (DE)
        LD      L,A
        INC     DE
        LD      A,(DE)
        LD      H,A
        EX      DE,HL           ; now DE = value
        LD      HL,(LOPINC)     ; Get increment
        PUSH    HL
        LD      A,H
        XOR     D               ; S = Sign of Differ
        LD      A,D             ; A = Sign of DE
        ADD     HL,DE           ; Add one step
        JP      M,L6B59         ; skip to NX3 if NEGATIVE (Cannot Overflow)
        XOR     H               ; May OVERFLOW
        JP      M,L6B7E         ; to NX5 if NEGATIVE and it DID
; *** NX3: with STEP added to LOOPVAR ***
L6B59:  EX      DE,HL
        LD      HL,(LOPVAR)     ; Put it back
        LD      A,E             ; Store DE word by HL
        LD      (HL),A
        INC     HL
        LD      A,D
        LD      (HL),A
        LD      HL,(LOPLMT)     ; HL = Limit
        POP     AF              ; Old HL
        OR      A               ; Examine Sign bit
        JP      P,L6B6B         ; to NX4 if POSITIVE Step > 0
        EX      DE,HL           ; Step < 0
; *** NX4: Compare with TO Limit ***
L6B6B:  CALL    L7A24           ; do CKHLDE to ChecK HL and DE
        POP     DE              ; restore Text pointer
        JR      C,L6B80                 ; (+$0f) to NX6 if Outside the Limit
        LD      HL,(LOPLN)      ; Within limit
        LD      (CURRNT),HL     ; Go back to the saved 'CURReNT'
        LD      HL,(LOPPT)      ; and the saved Text Pointer
        EX      DE,HL
        JP      L6460           ; to GETCHAR to Get Next Command

; *** NX5: Overflow, purge garbage in the Stack ***
L6B7E:  POP     HL
        POP     DE
; *** NX6: to Purge this loop ***
L6B80:  CALL    L6C04           ; do POPA level to restore old "FOR" or "GOSUB" params
        JP      L6460           ; to GETCHAR to Get Next Command

; ****** .PERIOD: for .REMarks and/or .COMments
; *** Handle '.' (no token) Command routine ***
L6B86:
        LD      HL,$0000        ; load with NULL pointer
        JR      L6B8E                   ; (+$03) to IF+3

; ****** IF: to CONTINUE execution of a COMMAND LINE only IF the EXPRESSION is TRUE
; *** Handle "I." or IF_token Command routine *** do NEXT LINE if inside a program ***
L6B8B:
        CALL    L7BBF           ; do Vector to EVALEXP
; *** IF+3:
L6B8E:  LD      A,H
        OR      L
        JP      NZ,L645A        ; to CONTINUE the SaMe Line if H or L is True
        CALL    L625B           ; else HL is False so do FNDSKP (LooK for CR)
        JP      NC,L6447        ; to RUNTSL if The Subsequent Line found
        JP      L61C3           ; to RSTART if no Next Line found

; ****** INPERR: on INPut ERRor (reprint the Prompt and Re-do the Input) routine
; Returns here after DISPlay error MeSsaGe finds a Negative Line Number flag ***
L6B9C:
        LD      HL,(STKINP)     ; restore old Stack Pointer
        LD      SP,HL
        POP     HL              ; and old 'CURReNT'
        LD      (CURRNT),HL
        POP     DE              ; and old Text pointer
        POP     DE              ; Redo Input
; ****** INPUT: to PRINT a '?' or optional PROMPT string and WAIT for NUMBERIC ENTRY
; *** Handle "IN." or INPUT_token Command routine ***
L6BA6:
        PUSH    DE              ; store in case of Error
        CALL    L7AB5           ; do QTSTG and Handle a QuoTed STrinG (to IP1 if OK)
        JR      L6BD1                   ; (+$25) to IP5 if Not

; *** IP1: on QTSTG printed ONLY! Yes, but followed by a M6IVariable? ***
        CALL    L685A           ; do CHKSTRNG to test for Variable
        JR      C,L6BC6                 ; (+$15) to IP3 if Not VRBL storage
; *** IP2: to Input Variable ***
L6BB1:  CALL    L6BE1           ; do IP7 to GET a LiNe get into BUFFER
        LD      DE,BUFFER       ; point at 160 character line BUFFER
        CALL    L7BBF           ; do Vector to EVALEXP input
        POP     DE              ; OK, get Old HL
        EX      DE,HL
        LD      A,E             ; Store DE word by HL
        LD      (HL),A
        INC     HL
        LD      A,D
        LD      (HL),A
        POP     HL              ; get old 'CURReNT'
        LD      (CURRNT),HL
        POP     DE              ; and old Text pointer
; *** IP3: to Check for more Items ***
L6BC6:  POP     AF              ; Purge junk in Stack
        TSTCC   COMMA,L6BCE     ; macroMATCHorSKIP (+$02) to IP4 to exit
        JR      L6BA6                   ; (-$28) back to Handle INPUT Command

; *** IP4: JPtoGetNextCommand to exit ***
L6BCE:  JP      L6460           ; to GETCHAR to Get Next Command

; *** IP5: if Not a "Prompt", is it really a Variable? ***
L6BD1:  PUSH    DE              ; store for Start of 'PRTCHS'
        CALL    L685A           ; do CHKSTRNG to test for Variable
        JR      NC,L6BDA                ; (+$03) to IP6 if a MEMORY location given
        JP      L7B53           ; else to StoreDEthenASK_WHAT?

; *** IP6: Yes, a Variable found, use its Name as Prompt ***
L6BDA:  LD      B,E             ; save position for End of 'PRTCHS'
        POP     DE
        CALL    L7AD2           ; do PRTCHS to PRinT CHaracterS as PROMPT
        JR      L6BB1                   ; (-$30) to IP2 Yes, Input Variable

; *** IP7: to Set up for NEXT LINE to GET a LiNe get into BUFFER ***
L6BE1:  POP     BC              ; restore Return Address
        PUSH    DE              ; store Text pointer in case of Error
        EX      DE,HL
        LD      HL,(CURRNT)     ; also store 'CURReNT'
        PUSH    HL
        LD      HL,L6BA6        ; point at Handle INPUT Command routine
        LD      (CURRNT),HL     ; a Negative ?? Line number used as a flag
        LD      HL,$0000        ; Save SP too
        ADD     HL,SP
        LD      (STKINP),HL
        PUSH    DE              ; store old HL
        PUSH    BC              ; re-store Return Address
        LD      A,' '           ; 32 ($20) ascii 'SPACE' after VaRiaBLe
        JP      L6288           ; to NEXTLINE to continue INPUT

; ****** NOTCMD: finalize here after searching TOKTXT table(s) and NOT finding a CoMmanD ***
L6BFC:
        LD      A,(DE)
        CP      CR              ; Is it 13 ($0D) for end-of-line marker?
        JR      Z,L6BCE                 ; (-$33) Yes, to IP4 to JPtoGetNextCommand
        JP      L7B53           ; No, to StoreDEthenASK_WHAT?

; ****** POPA: Un-Stacks the "FOR" or "GOSUB" variable save area from the Stack ***
L6C04:
        POP     BC              ; unstore Return Address
        POP     HL              ; unstore LOoP VARiable
        LD      (LOPVAR),HL     ; but LOPVAR = $0000 means No more
        LD      A,H
        OR      L
        JR      Z,L6C1D                 ; (+$10) to PPRET if ZERO go return
        POP     HL              ; Found LOPVAR, restore others
        LD      (LOPINC),HL
        POP     HL
        LD      (LOPLMT),HL
        POP     HL
        LD      (LOPLN),HL
        POP     HL
        LD      (LOPPT),HL
; *** PPRET: to exit ***
L6C1D:  PUSH    BC              ; re-store Return Address
        RET

; ****** PUSHA: Stacks the "FOR" or "GOSUB" variable save area into the Stack ***
L6C1F:
        LD      HL,STKLMT       ; point to $6DEC STacK LiMiT (bottom end of Z80 stack)
        POP     BC              ; unstore Return Address
        AND     A               ; clear CARRY flag to find difference
        SBC     HL,SP           ; is Stack near the top?
        JP      NC,L7B89        ; to StoreDEthenSAY_SORRY if Yep, no room on the Stack
; else save Loop Variables
        LD      HL,(LOPVAR)     ; but if LOPVAR is $0000 that will be all
        LD      A,H
        OR      L
        JR      Z,L6C43                 ; (+$13) exit to PURET if LOPVAR is NULL
        LD      HL,(LOPPT)      ; else more to save
        PUSH    HL
        LD      HL,(LOPLN)
        PUSH    HL
        LD      HL,(LOPLMT)
        PUSH    HL
        LD      HL,(LOPINC)
        PUSH    HL
        LD      HL,(LOPVAR)
; *** PURET: to exit ***
L6C43:  PUSH    HL              ; store LOoP VARiable
        PUSH    BC              ; re-store Return Address
        RET

; ****** =PX(): to Return Color of selected PiXel on Screen
; *** Handle "PX" (no token) Function routine ***
L6C46:
        TSTC    '(',L6C8F       ; macroMATCHorSKIP (+$44) on open paren else JP_ASK_WHAT6
        PUSH    BC
        CALL    L7BBF           ; do Vector to EVALEXP
        PUSH    HL              ; store Y value
        TSTCC   COMMA,L6C8F     ; macroMATCHorSKIP (+$3A) to JP_ASK_WHAT6
        CALL    L7BBF           ; do Vector to EVALEXP
        TSTC    ')',L6C8F       ; macroMATCHorSKIP (+$32) on close paren else JP_ASK_WHAT6
        POP     BC
        PUSH    DE              ; store text pointer
        LD      D,L             ; D = Y
        LD      E,C             ; E = X
        CALL    L6C6A           ; do GETPIX to GET PIXel color
        LD      L,A
        LD      H,$00           ; sign extend value
        POP     DE
        POP     BC
        RET

; *** GETPIX: read Color value at RELative Screen location (A = 0 to 3, or 4 for error) ***
L6C6A:  CALL    L7211           ; do R2ACLP for Relative to ABSolute convert with CLiPping
        LD      B,A
        LD      A,$04
        RET     C               ; conditional return a 4 if OUTSIDE window
        INC     B
        LD      A,(HL)          ; get Byte from Screen
L6C73:  RLCA
        RLCA
        DJNZ    L6C73                   ; (-$04) loop until Pixel in position
        AND     00000011B       ; mask with $03 for desired Pixel only
        RET

; ****** GETARGS: to GET all ARGumentS (Everybody JUMPs here)
; *** with A = Number of EXPRessions to get and PUSH onto the Stack ***
L6C7A:
        PUSH    HL              ; store RETurn address (once for each A)
        PUSH    AF
        CALL    L7BBF           ; do Vector to EVALEXP
        POP     AF
        PUSH    AF
        DEC     A
        JR      Z,L6C89                 ; (+$05) No Comma if last ARGument
        TSTCC   COMMA,L6C8F     ; macroMATCHorSKIP (+$06) to JP_ASK_WHAT6
L6C89:  POP     AF
        EX      (SP),HL         ; put ARGument onto Stack (HL is RETurn)
        DEC     A
        JR      NZ,L6C7A                ; (-$14) go thru loop A times
        JP      (HL)            ; RETurn to passed xxxBACK Label

; *** JP_ASK_WHAT6: ***
L6C8F:  JP      L7B53           ; to StoreDEthenASK_WHAT?

; ****** POINT: to DRAW a 1 x 1 BOX at the Screen Offsets in COLOR Option
; *** Handle "PO." or POINT_token Command routine *** DRAWPX also used by LIN.e and CI.rcle ***
L6C92:
        LD      A,$03
        LD      HL,L6C9A        ; point to PNTBACK for fake RETurn
        JP      L6C7A           ; to GETARGS from next 3 EXPRessions

; *** PNTBACK: with X location, Y location, and color Mode on the STACK ***
L6C9A:
        POP     HL              ; unstore arg3 for color Mode
        LD      A,L
        POP     HL              ; unstore arg2 for Y location
        POP     BC              ; unstore arg1 for X location
        PUSH    DE              ; store text pointer
        LD      D,L             ; D = Y
        LD      E,C             ; E = X
        CALL    L6CA8           ; do DRAWPX to put pixel on screen
        POP     DE              ; restore text pointer
        JP      L6460           ; to GETCHAR to Get Next Command

; ****** DRAWPX: to DRAW a PiXel onscreen at XY in DE, by Color MODE in A routine ***
L6CA8:
        BIT     2,A             ; is color Mode is greater than 0 through 3
        JR      NZ,L6CCB                ; (+$1f) to PLOP if 4 through 7
        RLCA                    ; else shift Color up
        RLCA
        AND     11111100B       ; mask with $FC for ON color and ignored bits
        OUT     (XPAND),A       ; write to outport 25 ($19) for eXPAND register
        BIT     5,A             ; was bit 3 ?? undefined ??
        JR      NZ,L6CBE                ; (+$08) skip if ZERO flag cleared
        CALL    L7211           ; do R2ACLP for Relative to ABSolute convert with CLiPping
        RET     C               ; conditional return if outside window
        OR      00101000B       ; mix in $28 to set bits 3 and 5 for XOR and EXPAND
        JR      L6CC4                   ; (+$06) to continue

L6CBE:  CALL    L7211           ; do R2ACLP for Relative to ABSolute convert with CLiPping
        RET     C               ; conditional return if outside window
        OR      00011000B       ; mix in $18 to set bits 3 and 4 for OR and EXPAND
L6CC4:  OUT     (MAGIC),A       ; write to outport 12 ($0C) for MAGIC register
        RES     6,H             ; mask ABSolute address with 10111111 11111111 word
        LD      (HL),$80        ; set 1 pixel to eXPAND (may also be SHIFTed 0 to 3)
        RET

L6CCB:  BIT     3,A             ; for ?? undefined ??
        JR      NZ,L6CF8                ; (+$29) to ?? if ZERO flag cleared
        PUSH    BC              ; why ??
L6CD0:  OUT     (XPAND),A       ; write to outport 25 ($19) for eXPAND register
        LD      A,00001000B     ; set $08 for eXPAND only, and
        OUT     (MAGIC),A       ; write to outport 12 ($0C) for MAGIC register
        LD      (WASTE),A       ; MAGIC write to $0FFF and read back the result
        LD      A,(NORMEM + WASTE)
        LD      B,A             ; save first FLUSH result
        CALL    L7211           ; do R2ACLP for Relative to ABSolute convert with CLiPping
        JR      C,L6CF6                 ; (+$14) exit if outside window
        OR      00001000B       ; mix in $08 for eXPAND only, and
        OUT     (MAGIC),A       ; write to outport 12 ($0C) for MAGIC register
        LD      A,10001100B     ; set $8C for unused ?? and ON color = FC
        OUT     (XPAND),A       ; write to outport 25 ($19) for eXPAND register
        LD      (WASTE),A       ; MAGIC write to $0FFF and read back the result
        LD      A,(NORMEM + WASTE)
        LD      C,A             ; save second FLUSH result
        LD      A,B             ; result of first FLUSH
        XOR     (HL)            ; toggle with Screen memory location
        AND     C               ; mask with result of second FLUSH
        XOR     (HL)            ; toggle with Screen memory location again
        LD      (HL),A          ; store PLOPped pixel to Screen location
L6CF6:  POP     BC              ; exit (why was BC saved ??)
        RET

L6CF8:  PUSH    BC              ; why ??
        AND     00000011B       ; mask with $03 for Color only
        LD      C,A             ; save new color
        CALL    L6C6A           ; do GETPIX to GET old PIXel color
        CP      C               ; is NEW pixel less than OLD pixel
        JR      NC,L6CF6                ; (-$0c) exit if less or equal
        LD      A,C             ; else NEW pixel color is greater than OLD
        JR      L6CD0                   ; (-$35) to continue with PLOP of pixel

; ****** CIRCLE: to DRAW a ROUND-ish OVAL at the Screen OFFSETs of RADIUS size in COLOR Option
; *** Handle "CI." or CIRCLE_token Command routine ***
L6D05:
        LD      A,$04
        LD      HL,L6D0D        ; point at CRCLBACK for fake RETurn
        JP      L6C7A           ; to GETARGS from next 4 EXPRessions

; *** CRCLBACK: with X, Y locations, RADIUS, and color Mode on the STACK ***
L6D0D:
        PUSH    IY              ; (SP offsets 0 and 1 used)
        LD      IY,$0000        ; load with NULL pointer
        ADD     IY,SP           ; reads Stack Pointer into IY
        PUSH    DE              ; (does not affect IY, still points at ARGs)
        LD      HL,$0001
        LD      ($8096),HL      ; write to 2nd BYTE of CIRCLE command variables ??
        DEC     HL
        LD      E,(IY+$04)      ; indexed read Radius lo (from 5th byte of Stack) into E
        LD      D,(IY+$05)      ; indexed read Radius hi (from 6th byte of Stack) into D
        PUSH    DE              ; store Radius
        DEC     DE
        CALL    L6DDD           ; do CIRCLEE with Radius - 1
        EX      DE,HL
        CALL    L6E0E           ; do COMPHL to Two's COMPlement HL (really to DE)
        EX      DE,HL
        CALL    L6DDD           ; do CIRCLEE with Radius - 1
        POP     HL              ; restore Radius
        ADD     HL,HL
        DEC     HL              ; (Radius times 2) - 1
        LD      ($8098),HL      ; write to 4th BYTE of CIRCLE command variables ??
        DEC     HL              ; (Radius times 2) - 2
        LD      ($809A),HL      ; write to 6th BYTE of CIRCLE command variables ??
; *** CIRCLEA:
L6D3A:  LD      HL,($809A)      ; read 6th BYTE of CIRCLE command variables ??
        ADD     HL,HL           ; Double ((Radius times 2) - 2)
        BIT     7,H
        JR      NZ,L6D5E                ; (+$1c) to CIRCLEB if ZERO flag cleared
        LD      DE,($8098)      ; read 4th BYTE of CIRCLE command variables ??
        AND     A
        SBC     HL,DE
        BIT     7,H
        JR      NZ,L6D76                ; (+$29) to CIRCLEC if ZERO flag cleared
        LD      HL,($8096)      ; read 2nd BYTE of CIRCLE command variables ??
        INC     HL
        INC     HL
        LD      ($8096),HL      ; write to 2nd BYTE of CIRCLE command variables ??
        EX      DE,HL
        LD      HL,($809A)      ; read 6th BYTE of CIRCLE command variables ??
        AND     A
        SBC     HL,DE
        JR      L6D8F                   ; (+$31) to CIRCLEX

; *** CIRCLEB:
L6D5E:  LD      DE,($8096)      ; read 2th BYTE of CIRCLE command variables ??
        ADD     HL,DE
        BIT     7,H
        JR      Z,L6D76                 ; (+$0f) to CIRCLEC if ZERO flag is set ??
        LD      HL,($8098)      ; read 4th BYTE of CIRCLE command variables ??
        DEC     HL
        DEC     HL
        LD      ($8098),HL      ; write to 4th BYTE of CIRCLE command variables ??
        EX      DE,HL
        LD      HL,($809A)      ; read 6th BYTE of CIRCLE command variables ??
        ADD     HL,DE
        JR      L6D8F                   ; (+$19) to CIRCLEX

; *** CIRCLEC:
L6D76:  LD      HL,($8096)      ; read 2nd BYTE of CIRCLE command variables ??
        INC     HL
        INC     HL
        LD      ($8096),HL      ; write to 2nd BYTE of CIRCLE command variables ??
        EX      DE,HL
        LD      HL,($8098)      ; read 4th BYTE of CIRCLE command variables ??
        DEC     HL
        DEC     HL
        LD      ($8098),HL      ; write to 4th BYTE of CIRCLE command variables ??
        LD      BC,($809A)      ; read 6th BYTE of CIRCLE command variables ??
        ADD     HL,BC
        AND     A
        SBC     HL,DE
; *** CIRCLEX: to EXit ***
L6D8F:  LD      ($809A),HL      ; write to 6th BYTE of CIRCLE command variables ??
        LD      HL,($8098)      ; read 4th BYTE of CIRCLE command variables ??
        DEC     HL
        DEC     HL
        BIT     7,H
        JR      Z,L6DB7                 ; (+$1c) to CIRCLED if ZERO flag is set ??
        LD      DE,$0000        ; load with NULL pointer
        LD      L,(IY+$04)      ; indexed read Radius lo (from 5th byte of Stack) into L
        LD      H,(IY+$05)      ; indexed read Radius hi (from 6th byte of Stack) into H
        CALL    L6DDD           ; do CIRCLEE
        CALL    L6E0E           ; do COMPHL to Two's COMPlement HL
        CALL    L6DDD           ; do CIRCLEE
        POP     DE              ; restore environment
        POP     IY
        POP     HL              ; unstore 4 ARGuments
        POP     HL
        POP     HL
        POP     HL
        JP      L6460           ; to GETCHAR to Get Next Command

; *** CIRCLED:
L6DB7:  LD      HL,($8098)      ; read 4th BYTE of CIRCLE command variables ??
        CALL    L6E06           ; do CIRCLEF to HALVE HL for ?? / 2
        PUSH    HL
        EX      DE,HL
        LD      HL,($8096)      ; read 2nd BYTE of CIRCLE command variables ??
        CALL    L6E06           ; do CIRCLEF to HALVE HL for ?? / 2
        CALL    L6DDD           ; do CIRCLEE
        EX      DE,HL
        CALL    L6E0E           ; do COMPHL to Two's COMPlement HL
        EX      DE,HL
        CALL    L6DDD           ; do CIRCLEE
        CALL    L6E0E           ; do COMPHL to Two's COMPlement HL
        CALL    L6DDD           ; do CIRCLEE
        POP     DE
        CALL    L6DDD           ; do CIRCLEE
        JP      L6D3A           ; to CIRCLEA to continue

; *** CIRCLEE:
L6DDD:  PUSH    HL
        PUSH    DE
        LD      C,(IY+$08)      ; indexed read X loc lo (from 9th byte of Stack) into C
        LD      B,(IY+$09)      ; indexed read X loc hi (from 10th byte of Stack) into B
        ADD     HL,BC
        LD      A,L
        RLCA
        LD      A,H
        ADC     A,$00
        JR      NZ,L6E03                ; (+$16) to CIRCLER if ZERO flag cleared
        EX      DE,HL
        LD      C,(IY+$06)      ; indexed read Y loc lo (from 7th byte of Stack) into C
        LD      B,(IY+$07)      ; indexed read Y loc hi (from 8th byte of Stack) into B
        ADD     HL,BC
        LD      A,L
        RLCA
        LD      A,H
        ADC     A,$00
        JR      NZ,L6E03                ; (+$07) to CIRCLER if ZERO flag cleared
        LD      D,L
        LD      A,(IY+$02)      ; indexed read Color Mode lo (from 3rd byte of Stack)
        CALL    L6CA8           ; do DRAWPX to put pixel on screen
; *** CIRCLER: to Return ***
L6E03:  POP     DE
        POP     HL
        RET

; *** CIRCLEF: to HALVE HL (always Positive) subroutine ***
L6E06:  AND     A               ; clear CARRY flag
; ****** HALVEHL: and Set bit 15 to Carry flag subroutine ***
L6E07:
        LD      A,H
        RRA
        LD      H,A             ; divide H by 2 with Carry out
        LD      A,L
        RRA
        LD      L,A             ; divide L by 2 with Carry in
        RET

; ****** COMPHL: to find the Two's COMPlement of HL subroutine***
L6E0E:
        LD      A,H
        CPL                     ; invert contents of ACCUM
        LD      H,A
        LD      A,L
        CPL                     ; invert contents of ACCUM
        LD      L,A             ; HL is 1's complemented
        INC     HL              ; Now it's 2's complemented
        RET

; ****** SCROLL: to MOVE an AREA of the Screen UP or DOWN
; *** Handle "SC." or SCROLL_token Command routine ***
L6E16:
        CALL    L6E1C           ; do SCROLLA (for real RETurn)
        JP      L6460           ; to GETCHAR to Get Next Command

; *** SCROLLA: (set up for a RETurn instead of Exit to Get Next Command) ***
L6E1C:  LD      A,$05
        LD      HL,L6E24        ; point at SCRLBACK for fake RETurn
        JP      L6C7A           ; to GETARGS from next 5 EXPRessions

; *** SCRLBACK: with X, Y locations, Width, Height, and Distance on the STACK ***
L6E24:
        PUSH    IY              ; (SP offsets 0 and 1 used)
        LD      IY,$0000        ; load with NULL pointer
        ADD     IY,SP           ; reads Stack Pointer into IY
        PUSH    DE              ; (does not affect IY, still points at ARGs)
        CALL    L7074           ; do INSIDE for window tests
        JR      C,L6E80                 ; (+$4e) to SCROLLR if Not Inside
        LD      A,(IY+$06)      ; indexed read Width lo (from 7th byte of Stack)
        ADD     A,$03           ; round up (Width + 3) / 4
        RRCA
        RRCA
        AND     00111111B       ; mask $3F to clean up stray bits
        LD      C,A             ; and save as BYTE Count
        LD      A,(IY+$02)      ; indexed read Distance lo (from 3rd byte of Stack)
        AND     A               ; set flags for Direction test
        JR      Z,L6E80                 ; (+$3e) to SCROLLR to Return if Distance is 0
        LD      DE,$FFD8        ; default -BYTESPL for Scroll UP 1 scanline
        LD      B,(IY+$04)      ; indexed read Height lo (from 5th byte of Stack) into B
        LD      A,(IY+$08)      ; indexed read Y location lo (from 9th byte of Stack)
        JP      M,L6E53         ; test to skip to SCROLLB if NEGATIVE Direction
        LD      DE,$0028        ; else POSITIVE BYTESPL for Scroll DOWN 1 scanline
        ADD     A,B
        DEC     A               ; and Y location up one line from BOTTOM of area
; *** SCROLLB:
L6E53:  DEC     B               ; Height - 1
        JR      Z,L6E80                 ; (+$2a) to SCROLLR to Return if Height is 0
        PUSH    DE
        LD      D,A
        LD      E,(IY+$0A)      ; indexed read X loc lo (from 11th byte of Stack) into E
        CALL    L7236           ; do REL6ABS to get ABSolute Address from X and Y OFFsets
        POP     DE
        LD      A,(IY+$02)      ; indexed read Distance lo (from 3rd byte of Stack) again
        CALL    L720C           ; do SABS to Set ABSoulute
; *** AGAIN: repeat 1-scanline Scrolls for Distance in A ***
L6E65:  PUSH    BC
        PUSH    HL
L6E67:  PUSH    BC
        PUSH    DE
        LD      B,$00
        EX      DE,HL
        ADD     HL,DE           ; +/- BYTESPL up or down a scanline
        PUSH    HL
        LDIR                    ; Scroll it !! copy for C BYTES wide
        POP     HL
        POP     DE
        POP     BC
        DJNZ    L6E67                   ; (-$0e) loop each scanline for Height - 1
; *** BLANK: to Blank final line (at Top or Bottom of area) ***
L6E75:  LD      (HL),$00        ; erase first (Left corner) byte
        INC     HL
        DEC     C
        JR      NZ,L6E75                ; (-$06) loop BLANK for C BYTES wide
        POP     HL
        POP     BC
        DEC     A
        JR      NZ,L6E65                ; (-$1b) loop AGAIN for Distance to Scroll
; *** SCROLLR: to SCROLL Return ***
L6E80:  POP     DE
        POP     IY
        POP     HL
        POP     HL
        POP     HL
        POP     HL
        POP     HL
        RET

; ****** SNAP: to take a SNAPSHOT of an AREA of the Screen and STORE it in a MEMORY block
; *** Handle "S." or SNAP_token Command routine *** needs (WIDTH/4 rounded up) x HEIGHT + 4 bytes ***
L6E89:
        LD      A,$04           ; (Storage address handled separate)
        LD      HL,L6E91        ; point at SNAPBACK for fake RETurn
        JP      L6C7A           ; to GETARGS from next 4 EXPRessions

; *** SNAPBACK: with X, Y Screen locations, Width, and Height on the STACK ***
L6E91:  TSTCC   COMMA,L6F05     ; macroMATCHorSKIP (+$6F) to JP_ASK_WHAT7
        CALL    L6853           ; do ADDRESSorASK_WHAT?
        PUSH    HL              ; (SP offsets 2 and 3 used) store Memory Location
        PUSH    IY              ; (SP offsets 0 and 1 used)
        LD      IY,$0000        ; load with NULL pointer
        ADD     IY,SP           ; reads Stack Pointer into IY
        PUSH    DE              ; (does not affect IY, still points at ARGs)
        CALL    L7074           ; do INSIDE for window tests
        JR      C,L6F24                 ; (+$7c) to SNAPEX if Not Inside
        PUSH    IX
        LD      A,(IY+$06)      ; indexed read Width lo (from 7th byte of Stack)
        LD      L,(IY+$02)      ; indexed read Address lo (from 3rd byte of Stack) into L
        LD      H,(IY+$03)      ; indexed read Address hi (from 4th byte of Stack) into H
        LD      (HL),A          ; write Width to Block+$00
        INC     HL
        LD      (HL),$00        ; sign extend into Block+$01
        INC     HL
        ADD     A,$03           ; round up (Width + 3) / 4
        RRCA
        RRCA
        AND     00111111B       ; mask $3F to clean up stray bits
        LD      E,A             ; and save as BYTE Count
        LD      D,(IY+$04)      ; indexed read Height lo (from 5th byte of Stack) into D
        LD      (HL),D          ; write Height to Block+$02
        INC     HL
        LD      (HL),$00        ; sign extend into Block+$03
        INC     HL
        PUSH    HL
        POP     IX              ; get Block+$04 into IndeX for Data start
        PUSH    DE              ; store Height and Bytes
        LD      E,(IY+$0A)      ; indexed read X loc lo (from 11th byte of Stack) into E
        LD      A,(IY+$08)      ; indexed read Y location lo (from 9th byte of Stack)
        ADD     A,D             ; set Y location up one line from BOTTOM of area
        DEC     A
        LD      D,A
        CALL    L7236           ; do REL6ABS to get ABSolute Address from X and Y OFFsets
        PUSH    HL
        POP     IY              ; get Starting Screen address into Index Y
        LD      C,A             ; save Offset value
        POP     DE              ; restore Height and Bytes
        JR      Z,L6F08                 ; (+$2a) to GETSNAP if Offset is ZERO
; *** OUTER: get Height count of scanlines from Screen to Memory ***
L6EDE:  PUSH    DE
        PUSH    IY
        LD      H,(IY+$00)      ; indexed read First (Left side) BYTE of Screen data into H
; *** MIDDLE: get one scanline worth of Screen Data into Memory ***
L6EE4:  INC     IY
        LD      D,(IY+$00)      ; indexed read Next BYTE of Screen data into D
        LD      L,D             ; to shift into H while old data shifts out
        LD      B,C             ; Offset 1 to 3 for number of pixel shifts
; *** INNER: shift Data over by Offset (this goes slow) ***
L6EEB:  ADD     HL,HL           ; Keep quadrupling HL until B = 0
        ADD     HL,HL
        DJNZ    L6EEB                   ; (-$04) loop INNER to shift L up into H
        LD      (IX+$00),H      ; indexed write Shifted BYTE of Memory from H
        LD      H,D             ; old Next BYTE becomes Current Screen BYTE
        INC     IX              ; Next Memory location to store into
        DEC     E
        JR      NZ,L6EE4                ; (-$14) loop MIDDLE for BYTES wide
        POP     IY
        LD      DE,$0028        ; add BYTESPL for next scanline
        ADD     IY,DE
        POP     DE
        DEC     D
        JR      NZ,L6EDE                ; (-$25) loop OUTER for Height scanlines
        JR      L6F22                   ; (+$1d) to GETEX to exit

; *** JP_ASK_WHAT7: ***
L6F05:  JP      L7B53           ; to StoreDEthenASK_WHAT?

; *** GETSNAP: to GET the SNAP data into Memory location (if Byte ALIGNED to Screen only)
; with D = Height, E = Width in BYTES, IX = Memory, and IY = ABSolute Screen location ***
L6F08:  LD      BC,$0028        ; hold BYTESPL for next scanline
; *** GETOUTR: outer loop ***
L6F0B:  LD      A,E             ; for SNAP Width in Bytes
        PUSH    IY
; *** GETINNR: inner loop ***
L6F0E:  LD      L,(IY+$00)      ; indexed read a BYTE of Screen data into L
        LD      (IX+$00),L      ; indexed write BYTE to Storage address from L
        INC     IX              ; Next Memory location to store into
        INC     IY              ; Next Screen location to read from
        DEC     A
        JR      NZ,L6F0E                ; (-$0d) loop GETINNR for next Byte
        POP     IY
        ADD     IY,BC           ; add BYTESPL for next scanline
        DEC     D
        JR      NZ,L6F0B                ; (-$17) loop GETOUTR for next Scanline
; *** GETEX: to EXit ***
L6F22:  POP     IX              ; restore environment
; *** SNAPEX: to EXit ***
L6F24:  POP     DE              ; restore environment
        POP     IY
        POP     HL              ; unstore 5 ARGuments
        POP     HL
        POP     HL
        POP     HL
        POP     HL
        JP      L6460           ; to GETCHAR to Get Next Command

; ****** SHOW: to DISPLAY a previously SNAPped image at Screen OFFSETs from a MEMORY block
; *** Handle "SH." or SHOW_token Command routine *** WIDTH and HEIGHT are stored in the BLOCK ***
L6F2F:
        LD      A,$03           ; (Memory address handled separate)
        LD      HL,L6F37        ; point at SHOWBACK for fake RETurn
        JP      L6C7A           ; to GETARGS from next 3 EXPRessions

; *** SHOWBACK: with X, Y Screen locations, and Show Mode on the STACK ***
L6F37:  TSTCC   COMMA,L6F41     ; macroMATCHorSKIP (+$05) to JP_ASK_WHAT8
        CALL    L6853           ; do ADDRESSorASK_WHAT?
        JR      L6F44                   ; (+$03) to SHOWSNAP (if valid, else garbage)

; *** JP_ASK_WHAT8: ***
L6F41:  JP      L7B53           ; to StoreDEthenASK_WHAT?

; *** SHOWSNAP: to SHOW the SNAP but ONLY if it fits ENTIRELY inside the current GRaphics Window
; with HL = SNAP address, (SP offsets will be 8 and 9) = Y, (SP offsets will be 10 and 11) = X ***
L6F44:  POP     BC              ; unstore Show Mode setting
        LD      A,C
        LD      B,$00
        LD      C,(HL)          ; read SNAP Width lo byte
        PUSH    BC              ; (SP offsets 6 and 7 used) store Width word
        INC     HL
        INC     HL
        LD      C,(HL)          ; read SNAP Height lo byte
        PUSH    BC              ; (SP offsets 4 and 5 used) store Height word
        PUSH    DE              ; (SP offsets 2 and 3 used) store Text pointer
        PUSH    IY              ; (SP offsets 0 and 1 used)
        LD      IY,$0000        ; load with NULL pointer
        ADD     IY,SP           ; reads Stack Pointer into IY
        PUSH    DE              ; (does not affect IY, still points at ARGs)
        PUSH    HL              ; store pointer to SNAP Height lo
        PUSH    AF              ; store Show Mode
        PUSH    HL              ; store pointer to SNAP Height lo again
        CALL    L7074           ; do INSIDE for window tests
        POP     HL              ; restore one pointer to SNAP Height lo
        JR      C,L6FA6                 ; (+$45) to SHOWEX if Not Inside
        LD      A,(IY+$04)      ; indexed read Height lo (from 5th byte of Stack)
        CP      (HL)            ; has INSIDE changed Height to fit Window ?
        JR      NZ,L6FA6                ; (+$3f) to SHOWEX if too Tall to Show all
        LD      B,A             ; save Height lo
        DEC     HL              ; point at SNAP Width lo
        DEC     HL
        LD      A,(IY+$06)      ; indexed read Width lo (from 7th byte of Stack)
        CP      (HL)            ; has INSIDE changed Width to fit Window ?
        JR      NZ,L6FA6                ; (+$36) to SHOWEX if too Wide to Show all
        ADD     A,$03           ; round up (Width + 3) / 4
        RRCA
        RRCA
        AND     00111111B       ; mask $3F to clean up stray bits
        LD      C,A
        LD      A,(IY+$08)      ; indexed read Y location lo (from 9th byte of Stack)
        ADD     A,B             ; set Y location up one line from BOTTOM of area
        DEC     A
        LD      D,A
        LD      E,(IY+$0A)      ; indexed read X loc lo (from 11th byte of Stack) into E
        CALL    L7236           ; do REL6ABS to get ABSolute Address from X and Y OFFsets
        LD      D,A             ; save Offset value
        POP     AF              ; restore Show Mode
        RLCA                    ; times 16 to shift up to hi nibble
        RLCA
        RLCA
        RLCA
        AND     00110000B       ; mask with $30 for XOR/OR bits only [NO FLOP !!]
        OR      D               ; mix in SHIFT Offset value
        OUT     (MAGIC),A       ; write to outport 12 ($0C) for MAGIC register
        RES     6,H             ; mask ABSolute address with 10111111 11111111 word
        POP     DE              ; restore other pointer to SNAP Height lo
        INC     DE              ; point at First Data byte
        INC     DE
        EX      DE,HL           ; now HL = Data byte, DE = Screen Address
; *** SHOWLP: put Height count of scanlines from Memory to Screen ***
L6F94:  XOR     A               ; clear Accum first
        PUSH    BC              ; store Height and Width
        PUSH    DE              ; store Starting address
        LD      B,A             ; copy only C bytes from HL to DE
        LDIR
        LD      (DE),A          ; write an extra byte (at Right side)
        POP     DE              ; restore Starting address
        EX      DE,HL           ; and move Down a scanline
        LD      C,BYTEPL        ; 40 (# OF BYTES / LINE)
        ADD     HL,BC
        EX      DE,HL
        POP     BC              ; restore Height and Width
        DJNZ    L6F94                   ; (-$10) to SHOWLP for next Scanline
        JR      L6FA8                   ; (+$02) skip to RESTORE

; *** SHOWEX: to EXit ***
L6FA6:  POP     AF              ; restore environment
        POP     AF
; *** RESTORE: to exit ***
L6FA8:  POP     DE              ; restore environment
        POP     IY
        POP     HL              ; unstore 5 ARGuments
        POP     HL
        POP     HL
        POP     HL
        POP     HL
        JP      L6460           ; to GETCHAR to Get Next Command

; ****** BOX: to DRAW a filled RECTANGLE at Screen OFFSETs of WIDTH and HEIGHT in COLOR Option
; *** Handle "BO." or BOX_token Command routine *** Clipping is done if BOX exceeds the Screen ***
L6FB3:
        CALL    L6FB9           ; do BOXA (for real RETurn)
        JP      L6460           ; to GETCHAR to Get Next Command

; *** BOXA: (set up for a RETurn instead of EXit to Get Next Command)
L6FB9:  LD      A,$05
        LD      HL,L6FC1        ; point at BOXBACK for fake RETurn
        JP      L6C7A           ; to GETARGS from next 5 EXPRessions

; *** BOXBACK: with X, Y Screen locations, Width, Height, and color Mode on the STACK
; also entry point for SHOCUR to SHOw CURsor ***
L6FC1:
        PUSH    IY              ; (SP offsets 0 and 1 used)
        LD      IY,$0000        ; load with NULL pointer
        ADD     IY,SP           ; reads Stack Pointer into IY
        PUSH    DE              ; (does not affect IY, still points at ARGs)
        CALL    L7074           ; do INSIDE for window tests
        JR      C,L703E                 ; (+$6f) to BOXRET if Not Inside
        LD      C,(IY+$02)      ; indexed read Color Mode lo (from 3rd byte of Stack) into C
        LD      A,C
        AND     A               ; draw Nothing if Color Mode = 0
        JR      Z,L703E                 ; (+$68) to BOXRET if ZERO flag is set
        AND     00000100B       ; mask with $04 for 0 = XOR, 4 = PLOP
        LD      (GRFCTL),A      ; write to GRaFics ConTroL for LINE command
        LD      A,C             ; get Color Mode lo byte again
        AND     00000011B       ; mask with $03 for Color only
        LD      C,A
        LD      B,$00           ; sign extend
        LD      HL,L718D        ; point at TBLOF55X for Color bytes
        ADD     HL,BC
        LD      A,(HL)          ; lookup either $00, $55, $AA, or $FF
        LD      (PIXVAL),A      ; write Color BYTE to PIXel VALue
        LD      E,(IY+$06)      ; indexed read Width lo (from 7th byte of Stack) into E
; *** BOXB: loop to draw Stripes ***
L6FEC:  LD      A,E             ; read remaining Width
        AND     A
        JR      Z,L703E                 ; (+$4e) to BOXRET if ZERO Width
        LD      A,(IY+$0A)      ; indexed read X location lo (from 11th byte of Stack)
        AND     00000011B       ; mask with $03 for Offset only
        CP      $01             ; (ie. -79 and 77 both Byte Aligned)
        JR      NZ,L7007                ; (+$0e) to BOXC if NOT Offset 1
        LD      A,E             ; read remaining Width again
        CP      $04             ; do Last stripe if less than full Byte left
        JR      C,L7032                 ; (+$34) to BOXH if CARRY flag is set
        LD      C,$FF           ; else do a full Byte
; !!! start  of 2nd 4K  EPROM !!!
        CALL    L7047           ; do OVRHERE to Draw a STRIPE
        LD      D,$04           ; and get ready for next one
        JR      L7026                   ; (+$1f) to BOXG

; *** BOXC: if NOT Byte Aligned ***
L7007:  DEC     A               ; change X Offset to 1 through 3
        AND     $03
        LD      C,A             ; and then to 3 through 1
        LD      A,$04
        SUB     C
        CP      E               ; is the remaining Width more than that
        JR      C,L7012                 ; (+$01) skip to BOXD if CARRY flag is set
        LD      A,E             ; else just do the Width left
; *** BOXD:
L7012:  LD      B,A             ; Stripe width 3 through 1
        LD      D,A             ; Stripe width again
        XOR     A
; *** BOXE: to make Mask the Stripe width needed ***
L7015:  RRCA                    ; rotate Right one pixel
        RRCA
        OR      11000000B       ; set 192 ($C0) to Left-most pixel
        DJNZ    L7015                   ; (-$06) loop to BOXE until Mask built
        LD      B,C             ; X Offset to 1 through 3
; *** BOXF: to shift Mask towards Right side of byte ***
L701C:  RRCA                    ; rotate Right one pixel
        RRCA
        AND     00111111B       ; mask 63 ($3F) for stray CARRY bits
        DJNZ    L701C                   ; (-$06) loop to BOXF until Mask in position
        LD      C,A
        CALL    L7047           ; do OVRHERE to Draw a STRIPE
; *** BOXG: move over to Next Stripe (with D = Stripe width) ***
L7026:  LD      A,D             ; shift BOX Left edge over by D
        ADD     A,(IY+$0A)      ; indexed add with Old X loc lo (from 11th byte of Stack)
        LD      (IY+$0A),A      ; indexed write to New X loc lo (in 11th byte of Stack)
        LD      A,E             ; and reduce BOX Width by D
        SUB     D
        LD      E,A
        JR      L6FEC                   ; (-$46) to BOXB

; *** BOXH: to draw Last (less than full width) Stripe ***
L7032:  LD      B,A             ; Last width 1 through 3
        XOR     A
; *** BOXI: to make Mask the Stripe width needed ***
L7034:  RRCA                    ; rotate Right one pixel
        RRCA
        OR      11000000B       ; set 192 ($C0) to Left-most pixel
        DJNZ    L7034                   ; (-$06) loop to BOXI until Mask done
        LD      C,A
        CALL    L7047           ; do OVRHERE to Draw a STRIPE
; *** BOXRET: to RETurn ***
L703E:  POP     DE              ; restore environment
        POP     IY
        POP     HL              ; unstore 5 ARGuments
        POP     HL
        POP     HL
        POP     HL
        POP     HL
        RET

; *** OVRHERE: come OVeR HERE to Draw a STRIPE (with C = pixel Mask) subroutine ***
L7047:  PUSH    DE
        LD      D,(IY+$08)      ; indexed read Y loc lo (from 9th byte of Stack) into D
        LD      E,(IY+$0A)      ; indexed read X loc lo (from 11th byte of Stack) into E
        CALL    L7236           ; do REL6ABS to get ABSolute Address from X and Y OFFsets
        LD      DE,$FFD8        ; save -BYTESPL for move UP one scanline
        LD      B,(IY+$04)      ; indexed read Height lo (from 5th byte of Stack) into B
        LD      A,(GRFCTL)      ; read GRaFics ConTroL for LINE command
        AND     A               ; zero to XOR Stripe, non-zero to PLOP
        JR      NZ,L7068                ; (+$0b) to OVR2HER if PLOP selected
; *** OVR1HER: for each scanline to X-OR a Stripe loop ***
L705D:  LD      A,(PIXVAL)      ; read PIXel VALue to XOR with
        AND     C               ; mask off unchanged pixels, and
        XOR     (HL)            ; toggle only changed pixels
        LD      (HL),A          ; write it
        ADD     HL,DE           ; subtract BYTESPL to move UP a scanline
        DJNZ    L705D                   ; (-$09) loop to OVR1HER until Stripe XOR'ed
        POP     DE
        RET

; *** OVR2HER: loop OVeR to HERe to PLOP a Stripe subroutine ***
L7068:  LD      A,(PIXVAL)      ; draw with solid color PIXel VALue
        XOR     (HL)            ; toggle that with ALL old pixels
        AND     C               ; mask off unchanged pixels, and
        XOR     (HL)            ; toggle with ALL old data again
        LD      (HL),A          ; write it
        ADD     HL,DE           ; subtract BYTESPL to move UP a scanline
        DJNZ    L7068                   ; (-$0a) loop to OVR2HER until Stripe drawn
        POP     DE
        RET

; ****** INSIDE: for BOTH window tests (return CARRY if completely OUTSIDE) routine
; for SCROLL, SNAP, SHOW and BOX Commands, returns X,Y as BOTTOM LEFT corner, and
; with Width and Height adjusted to fit INSIDE Current Window limits ***
L7074:
        LD      HL,(GRFXPTR)    ; read current GRAPHICS/TEXT window pointer
        CALL    L708E           ; do WITHIN for X between Left/Right edges
        RET     C               ; conditional return if Not WITHIN
        PUSH    IY
        DEC     IY              ; offset to Align to Y location in STACK
        DEC     IY
        LD      HL,(GRFXPTR)    ; read current GRAPHICS/TEXT window pointer again
        INC     HL              ; bump to Top/Bottom limits
        INC     HL
        INC     HL
        INC     HL
        CALL    L708E           ; do WITHIN for Y between Top/Bottom edges
        POP     IY
        RET

; *** WITHIN: for a SINGLE X (or Y) axis Window Test (return CARRY if Not IN) routine
; converts X to LEFT (or Y to BOTTOM) and limits Width (or Height) to fit WITHIN ***
L708E:  LD      E,(HL)          ; read Right (or Top) limit
        INC     HL
        LD      D,(HL)
        INC     HL
        LD      C,(HL)          ; read Left (or Bottom) limit
        INC     HL
        LD      B,(HL)
        PUSH    BC
; check for Positive Width (or Height)
        LD      L,(IY+$0A)      ; indexed read X loc lo (from 11th byte of Stack) into L
        LD      H,(IY+$0B)      ; indexed read X loc hi (from 12th byte of Stack) into H
        LD      C,(IY+$06)      ; indexed read Width lo (from 7th byte of Stack) into C
        LD      B,(IY+$07)      ; indexed read Width hi (from 8th byte of Stack) into B
        CALL    L711D           ; do CHECKBC to validate Width (or Height) in BC
        JR      Z,L711A                 ; (+$73) to WTRET2 if Width (or Height) less than 1
        DEC     BC
        CALL    L712D           ; do HALVEBC for (Width - 1) / 2
        AND     A
        SBC     HL,BC
; save Old X - (Width / 2) for Left edge (or Old Y - (Height / 2) for Bottom edge)
        LD      (IY+$0A),L      ; indexed write to X loc lo (in 11th byte of Stack) from L
        LD      (IY+$0B),H      ; indexed write to X loc hi (in 12th byte of Stack) from H
        EX      DE,HL           ; new Left edge (or new Bottom edge) location is now in DE
        CALL    L7135           ; do BIGGER to Compare DE to HL for window Right (or Top)
        JR      C,L711A                 ; (+$60) to WTRET2 if Left edge is Bigger than window Right
        EX      (SP),HL         ; swap window Left (or Bottom) for window Right (or Top)
        CALL    L7135           ; do BIGGER to Compare DE to HL again for window Left (or Bottom)
        JR      C,L70DF                 ; (+$1f) skip to LEFTDONE if Left edge is Bigger than window Left
; else need to crop some area off to fit
        PUSH    HL              ; get Overlap of Left (or Bottom) edge and window Left (or Bottom)
        EX      DE,HL
        AND     A
        SBC     HL,DE
        EX      DE,HL
; now add that negative Difference in DE to old Width (or old Height) in HL to narrow it
        LD      L,(IY+$06)      ; indexed read Width lo (from 7th byte of Stack) into L
        LD      H,(IY+$07)      ; indexed read Width hi (from 8th byte of Stack) into H
        ADD     HL,DE
        LD      (IY+$06),L      ; indexed write to Width lo (in 7th byte of Stack) from L
        LD      (IY+$07),H      ; indexed write to Width hi (in 8th byte of Stack) from H
        CALL    L7126           ; do CHECKHL to validate Width (or Height) in HL [gets rechecked below ??]
        JR      Z,L7119                 ; (+$41) to WTRET1 if Width (or Height) is less than 1
        POP     HL              ; restore old window Left (or Bottom) for new X (or Y) location
        LD      (IY+$0A),L      ; indexed write to X loc lo (in 11th byte of Stack) from L
        LD      (IY+$0B),H      ; indexed write to X loc hi (in 12th byte of Stack) from H
; *** LEFTDONE: skip to here if there was No Overlap on Left (or Bottom) edge ***
L70DF:  EX      DE,HL           ; now DE is Left (or Bottom) edge, load HL with the same ??
        LD      L,(IY+$0A)      ; indexed read X loc lo (from 11th byte of Stack) into L
        LD      H,(IY+$0B)      ; indexed read X loc hi (from 12th byte of Stack) into H
        LD      C,(IY+$06)      ; indexed read Width lo (from 7th byte of Stack) into C
        LD      B,(IY+$07)      ; indexed read Width hi (from 8th byte of Stack) into B
        CALL    L711D           ; do CHECKBC to validate Width (or Height) in BC
        JR      Z,L711A                 ; (+$29) to WTRET2 if Width (or Height) is less than 1
        DEC     BC              ; get X loc + (Width - 1) for Right edge (or get ... Top edge)
        ADD     HL,BC
        EX      DE,HL           ; new Right edge (or new Top edge) is now in DE
        CALL    L7135           ; do BIGGER to Compare DE to HL for window Left (or Bottom)
        POP     HL              ; restore window Right (or Top)
        JR      Z,L7117                 ; (+$1d) to WTDONE if Right edge is the SAME as Left edge
        JR      NC,L711B                ; (+$1f) to WTRET3 if Right edge is NOT Bigger than Left edge
        CALL    L7135           ; do BIGGER to Compare DE to HL again for window Right (or Top)
        JR      NC,L7117                ; (+$16) to WTDONE if Right edge is NOT Bigger than window Right
; else need to crop some area off the Width (or Height) to fit
        AND     A               ; get Overlap of Right (or Top) edge and window Right (or Top)
        SBC     HL,DE
        EX      DE,HL
; now add that negative Difference in DE to old Width (or old Height) in HL to narrow it
        LD      L,(IY+$06)      ; indexed read Width lo (from 7th byte of Stack) into L
        LD      H,(IY+$07)      ; indexed read Width hi (from 8th byte of Stack) into H
        ADD     HL,DE
        LD      (IY+$06),L      ; indexed write to Width lo (in 7th byte of Stack) from L
        LD      (IY+$07),H      ; indexed write to Width hi (in 8th byte of Stack) from H
        CALL    L7126           ; do CHECKHL to validate Width (or Height) in HL
        JR      Z,L711B                 ; (+$04) to WTRET3 if Width (or Height) less than 1
; *** WTDONE: Window Test all DONE (exit with ZERO flag set and Carry flag cleared on SUCCESS) ***
L7117:  AND     A
        RET

; *** WTRET1: for Window Test RETurns FAILURE (with various cleanup done) ***
L7119:  POP     HL
; *** WTRET2:
L711A:  POP     HL
; *** WTRET3:
L711B:  SCF                     ; return CARRY set
        RET

; *** CHECKBC: to CHECK that Width (or Height) in BC is Greater than 0 subroutine ***
L711D:  LD      A,B
        AND     A
        JP      M,L7124         ; to CHECKERR if Width (or Height) is NEGATIVE
        OR      C               ; mix lo and hi bytes of Width (or Height)
        RET

; *** CHECKERR: on CHECK ERRor return ZERO flag set ***
L7124:  XOR     A               ; clear A on value ERROR
        RET

; *** CHECKHL: to CHECK that Width (or Height) in HL is Greater than 0 subroutine ***
L7126:  LD      A,H
        AND     A
        JP      M,L7124         ; to CHECKERR if Width (or Height) is NEGATIVE
        OR      L               ; mix lo and hi bytes of Width (or Height)
        RET

; ****** HALVEBC: works like L6E06 on BC instead of HL (always Positive) subroutine ***
L712D:
        AND     A               ; clear CARRY flag
        LD      A,B
        RRA
        LD      B,A             ; divide B by 2 with Carry out
        LD      A,C
        RRA
        LD      C,A             ; Divide C by 2 with Carry in
        RET

; *** BIGGER: Compare DE to HL (return ZERO if the same and CARRY if DE is BIGGER) subroutine  ***
L7135:  LD      A,H             ; first compare Sign bits
        XOR     D
        JP      P,L7140         ; to MATCH if BOTH Signs match
        EX      DE,HL           ; else Not Matched so EXchange DE and HL
        CALL    L7140           ; do MATCH (with CARRY corrected)
        EX      DE,HL           ; reEXchange DE and HL back
        RET

; *** MATCH:  do COMPARE as if Signs MATCH (to be fixed if Not MAtched) subroutine ***
L7140:  LD      A,H             ; Compare hi bytes
        CP      D
        RET     NZ              ; conditional return if Not Equal
        LD      A,L             ; Compare lo bytes
        CP      E
        RET

; ****** CLEAR: to ERASE the Screen (use a BOX in Background Color to CLEAR an AREA)
; *** Handle "C." or CLEAR_token Command routine *** (also zeros ALL System RAM locations) ***
L7146:
        CALL    L7BC5           ; do Null Function vector
        PUSH    DE              ; store Text Pointer
        LD      HL,NORMEM       ; point to [som] at $4000
        LD      (HL),L          ; seed with Zero
        LD      DE,NORMEM + 1   ; copy to $4001
        LD      BC,$0FFF        ; byte count
        LDIR                    ; clear to $4FFF
        CALL    L74BC           ; do CURSORinCHaracterWindow
        POP     DE              ; restore Text Pointer
        JP      L6460           ; to GETCHAR to Get Next Command

; ****** LINE: to DRAW a LINE from LAST OFFSETs (or 0,0) to Screen OFFSETs in Color Option
; *** Handle "LIN." or LINE_token Command routine *** Clipping is done if LINE exceeds the Screen ***
L715D:
        LD      A,$03
        LD      HL,L7165        ; point to LINEBACK for fake RETurn
        JP      L6C7A           ; to GETARGS from next 3 EXPRessions

; *** LINEBACK: with X, Y Screen locations, and color Mode on the STACK ***
L7165:
        PUSH    IY              ; (SP offsets 0 and 1 used)
        LD      IY,$0000        ; load with NULL pointer
        ADD     IY,SP           ; reads Stack Pointer into IY
        PUSH    DE              ; (does not affect IY, still points at ARGs)
        LD      DE,(OLDXY)      ; read Previous Line Draw XY EndPoint location
        LD      H,(IY+$04)      ; indexed read New Y loc lo (from 5th byte of Stack) into H
        LD      L,(IY+$06)      ; indexed read New X loc lo (from 7th byte of Stack) into L
        LD      (OLDXY),HL      ; save New XY EndPoint location
        LD      A,(IY+$02)      ; indexed read Color Mode lo (from 3rd byte of Stack)
        AND     A               ; draw Nothing if Color Mode = 0
        JR      Z,L7184                 ; (+$03) skip to LINEEX if ZERO flag is set
        CALL    L7191           ; do DVECT for LINE Drawing
; *** LINEEX: to EXit
L7184:  POP     DE              ; restore environment
        POP     IY
        POP     HL              ; unstore 3 ARGuments
        POP     HL
        POP     HL
        JP      L6460           ; to GETCHAR to Get Next Command

; ****** TBLOF55X: Color values (for BOX draw only) ***
L718D:
        DB      $00             ; BCBCBCBC
        DB      $55             ; FAFAFAFA
        DB      $AA             ; FBFBFBFB
        DB      $FF             ; FCFCFCFC

; ****** DVECT: Larry Livermore's VECTOR DRAWING Algorithm routine
; *** with H = New Y1, L = New X1, D = Old Y2, E = Old X2, and A = color Mode ***
L7191:
        PUSH    DE
        LD      B,L
        LD      C,E
        CALL    L71E3           ; do CDELTA for X
        LD      E,B
        LD      L,C
; now we have: L = SGN(DX)
        LD      B,H
        LD      C,D
        CALL    L71E3           ; do CDELTA for Y
        LD      H,C
        LD      D,B
; now we have: H = SGN(DY)
        LD      (INCRO),HL      ; read coordinate INCRements
; decide which delta is larger and call bigger MX, smaller MN
        LD      C,$00
        LD      A,D
        CP      E
        JR      C,L71AC                 ; (+$03) skip to VECT1 if D was larger
        LD      D,E             ; else swap em
        LD      E,A
        INC     C               ; flag swap
; *** VECT1:
L71AC:  LD      A,D             ; MX to A
        SRL     A
        LD      B,A
        EX      DE,HL
        LD      (MNMX),HL       ; write to MiN/MaX Deltas for Vector Draw
        POP     DE
        LD      A,L
        INC     A               ; make sure last pixel is written
; *** VECT2: the infamous pixel painting loop ***
L71B7:  PUSH    AF
        LD      A,(IY+$02)      ; indexed read Color Mode lo (from 3rd byte of Stack)
        CALL    L6CA8           ; do DRAWPX to put pixel on screen
; increment coordinates
        LD      HL,(MNMX)       ; read MiN/MaX Deltas for Vector Draw
        LD      A,B
        ADD     A,H
        CP      L               ; did wrap around universe?
        JR      C,L71D3                 ; (+$0d) to VECT4 if CARRY flag is set ??
        SUB     L
        LD      B,A
        LD      HL,(INCRO)      ; read Vector Draw coordinate INCRement
        LD      A,D             ; add to Y
        ADD     A,H
        LD      D,A             ; and ...
; *** VECT3:
L71CE:  LD      A,E             ; add to X
        ADD     A,L
        LD      E,A
        JR      L71DE                   ; (+$0b) to VECT5

; *** VECT4:
L71D3:  LD      B,A
        LD      HL,(INCRO)      ; read Vector Draw coordinate INCRement
        LD      A,C             ; read swap flag
        RRCA
        JR      NC,L71CE                ; (-$0d) to VECT3 if bit 0 was cleared
        LD      A,D             ; else add to Y
        ADD     A,H
        LD      D,A
; *** VECT5: end of loop ***
L71DE:  POP     AF
        DEC     A
        JR      NZ,L71B7                ; (-$2b) loop to VECT2 until MX is 0
        RET

; *** CDELTA: to Compute DELTA for one axis subroutine ***
L71E3:  PUSH    HL
        PUSH    DE
        LD      L,C
        CALL    L7205           ; do SGNEXT to SiGN EXTend to a word
        EX      DE,HL
        LD      L,B
        CALL    L7205           ; do SGNEXT to SiGN EXTend to a word
        XOR     A
        SBC     HL,DE
; compute sgn(delta) and abs(delta)
        OR      H
        JR      Z,L71FB                 ; (+$07) to CDELT1 if ZERO flag is set ??
        LD      C,A
        LD      A,L
        CPL
        INC     A
        LD      B,A
        JR      L7202                   ; (+$07) to CDELT3 to exit

; *** CDELT1:
L71FB:  OR      L               ; pos case 0?
        JR      Z,L7200                 ; (+$02) skip to CDELT2 if ZERO flag is set ??
        LD      A,$01
; *** CDELT2:
L7200:  LD      B,L
        LD      C,A
; *** CDELT3:
L7202:  POP     DE
        POP     HL
        RET

; ****** SGNEXT: to SiGN EXTend from L into H subroutine ***
L7205:
        LD      H,$00
        LD      A,L
        AND     A
        RET     P               ; conditional return if Positive
        DEC     H               ; else change hi byte to $FF
        RET

; ****** SABS: to Set A to ABSoulute value subroutine ***
L720C:
        AND     A
        RET     P               ; conditional return if already Positive
        CPL                     ; else Two's ComPLement
        INC     A
        RET

; ****** R2ACLP: Relative (in DE) to Absolute Conversion WITH Clipping routine ***
L7211:
        LD      HL,(GRFXPTR)    ; read current GRAPHICS/TEXT window pointer
        LD      A,E             ; get X location
        CALL    L7259           ; do SMALLER against WINdow Right value
        INC     HL              ; point at WINdow Left side
        INC     HL
        JR      Z,L7223                 ; (+$07) skip to CLIPY if on the Right edge
        JR      NC,L7234                ; (+$16) to OUTSIDE if RIGHT of Right edge
        CALL    L7259           ; do SMALLER against WINdow Left value
        JR      C,L7234                 ; (+$11) to OUTSIDE if LEFT of Left edge
; *** CLIPY:
L7223:  INC     HL              ; point at WINdow Top side
        INC     HL
        LD      A,D             ; get Y location
        CALL    L7259           ; do SMALLER against WINdow Top value
        JR      Z,L7236                 ; (+$0b) to REL6ABS if on the TOP edge
        JR      NC,L7234                ; (+$07) to OUTSIDE if ABOVE Top edge
        INC     HL              ; point at WINdow Bottom side
        INC     HL
        CALL    L7259           ; do SMALLER against WINdow Bottom value
        JR      NC,L7236                ; (+$02) to REL6ABS if ABOVE Bottom edge
; *** OUTSIDE: on ERROR ***
L7234:  SCF                     ; Set Carry Flag
        RET

; ****** REL6ABS: convert X and Y RELative offsets into ABSolute Address (remainder 0 to 3 in A) ***
L7236:
        PUSH    BC
        LD      A,D             ; Y was -48 up to 51
        CPL                     ; reverse Sense
        ADD     A,$34           ; add 52 to make it 0-99
        LD      L,A             ; multiply by BYTESPL
        LD      H,$00
        ADD     HL,HL           ; times 2
        ADD     HL,HL           ; times 4
        ADD     HL,HL           ; times 8
        LD      B,H
        LD      C,L
        ADD     HL,HL           ; times 16
        ADD     HL,HL           ; times 32
        ADD     HL,BC           ; plus 8 = 40 bytes per scanline
; Same for X [0-159]
        LD      A,E             ; X was -79 up to 80
        ADD     A,$4F           ; add 79
        RRCA                    ; divide by 4
        RRCA
        AND     00111111B       ; mask with $3F for stray bits
        LD      C,A             ; add to scanlines result
        LD      B,$00
        ADD     HL,BC
        SET     6,H             ; add to NORMEM ($4000) in HL
        LD      A,E             ; get (X - 1) mod 4
        DEC     A
        AND     $03             ; pixel Offset 0 thru 3
        POP     BC
        RET

; ****** SMALLER: Compare A to MEMory (return ZERO if the same and CARRY if A is SMALLER) subroutine  ***
L7259:
        XOR     (HL)            ; first check Bit 7's
        JP      M,L7260         ; to NOMATCH if signs do Not Match
        XOR     (HL)            ; undo XOR
        CP      (HL)
        RET

; *** NOMATCH: if Positive and Negative COMPARED (or vice-versa) subroutine ***
L7260:  XOR     (HL)            ; undo XOR
        CP      (HL)            ; CARRY flag is wrong
        CCF                     ; Compliment Carry Flag
        RET

; ****** Command Print Table (terminated with Bit 7 of the last letter set)
; *** Here are the FULL Text strings to replace TOKENs or Shift-KEYs and CTRL-KEYs
; note: unlike TOKTXT, these are in ASCII order (from $68 to $7F) with no gaps ***
L7264:
        DB      'L','I','S'
        DB      'T' + $80

        DB      'C','L','E','A'
        DB      'R' + $80

        DB      'R','U'
        DB      'N' + $80

        DB      'N','E','X'
        DB      'T' + $80

        DB      'L','I','N'
        DB      'E' + $80

        DB      'I'
        DB      'F' + $80

        DB      'G','O','T'
        DB      'O' + $80

        DB      'G','O','S','U'
        DB      'B' + $80

        DB      'R','E','T','U','R'
        DB      'N' + $80

        DB      'B','O'
        DB      'X' + $80

        DB      'F','O'
        DB      'R' + $80

        DB      'I','N','P','U'
        DB      'T' + $80

        DB      'P','R','I','N'
        DB      'T' + $80

        DB      'S','T','E'
        DB      'P' + $80

        DB      'R','N'
        DB      'D' + $80

        DB      'T'
        DB      'O' + $80

        DB      'D','A','T'
        DB      'A' + $80

        DB      'C','I','R','C','L'
        DB      'E' + $80

        DB      'P','O','I','N'
        DB      'T' + $80

        DB      'D','E','F','A','U','L'
        DB      'T' + $80

        DB      'S','H','O'
        DB      'W' + $80

        DB      'S','N','A'
        DB      'P' + $80

        DB      'Z','E','R'
        DB      'O' + $80

        DB      'S','C','R','O','L'
        DB      'L' + $80

; ****** =SMALL: to Return address of built-in SMALL Character Font in ROM
; *** Handle "SM." or "SMALL" (no token) Function routine *** CF=SM. to use ***
L72CA:
        LD      HL,L731C       ; point at SM.all Character Font Descriptor Block
        RET

; ****** =LARGE: to Return address of LARGE Character Font (only) in RAM
; *** Handle "L." or "LARGE" (no token) Function routine *** (uses System Font)
; note: either edit the ALT FONt Table, or point CF at another valid Table ***
L72CE:
        LD      HL,ALTFON       ; point at L.arge Character Font Descriptor Block
        RET

; ****** TV=: Handle Output a character to the TeleVision set (Device Variable output)
; *** Handle "TV" or "T." (no token) Command routine ***
L72D2:
        TSTC    '=',L72E1       ; macroMATCHorSKIP (+$0A) to JP_ASK_WHAT9
        CALL    L7BBF           ; do Vector to EVALEXP
        LD      A,L
        CALL    L7BC8           ; do Vector to OUTPUT character in Accumulator
        JP      L6460           ; to GETCHAR to Get Next Command

; *** JP_ASK_WHAT9: ***
L72E1:  JP      L7B53           ; to StoreDEthenASK_WHAT?

; *** OUTPUTCR: to OUTPUT a <Carriage Return> routine ***
L72E4: ; why not use the CR EQUated to 13 already ??
        LD      A,$0D
; ****** OUTPUT: to OUTPUT Character to (Tape and PRinTer and) TV Screen routine ***
L72E6:
        PUSH    HL
        PUSH    DE
        PUSH    BC
        PUSH    AF
        LD      D,A
        CALL    L79EA           ; do TOUTCH for Tape OUTput CHaracter if needed
        LD      A,D
        CALL    L7DF1           ; do COLONPRT for 300/2000 baud TAPE output
        CALL    L732C           ; do VDM output
        POP     AF
        POP     BC
        POP     DE
        POP     HL
        RET

; *** TOKEP: Handle TOKen to Print (in full form) ***
L72FA:  CALL    L730E           ; do CONVTOK for TOKEn PoinTer returned in HL
; *** TOKEP1: loop for each character ***
L72FD:  LD      A,(HL)
        AND     01111111B       ; Strip bit 7 off
        PUSH    HL
        CALL    L7323           ; do OUTCH to OUTCHar to VDM
        POP     HL
        LD      A,(HL)
        INC     HL
        RLCA
        JR      NC,L72FD                ; (-$0d) loop to TOKEP1 for next character
        LD      A,$20           ; 'SPace' for OUTput CHaracter
        JR      L7323                   ; (+$15) to OUTCH and RETurn

; ****** CONVTOK: to CONvert TOKens into TEXT Strings ***
L730E:
        LD      HL,L7264        ; point at Command Print Table
        SUB     $68             ; make 0 through 23
; *** CTO: Outer loop for each entry ***
L7313:  RET     Z               ; conditional return when HL = TOKen String
; *** CTI: Inner loop for each letter ***
L7314:  BIT     7,(HL)          ; search for End of String flag
        INC     HL
        JR      Z,L7314                 ; (-$05) to CTI to next char
        DEC     A
        JR      L7313                   ; (-$09) to CTO to next entry

; ****** SMFNSZTB: SMall FoNt SiZe & location TaBle
; *** SM.all 3 x 5 in a 4 x 6 frame Character Font Descriptor block  ***
L731C:
        DB      $20             ; FonT BASE character = 32 (Space)
        DB      $03             ; FonT X size character = 3 BITs
        DB      $05             ; FonT Y SIZe height in bits = 5
        DB      $04             ; FonT Frame X Size width = 4
        DB      $06             ; FonT Frame Y Size height = 6
        DW      L75E0           ; FonT Pattern Table address at SMGRAF (in ROM)

; ****** OUTCH: to simulate a VDM (Virtual Display Monitor) with CR and RUBOUT ***
L7323:
        LD      L,A
        LD      A,(CHMODE)      ; read 300 baud tape status indicator
        CP      $06             ; for <KBD in, PRT out>
        LD      A,L
        JR      Z,L72E6                 ; (-$46) to OUTPUT if set for PRT out
; ****** VDM: Some funny guys enter here for Virtual Display Monitor routine
; This routine is called repeatedly pushing the stack very deep. ***
L732C:
        PUSH    IX
        PUSH    IY
        LD      HL,(GRFXPTR)    ; store current GRAPHICS window pointer
        PUSH    HL
        LD      HL,DEVCWIN      ; point at Character Window block for ??
        LD      (GRFXPTR),HL    ; write as TEMPorary TEXT area window pointer
        LD      IY,VDMX         ; Index Y by word VDM X for CX variable
        LD      IX,(DEVCFNT)    ; IndeX by word Character Font variable
        CP      CR              ; look for $0D Carriage Return
        JR      NZ,L7351                ; (+$0b) to VDM1 if Not found
; New Line character, did we just wrap around
        CALL    L74E1           ; do ?? to move cursor HALF RIGHT ??
        CALL    L74F7           ; do NEWLINE if new line is needed ??
        CALL    L75B0           ; do LINEFEED to move cursor DOWN ??
        JR      L73A4                   ; (+$53) to VDMDON to quit

; *** VDM1: to Handle BACKSPACE key ***
L7351:  CP      RUBOUT
        JR      NZ,L7361                ; (+$0c) to FILT1 if not 31 ($1F) ERASE
; Rubout entered - so rub out
        LD      A,$08           ; load a back space
        CALL    L732C           ; do VDM an ASCII BackSpace
        LD      A,' '
        CALL    L732C           ; do VDM a 32 ($20) ascii 'SPACE'
        LD      A,$08           ; and load back space again
; *** FILT1: is it BackSpace ASCII character ***
L7361:  CP      $08
        JR      NZ,L7375                ; (+$10) to FILT2 if NOT a BackSpace
        CALL    L747A           ; do ?? to move cursor LEFT ??
        CALL    L7570           ; do ?? check for NL needed ??
        JR      NC,L73A4                ; (+$37) to VDMDON to quit if done
        CALL    L748F           ; do ?? to move cursor UP ??
        CALL    L74A2           ; do ?? to move cursor RIGHT until New Line ??
        JR      L73A4                   ; (+$2f) to VDMDON to quit

; *** FILT2: is it a Token ***
L7375:  CP      $68
        JR      C,L7382                 ; (+$09) to FILT3 if less than 104 (LIST_token)
        CP      $80
        JR      NC,L7386                ; (+$09) to OUTCHQ if greater than or equal to 128
        CALL    L72FA           ; do TOKEP for TOKEn to Print
        JR      L73A4                   ; (+$22) to VDMDON to quit

; *** FILT3: is it a normal character ***
L7382:  CP      ' '
        JR      NC,L7388                ; (+$02) to VDM2 if greater than or equal to 32 ($20) SPACE
; *** OUTCHQ: to VDM a Question mark ***
L7386:  LD      A,'?'           ; preset to 63 ($3F) Question Mark
; *** VDM2: Handle normal CHARacter ***
L7388:  CALL    L7BCE           ; do Vector to PNOTE to Play NOTE tone for key in A
        PUSH    AF
        CALL    L7570           ; do ?? check for NL needed ??
        JR      NC,L739A                ; (+$09) skip to VDM3 if CARRY flag cleared ??
        CALL    L74E1           ; do ?? to move cursor HALF RIGHT ??
        CALL    L7528           ; do ??
        CALL    L75B0           ; do LINEFEED to move cursor DOWN ??
; *** VDM3:
L739A:  CALL    L74F7           ; do NEWLINE to new line if needed ??
        POP     AF
        CALL    L73AD           ; do DISPIT to DISPlay IT
        CALL    L759D           ; do ?? to move cursor RIGHT ??
; *** VDMDON: for VDM DONe to quit ***
L73A4:  POP     HL
        LD      (GRFXPTR),HL    ; restore old GRAPHICS window pointer
        POP     IY
        POP     IX
        RET

; *** DISPIT: to DISPlay IT [much more involved than just a CHRDIS] ***
L73AD:  PUSH    AF              ; store CHARacter
        LD      A,$04
        BIT     2,(IY+$04)      ; indexed Bit test 2nd bit of var_CC lo (from 5th byte of Stack)
        CALL    NZ,L745C        ; do SHOCUR if ZERO flag cleared ??
        POP     AF
        SUB     (IX+$00)        ; indexed SUBtract of Font BASE Char inside current CF table
        LD      E,A
        LD      A,(IY+$04)      ; indexed read var_CC lo (from 5th byte of Stack)
        RLCA
        RLCA
        OUT     (XPAND),A       ; write to outport 25 ($19) for eXPAND register
        LD      D,$00
        LD      A,(IX+$01)      ; indexed read Font WIDTH inside current CF table
        ADD     A,$07
        RRCA
        RRCA
        RRCA
        AND     $1F
        LD      B,A
        LD      C,(IX+$02)      ; indexed read Font HEIGHT inside current CF table
        LD      L,(IX+$05)      ; indexed read Font PATTERN lo inside current CF table
        LD      H,(IX+$06)      ; indexed read Font PATTERN hi inside current CF table
        PUSH    BC
L73DA:  PUSH    BC
L73DB:  ADD     HL,DE
        DJNZ    L73DB                   ; (-$03) to ?? until ??
        POP     BC
        DEC     C
        JR      NZ,L73DA                ; (-$08) to ?? if ZERO flag cleared
        PUSH    HL
        LD      A,(IX+$01)      ; indexed read Font WIDTH inside current CF table
        CALL    L75D5           ; do -ABS(A / 2) for ??
        ADD     A,(IY+$00)      ; indexed ADDition of var_CX lo (from 1st byte of Stack)
        LD      E,A
        LD      A,(IX+$02)      ; indexed read Font HEIGHT inside current CF table
        CALL    L75DC           ; do ABS(A / 2) for ??
        ADD     A,(IY+$02)      ; indexed ADDition of var_CY lo (from 3rd byte of Stack)
        LD      D,A
        CALL    L7236           ; do REL6ABS to get ABSolute Address from X and Y OFFsets
        OR      $28
        OUT     (MAGIC),A       ; write to outport 12 ($0C) for MAGIC register
        RES     6,H             ; mask ABSolute address with 10111111 11111111 word
        POP     DE
        POP     BC
L7402:  PUSH    BC
        PUSH    HL
L7404:  LD      A,(DE)
        INC     DE
        LD      (HL),A
        INC     HL
        LD      (HL),A
        INC     HL
        DJNZ    L7404                   ; (-$08) to ?? until ??
        LD      (HL),B
        INC     HL
        LD      (HL),B
        POP     HL
        LD      C,$28
        ADD     HL,BC
        POP     BC
        DEC     C
        JR      NZ,L7402                ; (-$15) to ?? if ZERO flag cleared
        RET

; ****** CURSE: to draw CURsor ON in Position ***
L7418:
        PUSH    AF
        LD      A,(CURSOR)      ; read CURSOR enable / disable
        AND     A
        CALL    Z,L7435         ; do DRWCUR if not on screen
        LD      A,$01
        LD      (CURSOR),A      ; write a 1 for ?? to CURSOR enable
        POP     AF
        RET

; ****** CUROFF: to erase the CURsor OFF the screen ***
L7427:
        PUSH    AF
        LD      A,(CURSOR)      ; read CURSOR enable / disable
        AND     A
        CALL    NZ,L7C52        ; do DRWCURthen?? if on screen ??
        XOR     A
        LD      (CURSOR),A      ; write a 0 for ?? to CURSOR disable
        POP     AF
        RET

; *** DRWCUR: to DRaW CURsor (A = 0 for None, A = 1 for Green ??) ***
L7435:
        PUSH    IX
        PUSH    IY
        LD      HL,(GRFXPTR)    ; store current GRAPHICS/TEXT window pointer
        PUSH    HL
        LD      HL,DEVCWIN      ; point at Character Window block
        LD      (GRFXPTR),HL    ; write as temp GRAPHICS/TEXT window pointer
        LD      IY,VDMX         ; Index Y by word var_CX
        LD      IX,(DEVCFNT)    ; IndeX by word Character Font variable
        LD      A,(DEVCCOL)     ; read var_CC for Character Color
        AND     $03             ; mask off Bits 0 and 1 for Cursor Color
        CALL    L745C           ; do SHOCUR
        POP     HL
        LD      (GRFXPTR),HL    ; restore old GRAPHICS/TEXT window pointer
        POP     IY
        POP     IX
        RET

; *** SHOCUR: to SHOw CURsor (A = 0 for None, A = 1 for Green ??) ??
L745C:  LD      E,(IY+$00)      ; indexed read var_CX lo (from 1st byte of Stack) into E
        LD      D,(IY+$01)      ; indexed read var_CX hi (from 2nd byte of Stack) into D
        LD      L,(IY+$02)      ; indexed read var_CY lo (from 3rd byte of Stack) into L
        LD      H,(IY+$03)      ; indexed read var_CY hi (from 4th byte of Stack) into H
        PUSH    DE              ; store X location
        PUSH    HL              ; store Y location
        LD      E,(IX+$03)      ; indexed read Font FRAME Width inside current CF table
        LD      D,$00
        LD      L,(IX+$04)      ; indexed read Font FRAME Height inside current CF table
        LD      H,D
        PUSH    DE              ; store Width
        PUSH    HL              ; store Height
        LD      L,A             ; store Cursor Color
        PUSH    HL
        JP      L6FC1           ; to BOXBACK to draw cursor

; *** to move cursor LEFT ??
L747A:  LD      L,(IY+$00)      ; indexed read var_CX lo (from 1st byte of Stack) into L
        LD      H,(IY+$01)      ; indexed read var_CX hi (from 2nd byte of Stack) into H
        LD      E,(IX+$03)      ; indexed read Font FRAME Width inside current CF table
        LD      D,$00
        AND     A               ; clear Carry
        SBC     HL,DE
        LD      (IY+$00),L      ; indexed write to var_CX lo (in 1st byte of Stack) from L
        LD      (IY+$01),H      ; indexed write to var_CX hi (1n 2nd byte of Stack) from H
        RET

; *** to move cursor UP ??
L748F:  LD      L,(IY+$02)      ; indexed read var_CY lo (from 3rd byte of Stack) into L
        LD      H,(IY+$03)      ; indexed read var_CY hi (from 4th byte of Stack) into H
        LD      E,(IX+$04)      ; indexed read Font FRAME Height inside current CF table
        LD      D,$00
        ADD     HL,DE
        LD      (IY+$02),L      ; indexed write to var_CY lo (in 3rd byte of Stack) from L
        LD      (IY+$03),H      ; indexed write to var_CY hi (in 4th byte of Stack) from H
        RET

; *** to move cursor ?? RIGHT until New Line ??
L74A2:  CALL    L74E1           ; do ?? to move cursor HALF RIGHT ??
; ??: loop for ??
L74A5:  LD      L,(IY+$00)      ; indexed read var_CX lo (from 1st byte of Stack) into L
        LD      H,(IY+$01)      ; indexed read var_CX hi (from 2nd byte of Stack) into H
        PUSH    HL
        CALL    L759D           ; do ?? to move cursor RIGHT ??
        CALL    L7570           ; do ?? check for NL needed ??
        POP     HL
        JR      NC,L74A5                ; (-$10) loop to ?? if CARRY flag cleared
        LD      (IY+$00),L      ; indexed write to var_CX lo (in 1st byte of Stack) from L
        LD      (IY+$01),H      ; indexed write to var_CX hi (in 2nd byte of Stack) from H
        RET

; ****** CURSORinCHaracterWindow: do CURSOR in Character Window routine ***
L74BC:
        PUSH    IX
        PUSH    IY
        LD      HL,(GRFXPTR)    ; store current GRAPHICS/TEXT window pointer
        PUSH    HL
        LD      HL,DEVCWIN      ; point at Character Window block
        LD      (GRFXPTR),HL    ; write as temp GRAPHICS/TEXT window pointer
        LD      IY,VDMX         ; Index Y by word var_CX
        LD      IX,(DEVCFNT)    ; IndeX by word Character Font variable
        CALL    L74E1           ; do ?? to move cursor ?? HALF RIGHT ??
        CALL    L7540           ; do ?? to ?? move cursor ?? HALF DOWN ?? subroutine ??
        POP     HL
        LD      (GRFXPTR),HL    ; restore old GRAPHICS/TEXT window pointer
        POP     IY
        POP     IX
        RET

; *** to ?? move cursor ?? HALF RIGHT ??
L74E1:  LD      A,(IX+$01)      ; indexed read Font WIDTH inside current CF table
        DEC     A
        CALL    L75DC           ; do ABS(A / 2) for ??
        LD      L,A
        LD      H,$00
        CALL    L75C5           ; do ?? read GRFXPTR + xx into DE for ??
        DB      $02             ; for read DEVGRXL (or DEVCHWL) for Left edge
        ;
        ADD     HL,DE
        LD      (IY+$00),L      ; indexed write to var_CX lo (in 1st byte of Stack) from L
        LD      (IY+$01),H      ; indexed write to var_CX hi (in 2nd byte of Stack) from H
        RET

; ****** NEWLINE: to new line ?? if needed ??
L74F7:
        CALL    L7528           ; do ??
        CALL    L7558           ; do ?? to ?? move cursor UP
        RET     NC              ; conditional return ??
        CALL    L7540           ; do ?? to ?? move cursor ?? HALF DOWN ??
L7501:  LD      L,(IY+$02)      ; indexed read var_CY lo (from 3rd byte of Stack) into L
        LD      H,(IY+$03)      ; indexed read var_CY hi (from 4th byte of Stack) into H
        PUSH    HL
        CALL    L75B0           ; do LINEFEED to move cursor DOWN ??
        CALL    L7558           ; do ??
        POP     HL
        JR      NC,L7501                ; (-$10) to ?? if CARRY flag cleared
        LD      (IY+$02),L      ; indexed write to var_CY lo (in 3rd byte of Stack) from L
        LD      (IY+$03),H      ; indexed write to var_CY hi (in 4th byte of Stack) from H
        LD      C,(IX+$04)      ; indexed read Font FRAME Height inside current CF table
        LD      B,$00
        LD      HL,$0000        ; load with NULL pointer
        PUSH    HL
        PUSH    HL
        INC     H
        PUSH    HL
        PUSH    HL
        PUSH    BC
        JP      L6E24           ; to SCRLBACK to continue ??

; *** ??; ?? move cursor ?? HALF UP ??
L7528:  LD      A,(IX+$02)      ; indexed read Font HEIGHT inside current CF table
        CALL    L75DC           ; do ABS(A / 2) for ??
        LD      E,A
        LD      D,$00
        LD      L,(IY+$02)      ; indexed read var_CY lo (from 3rd byte of Stack) into L
        LD      H,(IY+$03)      ; indexed read var_CY hi (from 4th byte of Stack) into H
        ADD     HL,DE
        CALL    L75C5           ; do ?? read GRFXPTR + xx into DE for ??
        DB      $04             ; for read DEVGRYT (or DEVCHWT) for Top edge
        ;
        CALL    L7135           ; do BIGGER to Compare DE to HL
        RET     C               ; conditional return if DE is Bigger than HL ??
; *** to ?? move cursor ?? HALF DOWN ?? subroutine ??
L7540:  CALL    L75C5           ; do ?? read GRFXPTR + xx into DE for ??
        DB      $04             ; for read DEVGRYT (or DEVCHWT) for Top edge
        ;
        EX      DE,HL
        LD      A,(IX+$02)      ; indexed read Font HEIGHT inside current CF table
        CALL    L75DC           ; do ABS(A / 2) for ??
        LD      E,A
        LD      D,$00
        AND     A               ; clear CARRY
        SBC     HL,DE
        LD      (IY+$02),L      ; indexed write to var_CY lo (in 3rd byte of Stack) from L
        LD      (IY+$03),H      ; indexed write to var_CY hi (in 4th byte of Stack) from H
        RET

; *** to ?? move cursor UP ??
L7558:  LD      A,(IX+$02)      ; indexed read Font HEIGHT inside current CF table
        CALL    L75D5           ; do -ABS(A / 2) for ??
        LD      E,A
        LD      D,$FF
        LD      L,(IY+$02)      ; indexed read var_CY lo (from 3rd byte of Stack) into L
        LD      H,(IY+$03)      ; indexed read var_CY hi (from 4th byte of Stack) into H
        ADD     HL,DE
        CALL    L75C5           ; do ?? read GRFXPTR + xx into DE for ??
        DB      $06             ; for read DEVGRYB (or DEVCHWB) for Bottom edge
        ;
        CALL    L7135           ; do BIGGER to Compare DE to HL
        RET                     ; RETurn Carry if DE is Bigger than HL ??

; ?? check for NL needed ??
L7570:  LD      L,(IY+$00)      ; indexed read var_CX lo (from 1st byte of Stack) into L
        LD      H,(IY+$01)      ; indexed read var_CX hi (from 2nd byte of Stack) into H
        LD      A,(IX+$01)      ; indexed read Font WIDTH inside current CF table
        CALL    L75DC           ; do ABS(A / 2) for ??
        LD      E,A
        LD      D,$00
        PUSH    HL
        ADD     HL,DE
        CALL    L75C5           ; do ?? read GRFXPTR + xx into DE for ??
        DB      $00             ; for read DEVGRXR (or DEVCHWR) for Right edge
        ;
        EX      DE,HL
        CALL    L7135           ; do BIGGER to Compare DE to HL
        POP     HL
        RET     C               ; conditional return if DE is Bigger than HL ??
;
        LD      A,(IX+$01)      ; indexed read Font WIDTH inside current CF table
        CALL    L75D5           ; do -ABS(A / 2) for ??
        LD      E,A
        LD      D,$FF
        ADD     HL,DE
        CALL    L75C5           ; do ?? read GRFXPTR + xx into DE for ??
        DB      $02             ; for read DEVGRXL (or DEVCHWL) for Left edge
        ;
        CALL    L7135           ; do BIGGER to Compare DE to HL
        RET                     ; return Carry if DE is Bigger than HL ??

; *** to move cursor RIGHT ??
L759D:  LD      E,(IX+$03)      ; indexed read Font FRAME Width inside current CF table
        LD      D,$00
        LD      L,(IY+$00)      ; indexed read var_CX lo (from 1st byte of Stack) into L
        LD      H,(IY+$01)      ; indexed read var_CX hi (from 2nd byte of Stack) into H
        ADD     HL,DE
        LD      (IY+$00),L      ; indexed write to var_CX lo (in 1st byte of Stack) from L
        LD      (IY+$01),H      ; indexed write to var_CX hi (in 2nd byte of Stack) from H
        RET

; *** LINEFEED: to move cursor DOWN ??
L75B0:  LD      E,(IX+$04)      ; indexed read Font FRAME Height inside current CF table
        LD      D,$00
        LD      L,(IY+$02)      ; indexed read var_CY lo (from 3rd byte of Stack) into L
        LD      H,(IY+$03)      ; indexed read var_CY hi (from 4th byte of Stack) into H
        AND     A
        SBC     HL,DE
        LD      (IY+$02),L      ; indexed write to var_CY lo (in 3rd byte of Stack) from L
        LD      (IY+$03),H      ; indexed write to var_CY hi (in 4th byte of Stack) from H
        RET

; ?? read next number, add it to GRFXPTR and save word there to DE for ??
L75C5:  EX      (SP),HL         ; read a number and skip past it
        LD      E,(HL)
        INC     HL
        EX      (SP),HL
        LD      D,$00
        PUSH    HL
        LD      HL,(GRFXPTR)    ; read current GRAPHICS/TEXT window pointer
        ADD     HL,DE           ; add number to ?? base address
        LD      E,(HL)          ; shove word into Program Text Pointer ??
        INC     HL
        LD      D,(HL)
        POP     HL
        RET

; *** compute -ABS(A / 2) for ??
L75D5:  DEC     A
        RRCA
        AND     01111111B       ; $7F to strip off bit 7
        CPL
        INC     A
        RET

; *** compute ABS(A / 2) for ??
L75DC:  RRCA
        AND     01111111B       ; $7F to strip off Carry bit
        RET

; ****** SMGRAF: SM char fnt grafx table
; SM.all 3 x 5 pixel Font Pattern table ***
L75E0:
        DB      $00             ; . . . . . . . . ascii SPACE
        DB      $00             ; . . . . . . . .
        DB      $00             ; . . . . . . . .
        DB      $00             ; . . . . . . . .
        DB      $00             ; . . . . . . . .

        DB      $40             ; . X . . . . . . ascii BANG
        DB      $40             ; . X . . . . . .
        DB      $40             ; . X . . . . . .
        DB      $00             ; . . . . . . . .
        DB      $40             ; . X . . . . . .

        DB      $A0             ; X . X . . . . . ascii QUOTE
        DB      $A0             ; X . X . . . . .
        DB      $00             ; . . . . . . . .
        DB      $00             ; . . . . . . . .
        DB      $00             ; . . . . . . . .

        DB      $A0             ; X . X . . . . . ascii NUMBER
        DB      $E0             ; X X X . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $A0             ; X . X . . . . .

        DB      $40             ; . X . . . . . .. ascii DOLLARS
        DB      $E0             ; X X X . . . . .
        DB      $80             ; X . . . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $40             ; . X . . . . . .

        DB      $80             ; X . . . . . . . ascii PERCENT
        DB      $20             ; . . X . . . . .
        DB      $40             ; . X . . . . . .
        DB      $80             ; X . . . . . . .
        DB      $20             ; . . X . . . . .

        DB      $00             ; . . . . . . . . ascii AMPERSAND
        DB      $00             ; . . . . . . . .
        DB      $40             ; . X . . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .

        DB      $40             ; . X . . . . . . ascii APOSTROPHE
        DB      $40             ; . X . . . . . .
        DB      $00             ; . . . . . . . .
        DB      $00             ; . . . . . . . .
        DB      $00             ; . . . . . . . .

        DB      $40             ; . X . . . . . . ascii OPEN-PARENthesis
        DB      $80             ; X . . . . . . .
        DB      $80             ; X . . . . . . .
        DB      $80             ; X . . . . . . .
        DB      $40             ; . X . . . . . .

        DB      $40             ; . X . . . . . . ascii CLOSE-PARENthesis
        DB      $20             ; . . X . . . . .
        DB      $20             ; . . X . . . . .
        DB      $20             ; . . X . . . . .
        DB      $40             ; . X . . . . . .

        DB      $A0             ; X . X . . . . .. ascii ASTERISK
        DB      $40             ; . X . . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $40             ; . X . . . . . .
        DB      $A0             ; X . X . . . . .

        DB      $00             ; . . . . . . . . ascii PLUS-Sign
        DB      $40             ; . X . . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $40             ; . X . . . . . .
        DB      $00             ; . . . . . . . .

        DB      $00             ; . . . . . . . . ascii Comma
        DB      $00             ; . . . . . . . .
        DB      $00             ; . . . . . . . .
        DB      $40             ; . X . . . . . .
        DB      $80             ; X . . . . . . .

        DB      $00             ; . . . . . . . . ascii MINUS-Sign
        DB      $00             ; . . . . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $00             ; . . . . . . . .
        DB      $00             ; . . . . . . . .

        DB      $00             ; . . . . . . . . ascii PERIOD
        DB      $00             ; . . . . . . . .
        DB      $00             ; . . . . . . . .
        DB      $00             ; . . . . . . . .
        DB      $40             ; . X . . . . . .

        DB      $00             ; . . . . . . . . ascii SLASH
        DB      $20             ; . . X . . . . .
        DB      $40             ; . X . . . . . .
        DB      $80             ; X . . . . . . .
        DB      $00             ; . . . . . . . .

        DB      $40             ; . X . . . . . . ascii 0
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $40             ; . X . . . . . .

        DB      $40             ; . X . . . . . . ascii 1
        DB      $40             ; . X . . . . . .
        DB      $40             ; . X . . . . . .
        DB      $40             ; . X . . . . . .
        DB      $40             ; . X . . . . . .

        DB      $E0             ; X X X . . . . . ascii 2
        DB      $20             ; . . X . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $80             ; X . . . . . . .
        DB      $E0             ; X X X . . . . .

        DB      $E0             ; X X X . . . . . ascii 3
        DB      $20             ; . . X . . . . .
        DB      $60             ; . X X . . . . .
        DB      $20             ; . . X . . . . .
        DB      $E0             ; X X X . . . . .

        DB      $A0             ; X . X . . . . . ascii 4
        DB      $A0             ; X . X . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $20             ; . . X . . . . .
        DB      $20             ; . . X . . . . .

        DB      $E0             ; X X X . . . . . ascii 5
        DB      $80             ; X . . . . . . .
        DB      $C0             ; X X . . . . . .
        DB      $20             ; . . X . . . . .
        DB      $C0             ; X X . . . . . .

        DB      $E0             ; X X X . . . . . ascii 6
        DB      $80             ; X . . . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $E0             ; X X X . . . . .

        DB      $E0             ; X X X . . . . . ascii 7
        DB      $20             ; . . X . . . . .
        DB      $40             ; . X . . . . . .
        DB      $40             ; . X . . . . . .
        DB      $40             ; . X . . . . . .

        DB      $E0             ; X X X . . . . . ascii 8
        DB      $A0             ; X . X . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $E0             ; X X X . . . . .

        DB      $E0             ; X X X . . . . . ascii 9
        DB      $A0             ; X . X . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $20             ; . . X . . . . .
        DB      $E0             ; X X X . . . . .

        DB      $00             ; . . . . . . . . ascii COLON
        DB      $40             ; . X . . . . . .
        DB      $00             ; . . . . . . . .
        DB      $40             ; . X . . . . . .
        DB      $00             ; . . . . . . . .

        DB      $00             ; . . . . . . . . ascii Semi-COLON
        DB      $40             ; . X . . . . . .
        DB      $00             ; . . . . . . . .
        DB      $40             ; . X . . . . . .
        DB      $80             ; X . . . . . . .

        DB      $20             ; . . X . . . . . ascii LESS-Than
        DB      $40             ; . X . . . . . .
        DB      $80             ; X . . . . . . .
        DB      $40             ; . X . . . . . .
        DB      $20             ; . . X . . . . .

        DB      $00             ; . . . . . . . . ascii EQUALS
        DB      $E0             ; X X X . . . . .
        DB      $00             ; . . . . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $00             ; . . . . . . . .

        DB      $80             ; X . . . . . . . ascii GREATER-Than
        DB      $40             ; . X . . . . . .
        DB      $20             ; . . X . . . . .
        DB      $40             ; . X . . . . . .
        DB      $80             ; X . . . . . . .

        DB      $E0             ; X X X . . . . . ascii QUESTION-Mark
        DB      $20             ; . . X . . . . .
        DB      $40             ; . X . . . . . .
        DB      $00             ; . . . . . . . .
        DB      $40             ; . X . . . . . .

        DB      $E0             ; X X X . . . . . ascii Commercial-AT
        DB      $A0             ; X . X . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $80             ; X . . . . . . .
        DB      $C0             ; X X . . . . . .

        DB      $E0             ; X X X . . . . . ascii A
        DB      $A0             ; X . X . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .

        DB      $E0             ; X X X . . . . . ascii B
        DB      $A0             ; X . X . . . . .
        DB      $C0             ; X X . . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $E0             ; X X X . . . . .

        DB      $E0             ; X X X . . . . . ascii C
        DB      $80             ; X . . . . . . .
        DB      $80             ; X . . . . . . .
        DB      $80             ; X . . . . . . .
        DB      $E0             ; X X X . . . . .

        DB      $C0             ; X X . . . . . . ascii D
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $C0             ; X X . . . . . .

        DB      $E0             ; X X X . . . . . ascii E
        DB      $80             ; X . . . . . . .
        DB      $C0             ; X X . . . . . .
        DB      $80             ; X . . . . . . .
        DB      $E0             ; X X X . . . . .

        DB      $E0             ; X X X . . . . . ascii F
        DB      $80             ; X . . . . . . .
        DB      $C0             ; X X . . . . . .
        DB      $80             ; X . . . . . . .
        DB      $80             ; X . . . . . . .

        DB      $E0             ; X X X . . . . . ascii G
        DB      $80             ; X . . . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $E0             ; X X X . . . . .

        DB      $A0             ; X . X . . . . . ascii H
        DB      $A0             ; X . X . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .

        DB      $E0             ; X X X . . . . . ascii I
        DB      $40             ; . X . . . . . .
        DB      $40             ; . X . . . . . .
        DB      $40             ; . X . . . . . .
        DB      $E0             ; X X X . . . . .

        DB      $20             ; . . X . . . . . ascii J
        DB      $20             ; . . X . . . . .
        DB      $20             ; . . X . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $E0             ; X X X . . . . ..

        DB      $A0             ; X . X . . . . . ascii K
        DB      $A0             ; X . X . . . . .
        DB      $C0             ; X X . . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .

        DB      $80             ; X . . . . . . . ascii L
        DB      $80             ; X . . . . . . .
        DB      $80             ; X . . . . . . .
        DB      $80             ; X . . . . . . .
        DB      $E0             ; X X X . . . . .

        DB      $A0             ; X . X . . . . . ascii M
        DB      $E0             ; X X X . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .

        DB      $C0             ; X X . . . . . . ascii N
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .

        DB      $E0             ; X X X . . . . . ascii O
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $E0             ; X X X . . . . .

        DB      $E0             ; X X X . . . . . ascii P
        DB      $A0             ; X . X . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $80             ; X . . . . . . .
        DB      $80             ; X . . . . . . .

        DB      $E0             ; X X X . . . . . ascii Q
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $20             ; . . X . . . . .

        DB      $C0             ; X X . . . . . . ascii R
        DB      $A0             ; X . X . . . . .
        DB      $C0             ; X X . . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .

        DB      $E0             ; X X X . . . . . ascii S
        DB      $80             ; X . . . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $20             ; . . X . . . . .
        DB      $E0             ; X X X . . . . .

        DB      $E0             ; X X X . . . . . ascii T
        DB      $40             ; . X . . . . . .
        DB      $40             ; . X . . . . . .
        DB      $40             ; . X . . . . . .
        DB      $40             ; . X . . . . . .

        DB      $A0             ; X . X . . . . . ascii U
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $E0             ; X X X . . . . .

        DB      $A0             ; X . X . . . . . ascii V
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $40             ; . X . . . . . .

        DB      $A0             ; X . X . . . . . ascii W
        DB      $A0             ; X . X . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $A0             ; X . X . . . . .

        DB      $A0             ; X . X . . . . . ascii X
        DB      $A0             ; X . X . . . . .
        DB      $40             ; . X . . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .

        DB      $A0             ; X . X . . . . . ascii Y
        DB      $A0             ; X . X . . . . .
        DB      $40             ; . X . . . . . .
        DB      $40             ; . X . . . . . .
        DB      $40             ; . X . . . . . .

        DB      $E0             ; X X X . . . . . ascii Z
        DB      $20             ; . . X . . . . .
        DB      $40             ; . X . . . . . .
        DB      $80             ; X . . . . . . .
        DB      $E0             ; X X X . . . . .

        DB      $C0             ; X X . . . . . . ascii OPEN-Brace
        DB      $80             ; X . . . . . . .
        DB      $80             ; X . . . . . . .
        DB      $80             ; X . . . . . . .
        DB      $C0             ; X X . . . . . .

        DB      $00             ; . . . . . . . . ascii BACK-Slash
        DB      $80             ; X . . . . . . .
        DB      $40             ; . X . . . . . .
        DB      $20             ; . . X . . . . .
        DB      $00             ; . . . . . . . .

        DB      $60             ; . X X . . . . . ascii CLOSE-Brace
        DB      $20             ; . . X . . . . .
        DB      $20             ; . . X . . . . .
        DB      $20             ; . . X . . . . .
        DB      $60             ; . X X . . . . .

        DB      $40             ; . X . . . . . . ascii UP-Arrow
        DB      $E0             ; X X X . . . . .
        DB      $40             ; . X . . . . . .
        DB      $40             ; . X . . . . . .
        DB      $40             ; . X . . . . . .

        DB      $20             ; . . X . . . . . ascii LEFT-Arrow
        DB      $40             ; . X . . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $40             ; . X . . . . . .
        DB      $20             ; . . X . . . . .

        DB      $40             ; . X . . . . . . ascii DOWN-Arrow
        DB      $40             ; . X . . . . . .
        DB      $40             ; . X . . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $40             ; . X . . . . . .

        DB      $80             ; X . . . . . . . ascii RIGHT-Arrow
        DB      $40             ; . X . . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $40             ; . X . . . . . .
        DB      $80             ; X . . . . . . .

        DB      $00             ; . . . . . . . . ascii MULTIPLY-Sign
        DB      $A0             ; X . X . . . . .
        DB      $40             ; . X . . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $00             ; . . . . . . . .

        DB      $40             ; . X . . . . . . ascii DIVIDE-Sign
        DB      $00             ; . . . . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $00             ; . . . . . . . .
        DB      $40             ; . X . . . . . .

; ****** =KP: Function to return NEXT CHARacter Key Press
; *** Handle "KP" (no token) Function routine ***
L7734:
        PUSH    BC
        PUSH    DE
        CALL    L7BCB           ; do Vector to CHKIO to read char
        POP     DE
        POP     BC
        LD      L,A             ; HL is output register
        LD      H,$00
        RET

; ****** CHKIO: to Read a CHaracter from Keypad or cassette tape (I/O ??) ***
L773F:
        LD      A,(CHMODE)      ; read 300 baud tape status indicator
        DEC     A               ; to check for <TAP in, VID out> setting
        JR      NZ,L7766                ; (+$21) to GETKEY unless CHMODE was a 1
        CALL    L7837           ; 1 = TAP input, do KEYSCN to chk for Abort
        JP      NZ,L6095        ; to RINIT, start over if ANY Key pressed
        LD      A,(HALTFLG)     ; read HALT flag (non-zero halts program)
        AND     A
        JP      NZ,L6095        ; to RINIT, Re-INITialize if HALT flag set
        LD      HL,(TAPINS)     ; read BOTH 300 baud TAPe buffer pointers
        LD      A,H             ; Get TAPe EXTract pointer
        CP      L               ; Compare to TAPe INSet pointer
        JR      Z,L773F                 ; (-$1a) back to CHKIO if No DATA yet
        LD      HL,TAPBUF       ; point at 300 baud TAPe input ring BUFfer
        LD      L,A             ; (TAPBUF >> 8) + TAPe EXTract pointer
        LD      C,(HL)          ; Get tape data
        CALL    L6149           ; do RAMPIT to adjust TAPe BUFfer
        LD      (TAPEXT),A      ; Update TAPe EXTract pointer
        LD      A,C             ; Get byte
        RET

; ****** GETKEY: to GET a KEYpress from Calculator style keypad or KEYboard BUFfer ***
L7766:
        CALL    L7837           ; do KEYSCN to Get keypad data
        JR      NZ,L7766                ; (-$05) to GETKEY to Wait till no key change
        LD      HL,KEYTMR       ; point at KEYboard scan TiMeR
        LD      (HL),$06        ; set it for keyboard debounce
; *** LOOPER: to Wait for timer to expire ***
L7770:  LD      A,(HL)          ; Timing Loop for 6 tix of
        AND     A               ; Keyboard scan timer (downcounted by Interrupts)
        JR      NZ,L7770                ; (-$04) loop to LOOPER until Zero
        LD      A,(DEVCL0)      ; read BC variable (to un-shift with)
        PUSH    AF              ; and store it
        LD      HL,L786D        ; point at FIRSTL for FIRST Level keycodes
; *** GETK1: to save table pointer ***
L777B:  PUSH    HL              ; store current un-shifted address
        LD      A,(HALTFLG)     ; read HALT flag
        AND     A
        JP      NZ,L6098        ; to RINIT if non-zero
        LD      HL,L78C0        ; point at KTBL4 to scan only for SHIFT KEYS
        LD      DE,$FFEB        ; -21 for size of LOOKUP TABLE (20 keys + color)
        LD      BC,$0414        ; B = Count, C = Port #20
; *** GETK2: to Scan all 4 Keypad columns ***
L778C:  IN      A,(C)           ; get input from ports 20 thru 23
        AND     00100000B       ; mask with $20 for Shift Key
        JR      NZ,L7799                ; (+$07) to SHIFT if Got one
        ADD     HL,DE           ; else Back up to previous table
        INC     C               ; and next port
        DJNZ    L778C                   ; (-$0a) loop to GETK2 to read all 4 ports
        POP     HL              ; restore un-shifted table address
        JR      L77A8                   ; (+$0f) to CHKKEYBUF

; *** SHIFT: to Handle SHIFT key [was GETK3:] Same old story? ***
L7799:  POP     DE              ; discard old beliefs
        LD      A,(DEVCL0)      ; see if it is already same as desired
        CP      (HL)
        JR      Z,L77A7                 ; (+$07) skip to GETK4 if it is
        LD      A,(HL)          ; read shift color from table
        LD      (DEVCL0),A      ; and set Background Color
        CALL    L77FA           ; do a short CLICK
; *** GETK4: to skip Color byte ***
L77A7:  INC     HL              ; Point to keys
; *** CHKKEYBUF: CHecK for KEYboard BUFfer data ***
L77A8:  PUSH    HL              ; store pointer to keys
        LD      HL,(KEYBIN)     ; read both KEYboard Buffer INdex pointers
        LD      A,H
        CP      L
        JR      Z,L77C6                 ; (+$16) skip to GETK5 if No chars added
        LD      E,H             ; find KEYBoard EXtraction location
        LD      D,$00
        LD      HL,KEYBUF       ; point at KEYboard BUFfer
        ADD     HL,DE
        LD      D,(HL)          ; read a NEW KEY from buffer
        CALL    L7867           ; do RAMPKB to adjust KEYBEX
        LD      (KEYBEX),A      ; write to KEYboard Buffer EXtraction pointer
        POP     AF              ; unstore KEYpad pointer from Stack
        POP     AF              ; restore Old BC variable
        LD      (DEVCL0),A      ; cancel shift color
        LD      A,D
        JR      L77EE                   ; (+$28) to GOPLUS10

; *** GETK5: now Scan for any Normal Key depression ***
L77C6:  POP     HL
        CALL    L7837           ; do KEYSCN to Get input
        JR      Z,L777B                 ; (-$51) back to GETK1 if no Key DOWN
        DEC     A               ; convert 0 to 23 to ASCII by Table lookup
        LD      C,A
        LD      B,$00
        ADD     HL,BC           ; Point to conversion
        POP     AF
        LD      (DEVCL0),A      ; Reset original BC color
        LD      A,(HL)          ; get Key code from Table
        AND     A
        JR      Z,L7831                 ; (+$58) to INIJMP to Reset if Key was HALT
        CP      $01             ; converts as a Meaningless unused key ?
        JP      Z,L773F         ; to CHKIO to Go Doit again if A was 1
        PUSH    AF              ; Good key... store Key code
        CP      NLLN            ; is $67 or greater? [last table entry is 99 ($63) ??]
        JR      NC,L77ED                ; (+$0a) skip to CHKI02 if a word
        SYSSUK  INDEXB          ; UPI INDEX Byte by A for TABLE POSITION
        DW      L7950 + 7       ; ... Base Address = 14679 (DICKY + 7)
        ;
        INC     A
        JR      NZ,L77ED                ; (+$03) skip to CHKI02 if was not -1
        CALL    L77FA           ; do CLICK for $FF (GO,ERASE,SPACE,+,-,0,x,divide)
; *** CHKI02: to exit ***
L77ED:  POP     AF              ; restore converted key
; *** GOPLUS10: to Handle GO+10 key or return ***
L77EE:  CP      NLLN
        RET     NZ              ; done unless 103 ($67) for GO+10
        LD      HL,$0005        ; Yes, digits = 5, Leading ZERO's Off
        LD      (NLLNCT),HL     ; write to set CounTer and Zero Supress
        LD      A,CR            ; set to Carriage Return as First Character
        RET

; *** CLICK: new CLICK routine (from Astro BASIC) ***
L77FA:  LD      A,(NEWTMR)      ; read NEW note TiMeR for current note
        AND     A
        JR      NZ,L77FA                ; (-$06) wait until NEW note TiMeR = 0
        LD      A,G0            ; value 253 ($FD) not "GO"
        LD      (MUZTON),A      ; write to MUSic TONe value
        LD      A,(DEVTEM)      ; read NT for note time
        AND     A
        RET     Z               ; Silence if Tempo = 0
        LD      A,$01           ; 1 beat delay
        LD      (NEWTMR),A      ; write to NEW note TiMeR for next note
        RET

; ****** WHATSU: Check for PAUSE or HALT key while Program is running ***
L7810:
        CALL    L7BD4           ; do Null Function vector
        PUSH    BC
        PUSH    DE
        LD      A,(HALTFLG)     ; read HALT flag (non-zero halts program)
        AND     A
        JP      NZ,L6098        ; to RINIT if Not Zero
        CALL    L7837           ; do KEYSCN to Get calculator input
        SUB     $02             ; Freeze?
        JR      Z,L782A                 ; (+$07) to FRZKEY if PAUSE key
        DEC     A
        JR      Z,L7831                 ; (+$0b) to INIJMP if HALT key
        CP      $01             ; set ZERO flag if 4 ??
        JR      L7834                   ; (+$0a) to FRZGBK to leave

; *** FRZKEY: wait for another key ***
L782A:  CALL    L7837           ; do KEYSCN for non-zero key to release
        JR      Z,L782A                 ; (-$05) loop FRZKEY until all keys released
        CP      $03             ; was another HALT nailed?
; *** INIJMP: to JuMP to INIT if so ***
L7831:  JP      Z,L6098         ; to RINIT if ZERO flag is set
; *** FRZGBK: else to eXit ***
L7834:  POP     DE
        POP     BC
        RET

; ****** KEYSCN: to run a KEYpad SCAN (all but shift) ***
L7837:
        LD      BC,$0414        ; B = Count, C = Port #20
        LD      DE,KEYTRK       ; read KEYboard debounce TRacKer
        PUSH    BC
        PUSH    DE
        PUSH    HL
        CALL    L6953           ; do RNDNUM to update 60 times per Second
        POP     HL
        POP     DE
        POP     BC
; *** KYSCN1: for all 4 input ports ***
L7846:  IN      A,(C)           ; for 20 through 23 (Scan Keypad)
        AND     00011111B       ; mask with $1F for all keys
        JR      NZ,L7852                ; (+$06) to KYSCN2 if one pressed
        INC     C
        DJNZ    L7846                   ; (-$09) to KYSCN1 for next column
        XOR     A
        LD      (DE),A          ; set last key = 0
        RET

; *** KEYSCN2: depression found, jump up and down ***
L7852:  DEC     B
        LD      C,$00          ; find the bit number
; *** KYSCN4: for each bit until located ***
L7855:  RRCA                   ; shift bit over
        JR      C,L785B                 ; (+$03) to KYSCN3 if the one
        INC     C              ; else count up
        JR      L7855                   ; (-$06) to KYSCN4 to try again

; *** KEYSCN3: found bit, assemble keycode ***
L785B:  LD      A,C             ; A & C has 1< # of times RRCA of L7855
        RLCA                    ; times 2
        RLCA                    ; times 4
        OR      B               ; combine with Column number
        INC     A               ; Keys 1-24
        LD      B,A
        LD      A,(DE)
        XOR     B
        LD      A,B             ; Save new value
        RET     Z               ; Leave if same as last time
        LD      (DE),A          ; else update tracker
        RET                     ;  and leave

; ****** RAMPKB: to increment KEYboard Buffer INsert (or EXtract) pointer ***
L7867:
        INC     A
        CP      $28
        RET     NZ              ; if not to KEYBUF + 40 yet
        XOR     A               ; else Zero it
        RET

; ********* BASIC KEYPAD OVERLAY TABLE
; ****** FIRSTL: for TABLE OF FIST LEVEL KEYCODES
; *** CHARACTER TABLE, NO SHIFT KEYS ***
L786D:
        DB      CR              ; Go
        DB      EDKEY           ; Pause (and EDit KEY)
        DB      $00             ; Halt
        DB      $63             ; Divide
        DB      '7'
        DB      '8'
        DB      '9'
        DB      $62             ; Multiply
        DB      '4'
        DB      '5'
        DB      '6'
        DB      '-'
        DB      '1'
        DB      '2'
        DB      '3'
        DB      '+'
        DB      ' '
        DB      '0'
        DB      RUBOUT
        DB      '='

; ****** KTBL1: for FIRST SHIFT KEY
; *** PORT 17 SHIFT KEY (GREEN BACKGROUND) ***
; L7881:
        DB      $A7             ; FIRST SHIFT KEY COLOR = Green
        DB      CR              ; (green + Go)
        DB      $01             ; (green + Pause) [not EDKEY ??]
        DB      $00             ; (green + Halt)
        DB      $01             ; (green + Divide)
        DB      'A'
        DB      'D'
        DB      'G'
        DB      'J'
        DB      'M'
        DB      'P'
        DB      'S'
        DB      'V'
        DB      'Y'
        DB      $5F             ; Left Arrow
        DB      $5E             ; Up Arrow
        DB      '&'
        DB      '$'
        DB      '<'
        DB      '('
        DB      '#'

; ****** KTBL6: for SECOND SHIFT KEY
; *** PORT 16 SHIFT KEY (RED BACKGROUND) ***
; L7896:
        DB      $5F             ; SECOND SHIFT KEY COLOR = Red
        DB      CR              ; (red + Go)
        DB      $2F             ; Slash
        DB      $00             ; (red + Halt)
        DB      $5B             ; Left Bracket
        DB      'B'
        DB      'E'
        DB      'H'
        DB      'K'
        DB      'N'
        DB      'Q'
        DB      'T'
        DB      'W'
        DB      'Z'
        DB      $27             ; Apostrophe
        DB      '.'
        DB      '@'
        DB      ','
        DB      $22             ; Quotes
        DB      ';'
        DB      '%'

; ****** KTBL7: TABLE THE THIRD
; *** PORT 15 SHIFT KEY (BLUE BACKGROUND) ***
; L78AB:
        DB      $0F             ; THIRD SHIFT KEY COLOR = Blue
        DB      CR              ; (blue + Go)
        DB      $5C             ; Backslash
        DB      $00             ; (blue + Halt)
        DB      $5D             ; Right Bracket
        DB      'C'
        DB      'F'
        DB      'I'
        DB      'L'
        DB      'O'
        DB      'R'
        DB      'U'
        DB      'X'
        DB      '!'
        DB      $61              ; Right Arrow
        DB      $60              ; Down Arrow
        DB      '*'
        DB      '?'
        DB      '>'
        DB      ')'
        DB      ':'

; ****** KTBL4: TOKEN KEY
; *** PORT 14 SHIFT KEY (WORDS) ***
L78C0:
        DB      $77             ; WORDS KEY COLOR = Gold
        DB      NLLN            ; GO+10
        DB      EDKEY           ; (word + Pause)
        DB      $6A             ; RUN_token
        DB      $68             ; LIST_token
        DB      $72             ; FOR_token
        DB      $77             ; TO_token
        DB      $75             ; STEP_token
        DB      $6B             ; NEXT_token
        DB      $6F             ; GOSUB_token
        DB      $70             ; RETURN_token
        DB      $76             ; RND_token
        DB      $6D             ; IF_token
        DB      $69             ; CLEAR_token
        DB      $6C             ; LINE_token
        DB      $71             ; BOX_token
        DB      $6E             ; GOTO_token
        DB      EDKEY           ; (word + SPACE)
        DB      $73             ; INPUT_token
        DB      $01             ; (word + BackSpace)
        DB      $74             ; PRINT_token

;                    More Routines here

; ****** MU=: to PLAY a NOTE (without echoing to TV=) Device Variable to Play Note
; *** Handle "MU" or "M." (no token) Command routine ***
L78D5:
        TSTC    '=',L78E4       ; macroMATCHorSKIP (+$0A) to JP_ASK_WHAT10
        CALL    L7BBF           ; do Vector to EVALEXP
        LD      A,L
        CALL    L7BCE           ; do Vector to PNOTE tone for key in A
        JP      L6460           ; to GETCHAR to Get Next Command

; *** JP_ASK_WHAT10: ***
L78E4:  JP      L7B53           ; to StoreDEthenASK_WHAT?

; ****** PNOTE: SUBROUTINE TO PLAY A NOTE
; *** NOTE OUTPUT *** Play NOTE tone for key in A ***
L78E7:
        PUSH    HL
        PUSH    DE
        PUSH    AF
        LD      H,A
; *** PRWAIT: to Wait for previous parameters to be eaten ***
L78EB:  LD      A,(NEWTMR)      ; read NEW note TiMeR for next note
        AND     A
        JR      NZ,L78EB                ; (-$06) to PRWAIT
        LD      A,H
        CP      $63
        JR      Z,L7924                 ; (+$2e) to PNOTDV if 99 (ascii 'DIVIDE Sign')
        CP      $62
        JR      Z,L792B                 ; (+$31) to PNOTML if 98 (ascii 'MULTIPLY Sign')
        CP      '+'
        JR      Z,L792F                 ; (+$31) to PNOTPL if 43 ($2B) ascii 'PLUS Sign'
        CP      '-'
        JR      Z,L7932                 ; (+$30) to PNOTMN if 45 ($2D) ascii 'MINUS Sign'
        CP      '0'
        JR      Z,L7936                 ; (+$30) to PNOTZ if 48 ($30) ascii 'ZERO'
        LD      HL,L7950 + 7    ; Offset past DICKS MUSIC SYSTEM NOTE LOOKUP Table to DICKY + 7
; *** TSTOR: Tone STORe routine by A from table at HL ***
L7909:  SYSTEM  INDEXB          ; UPI INDEX Byte by A
        ;
        INC     A
        JR      Z,L791C                 ; (+$0e) to PNOTCL if -1 ($FF) for CLICK sound
        INC     A
        JR      Z,L7942                 ; (+$31) to ANSW if -2 ($FE) for NUMBER key
        DEC     A
        DEC     A
        LD      (MUZTON),A      ; write next note to MUSic TONe value
        LD      A,(DEVTEM)      ; read NT variable
        LD      (NEWTMR),A      ; write to NEW note TiMeR for next note
; *** PNOTCL: to Play NOTe as a CLick only ***
L791C:  XOR     A               ; set for normal notes
; *** PSHARP: to save Play SHARP (or flat) for next note ***
L791D:  LD      (SHARPF),A      ; write to music note SHARP/Flat indicator
; *** LINKB: LINK Back to return ***
L7920:  POP     AF
        POP     DE
        POP     HL
        RET

; *** PNOTDV: to Play next NOTe lower after a DiVide sign ***
L7924:  LD      A,OA1           ; 143 ($8F) for Down an octave
; *** PMOSC: to save Play Master OSCillator for next note ***
L7926:  LD      (MUZMO),A       ; write to MUSic Master Oscillator setting
        JR      L7920                   ; (-$0b) to LINKB to return

; *** PNOTML: to Play next NOTe higher after a MuLtiply sign ***
L792B:  LD      A,OA3           ; 35 ($23) for Up an octave
        JR      L7926                   ; (-$09) to PMOSC to Save it

; *** PNOTPL: to Play next NOTe sharp after a PLus sign ***
L792F:  LD      A,$01           ; Set for sharps
        DB      $11             ; does a LD  DE,$023E to Skip 2 bytes
; *** PNOTMN: to Play next NOTe flat after a MiNus sign ***
L7932:  DB      $3E             ; does a LD A,$02 to Set for flats
        DB      $02
        JR      L791D                   ; (-$19) to PSHARP to save it

; *** PNOTZ: to Play NOTe Zero routine ***
L7936:  LD      HL,MUZTMR       ; point to MUSic TiMeR
        LD      A,(DEVTEM)      ; read NT for TEMpo variable
        DI
        ADD     A,(HL)          ; add NT to MUSic TiMeR
        LD      (HL),A          ; save as new MUSic TiMeR
        EI
        JR      L7920                   ; (-$22) to LINKB to LINK Back

; *** ANSW: for Dick AiNSWorth's NUMBER Key music ***
L7942:  LD      A,(SHARPF)      ; read music note SHARP/Flat indicator
        SYSSUK  INDEXW          ; UPI INDEX Word by A [not loaded!]
        DW      L7950           ; ... Base Address = 14672 (DICKY)
        ;
        EX      DE,HL           ; Entry looked up into HL
        POP     AF              ; restore Number
        PUSH    AF
        SUB     '1'             ; Set for proper increment
        JR      L7909                   ; (-$47) to TSTOR for HL+A to HL

; ****** DICKY: for DICKS MUSIC SYSTEM NOTE LOOKUP Table
; note: does a 1-tick CLICK if set to $FF ***
L7950:
        DW      L795D           ; NORMAL note table

        DW      L796F           ; SHARPS note table

        DW      L7956           ; FLATS note table

; *** FLATS: for FLAT 1-8 TABLE, also NULL and ASCII VALUE NOTE TABLE 0 to 5 ***
L7956:
        DB      $64,$59,$4F,$4A,$42,$3B,$34

; *** NORMAL: for NORMAL 1-8 TABLE, also ASCII VALUE NOTE TABLE 6 to 12 & 13 (Carriage return) ***
L795D:
        DB      $5E,$54,$4A,$46,$3E,$37,$31
        DB      $FF             ; DICKY + 7 + CR

; *** BLANKS: NOT TV=<Carriage Return>: routine (use ) ***
; L7965:  LD      A,$0D           ; use instead direct L72E4: OUTPUTCR
;         JP      L7BC8           ; to Vector to TV=(NT) and RETurn
        DB      $00,$00,$00,$00,$00

; *** NOT SPace PRinter OUTput CHaracter stub ***
; L796A:  LD      A,' '           ; 32 ($20) ascii 'SPACE'
;         JP      L7E81           ; do OUTCH to to VDM to continue
        DB      $00,$00,$00,$00,$00

; *** SHARPS: for SHARP 1-8 TABLE, also ASCII VALUE NOTE TABLE 24 to 30 ***
L796F:
        DB      $59,$4F,$46,$42,$3B,$34,$2E

; Each Letter has its own Note offset DICKY + 7 + ASCII
        DB      $FF             ; ASCII 31 (Erase aka RUBOUT)

; 16 SYMBOLS from Space ! " # $ % & ' ( ) * + , - . /
        DB      $00,$E1,$D4,$C8,$BD,$B2,$A8,$9F
        DB      $96,$8D,$85,$FF,$77,$FF,$6A,$64

; Flags for NUMBERS 0 through 7
        DB      $FF,$FE,$FE,$FE,$FE,$FE,$FE,$FE

; NUMBERS 8 and 9 plus 6 SYMBOLS from  : ; < = > ?
        DB      $2E,$2C,$29,$27,$25,$22,$20,$1F

; AT sign and LETTERS A through Z plus  [ \ ] Up Left
        DB      $1D,$1B,$1A,$18,$17,$15,$14,$13
        DB      $12,$11,$10,$0F,$0E,$0D,$0B,$0A
        DB      $09,$08,$07,$06,$05,$04,$03,$02
        DB      $01,$64,$5E,$59,$54,$4F,$4A,$46

; Ending with Down and Right then Multiply and Divide
        DB      $42,$3E,$FF,$FF

; ****** CINP300: for 300 baud TAPE input (any data on Tape acts as a Key Press)
; *** Handle ":IN.300" or <':' and INPUT_token and "300"> (no token) Command routine ***
L79BB:
        CALL    L6177           ; do RUNA to Prepare for tape input
        JP      L6460           ; to GETCHAR to Get Next Command

; ****** CLST300: for 300 baud TAPE verification (echos to Screen until :RETURN entered)
; *** Handle ":L.300" or <':' and LIST_token and "300"> (no token) Command routine ***
L79C1:
        CALL    L6177           ; do RUNA to Prepare for tape input
L79C4:  CALL    L7BCB           ; do Vector to CHKIO to read char
        CALL    L7BC8           ; do Vector to TV=(NT)
        JR      L79C4                   ; (-$08) loop until COLONRST

; ****** STARPRT: for 300 baud (serial ??) PRINTER output (any TV= also goes to Printer)
; *** Handle "*P." or <'*' and PRINT_token> (no token) Command routine ***
L79CC:
        LD      A,$06           ; for <KBD in, PRT out>
        DB      $01             ; does a LD BC,$023E instead of LD A,$02
; *** CPRT300: entry point for <COLONPRT and "300"> (any TV= also goes to 300 baud Tape) ***
L79CF:  DB      $3E             ; does a LD A,$02
        DB      $02             ; for <KBD in, TAP out>
        LD      (CHMODE),A      ; write a 6 or 2 to 300 baud tape status indicator
        JP      L6460           ; to GETCHAR to Get Next Command

; ****** COLONRUN: for 300 baud TAPE input (until end) then execute program
; *** Handle ":RUN" (but NOT ":R.") or <':' and RUN_token> (no token) Command routine ***
L79D7:
        CALL    L6177           ; do RUNA to Prepare for tape input
        LD      HL,NORMEM       ; point to [som] at $4000
        PUSH    HL
; *** INBLK300: to INput a BLocK, HL = store addr ***
L79DE:  PUSH    HL              ; store storage addr.
        CALL    L7BCB           ; do Vector to CHKIO to read char
        POP     HL              ; restore storage addr.
        LD      (HL),A
        INC     HL
        BIT     7,L
        JR      Z,L79DE                 ; (-$0b) loop to INBLK300 until $4080 reached
        RET

; ****** TOUTCH: for 300baud Tape OUTput CHaracter in D subroutine ***
L79EA:
        LD      A,(CHMODE)      ; read 300 baud tape status indicator
        CP      $06
        JR      Z,L7A1E                 ; (+$2d) to OUTX1 if set to PRT out
        AND     00000010B       ; mask with $02 for TAP out
        RET     Z               ; conditional return if bit 1 is OFF
; *** OUT1: Handle TAPe or PrinTeR OUTput ***
L79F4:  LD      C,D             ; copy 8 bits of data
        RLC     C               ; make a start bit
; *** OUT2: loop until clock high ***
L79F7:  IN      A,(SW2)         ; read inport 18 ($12) for JOYSTICK #3
        AND     00000010B       ; mask with $02 for DOWN
        JR      Z,L79F7                 ; (-$06) to OUT2 while clock low
        LD      B,$0A           ; for 10 bits
; *** OUT3: loop here for count of ten ***
L79FF:  LD      A,$C0
; for WASTEIT1: timing loop to Give clock some time ***
L7A01:  DEC     A
        JR      NZ,L7A01                ; (-$03) to WASTEIT1 [since macro is not defined yet]
        DEC     B               ; count output bits
        RET     Z               ; conditional return ?? when done
        IN      A,(SW2)         ; read inport 18 ($12) for JOYSTICK #3
        LD      E,A             ; save old value
; *** OUT4: inner loop for ?? ***
L7A09:  IN      A,(SW2)         ; read inport 18 ($12) for JOYSTICK #3
        XOR     E               ; look for change in direction
        AND     00000010B       ; mask with $02 for bit 1
        JR      Z,L7A09                 ; (-$07) loop to OUT4 until CHANGE
        LD      A,E             ; unsave old value
        XOR     C               ; toggle with CHAR data
        AND     00000010B       ; mask with $02 for DOWN
        JR      Z,L7A18                 ; (+$02) skip to OUT5 if clock low
        IN      A,(SW2)         ; read inport 18 ($12) for JOYSTICK #3
; *** OUT5: prepare for next bit to send ***
L7A18:  SET     1,C             ; mark old bit as sent
        RRC     C               ; align next bit
        JR      L79FF                   ; (-$1f) loop to OUT3 for next bit

; *** OUTX1: *PRINT process just blocks tokens from printing ***
L7A1E:  LD      A,D
        CP      $68             ; 104 (ascii 'LIST_token')
        JR      C,L79F4                 ; (-$2f) to OUT1 if not word
        RET

; ****** CKHLDE: to ChecK HL and DE registers then COMPare them ***
L7A24:
        LD      A,H
        XOR     D
        JP      P,L7A2A         ; to COMP if same sign
        EX      DE,HL           ; else EXchange first
; ****** COMP: to COMPare HL and DE (but old A is lost) routine
; *** Return with Z for HL = DE, CARRY set if DE > HL ***
L7A2A:
        LD      A,H
        CP      D
        RET     NZ
        LD      A,L
        CP      E
        RET

; ****** ZONATNL: returns Z-flag set ON if char was a NL or ';' ***
L7A30:
        CP      ';'             ; 59 ($3B) ascii 'SemiColon'
        RET     Z               ; conditional return if found
L7A33:  CP      CR              ; 13 ($0D) ascii 'Carriage Return'
        RET

; ****** SKIPSPC: read and SKIP ahead until not a SPaCe routine
; *** return the first non-blank character in A and pointed to by DE ***
L7A36:
        LD      A,(DE)
        CP      ' '             ; 32 ($20) ascii 'SPACE'
        RET     NZ              ; exit when no more spaces to eat
        INC     DE
        JR      L7A36                   ; (-$07) loop

; ****** TSTCH: TEST CHARacter (match inline char or jump relative 2nd inline byte) routine
; used only in TSTC and TSTCC macros [taken straight from TinyBASIC RST $08 routine] ***
L7A3D:
        EX      (SP),HL         ; Get (caller+1)
        CALL    L7A36           ; do SKIPSPC to put first non-blank in A
        CP      (HL)            ; is A the same as Byte that follows Call ?
        INC     HL              ; Next location past match byte
        JR      Z,L7A4C                 ; (+$07) skip if found a match
        PUSH    BC              ; store BC
        LD      C,(HL)          ; else Get # of bytes to skip
        LD      B,$00
        ADD     HL,BC           ; and add next byte to HL
        POP     BC              ; restore BC
        DEC     DE              ; Stay stuck on non-match
; *** TC1: if a match, skip those bytes ***
L7A4C:  INC     DE              ; Next char.
        INC     HL              ; set RETurn address past number
        EX      (SP),HL         ; and return farther along
        RET

; ****** TSTNUM: Get possible (line) number and returns Number in HL
; note: way different than TinyBASIC TSTNUM routine ***
L7A50:
        LD      HL,$0000        ; load with NULL pointer
        LD      B,H
        TSTC    '!',L7A81       ; macroMATCHorSKIP (+$28) to TNM2 if not Bang
; *** TNM1: loop for up to four HEX numerals ***
L7A59:  LD      A,(DE)          ; Get character from USER's BASIC program or BUFFER
        CP      '0'
        RET     C               ; return if less than 48 ($30) ascii 'ZERO'
        CP      'G'
        RET     NC              ; return if greater than or equal 71 ($47) ascii 'G'
        CP      ':'
        JR      C,L7A69                 ; (+$05) skip if less than 58 ($3A) ascii 'COLON'
        SUB     $37             ; minus 55 to make remaining ASCII into 3 through 15
        CP      $0A             ; keep 10 through 15 (was 'A' through 'F') and
        RET     C               ; throw out 3 through 9 (was ';' through '@')
; didn't bail so stuff a HEX digit
L7A69:  AND     00001111B       ; mask with $0F (not needed ??)
        PUSH    AF
        LD      A,H
        AND     11110000B       ; mask with $F0
        JP      NZ,L7B90        ; to StoreDEthenASK_HOW? if already a fourth digit
        POP     AF
        INC     B               ; counts number of digits
; does HL = 16 * HL + (new digit)
        ADD     HL,HL           ; times 2
        ADD     HL,HL           ; times 4
        ADD     HL,HL           ; times 8
        ADD     HL,HL           ; times 16
        ADD     A,L
        LD      L,A
        LD      A,$00
        ADC     A,H
        LD      H,A
        INC     DE
        JR      L7A59                   ; (-$28) to TNM1 for next Hex digit

; *** TNM2: if not a Bang! then read up to five decimal numbers ***
L7A81:  CP      '0'
        RET     C               ; conditional return if less than 48 ($30) ZERO
        CP      ':'
        RET     NC              ; conditional return if greater than or equal 58 ($3A) COLON
        LD      A,11110000B     ; mask $F0 with H if > 15 there is no room for next digit
        AND     H
        JP      NZ,L7B90        ; to StoreDEthenASK_HOW? if already has 4096 or greater
; didn't bail so stuff a DECIMAL digit
        INC     B
        PUSH    BC              ; store number of digits
; does HL = 10 * HL + (new digit)
        LD      B,H
        LD      C,L
        ADD     HL,HL           ; times 2
        ADD     HL,HL           ; times 4
        ADD     HL,BC           ; plus 1 equals x5
        ADD     HL,HL           ; times 2 now equals x10
        LD      A,(DE)          ; and digit is from TXT or BUFFER
        INC     DE
        AND     $0F             ; striping the ASCII code
        ADD     A,L
        LD      L,A
        LD      A,$00
        ADC     A,H
        LD      H,A
        POP     BC              ; restore number of digit
        LD      A,(DE)          ; read next digit AFTER from TXT
        JP      P,L7A81         ; to TNM2 loop unless it went over 32767
        JP      L7B90           ; to StoreDEthenASK_HOW?

; ********* PRNSTRG: to PRiNt STRinG in DE (terminated by NULL) routine ***
L7AA7:
        SUB     A               ; zero accumulator
; *** PS1: called by QTSTG to Print the String (terminated by Delimiter in A) ***
L7AA8:  LD      B,A             ; B = Delimiter
; *** PS2: for each CHARacter in the String ***
L7AA9:  LD      A,(DE)          ; Get USER's BASIC character
        INC     DE              ; Increment USER's Program Counter
        CP      B               ; See if character is Delimiter (last character of line #)
        RET     Z               ; conditional return if so
        CALL    L7BC8           ; do Vector to TV=(NT)
        CP      CR              ; check for Carriage Return
        JR      NZ,L7AA9                ; (-$0b) loop to PS2 if not CR
        RET

; ****** QTSTG: check for a QuoTed "STrinG" (and Handle it) routine ***
L7AB5:
        TSTCC   $22,L7AC8       ; macroMATCHorSKIP (+$0E) to SINGLE unless quotes found
        LD      A,'"'           ; 34 ($22) ascii 'QUOTES' for Opening Quotes
; *** QT1: re-entry point for SINGLE ***
L7ABC:  CALL    L7AA8           ; do PS1 with Delimiter in A
        CP      CR              ; check for Carriage Return (ignore omitted Closing Quotes)
        POP     HL              ; unstore Return Address
        JP      Z,L643E         ; to RUNX1 if it was a CR
        INC     HL              ; else returns 2 bytes late If Found
        INC     HL
        JP      (HL)            ; to Return Address PLUS TWO

; *** SINGLE: QTSTG also works with 'single-quotes' as well ***
L7AC8:  TSTCC   $27,L7AD1       ; macroMATCHorSKIP (+$04) to stub unless opening apostrophe
        LD      A,"'"           ; 39 ($27) ascii 'APOSTROPHE'
        JR      L7ABC                   ; (-$15) to QT1 to continue

; *** if Not a '"' or "'" then RETurn stub ***
L7AD1:  RET

; ****** PRTCHS: to PRinT the CHaracter String in DE (until Ending position) routine ***
L7AD2:
        LD      A,E             ; read current position
        CP      B
        RET     Z               ; conditional return if reached B
        LD      A,(DE)          ; else read a CHARacter
        CALL    L7BC8           ; do Vector to TV=(NT)
        INC     DE              ; for next Character
        JR      L7AD2                   ; (-$0a) loop to PRTCHS

; ****** PRTNUM: to PRinT the NUMber in HL (padded to C digits) routine ***
L7ADC:
        PUSH    DE
        LD      DE,$00FF
        PUSH    DE
        LD      A,(DEVNBAS)     ; read Number BASe variable
        AND     00111111B       ; mask with $3F to strip top 2 bits
        CP      $02             ; test for Base 2 [for BRB1.0 ??]
        JR      NC,L7AEC                ; (+$02) if at least 2
        LD      A,$0A           ; else force Base 10
; *** PN0: [up to Base 31 allowed ??] ***
L7AEC:  LD      E,A
        LD      D,$00
        LD      B,$00
        CALL    L69B4           ; do CHKSGN to CHecK SiGN of HL
        JP      P,L7AFA         ; skip to PN1 if Number is POSITIVE
        LD      B,'-'           ; else B = 45 ($2D) ascii 'MINUS Sign'
        DEC     C               ; because '-' takes up space
; *** PN1: on Sign or No Sign ***
L7AFA:  DEC     C
        PUSH    BC
; *** PN2: DIVide HL by 10 ***
L7AFC:  CALL    L699F           ; do DIVIDE HL by DE (results in BC)
        LD      A,B             ; Result 0
        OR      C
        JP      Z,L7B0B         ; to PN3 if Yes, we got all
        EX      (SP),HL         ; else No, save Remainder
        DEC     L               ; and Count Space
        PUSH    HL              ; HL is old BC
        LD      H,B             ; Move Result to BC
        LD      L,C
        JR      L7AFC                   ; (-$0f) loop to PN2 to Divide by 10

; *** PN3: We got all digits in the Stack ***
L7B0B:  POP     BC
; *** PN4: if Space Count NEGative, no leading Blanks ***
L7B0C:  DEC     C
        LD      A,C
        OR      A
        JP      M,L7B19         ; to PN5 if Sign is NEGATIVE
        LD      A,' '           ; else 32 ($20) ascii 'SPACE'
        CALL    L7BC8           ; do Vector to TV=(NT) SPOUTCH
        JR      L7B0C                   ; (-$0d) to PN4 for more

; *** PN5: to Print Sign ***
L7B19:  LD      A,B
        OR      A
        CALL    NZ,L7BC8        ; maybe do Vector to TV=(NT) - or NULL
        LD      E,L             ; Last Remainder in E
; *** PN6: to Check digit in E ***
L7B1F:  LD      A,E
        CP      $FF             ; -1 is flag for No more
        POP     DE              ; restore DE or pull Next from Stack
        RET     Z               ; if done conditional return
        ADD     A,'0'           ; plus 48 ($30) to make ASCII
        CP      ':'             ; Still less than a 58 ($3A) ?
        JR      C,L7B2C                 ; (+$02) skip to PN7 if '0' to '9'
        ADD     A,$07           ; No, make into 'A' to 'F'
; *** PN7: and Print the digit ***
L7B2C:  CALL    L7BC8           ; do Vector to TV=(NT)
        JR      L7B1F                   ; (-$12) to PN6 to go back for more

; ****** PRTLN: to PRinT the Line Number ***
L7B31:
        LD      A,(DE)          ; Get USER's BASIC char
        LD      L,A             ; Low order Line #
        INC     DE              ; Set BASIC to next byte
        LD      A,(DE)          ; Get USER's BASIC char
        LD      H,A             ; High order Line #
        INC     DE              ; Set BASIC to next byte
        LD      C,$02           ; Print 2 digit (minimum) Line #
        CALL    L7ADC           ; do PRTNUM to PRinT NUMber in HL
        LD      A,' '           ; 32 ($20) ascii 'SPACE'
        CALL    L7BC8           ; do Vector to TV=(NT)
        RET

; ****** "WHAT?<cr>" unterminated text string ***
L7B42:
        DB      'W','H','A','T','?',CR

; ****** "HOW?<cr>" unterminated text string ***
L7B48:
        DB      'H','O','W','?',CR

; ****** "SORRY<cr>" unterminated text string ***
L7B4D:
        DB      'S','O','R','R','Y',CR

; *** QWHAT: StoreDEthenASK_WHAT?: to Store Text Pointer then ASK "WHAT?<cr>" stub ***
L7B53:  PUSH    DE
; ****** AWHAT: ASK_WHAT?thenSTOP: to ASK "WHAT?<cr>" and then STOP routine ***
L7B54:
        LD      DE,L7B42
        JP      L7BD1           ; to Vector to DISPMSG to Handle ERROR Message

; ****** DISPMSG: DISPlays error MesSaGe string in DE (then STOP)
; aka ERROR: vectors here after ASK_WHAT?, ASK_HOW?, or SAY_SORRY ***
L7B5A:
        CALL    L72E4           ; do OUTPUTCR [NOT L7965 TV=<cr> !!]
        CALL    L7AA7           ; do PRNSTRG (NULL terminated)
        LD      HL,(CURRNT)     ; read CURReNT Line address
        PUSH    HL              ; store it
        EX      DE,HL           ; Check the Value
        LD      A,(DE)
        LD      H,A
        INC     DE
        LD      A,(DE)
        OR      H
        EX      DE,HL
        POP     DE              ; Set DE to line #
        JP      Z,L61C0         ; to STOP if 0, just restart
        EX      DE,HL
        LD      A,(DE)          ; read hi byte of Line Number
        EX      DE,HL
        OR      A
        JP      M,L6B9C         ; to INPERR (redo input) if NEGATIVE
        CALL    L7B31           ; else do PRTLN to PRinT Line Number
        POP     BC              ; BC = Error Addr.
        LD      B,C             ; save lo byte for End of 'PRTCHS'
        CALL    L7AD2           ; do PRTCHS to PRinT CHaracterS
        LD      A,'?'           ; 63 ($3F) ascii 'QUESTION Mark'
        CALL    L7BC8           ; do Vector to TV=(NT) a '?'
        CALL    L7AA7           ; do PRNSTRG (remainder of Line)
        JP      L61C0           ; to STOP to continue

; *** StoreDEthenSAY_SORRY: Store Text Pointer then SAY "SORRY<cr>" stub ***
L7B89:  PUSH    DE
; ****** SAY_SORRYthenSTOP: SAY "SORRY<cr>" and then STOP subroutine ***
L7B8A:
        LD      DE,L7B4D
        JP      L7BD1           ; to Vector to DISPMSG to Handle ERROR Message

; *** StoreDEthenASK_HOW?: Store TEXT Pointer then ASK "HOW?<cr>" stub ***
L7B90:  PUSH    DE
; ****** ASK_HOW?thenSTOP: ASK "HOW?<cr>" and then STOP subroutine ***
L7B91:
        LD      DE,L7B48
        JP      L7BD1           ; to Vector to DISPMSG to Handle ERROR Message

; ************ VECTOR to ViperSoft BASIC execution start ***
L7B97:
        JP      L6003           ; to START to begin

; TXT: pointer at $7B9A in RAM !! [change Program area start here] !!
L7B9A:    ; word start of TeXT area [sot] pointer (loads as EXTMEM + $0400)
        DW      $8400           ; [preset to default TeXT area start]

; NOT !! ENDTXT: pointer in RAM [change RAM SEARCH and Clear start here] !!
L7B9C:  DW      EXTMEM          ; [preset to $8000 for start of EXTended MEMory]

; *** Null Function vector at Start of NLthenSTOP subroutine ***
L7B9E:  RET                     ; Null RETurn
        DB      $00,$00         ; reserved for JP address

; *** User Hook vector to ViperSoft PRINTER / KEYBOARD SCAN routine ***
L7BA1:  JP      L7FD0           ; to INC TIMe then service PRINTER and KEYBOARD

; *** Null Function vector at End of LPINT routine ***
L7BA4:  RET                     ; Null RETurn
        DB      $00,$00         ; reserved for JP address

; *** Null Function vector at Start of STOP routine ***
L7BA7:  RET                     ; Null RETurn
        DB      $00,$00         ; reserved for JP address

; *** User Hook vector to MVDN routine *** [only used once ??]
L7BAA:  JP      L6347           ; to MVDN to MoVe a block DowN

; *** User Hook vector to MVUP routine *** [not used ??]
; L7BAD:
        JP      L633D           ; to MVUP to MoVe a block UP

; *** Null Function vector at Start of FNDLN routine ***
L7BB0:  RET                     ; Null RETurn
        DB      $00,$00         ; reserved for JP address

; *** User Hook vector to FDCMDTKN routine ***
L7BB3:  JP      L63D2           ; to FDCMDTKN to FinD a CoMmandD ToKeN

; *** User Hook vector to GetNextCommand to Get Next Command routine ***
L7BB6:  JP      L6466           ; to GetNextCommand routine

; *** User Hook vector to LASTTOK following ViperSoft CMNDTBL TOKTXT table ***
; note: hook a User TOKTXT here or continue with NOTACMD After Command Not found
L7BB9:  JP      L6BFC           ; to NOTCMD (if NOT a CoMmanD) routine

; *** User Hook vector to LASTFUNC following FUNCTXT table ***
; note: hook a User FUNCTXT here or continue with NOTAF After Function Not found
L7BBC:  JP      L6660           ; to NOTFUNC (if NOT a FUNCtion) routine

; *** User Hook vector to EVALEXP routine ***
L7BBF:  JP      L656F           ; to EVALEXP to EVALuate EXPression

; *** Null Function vector at Start of ALPHAorTOKEN routine ***
L7BC2:  RET                     ; Null RETurn
        DB      $00,$00         ; reserved for JP address

; *** Null Function vector at Start of CLEAR routine ***
L7BC5:  RET                     ; Null RETurn
        DB      $00,$00         ; reserved for JP address

; *** User Hook vector to OUTPUT routine ***
L7BC8:  JP      L72E6           ; to OUTPUT a character and RETurn

; *** User Hook vector to CHKIO (Input NO Output ??) routine ***
L7BCB:  JP      L773F           ; to read CHaracter from Keypad or Tape

; *** User Hook vector to PNOTE to Play NOTE routine ***
L7BCE:  JP      L78E7           ; to PNOTE to continue

; *** User Hook vector to DISPMSG to Handle ERROR Message routine ***
L7BD1:  JP      L7B5A           ; to DISPlay MesSaGe "WHAT?", "HOW?", or "SORRY"

; *** Null Function vector at Start of WHATSU routine ***
L7BD4:  RET                     ; Null RETurn
        DB      $00,$00         ; reserved for JP address

;
; ************ Start of !! NEW for ViperSoft !! machine code ***
; BIT BANGER GOODIES FOLLOW:
BANGIN  EQU     $3C00           ; BIT BANGER READ PORT
BANG1   EQU     $3800           ; BIT BANG CODE TO WRITE A ONE
BANG0   EQU     $3C00           ; BIT BANG CODE TO WRITE A ZERO
;
; and another macro

WASTEIT MACRO  TIME, ?LAB       ; was WASTE[TIME,%LAB]= originally
        LD      A,TIME
?LAB    DEC     A
        JR      NZ,?LAB
        ENDM

; ****** Vipersoft KEYBOARD: to scan the KEYBOARD for input ***
L7BD7:  ; expects Serial ?? ASCII from UART ??
        XOR     A
        IN      A,($48)         ; read inport 72 for ??
        AND     01000000B       ; mask $40 for bit 6
        JR      NZ,L7BE1                ; (+$03) if bit 6 = 1 for KEYDOWN
        OUT     ($C0),A         ; write 0 to outport 192 for "NO KEY DOWN"
        RET

; *** KEYDOWN: found a KEYboard KEY DOWN
L7BE1:  LD      B,$08
L7BE3:  XOR     A               ; ?? clear Carry ??
        IN      A,($4A)         ; read inport 74 for Serial UART data ??
        RRA
        RR      E
        DJNZ    L7BE3                   ; (-$08) for All 8 bits into E
        LD      HL,$81E5        ; point at KSTORE ?? Keyboard STORagE
        LD      A,(HL)
        AND     10000000B       ; mask $80 for bit 7 ??
        LD      D,A
        IN      A,($4A)         ; read inport 74 for ?? again
        AND     00000001B       ; mask $01 for bit 0
        OR      D
        LD      D,A
        XOR     A
        OUT     ($C0),A         ; write 0 to outport 192 for ?? Keyboard RESET ??
        LD      (HL),D          ; save Old Keyboard STATES ??
        DEC     HL
        LD      (HL),E          ; save ASCII and fall through to ...
; ****** !! Old KEYBOARD: to scan the KEYBOARD for input ***
L7BFE: ; expects 8-bit ASCII in the E register
        IN      A,($48)         ; read inport 72 [hangs waiting for Key Release ??]
        AND     $40
        JR      NZ,L7BFE                ; (-$06) wait for bit 6 = 0 for ??
        OUT     ($C0),A         ; write 0 to outport 192 for "NO KEY DOWN" again
        LD      A,E             ; get back ASCII data !!
; *** KEYBD1: to scan the KEYBOARD for input ***
        AND     01111111B       ; mask $7F to strip top bit
        CP      ' '             ; check for 32 ($20) ascii 'SPACE'
        JR      NC,L7C1D                ; (+$10) to ADDKEYB if greater than 'RUBOUT'
        LD      C,A             ; else handle CTRL+Key entries
        LD      B,$00
        LD      HL,L7C32        ; point at Keyboard COMMAND Token table
        ADD     HL,BC           ; and translate $00 to $1F into TOKENs
        LD      A,(HL)
        AND     A
        JR      NZ,L7C1D                ; (+$05) to ADDKEYB if not ZERO
        INC     A
        LD      (HALTFLG),A     ; write a 1 to HALT FLaG ($8081) for "HALT"
        RET

; ****** ADDKEYB: to ADD a CHARacter into the KEYboard ring Buffer ***
L7C1D:  LD      E,A
        LD      HL,(KEYBIN)     ; read both KEYboard Buffer INdexes
        LD      A,L
        CALL    L7867           ; do RAMPKB to adjust KEYBIN pointer
        CP      H
        RET     Z               ; conditional return if KEYBUF is FULL
        LD      (KEYBIN),A      ; write to KEYboard Buffer INsertion pointer
        LD      H,$00
        LD      BC,KEYBUF       ; point at KEYboard BUFfer new location
        ADD     HL,BC
        LD      (HL),E          ; and write Character
        RET

; ********* ASCII KeyBoard <CoNTroL plus LETTER> Command TOKEN Replacement table
; *** Look up equivalant for [ASCII 0 through 31] <Keys> = TOKEN and (mnemonic)
; Keyboards also send: BackSpace [BS], TAB [HT], Enter [LF], and ESC [ESC] ***
L7C32:
        DB      $00             ; [NUL] <CTRL + `> = empty key (but does a HALT)
        DB      $76             ; [SOH] <CTRL + a> = RND_token (rAndom)
        DB      $71             ; [STX] <CTRL + b> = BOX_token (Box)
        DB      $69             ; [ETX] <CTRL + c> = CLEAR_token (Clear screen)
        DB      $78             ; [EOX] <CTRL + d> = DATA_token (Data)
        DB      EDKEY           ; [ENQ] <CTRL + e> = pause (Edit key)
        DB      $72             ; [ACK] <CTRL + f> = FOR_token (For)
        DB      $6F             ; [BEL] <CTRL + g> = GOSUB_token (Gosub)
        DB      RUBOUT          ; [BS]  <CTRL + h> = ascii 'BackSpace'
        DB      $73             ; [HT]  <CTRL + i> = INPUT_token (Input)
        DB      $67             ; [LF]  <CTRL + j> = GOTO_token (Jumpto)
        DB      $6D             ; [VT]  <CTRL + k> = IF_token (K, near I?)
        DB      $68             ; [FF]  <CTRL + l> = LIST_token (List)
        DB      CR              ; [CR]  <CTRL + m> = ascii 'GO'
        DB      $6B             ; [SO]  <CTRL + n> = NEXT_token (Next)
        DB      $79             ; [SI]  <CTRL + o> = CIRCLE_token (O, it's round!)
        DB      $74             ; [DLE] <CTRL + p> = PRINT_token (Print)
        DB      $7D             ; [DC1] <CTRL + q> = SNAP_token (Q, near shoW?)
        DB      $70             ; [DC2] <CTRL + r> = RETURN_token (Return)
        DB      $75             ; [DC3] <CTRL + s> = STEP_token (Step)
        DB      $77             ; [DC4] <CTRL + t> = TO_token (To)
        DB      $7A             ; [NAK] <CTRL + u> = POINT_token (Update a point?)
        DB      $7B             ; [SYN] <CTRL + v> = DEFAULT_token (Variable default?)
        DB      $7C             ; [ETB] <CTRL + w> = SHOW_token (shoW or Write snap?)
        DB      $6A             ; [CAN] <CTRL + x> = RUN_token (eXecute)
        DB      $7F             ; [EM]  <CTRL + y> = SCROLL_token (Y ??)
        DB      $7E             ; [SUB] <CTRL + z> = ZERO_token (Zero)
        DB      $00             ; [ESC] <CTRL + [> = empty key
        DB      $6C             ; [FS]  <CTRL + \> = LINE_token (line or | pipe?)
        DB      NLLN            ; [GS]  <CTRL + ]> = GO+10 (??)
        DB      $62             ; [RS]  <CTRL + ^> = Multiply sign (x)
        DB      $63             ; [US]  <CTRL + _> = Divide symbol (obelus)

; ?? DRWCURthen??: ?? toggles CF by ??
L7C52:  CALL    L7435           ; do DRWCUR
        LD      HL,$81E5        ; point at KSTORE ?? for old Keyboard STOREd
        LD      A,(HL)
        DEC     HL
        BIT     7,(HL)          ; test Key Handled bit in Old ASCII Character ??
        RLA
        INC     HL
        JR      Z,L7C6A                 ; (+$0a) to stub if SM.all
        RET     C
        SET     7,(HL)          ; mark Key Handled bit ??
        LD      HL,ALTFON       ; point at L80A2 L.arge FoNt Descriptor Block
L7C66:  LD      ($80F8),HL      ; write L.arge or SM.all into DEVCFNT for CF_var.
        RET

L7C6A:  RET     NC
        RES     7,(HL)          ; unmark Key Handled bit ??
        LD      HL,L731C        ; point at SMFNSZTB SM.all FoNt Descriptor Block
        JR      L7C66                   ; (-$0c) folded

; ****** PUT: to Handle tape outPUT 300 baud tape Command
; *** Handle "PUT" or "PU." (no token) Command routine ***
L7C72: ; aka TOUTPU: replaces :PRINT command <start-address, #-of-words>
        CALL    L6853           ; do ADDRESSorASK_WHAT?
        PUSH    HL              ; save that
        TSTC    ',',L7CBC       ; macroMATCHorSKIP (+$41) to BADSAV if Not COMMA
        CALL    L7BBF           ; do Vector to EVALEXP to get block size
        ADD     HL,HL           ; convert to bytes
        EX      DE,HL
        EX      (SP),HL         ; PUSH DE on stack
        EX      DE,HL           ; DE=Start, HL=Size
        JR      L7C8E                   ; (+$0a) to YYOUTB outputer

; ****** SAVE: to Handle SAVE 2000 baud tape Command
; *** Handle "SAVE" or "SA." (no token) Command routine ***
L7C84: ; aka YYSPGM: save program to tape, replaces :PRINT command <no arguments>
        LD      HL,(TXTUNF)     ; read TeXT UNF [eop + 2] pointer in $8082
        PUSH    DE
        LD      DE,(TXT)        ; read current [sot] in $7B9A
        SBC     HL,DE
; *** aka YYOUTB:
L7C8E:  SYSSUK  EMUSIC          ; UPI End playing MUSIC
        ;
        DI
        CALL    L7CF4           ; do LEADER write out some leader
        LD      A,$A5
        CALL    L7CBF           ; do OUTput BYte in A to 2000-baud tape
; *** OBL: Output Byte Loop until ??
L7C99:  CALL    L7D24           ; do LD A,(DE)
        CALL    L7CBF           ; tweedle it out
        INC     DE              ; bump block ptr
        DEC     HL              ; decrement block size
        LD      A,H             ; loop end yet?
        OR      L
        JR      NZ,L7C99                ; (-$0c) to OBLoop if ??
        CALL    L7D24           ; do LD A,(DE)
        LD      A,B             ; output checksum
        CPL                     ; complement for later test
        CALL    L7CBF           ; do OUTput BYte in A to 2000-baud tape
        LD      B,$02
        CALL    L7D24           ; do LD A,(DE)
        EX      (SP),HL
        EX      (SP),HL
        CALL    L7CFC           ; do LEADR1 to put out trailer
        POP     DE
        EI
        JP      L6460           ; to GETCHAR to Get Next Command, bye bye

; *** BADSAV: aka JP_ASK_WHAT11: ***
L7CBC:  JP      L7B53           ; to StoreDEthenASK_WHAT?

; *** OUTBYA: OUTput BYTe in A clobbers A, BC !! VERY TIME SENSITIVE !!
L7CBF:  LD      C,A             ; get char from A
        ADD     A,B             ; add checksum Accum
        LD      B,A             ; and save
        PUSH    BC
        CALL    L7D16           ; do WRZERO to WRite start bit
        WASTEIT $0E             ; macroWASTEIT timing loop
        LD      B,$08           ; write 8 data, 1 stop
; *** WRL: WRite loop
L7CCD:  SCF
        RR      C               ; get bit, insert 1 for stop
        JR      C,L7CDE                 ; (+$0c) to WR1 if one, write one
        CALL    L7D16           ; else do WRZERO write zero again
        WASTEIT $0C             ; macroWASTEIT timing loop
        JR      L7CDC                   ; (+$00) to NXT [already there !!]

; *** NXT: NeXT ??
L7CDC:  JR      L7CE6                   ; (+$08) to WRE loop counter

; *** WR1:
L7CDE:  CALL    L7D0A           ; do WRONE write one-bit
        WASTEIT $20             ; macroWASTEIT timing loop
; *** WRE:
L7CE6:  DJNZ    L7CCD                   ; (-$1b) loop WRL till 8 bits done
        JR      L7CEA                   ; (+$00) to Save EXit [there already !!]

; *** SEX: Save EXit !! write a one bit for STOP
L7CEA:  POP     BC
        CALL    L7D0A           ; do WRONE again to write a one bit for stop
        WASTEIT $18             ; macroWASTEIT timing loop
        RET

; *** LEADER: clobebers [sic!] BC and A
L7CF4:  LD      B,$0F           ; approx 3 secs
; *** LEADR2:
L7CF6:  WASTEIT $20             ; macroWASTEIT timing loop
        NOP
; LEADR1: ; since Leader (or Trailer) is all ones
L7CFC:  CALL    L7D0A           ; do WRONE
        DEC     BC
        LD      A,B
        OR      C
        JR      NZ,L7CF6                ; (-$0e) to LEADR2
        WASTEIT $1D             ; macroWASTEIT timing loop
        RET

; WRONE: writes one half cycle of one-bit (1/1200 sec)
L7D0A:  LD      A,(BANG1)       ; change its state, wait some
        WASTEIT $24             ; macroWASTEIT timing loop
        LD      A,(BANG0)       ; then fall into...
        RET

; WRZERO: writes one half cycle of zero bit (1/2400 sec)
L7D16:  LD      A,(BANG1)       ; fake write to ($3800)
        WASTEIT $11             ; macroWASTEIT timing loop
        NOP
        NOP
        LD      A,(BANG0)       ; fake write to ($3C00)
        RET

; LD A,(DE) [why repeated 3 times ??]
L7D24:  LD      A,(DE)
        SUB     A
        LD      A,(DE)
        SUB     A
        LD      A,(DE)
        RET

; ****** LOAD: to Handle LOAD 2000 baud tape Command [replaces :INPUT <cr>]
; *** Handle "LOAD" or "LO." (no token) Command routine ***
L7D2A:  LD      HL,(TXT)        ; read current [sot] in $7B9A
        CALL    L7D3E           ; do TINPUT to INPUT block from 2000 baud Tape
        LD      (TXTUNF),HL     ; write TeXT UNF [eop + 2] pointer to $8082
L7D33:  JP      L6460           ; to GETCHAR to Get Next Command

; ****** GET: to Handle GET 300 baud tape Command [replaces :INPUT <start-address>]
; *** Handle "GET" or "GE." (no token) Command routine ***
L7D36:  CALL    L6853           ; do ADDRESSorASK_WHAT?
        CALL    L7D3E           ; do TINPUT to INPUT block from 300 baud Tape
        JR      L7D33                   ; (-$0b) to fold

; TINPUT: {was :INPUT command <start-address> with address already supplied]
L7D3E:  PUSH    DE
        CALL    L7D44           ; do INBLK to INput a BLocK from 300 or 2000-baud tape
        POP     DE
        RET

; *** INBLK: subroutine to input a block, HL=store addr
; First - an entry to reveal feedback area
L7D44:  CALL    L7D61           ; do SENWAI for SENtinel WAIt
; *** ZZCHRL: loop to grab chars and store em
L7D47:  CALL    L7D6F           ; do INCHAR to Read CHARacter from 2000-baud tape
        JR      Z,L7D58                 ; (+$0c) to ZZEOT
        LD      (HL),A
        INC     HL
        JR      L7D47                   ; (-$09) to ZZCHRL loop

; *** TVLLNK: to Prepare for tape input
L7D50:  CALL    L7D61           ; do SENWAI for SENtinel WAIt
; *** ZZKIL:
L7D53:  CALL    L7D6F           ; do INCHAR to Read CHARacter from 2000-baud tape
        JR      NZ,L7D53                ; (-$05) to ZZKIL if ??
; *** ZZEOT:
L7D58:  DEC     HL
        EI
        INC     D               ; should have been $FF
        RET     Z
        LD      A,'?'
        JP      L7BC8           ; to Vector to OUTPUT a $3F for 'Question Mark'

; *** SENWAI: to  WAIt for the ENtinel
L7D61:  SYSSUK  EMUSIC          ; UPI End playing MUSIC
        ;
        DI
; *** SENW: SENtinel Wait loop
L7D64:  CALL    L7D6F           ; do INCHAR to INput a CHARacter from tape
        JR      Z,L7D64                 ; (-$05) to SENW if ??
        CP      $A5
        JR      NZ,L7D64                ; (-$09) to SENW if sentinel NOT found
        LD      D,A
        RET

; *** INCHAR: clobbers A, BC, DE ***
; NZ if no timeout, Z if timeout, char inc
L7D6F:  LD      A,(BANGIN+2)    ; fake write to ($3C02)
        AND     $01
        LD      E,A             ; prime the pump
        LD      BC,$0810        ; 8 bits, 10=timeout factor
; *** SBW:
L7D78:  CALL    L7D91           ; do INBIT to wait for start bit
        JR      NC,L7D81                ; (+$04) to GETL if got it
        DEC     C               ; timeout?
        JR      NZ,L7D78                ; (-$08) to SBW if not yet
        RET                     ; z set

; *** GETL: to GET Length of pulse ***
L7D81:  CALL    L7D91           ; do INBIT
        CALL    C,L7D91         ; do INBIT again to get another 1
        RR      C               ; Rotate CARRY into CHARacter byte
        DJNZ    L7D81                   ; (-$0a) to get 8 BITS
        LD      A,C             ; update CHECKSUM
        ADD     A,D
        LD      D,A
        DEC     B               ; set non-zero
        LD      A,C             ; return CHARacter value
        RET

; ****** INBIT: read tape, but first check for Abort Load key ***
L7D91:  IN      A,(HLTPORT)     ; read =&(21) KEYpad column 1 (center right)
        RRCA
        JR      NC,L7D9A                ; (+$04) if bit 0 was clear
        EI                      ; initialize interrupts
        JP      L61C0           ; to STOP since 'HALT' pressed

; ?? more INput tape BITs ??
L7D9A:  LD      A,(BANGIN)      ; fake write to ($3C00)
        XOR     E               ; check for change
        RRCA                    ; Rotate bit 0 into CARRY
        JR      NC,L7D91                ; (-$10) to INBIT loop if no - wait
        WASTEIT $17             ; macroWASTEIT timing loop
        LD      A,(BANGIN + 1)  ; fake write to ($3C01)
        AND     00000001B       ; mask with $01
        CP      E
        LD      E,A
        RET     Z               ; on LONG pulse for a 0
        SCF                     ; flag SHORT pulse for a 1
        RET

; ****** VERIFY: to Handle VERIFY 300 baud tape Command
; *** Handle "VERIFY" or "V." (no token) Command routine ***
L7DB0: ; aka TVLIST: replaces :LIST command to LIST the data on tape
        PUSH    DE
        CALL    L7D50           ; do TVLLNK to prepare for tape input
        POP     DE
        JP      L6460           ; to GETCHAR to Get Next Command

; ****** VPRINT: to Handle VPRINT for Viper PRINTer ON Command
; *** Handle "VP." or <'V' and PRINT_token> Command routine ***
L7DB8:  CALL    L685A           ; do CHKSTRNG to test for Variable
        JR      C,L7DD6                 ; (+$19) to VPRTON if not
        LD      ($81E0),HL      ; save as PRinTer EXTract pointer ??
        TSTC    ',',L7DD3       ; macroMATCHorSKIP (+$0E) to BADPRT if Not COMMA
        CALL    L7BBF           ; do Vector to EVALEXP for Block Size
        LD      ($81E6),HL
        LD      A,$07
        LD      ($81E3),A       ; 7 for PRinTer ON/OFF flag ??
        JP      L6460           ; to GETCHAR to Get Next Command

; *** BADPRT: or JP_ASK_WHAT12: ***
L7DD3:  JP      L7B53           ; to StoreDEthenASK_WHAT?

; *** VPRTON: to turn Viper PRinTer ON and Clear Bottom of System Stack ??
L7DD6:  LD      HL,$81EC        ; ?? point at STKLMT for PRinTer BUFFER ??
        LD      ($81DE),HL      ; write into PRinTer BUFFER INSert pointer ??
        LD      ($81E0),HL      ; and also into PRinTer EXTract pointer ??
        PUSH    DE
        SYSSUK  FILL            ; UPI FILL memory with data
        DW      $81EC           ; ... Memory Address = 33260
        DW      $00A0           ; ... Byte Count = 160
        DB      $00             ; ... Data = 0
        ;
        POP     DE
        LD      HL,$C24F        ; ?? for ?? and 194 for PRinTer ON/OFF flag ??
        LD      ($81E2),HL
        JP      L6460           ; to GETCHAR to Get Next Command

; ****** COLONPRT: for 300/2000 baud TAPE output (with or without Start and Size given)
; *** Handle ":P." or <':' and PRINT_token> (no token) Command routine ***
L7DF1:  LD      ($80F6),A       ; store ?? in DEVLCHR
        LD      HL,$81E3        ; point at PRinTer ON/OFF flag ??
        BIT     6,(HL)
        RET     Z
        CP      $1F             ; die at RUBOUT char ??
        RET     Z
        CP      $68
        JP      C,L7E19         ; to PRINT if lower than 'LIST_token'
        CALL    L730E           ; do CONVTOK to Text String
; loop each character in TOKEN string
L7E05:  LD      A,(HL)
        AND     $7F             ; mask to 7-bit ASCII
        CALL    L7E19           ; do PRINT again
        OR      (HL)
        INC     HL
        JP      P,L7E05         ; to loop until ??
        LD      A,$20
        CALL    L7E19           ; do PRINT again for 'SPACE'
        LD      A,($80F6)       ; restore ?? from DEVLCHR
        RET

; PRINT non-TOKen found
L7E19:  PUSH    HL
L7E1A:  LD      HL,$81E3        ; point at PRinTer ON/OFF flag ??
        BIT     7,(HL)
        JR      NZ,L7E27                ; (+$06) to ?? if ??
        HALT                    ; do NOTHING until next Interrupt ??
        CALL    L7E4A           ; do ??
        JR      L7E1A                   ; (-$0d) loop until ??

; ??
L7E27:  LD      DE,($81DE)      ; read current PRinT BUFFER INSert pointer ??
        LD      (DE),A
        INC     DE
        LD      ($81DE),DE      ; write INSert pointer + 1 ??
        SET     0,(HL)
        CALL    L7E3B           ; do ?? check INSert for End of RingBuffer ??
        CALL    L7E4A           ; do ??
        POP     HL
        RET

; ?? INSert at End of PRinTer ringBUFFER ?? [!! seems WRONG endpoint !! [should be $828C ??]]
L7E3B:  LD      D,A
        LD      A,($81DE)      ; read high byte of PRinT BUFFER INSert pointer  ??
        CP      $8D            ; is it $8Dxx yet ? [?? way past scratchpad ??]
        LD      A,D
        RET     NZ
        LD      HL,$81EC       ; yes, end of Ring BUFFER ??
        LD      ($81DE),HL     ; reset to start of PRinTer BUFFER
        RET

; ??
L7E4A:  LD      D,A
        LD      HL,($81DE)      ; read PRinT BUFFER INSert pointer  ??
        LD      A,(HL)          ; read Character
        AND     A
        LD      HL,$81E3        ; point at PRinTer ON/OFF flag ??
        LD      A,D
        SET     7,(HL)
        RET     Z
        RES     7,(HL)
        RET

; 60 Hz. ViperSoft PRINTER background routine, then bail to KEYBOARD scan
L7E5A:  LD      A,($81E3)       ; read PRinTer ON/OFF flag ??
        LD      D,A
        AND     $02
        JP      Z,L7BD7         ; to Vipersoft KEYBOARD if bit 1 is 0 ??
        LD      BC,$204F
        IN      A,(C)           ; ?? PRinTer BUSY inport 79 ??
        RRA
        JP      NC,L7BD7        ; to Vipersoft KEYBOARD if bit 0 is 1 ??
        LD      A,D
        AND     $04
        JP      Z,L7E88         ; to ?? if ?? bit 2 is 0 ??
        CALL    L7EB8           ; do EXTract Character from Buffer ??
        LD      HL,($81E6)      ; read PRinT Block Size
        DEC     HL
        LD      ($81E6),HL      ; write Block Size - 1
        LD      A,H
        OR      L
        JP      NZ,L7BD7        ; to Vipersoft KEYBOARD if Block Size NOT $0000
        XOR     A               ; else done, so ...
        LD      ($81E3),A       ; clear PRinTer ON/OFF flag if Block Size = 0
        JP      L7BD7           ; to Vipersoft KEYBOARD ??

L7E88:  LD      A,D
        RRA
        JP      NC,L7BD7        ; to Vipersoft KEYBOARD if ??
        CALL    L7EB8           ; do EXTract Character from Buffer ??
        LD      HL,$81E2
        CP      $0D
        JR      Z,L7E9F                 ; (+$08)
        DEC     (HL)
        LD      A,$0D
        JR      NZ,L7EA1                ; (+$05)
        CALL    L7ED2           ; do ??
L7E9F:  LD      (HL),$4F
L7EA1:  CALL    L7EDC           ; do ?? check EXTract for End of PRinTer ringBUFFER ??
        CALL    L7EE9           ; do ?? to PRinTer ON/OFF flag bit 0 ??
        JP      L7BD7           ; to Vipersoft KEYBOARD again

; L7EAA: ?? 14 blanks
        DS      $0E

; ?? EXTract Character from PRinTer EXTract pointer
L7EB8:  LD      HL,($81E0)      ; read PRinTer EXTract pointer ??
        LD      A,(HL)          ; read Character
        LD      (HL),$00        ; 0 for ?? blank that location ??
        INC     HL
        LD      ($81E0),HL      ; write EXTract pointer + 1 ??
        BIT     2,D             ; ?? is translate symbols on ?
        JR      NZ,L7ED2                ; (+$0c) skip if off
        CP      $62             ; is it 98 Multiply ?
        JR      NZ,L7ECC                ; (+$02) skip if not
        LD      A,$2A           ; make it ASCII '*'
L7ECC:  CP      $63             ; is it 99 Divide ?
        JR      NZ,L7ED2                ; (+$02) skip if not
        LD      A,$2F           ; make it ASCII '/'
; ?? symbol translate done
L7ED2:  LD      E,A
L7ED3:  IN      A,(C)           ; ?? PRinTer BUSY inport 79 ??
        RRA
        JR      NC,L7ED3                ; (-$05) loop if bit 0 is 1 ??
        LD      A,E
        OUT     (C),A           ; ?? to Printer outport 79 ??
        RET

; ?? EXTract at End of PRinTer ringBUFFER ?? [!! seems WRONG endpoint !! [should be $828C ??]]
L7EDC:  LD      A,($81E0)       ; read high byte of PRinT EXTract pointer  ??
        CP      $8D             ; is it $8Dxx yet ? [?? way past scratchpad ??]
        RET     NZ
        LD      HL,$81EC        ; yes, end of Ring BUFFER ??
        LD      ($81E0),HL      ; reset to start of PRinTer BUFFER
        RET

; ?? SET or RESet PRinTer ON/OFF flag bit 0 ?? by ??
L7EE9:  LD      HL,($81E0)      ; read PRinTer EXTract pointer ??
        LD      A,(HL)          ; read Character
        AND     A
        LD      HL,$81E3        ; point at PRinTer ON/OFF flag ??
        SET     0,(HL)
        RET     NZ
        RES     0,(HL)
        RET

; ****** VRETURN: to Handle VRETURN for Viper PRINTer OFF
; *** Handle "VR." or <'V' and RETURN_token> Command routine ***
L7EF7:  LD      A,($81E3)       ; wait until printer finished printing ??
        AND     $01
        JR      Z,L7F01                 ; (+$03) to VPRTOFF
        HALT                    ; do NOTHING until next Interrupt ??
        JR      L7EF7                   ; (-$0a) loop until ??

; VPRTOFF: to turn Viper PRinTer OFF
L7F01:  LD      ($81E3),A       ; 0 for Off
        JP      L6460           ; to GETCHAR to Get Next Command

; spare byte
        NOP

; *** ViperSoft Hook vector to VIPERTOK following CMNDTBL TOKTXT table !!
; [note: new Commands for ViperSoft BASIC] ***
L7F08:
        LD      HL,L7F0E        ; point at a ViperSoft TOKTXT
        JP      L6402           ; to EXEC to continue searching

; *** ViperSoft TOKTXT (ViperSoft Command TOKen tests) !! NEW for ViperSoft !!
; *** Like other Command TOKTXT table but shorter ***
L7F0E:
        DB      'S','A','V'
        DB      'E' + $80       ; (4 chars) "SAVE" or "SA."
        DW      L7C84           ; to SAVE: for :PRINT 2000 baud tape

        DB      'P','U'
        DB      'T' + $80       ; (3 chars) "PUT" or "PU."
        DW      L7C72           ; to TOUTPU: for :PRINT 300 baud tape

        DB      'L','O','A'
        DB      'D' + $80       ; (4 chars) "LOAD" or "LO."
        DW      L7D2A           ; to LOAD: for :INPUT 2000 baud tape

        DB      'G','E'
        DB      'T' + $80       ; (3 chars) "GET" or "GE."
        DW      L7D36           ; to GET: for :INPUT 300 baud tape

        DB      'V','E','R','I','F'
        DB      'Y' + $80       ; (6 chars) "VERIFY" or "V."
        DW      L7DB0           ; to VERIFY: for :LIST 300 (NOT 2000 ??) baud tape

; [four NEW Commands for ViperSoft PRINTER !!]
        DB      'V'
        DB      $74 + $80       ; ($56,$74) 'V',PRINT_token
        DW      L7DB8           ; to VPRINT: for Viper PRINTer ON
; shorter than
        DB      'V','P','R','I','N'
        DB      'T' + $80       ; (6 chars) "VPRINT" or "VP."
        DW      L7DB8           ; to VPRINT: for Viper PRINTer ON

        DB      'V'
        DB      $70 + $80       ; ($56,$70) 'V',RETURN_token
        DW      L7EF7           ; to VRETURN: for Viper PRINTer OFF
; shorter than
        DB      'V','R','E','T','U','R'
        DB      'N' + $80       ; (7 chars) "VRETURN" or "VR."
        DW      L7EF7           ; to VRETURN: for Viper PRINTer OFF

        DB      '/'
        DB      'T' + $80       ; (2 chars) "/T" or "/."
        DW      L7F4C           ; to SLASHTIME: to DISPLAY (or SET ??) current TIME

        DB      $FF             ; end of table ***

; *** Location of (Last TOKTXT Command table or) NOT a CoMmanD routine ***
; L2577:
        DW      L7BB9           ; to Vector to LASTTOK (LAST Command TOKen tests)

; ****** SLASHTIME: to Handle TIME Display (or Set ??) Command
; *** Handle "/T" or "/." (no token) Command routine ***
L7F4C:  CALL    L7FD6           ; do loadDEintoAthenJUMPtoZONATNL
        JR      Z,L7F71                 ; (+$20) to TIMDIS to DISplay TIMe
        XOR     A               ; else SET TIMe ...
        LD      (BOTSCR + 4),A  ; first clear $8004 to stop Clock from counting
        LD      HL,BOTSCR       ; point at EXTMEM ($8000) for HOURs
        CALL    L7F87           ; do ReadTWOchars for HOURs (00 thru 23, please)
        TSTC    ':',L7F6E       ; macroMATCHorSKIP (+$0E) to BADTIM if Not 'SemiColon'
        CALL    L7F87           ; do ReadTWOchars again for MINUTEs (00 thru 59)
        XOR     A
        LD      (HL),A          ; write a 0 for SECONDs at $8002  (BOTSCR + 3)
        INC     HL
        LD      (HL),$3C        ; write 60 for 60ths DownCounter at $8003 (BOTSCR + 3)
        INC     HL
        CPL
        LD      (HL),A          ; write -60 for NotZero into Flag at $8004 (BOTSCR + 4)
        JP      L6460           ; to GETCHAR to Get Next Command

; *** BADTIM: or JP_ASK_WHAT13: on TIME error ***
L7F6E:  JP      L7B53           ; to StoreDEthenASK_WHAT?

; ****** TIMDIS: to DISplay the TIMe
L7F71:  NOP
        PUSH    DE
        LD      HL,$8000        ; point at EXTMEM for HOURs
        LD      E,$3A           ; 58 for ASCII 'SemiColon's
        CALL    L7F98           ; do DisplayTWOdigits for Hours
        CALL    L7F98           ; do DisplayTWOdigits for Minutes
        LD      E,$0D           ; 13 for ASCII <cr>
        CALL    L7F98           ; do DisplayTWOdigits for Seconds
        POP     DE
        JP      L6460           ; to GETCHAR to Get Next Command

; *** ReadTWOchars: to READ 2 CHARacterS as a time unit
L7F87:  LD      A,(DE)
        AND     $0F             ; mask for digit 0 thru 5 or ??
        RLCA                    ; times 16 for Upper nybble
        RLCA
        RLCA
        RLCA
        INC     DE              ; next char.
        LD      C,A
        LD      A,(DE)
        AND     $0F             ; mask for digit 0 thru 9 or ??
        OR      C               ; mix in as Lower nybble
        INC     DE
        LD      (HL),A          ; save unit as 00 through 59 or ??
        INC     HL
        RET

; *** DisplayTWOdigits: to DISPLAY 2 DIGITs as a time unit, then SEPARATOR
L7F98:  LD      BC,$0201        ; twice, first is Upper nybble
; loop 2 digits
L7F9B:  SYSTEM  INDEXN          ; UPI INDEX Nibble by C
        ;
        ADD     A,'0'           ; +48 to make ASCII $30 'Zero' and up
        CALL    L7BC8           ; do Vector to OUTPUT a digit
        DEC     C
        DJNZ    L7F9B                   ; (-$0a) loop for Lower nybble
        LD      A,E
        CALL    L7BC8           ; do Vector to OUTPUT Separator in E
        INC     HL
        RET

; ****** INCTIM: to INCrement TIMe routine
; called by ViperSoft KEYBOARD scan 60 times per second
L7FAB:  LD      HL,BOTSCR + 4   ; check $8004 for Clock running ?
        LD      A,(HL)
        OR      A
        RET     Z               ; no, Flag is zero (TIME never set)
        DEC     HL              ; ... or yes, decrement 60ths
        DEC     (HL)
        RET     NZ
        LD      (HL),$3C        ; reset to 60, and ...
        DEC     HL
        LD      C,$60           ; for BCD 60 max limit
        CALL    L7FC6           ; do INCBCD for Seconds
        CALL    Z,L7FC6         ; do INCBCD for Minutes if bumped
        RET     NZ
        LD      C,$24           ; for BCD 24 max limit
        CALL    L7FC6           ; do INCBCD again for Hours
        RET

; *** INCBCD: to INCrement BCD time unit and Reset if at Limit
L7FC6:  LD      A,(HL)          ; read 2-digit BCD
        INC     A
        DAA
        CP      C               ; too much now ?
        JR      C,L7FCD                 ; (+$01) no, skip Zeroing
        XOR     A
L7FCD:  LD      (HL),A          ; save 2-digit BCD
        DEC     HL              ; point at larger units
        RET

; ****** INCrement Clock, scan ViperSoft PRINTER then KEYBOARD routine ***
L7FD0:  CALL    L7FAB           ; do INCTIM to INCrement TIMe by 60ths
        JP      L7E5A           ; do ViperSoft PRINTER then KEYBOARD scans

; *** loadDEintoAthenJUMPtoZONATNL: to load DE into A then JUMP to ZONATNL
L7FD6:  LD      A,(DE)
        JP      L7A30           ; to ZONATNL check for end of command

; ********************* End of ViperSoft BASIC Interpreter Z80 Source Code
; L7FDA: 36 filler bytes needed
        DS      $$24

; L7FFE: end with DW $A5DF for ?? identifier ??
        RST     $28             ; User ReStarT #5 of 6
        AND     L
                                ; $7FFF = End of Code
        END
