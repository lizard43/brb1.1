; note: combined BRB1.0 and BRB1.1 for comparison only!
; comments marked with an x were either a 0 or 1 below.
;
; ###### Conditional Assembly control marked by ######'s
; ### Important note: for proper assembly, pick 0 or 1 only!
; ###                                              ###
; VERSN   EQU     0       ; for Blue RAM BASIC version 1.0
VERSN   EQU     1       ; for Blue RAM BASIC version 1.1
; ###                                              ###
; ####################################################
; [end of note]

; Reverse Source of the file "Blue RAM BASIC 1-x.bin"
; Blue Ram BASIC ver. 1.x - Programed by John and
; Clyde Perkins (C)198x Perkins Engineering, Inc.
;
; Based on Hot Rod Bally BASIC by J. Fenton,
; based on Bally BASIC (C)JULY 1978 BALLY MFG
; BASED ON PALO ALTO TINY BASIC BY LICHEN WANG
;
; CPU Type: Z80 for the Bally Professional Astrocade
;
; Created with dZ80 2.0 using script "BallyHVG.LUA"
;
; Re-assembles correctly with: zmac -i -m BLUE1-x.ASM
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
; BLUE RAM 4K EXTENDED Memory starts with $6000 - $6FFF, as:
; TEXT area at $6000 ~ $6C1F, and ScratchPad at $6C20 ~ 6FFF.
; Program and @() area can be moved up to $7000 through $FFFF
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
        CALL    L3A3D           ; TSTCH
        DB      'CAT'           ; Char. to check
        DB      (DOG - $)-1     ; Jump bias if no match
        ENDM

TSTCC   MACRO   CAT1, DOG1
        CALL    L3A3D           ; TSTCH
        DB      CAT1            ; Byte to check
        DB      (DOG1 - $)-1    ; Jump bias if no match
        ENDM

;           Defines
HLTPORT EQU     $15             ; keypad column with HALT on it
;
CR      EQU     $0D
RUBOUT  EQU     $1F             ; aka BACKSPace
COMMA   EQU     $2C
EDKEY   EQU     $66             ; [as in Astro Basic]
NLLN    EQU     $67
;
;        Equates and Label names

; BASMEM  EQU     $2000   ; start of B.R.BASic 1.x program Cartridge MEMory
; ### conditional assembly ###
if VERSN = 0 ; ### else TXT and ENDTXT moved to $6FFC in BRB 1.1 !! ###
; !! these pointers are burned into ROM so they can NOT be changed !! in BRB 1.0 !!
TXT     EQU     $3B9A   ; word start of TeXT area [sot] pointer (permanently EXTMEM !!)
ENDTXT  EQU     $3B9C   ; word END of TeXT - 2 [eot] pointer (defaulted to DFTLMT)
endif ; ##### end conditional #########

; NORMEM  EQU     $4000   ; start of screen RAM memory [som]

; !!! Normal program area shared with @( ) string !!! default for BRBasic 1.x
EXTMEM  EQU     $6000   ; start of EXTended MEMory [sox] in TXT (was TEXT) area
DFTLMT  EQU     EXTMEM + $0C1E ; DeFault Text area LiMiT [eox] stored in ENDTXT
;
TAPINS  EQU     $6C20   ; (byte) 300 baud TAPe INSert pointer
TAPEXT  EQU     $6C21   ; (byte) 300 baud TAPe EXTract pointer
TAPBUF  EQU     $6C22   ; (48 bytes) 300 baud TAPe input ring BUFfer
RNDLOW  EQU     $6C52   ; (word) RaNDom polynomial shift register LO Word
RNDHIW  EQU     $6C54   ; (word) RaNDom polynomial shift register HI Word
KEYBIN  EQU     $6C56   ; (byte) KEYboard Buffer INsert pointer or (word) INdex for both
KEYBEX  EQU     $6C57   ; (byte) KEYboard Buffer EXtract pointer
KEYBUF  EQU     $6C58   ; (40 bytes) KEYboard input ring BUFfer
; OLDKEY  EQU     $6C80   ; (byte) Last key from keyboard
HALTFLG EQU     $6C81   ; (byte) HALT FLaG. Any non-zero value halts program
TXTUNF  EQU     $6C82   ; (word) Current end of program + 2 [eop] pointer
CURSOR  EQU     $6C84   ; (byte) 0 = Cursor disabled, else enabled indicator
KEYTMR  EQU     $6C85   ; (byte) KEYboard scan TiMeR
MUZTMR  EQU     $6C86   ; (byte) MUSic TiMeR (downcounts 60 times per Second)
NEWTMR  EQU     $6C87   ; (byte) NEW note TiMeR for next note (Duration in 1/60ths)
MUZMO   EQU     $6C88   ; (byte) MUSic Master Oscillator setting (preset to 71)
MUZTON  EQU     $6C89   ; (byte) MUSic TONe value
SHARPF  EQU     $6C8A   ; (byte) music note SHARP/Flat indicator
GRFXPTR EQU     $6C8B   ; (word) Current GRAPHICS/text window PoinTeR (preset to DEVGRFW)
INCRO   EQU     $6C8D   ; (word) coordinate INCRements for Vector Draw
MNMX    EQU     $6C8F   ; (word) MiN/MaX Deltas for Vector Draw
PIXVAL  EQU     $6C91   ; (byte) PIXel VALue TO DRAW WITH
GRFCTL  EQU     $6C92   ; (byte) GRaFics ConTroL for LINE command
EDFLG   EQU     $6C93   ; (byte) Line Iput Buffer EDit FLaG
EDPTR   EQU     $6C94   ; (word) Line Iput Buffer EDit PoinTeR
; ??   EQU     $6C96           ; through $6C9B  Variables for the CIRCLE command
NLLNLN  EQU     $6C9C   ; (word) Auto line number stuff (GO+10) flag
NLLNCT  EQU     $6C9E   ; (byte) Auto line number digit CounTer
NLLNZS  EQU     $6C9F   ; (byte) Auto line number Zero Suppress (if 0)
OLDLN   EQU     $6CA0   ; (word) OLD (previous) Line Number
ALTFON  EQU     $6CA2   ; 7 byte ALTernate FONt descriptor
KEYTRK  EQU     $6CA9   ; (byte) KEYboard debounce TRacKer
; fixed VARIABLE locations (two bytes each) zeroed by Z.ero
VARBGN  EQU     $6CAA   ; One-letter VARiables BeGiN (A through Z)
; initialized and copied from INIDEV at L26F1 through L271A by DE.fault
DEVVAR  EQU     $6CDE   ; Two-letter DEVices VARiables thusly:
DEVCL0  EQU     DEVVAR  ; BC = Background Color (default 253) [last DEVLST entry]
DEVCL1  EQU     $6CE0   ; FA = Foreground color A (default 165 GREEN)
DEVCL2  EQU     $6CE2   ; FB = Foreground color B (default 91 RED)
DEVCL3  EQU     $6CE4   ; FC = Foreground color C (default 8 LIGHT BLUE)
DEVGRFW EQU     $6CE6   ; GRaphics Window block location, saved in GRFXPTR
; DEVGRXR EQU     DEVGRFW ; XR = GRaphics window X Right
; DEVGRXL EQU     $6CE8   ; XL = GRaphics window X Left
; DEVGRYT EQU     $6CEA   ; YT = GRaphics window Y Top
; DEVGRYB EQU     $6CEC   ; YB = GRaphics window Y Bottom
DEVTEM  EQU     $6CEE   ; (byte only, see BRBMODE) NT = TEMpo Note Timer (default 2)
BRBMODE EQU  DEVTEM + 1 ; $6CEF   ; (byte, new for BRB) control MODE Flags
VDMX    EQU     $6CF0   ; CX = VDM X coordinate (default -77)
VDMY    EQU     $6CF2   ; CY = VDM Y coordinate (default 40)
DEVCCOL EQU     $6CF4   ; CC = Character COLor (default 7 for PLOP FC on BC)
DEVLCHR EQU     $6CF6   ; LC = Last CHaRacter entered
DEVCFNT EQU     $6CF8   ; CF = Character FoNT (must be valid Character Descriptor Block)
DEVCWIN EQU     $6CFA   ; Character WINdow block location
; DEVCHWR EQU     DEVCWIN ; CR = CHaracter Window Right
; DEVCHWL EQU     $6CFC   ; CL = CHaracter Window Left
; DEVCHWT EQU     $6CFE   ; CT = CHaracter Window Top
; DEVCHWB EQU     $6D00   ; CB = CHaracter Window Bottom
DEVNBAS EQU     $6D02   ; NB = Number BASe (default 10 for Decimal)
OLDXY   EQU     $6D04   ; XY = previoue coordinates from Vector Draw
REMAIN  EQU     $6D06   ; RM = REMAINder from last divide [first entry in DEVLST]
; note: the @(x) array runs up from TXTUNF to ENDTXT and limit check is performed
; SZ is a calculation of %(!ENDTXTx) minus %(!6C82) and not a two-letter variable.

BCDN1   EQU     $6D08   ; through 8110  Interpreter arguments (first 9)
BCDN2   EQU     $6D11   ; through 8119  Interpreter arguments (second 9)
CHMODE  EQU     $6D1A   ; (byte) 300 baud tape status indicator
                        ; I/O flag 0 = <KBD in, VID out>
                                ; 1 = <TAP in, VID out>
                                ; 2 = <KBD in, TAP out>
                                ; 6 = <KBD in, PRT out>
; note: $6D1B through $6D2A are Current FOR/NEXT and GOSUB stack pointers
CURRNT  EQU     $6D1B   ; (word) CURReNT Line Number
STKGOS  EQU     $6D1D   ; (word) STacK for GOSub
STKINP  EQU     $6D1F   ; (word) STacK IteratioN Pointer ??, or
VARNXT  EQU     STKINP  ; (word) "NEXT" VRBL address
LOPVAR  EQU     $6D21   ; (word) "FOR" VARiable address
LOPINC  EQU     $6D23   ; (word) FOR "STEP" VRBL address
LOPLMT  EQU     $6D25   ; (word) FOR "TO" VRBL address
LOPLN   EQU     $6D27   ; (word) LOoP Line Number
LOPPT   EQU     $6D29   ; (word) LOoP PoinTer

; SPACER  EQU     $6D2B   ; (byte) •• spacer ••

BUFFER  EQU     $6D2C   ; (word) line input BUFFER (160 Characters)
BUFEND  EQU     $6DCC   ; (word) line input BUFfer END (plus one)

OPVECT  EQU     BUFEND  ; (3 bytes) User OP command interpreter linkage vector
BGPROC  EQU     $6DCF   ; (3 bytes) User background processor interpreter linkage vector
BOMBREC EQU     $6DD2   ; (3 bytes) User RESET / PRINT start up routine vector
; ??      EQU     $6DD5   ; (3 bytes) User RST 3 (24) linkage vector [not initialized ??]
OUTCH   EQU     $6DD8   ; (3 bytes) User output character trap linkage vector
; ??      EQU     $6DDB   ; through $6DEB  •• spare ••
STKLMT  EQU     $6DEC   ; STacK LiMiT at bottom end of Z80 stack (528 bytes available)
; ### conditional assembly ###
if VERSN = 0 ; ### STACK Pointer still at $6FFF in BRB 1.0 !! ###
        STACKP  EQU     $6FFF   ; initialized STACK Pointer (top of ScratchPad - 1)
else ; ### STACK Pointer moved down to make room for 2 words at $6FFC ###
STACKP  EQU     $6FFC   ; initialized STACK Pointer (top of ScratchPad - 4 now !!)
; !! new location for these pointers in RAM so they can be changed !! in BRB 1.1 !!
TXT     EQU     $6FFC   ; (word) start of TeXT area [sot] pointer (preset to EXTMEM)
ENDTXT  EQU     $6FFE   ; (word) TeXT END - 2 [eot] pointer (defaulted to DFTLMT)
endif ; ##### end conditional #########

; note: locations $7000 through $9FFF are Alternative program area for 16K BLUE RAM
; and $7000 through $DFFF are Alternative program area for 32K BLUE RAM (or equivalant)
;

        LIST

        ORG     FIRSTC

; ********************* Start of Z80 Source Code
; *** COLDSTRT:
; L2000:
        JP      L3B97           ; to Blue Ram BASIC 1.x start vector

;
; ****** ROTLEFT: to ROTate LEFT for Negative value in RIGHT Arrow MATH stub
; note: BRB Utility jumps back here from L6000 *** [new for BRB] ***
L2003:
        ADD     HL,HL           ; times Two (will be Even)
        JR      NC,L2007                ; (+$01) if OK skip to ROTOK
        INC     L               ; else OVERFLOWed so Set bit 0
; *** ROTOK: if ROTate went OKay ***
L2007:  DJNZ    L2003                   ; (-$06) loop to ROTLEFT
        JP      L2636           ; to NEXTTERM to continue

; ****** WRMBOOT: for WaRM BOOT ?? HOW ??
;?? L200C:
        DB      $00

; ?? L200D: ReStarT #3/24/$18 vector into RAM ?? for ??
        JP      $6DD5

; ****** VECTOR to Light Pen INTerrupt [at I register with (INFBK & 11110000B)] routine address
; *** TAPEINT: from 300-baud TAPE interface INTerrupt ***
; L2010:
        DW      L2110           ; to LPINT routine

; ****** VECTOR to TinyBasicInterpreter INTerrupt [at I register with INFBK] routine address
; *** VERTINTR: from VERTical screen INTeRrupt at scanline $C8 ***
; L2012:
        DW      L20C1           ; to TBIINT routine

;
; ************ begin Blue Ram BASIC 1.x execution starting here
; *** START: Vectored to by COLDSTRT's JumP to L3B97 ***
L2014:
        DI                      ; disable interrupts
        LD      SP,STACKP       ; set Stack Pointer to $6FFx in EXtended RAM
        IN      A,(KEY0)        ; KEYboard column 0 (right side)
        BIT     4,A             ; check for BOMB RECOVERY key BASIC overlay '+' key
        JP      NZ,BOMBREC      ; to User RESET / PRINT start up routine vector in RAM
        AND     A               ; check for OTHER RESTART keys KPs '=-x/%' ??
        JR      NZ,L2087                ; (+$65) jp to KEYPRSED if NZ
; ### conditional assembly ###
if VERSN = 0 ; ### this block done in BRB 1.0 !! ###
; *** LDVARTBL: ?? LoaD some VARiables into what TaBLe ??
        OUT     ($C0),A         ; send ZERO to KEYBOARD PORT 192 to set AUTO/mode to RAM
        OUT     ($A4),A
        OUT     ($A3),A
        OUT     ($A2),A
        OUT     (INMOD),A
        OUT     (MAGIC),A       ; &(12) = 0 to clear MAGIC register
        LD      (WASTE),A       ; clear shifter to WASTER
        LD      HL,NORMEM       ; point to start of NORmal MEMory [som] at $4000
        LD      B,A
; *** CLS: loop here until entire 4K SYSTEM RAM is cleared ***
L2035:  LD      (HL),B
        INC     HL
        LD      A,H
        SBC     A,$50
        JR      NZ,L2035                ; (-$07) to CLS, stop at $5000
        LD      HL,EXTMEM       ; point to start of EXTended MEMory [sox] at $6000
; *** CLRPGM: loop here until entire 4K extended RAM is cleared ***
L203F:  LD      (HL),$00
        INC     HL
        LD      A,H
        CP      $70
        JR      NZ,L203F                ; (-$08) to CLRPGM, stop at $7000
else ; ### this block done in BRB 1.1 !! ###
        OUT     ($C0),A         ; send ZERO to KEYBOARD PORT 192 to set AUTO/mode to RAM
        LD      HL,NORMEM       ; point to start of NORmal MEMory [som] at $4000
; *** CLS: loop here until entire 4K SYSTEM RAM is cleared ***
L2027:  LD      (HL),A
        INC     HL
        BIT     4,H
        JR      Z,L2027                 ; (-$06) to CLS, stop at $5000
        LD      HL,EXTMEM       ; point to start of EXTended MEMory [sox] at $6000
; *** CLRPGM: loop here until entire 4K extended RAM is cleared ***
L2030:  LD      (HL),A
        INC     HL
        BIT     4,H
        JR      Z,L2030                 ; (-$06) to CLRPGM, stop at $7000
; *** LDVARTBL: ?? LoaD some VARiables into what TaBLe ??
        LD      HL,EXTMEM       ; point to start of EXTended MEMory [sox] again
        LD      (TXT),HL        ; preset [sot] in $6FFC to $6000
        LD      HL,DFTLMT
        LD      (ENDTXT),HL     ; preset [eot] in $6FFE to $6C1E
        OUT     (MAGIC),A       ; &(12) = 0 to clear MAGIC register
        LD      (WASTE),A       ; clear shifter to WASTER
endif ; ##### end conditional #########
; *** COLSET1: ?? NO COLor SET here ??
        SYSTEM  INTPC           ; UPI INTerPret with Contex create
        ;
        DO      SETOUT          ; UPI SET some OUTput ports
        DB      $CA             ; ... VERBL*2 = 202 (101 lines)
        DB      $2C             ; ... HORCB/4 = 44 (at pixel 176)
        DB      $08             ; ... INMOD = 8 (screen ints ONLY)
        ;
        DO      EMUSIC          ; UPI End playing MUSIC
        ;
        DO      SETB            ; UPI SET Byte to initialize MUSic Master Oscillator
        DB      OA2             ; ... Data = 71 ($47) for Prnt note osc set
        DW      MUZMO           ; ... Memory Address = 27784 ($6C88)
        ;
                ; preset TWO-LETTER Variables to defaults
        DO      MOVE            ; UPI MOVE block transfer
        DW      DEVVAR          ; ... Destination Address = 27870 (first is BC)
        DW      $0026           ; ... Byte Count = 38 [also an LDIR of 42]
        DW      L26F1           ; ... Source Address = 9969 (INIDEV)
        ;
                ; copy L.arge Font Descriptor Block template into RAM
        DO      MOVE            ; UPI MOVE block transfer
        DW      ALTFON          ; ... Destination Address = 27810
        DW      $0005           ; ... Byte Count = 5 (starting at $6CA2)
        DW      L20A8           ; ... Source Address = 8360
        ;
        ; Set Default graphics / text window pointer to XY Graphics window
        DO      SETW            ; UPI SET Word
        DW      DEVGRFW         ; ... Data Word = 27878 (var_XR at $6CE6)
        DW      GRFXPTR         ; ... Memory Address = 27787 ($6C8B)
        ;
        DONT    XINTC           ; UPI eXit INTerpreter with Context
        ;
        LD      HL,(FNTSYS+FTPTL) ; copy LARGE FONT PATTERN address at $020B in DOPE vector
        LD      (ALTFON+FTPTL),HL ; into Alt Font Descriptor table at $6CA7
; preset 4-byte RaNDom polynomial shift register to "JP" + "KP"
        LD      HL,$4A50        ; for 'J','P' in ASCII dump for John D. Perkins,
        LD      (RNDLOW),HL     ; save as 1st rnd # seed w/ 19024  \ and his ...
        LD      HL,$4B50        ; for 'K','P' in ASCII dump ... wife K?? Perkins
        LD      (RNDHIW),HL     ; save as 2nd rnd # sd w/ 19280
;
        CALL    L34BC           ; do CURSORinCHaracterWindow
        LD      HL,(TXT)        ; setup End of Program [eop] marker at $6000 [sot]
        LD      (HL),$FF
        INC     HL
        LD      (HL),$FF
        INC     HL
        LD      (TXTUNF),HL     ; save TeXT UNF [fixed at $6002 in BRB1.0 !!] pointer
; *** KEYPRSED:  *** skip to here on OTHER RESET keys down ***
L2087:  LD      A,$FF
        CALL    L2156           ; do INTRINIT (and reset Tape Buffer)
        LD      DE,L20AD        ; point to " BLUE RAM BASIC 1.x<cr>" text
        CALL    L3AA7           ; do PRNSTRG (NULL terminated)
        JP      L21B5           ; to continue Warm Boot ??

; ****** RINIT: to ReINITialize ***
L2095:
        CALL    L2156           ; do INTRINIT (and reset Tape Buffer)
L2098:  CALL    L3427           ; do CUROFF to turn CURsor OFF
        XOR     A
; *** UNHALTthenNLthenSTOP: since A is always 0 here ***
L209C:  LD      (HALTFLG),A     ; write to HALT flag. Any non-zero value halts program
; *** NLthenSTOP: Output a CR then Wait for User ***
L209F:  CALL    L3B9E           ; do Null Function vector
; ### conditional assembly ###
if VERSN = 0
        CALL    L32E4           ; do OUTPUT a <CR>
else
        CALL    L3965           ; do TV=<cr>
endif ; ##### end conditional #########
        JP      L21C0           ; to STOP to continue

; ********* L.arge CHARACTER FONT Descriptor Block template
; System Font compacted Character Size Table, Pattern Address taken from DOPE Vector ***
L20A8:
        DB      $20             ; FonT BASE character = 32 (Space)
        DB      $05             ; FonT X size character = 5 BITs
        DB      $07             ; FonT Y SIZe height in bits = 7
        DB      $06             ; FonT Frame X Size width = 6 [was 8]
        DB      $08             ; FonT Frame Y Size height = 8

; ****** title " BLUE RAM BASIC 1.x<cr>" text string ***
L20AD:
        DB      $20,'B','L','U','E',$20,'R','A','M',$20
; ### conditional assembly ###
if VERSN = 0
        DB      'B','A','S','I','C',$20,'1',$2E,'0',CR
else
        DB      'B','A','S','I','C',$20,'1',$2E,'1',CR
endif ; ##### end conditional #########

; ********* TBIINT: do SCREEN INTERRUPT ROUTINE here ***
L20C1:
        PUSH    AF              ; store accumulator and flags
        PUSH    BC              ; store environment
        PUSH    DE
        PUSH    HL
        LD      HL,KEYTMR       ; point at KEYboard Scan TiMeR
        LD      A,(HL)          ; Deal with downcounter
        AND     A               ; already zero ?
        JR      Z,L20CD                 ; (+$01) skip
        DEC     (HL)            ; count KEYTMR down to zero
; *** TBIN0: has music timer counted down? ***
L20CD:  INC     HL              ; point at MUSic TiMeR (lo byte)
        LD      A,(HL)
        AND     A
        JR      Z,L20DA                 ; (+$08) to TBIN1 if already Zero
        DEC     (HL)            ; count MUZTMR down
        JR      NZ,L20F4                ; (+$1f) skip to TBIN3 if Not zero
        XOR     A
        OUT     (TONEA),A       ; write &(17) = 0 for Staccato
        JR      L20F2                   ; (+$18) to TBIN2 to set silence

; *** TBIN1: music timer is at zero - are new parameters ready? ***
L20DA:  INC     HL              ; point at NEW Note TiMeR for next note
        OR      (HL)
        JR      Z,L20F4                 ; (+$16) skip to TBIN3 if NEWTMR = Zero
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
        JR      Z,L20F4                 ; (+$04) no, TBIN3 to leave VOLume off
        LD      A,$0F           ; yes, play at full blast
; *** TBIN2: set VOLume of Tone A (and VOL B to 0) ***
L20F2:  OUT     (VOLAB),A       ; write &(22) = 0 or 15
; *** TBIN3: set color registers to values in parameter vars %1 through %4 ***
L20F4:  LD      A,(DEVCL0)
        OUT     (COL0L),A       ; write &(4) = Background Color
        LD      A,(DEVCL1)
        OUT     (COL1L),A       ; write &(5) = Forground color A
        LD      A,(DEVCL2)
        OUT     (COL2L),A       ; write &(6) = Forground color B
        LD      A,(DEVCL3)
        OUT     (COL3L),A       ; write &(7) = Forground color C
        CALL    L3BA1           ; do Vector to CHK4BGPthenKEYBOARD scan
        POP     HL              ; restore environment
        POP     DE
        POP     BC
        JR      L2146                   ; (+$36) to LPIEX to POP AF, EI, and RETurn

; ****** LPINT: Light Pen (really 300 baud Cassette Tape read) INTERRUPT ROUTINE ***
L2110:
        PUSH    AF
        EXX                     ; get SACRED registers
        IN      A,(SW2)         ; Collect at least 4 1s to start
        RRA                     ; Then wait on a 0 (Start bit)
        LD      A,C             ; Collect 8 bits, then wait for
        RRA                     ;  another start bit.
        LD      C,A             ; Move old data to hi C
        LD      A,B
        AND     A
        JP      M,L2127         ; to LPI1 if collecting 4 1s
        JR      NZ,L2130                ; (+$11) to LPT2 if collecting data
        BIT     7,C             ; Else waiting on start bit
        JR      NZ,L2142                ; (+$1f) to FINISHIT unless start bit found
        LD      B,$08           ; Now collect 8 data bits
        JR      L2142                   ; (+$1b) to FINISHIT

; *** LPI1: on Collecting Ones ***
L2127:  INC     B               ; Increment 1 collector
        BIT     7,C
        JR      NZ,L2142                ; (+$16) to FINISHIT if a 1
        LD      B,$FC           ; Else reset collector
        JR      L2142                   ; (+$12) to FINISHIT

; *** LPI2: on Collecting Data ***
L2130:  DJNZ    L2142                   ; (+$10) FINISHIT unless 8 bits collected
        LD      HL,(TAPINS)     ; read TAPe INSert pointer
        LD      A,L
        CALL    L2149           ; do RAMPIT to adjust TAPe BUFfer
        CP      H
        JR      Z,L2142                 ; (+$06) FINISHIT if buffer is jammed; forget it!
        LD      (TAPINS),A      ; write to TAPe INSert pointer
        LD      H,TAPBUF >> 8   ; point back to $6C00+TAPINS
        LD      (HL),C
; *** FINISHIT: to FINISH LPI and save SACRED registers ***
L2142:  EXX
        CALL    L3BA4           ; do Null Function vector
; *** LPIEX: exit INTERRUPT ROUTINE(s) here ***
L2146:  POP     AF
        EI
        RET

; ****** RAMPIT: Ramp pointer and reset to start of TAPe BUFfer if past end ***
L2149:
        INC     A
        CP      RNDLOW & $FF
        RET     NZ              ; if not to TAPBUF + 48 (or $30) yet
        LD      A,TAPBUF & $FF
        RET

; ****** COLONRET: to turn OFF 300 baud TAPE input (STOP reading data from Tape)
; *** Handle ":R." (Not just ":RE.") or <':' and RETURN_token> (no token) Command routine ***
L2150:
        CALL    L2156           ; do INTRINIT (and reset Tape Buffer)
        JP      L2460           ; to GETCHAR to Get Next Command

; ****** INTRINIT: reset Tape Buffer and INTerRupt INITialization routine ***
; loop here until ??
L2156:
        IN      A,(SW2)         ; read SWitch bank 2 for player 3 hand control
        AND     1 << CHDOWN     ; mask with $02 for DOWN (300 baud tape input ??)
        JR      NZ,L2156                ; (-$06) loop while DOWN is active
        LD      (CHMODE),A      ; clear 300 Baud tape indicator for <KBD in, VID out>
        JR      L2164                   ; (+$03) skip to INIT1 past three NOPs for ??
        NOP                     ; filler ?? [was LD (DEVTEM),A before to clear NT]
        NOP                     ; [two too many ?? pushed down RUNA: below ??]
        NOP
; *** INIT1: skip to here ***
L2164:  DI                      ; disable interrupts
        IM      2               ; setup Z-80 Interrupt Mode for BALLY standard
        LD      A,$20
        LD      I,A             ; I register and &(13) for INTERRUPT routine ...
        LD      A,$08
        OUT     (INMOD),A       ; &(14) = 8 for (screen ints ONLY) again
        LD      A,$C8
        OUT     (INLIN),A       ; &(15)= INterrupt LINe set to 200 (for 2*100)
        LD      A,$12
        OUT     (INFBK),A       ; ... with I, set INterrupt FeedBacK for L2012
        EI                      ; enable interrupts
        RET

; ****** RUNA: to Prepare for 300 baud ONLY Tape input [and turn off cursor ??] subroutine
; CINP300, CLST300, and COLONRUN call this subroutine to setup CHMODE for <TAP in, VID out> ***
L2179:
        DI                      ; disable interrupts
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

; ****** DIVIDE: to DIVIDE HL by DE (result in BC, remainder in HL) continued ***
L2192:
        LD      A,H
        LD      C,L
        LD      B,$10           ; for 16 bits in a word
        LD      HL,$0000        ; load with NULL for result
; *** DV1: for each Power of 2 ***
L2199:  SLA     C               ; top bit of lo byte into Carry
        RLA                     ; Carry into hi byte of word
        ADC     HL,HL           ; result times 2 + old Top bit
        INC     C               ; remove one Power of Two
        SBC     HL,DE
        JR      NC,L21A5                ; (+$02) skip to DIV2 if No Carry
        DEC     C               ; on Carry put it back
        ADD     HL,DE
; *** DV2: to here to short circuit un-SUBtract ***
L21A5:  DJNZ    L2199                   ; (-$0e) loop to DIV1
        LD      B,A
        RET

; ****** ROTATE: to Handle RIGHT Arrow MATH OPeration stub [new for BRB] ***
L21A9:
        LD      B,A             ; A was 0 [not needed anymore ??]
        LD      A,H
        OR      L
        JP      Z,L2636         ; to NEXTTERM if HL = Zero (do Not ROTATE)
        CALL    L29B4           ; do CHKSGN to CHecK SiGN of HL
        JP      L29BE           ; to MOREROT to continue

;?? Warm Boot ?? continued
L21B5:
        LD      A,$25
        LD      (VDMY),A        ; write a 37 to Character Y position
        CALL    L32CA           ; do SMALL to return SM.all in HL
        LD      (DEVCFNT),HL    ; write to Character Font variable
; ****** STOP: to END program execution (entry to continue multiple jumps)
; *** Handle "ST." or "STOP" (no token) Command routine ***
L21C0:
        CALL    L3BA7           ; do Null Function vector
; ****** RSTART: to ReSTART ***
L21C3:
        LD      SP,STACKP       ; set Stack Pointer to $6FFx in EXtended RAM again
        LD      HL,L21CC + 1    ; point at bogus Return Address XXST1 + 1 ??
        LD      (CURRNT),HL     ; write to CURReNT Line address
; *** XXST1: ?? for fake L21CD: NOP NOP ??
L21CC:  LD      HL,$0000        ; load with NULL pointer
        LD      (LOPVAR),HL     ; write to FOR/NEXT LOoP VARiable
        LD      (STKGOS),HL     ; and GOSUB stack to initialize them
; *** XXST2: to Get NEXT LINE ***
L21D5:  LD      A,'>'           ; 62 ($3E) ascii 'Greater Than' for Prompt
        CALL    L2288           ; do NEXTLINE to GET a LiNe
        PUSH    DE
        LD      DE,BUFFER       ; point at 160 character line BUFFER
        LD      A,(DE)
        CP      '>'             ; is it 62 ($3E) ascii 'Greater Than' for Prompt?
        JR      NZ,L21E4                ; (+$01) skip to XXST3 if not '>'
        INC     DE              ; ignore inital Prompt char
; *** XXST3: with DE = first valid CHARacter in BUFFER ***
L21E4:  CALL    L3A50           ; do TSTNUM to get possible line number
        CALL    L3A36           ; do SKIPSPC for next non-blank from (DE)
        LD      A,H             ; does Line start with a Line Number ?
        OR      L
        POP     BC              ; BC = end of line
        JP      Z,L3BB3         ; to Vector to FDCMDTKN for DIRECT Mode if no line #
; *** XXST4: for PROGRAM Mode with line #'s ***
L21F0:  LD      (OLDLN),HL      ; save Old (previous) Line Number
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
        CALL    L223C           ; do FNDLN to find this line in SAVE area
        PUSH    DE              ; store address
        JR      NZ,L2214                ; (+$10) skip to XXST5 if not found
        PUSH    DE              ; Found, delete it then find next line
        CALL    L2259           ; do FNDNXT (DE + 2 then LooK for next CR)
        POP     BC              ; restore Start address of line to delete
        LD      HL,(TXTUNF)     ; read TeXT UNF [eop + 2] pointer
        CALL    L233D           ; do MVUP to MoVe a block UP to delete
        LD      H,B             ; save new Text End address
        LD      L,C
        CALL    L2378           ; do ?? [was just LD HL,(TXTUNF) ??]
; *** XXST5: with Old Line deleted (if it existed) ***
L2214:  POP     BC              ; restore address of where to insert
        LD      HL,(TXTUNF)     ; read TeXT UNF [eop + 2] pointer again
        POP     AF              ; restore Length of new line
        PUSH    HL              ; Save text last adrs.
        CP      $03             ; Length = 3, DELETE only
        JR      Z,L21C3                 ; (-$5b) to RSTART if just LN and CR
; *** XXST6: to do Insert of New Line ***
L221E:  ADD     A,L             ; Compute new text end
        LD      E,A             ;   to DE
        LD      A,$00
        ADC     A,H
        LD      D,A
        LD      HL,(ENDTXT)     ; read Last possible address [eot]
        EX      DE,HL
        CALL    L3A2A           ; do COMP HL and DE
        JP      NC,L3B89        ; to StoreDEthenSAY_SORRY if no room
        CALL    L2354           ; do ERASEFND to Save new End of TeXT area
        POP     DE
        CALL    L2347           ; do MVDN to MoVe a block DowN
        POP     DE              ; restore New line start
        POP     HL              ; restore          end
        CALL    L233D           ; do MVUP to MoVe UP line to SAVE
        JR      L21D5                   ; (-$67) to XXST2 to Get next line

; ****** FNDLN: FiND a Line Number in TeXT area, moves DE to the Line Number and Flags NC and Z;
; if NOT found moves to Next higher Line and Flags NC and NZ; if No higher Line flags C and NZ ***
L223C:
        CALL    L3BB0           ; do Null Function vector
        LD      A,H
        OR      A               ; Check sign of HL
        JP      M,L3B90         ; to StoreDEthenASK_HOW? if HL is Negative
        LD      DE,(TXT)        ; read [sot] to init Text pointer
; *** BCKHERE: come BaCK HERE [was FNDLP:] to FiND Line looP ***
L2248:  INC     DE              ; is it EDT mark?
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
        JR      C,L225A                 ; (+$04) to LK4CR if not there yet
        DEC     DE              ; else we either found it,
        OR      B               ; or it is not there
        RET                     ; NC, Z: found, NC, NZ: not found

; *** FNDNXT: INCrement DE Twice and LooK FOR Carriage Return entry point ***
L2259:  INC     DE              ; FiND NeXT line
; ****** LK4CR: INCrement DE and LooK FOR Carriage Return routine ***
L225A:
        INC     DE              ; Just passed byte
; *** FNDSKP: faster FiND SKiP to LooK FOR Carriage Return entry point ***
L225B:  LD      A,(DE)
        CP      CR             ; Hit a 13 ($0D) Carriage Return yet?
        JR      NZ,L225A                ; (-$06) loop to LK4CR if no sir eee
        INC     DE              ; we found it, next address
        JR      L2248                   ; (-$1b) to BCKHERE to reenter Find Loop

; ****** GLED: Graphic Line EDitor (recall a character into A) routine ***
L2263:
        LD      A,(EDFLG)       ; read Line Buffer EDit FLaG
        AND     A               ; if zero
        JR      Z,L227D                 ; (+$14) to GLEDA if EDit FLaG is Zero
        LD      DE,BUFFER       ; point at 160 character line BUFFER
        CALL    L3A50           ; do TSTNUM to TeST for NUMber
        CALL    L223C           ; do FNDLN to FiND HL Line Number
        LD      A,'?'           ; 63 ($3F) ascii 'Question Mark'
        RET     NZ              ; conditional return if Line Not found
        INC     DE
        CALL    L2282           ; do GLEDB for Bump EDit PoinTeR
        XOR     A
        LD      (EDFLG),A       ; clear Line Buffer EDit FLaG
; *** GLEDA: to Read Line Buffer EDit PoinTeR ***
L227D:  LD      DE,(EDPTR)      ; read Line Buffer EDit PoinTeR
        LD      A,(DE)
; *** GLEDB: to Bump (and Set) Line Buffer EDit PoinTeR ***
L2282:  INC     DE
        LD      (EDPTR),DE      ; save Line Buffer EDit PoinTeR
        RET

; ****** NEXTLINE: (with A = Prompt) output A and GET a LiNe into Buffer routine ***
L2288:
        LD      DE,BUFFER       ; point at 160 character line BUFFER
        LD      (EDFLG),A       ; write SPACE or '>' to Line Buffer EDit FLaG
; *** GL1: to Prompt or Echo, loop here for each CHARacter ***
L228E:  CALL    L3BC8           ; do Vector to TV=(NT)
; *** GL2: main Get a Line routine ***
L2291:  PUSH    BC              ; store environment
        PUSH    HL
        PUSH    DE
; *** GL2A: loop to return char from each line # digit ***
L2294:  LD      HL,NLLNCT       ; point to Auto line number digit CounTer
        LD      A,(HL)          ; sense flag
        AND     A
        JR      Z,L22D3                 ; (+$38) to GL2C if No more digits
        DEC     (HL)            ; count down for digit (5 to 1)
        CP      $05             ; first time thru?
        JR      NZ,L22AC                ; (+$0c) to GL2B if Not
        LD      HL,(OLDLN)      ; get OLD (previous) Line Number and Bump it
        LD      DE,$000A
        ADD     HL,DE           ; Add 10 to current line #
        RES     7,H             ; NO neg #'s
        LD      (NLLNLN),HL     ; write to Working RAM cell ??
; *** GL2B: Get TBLDIV + (A * 2) to DE to Compute Division Subtractor ***
L22AC:  SYSSUK  INDEXW          ; UPI INDEX Word by A (1 to 5)
        DW      L2398 - 2       ; ... Base Address = 9110 (TBLDIV - 2)
        ;
        LD      HL,(NLLNLN)     ; read Auto line number stuff
        LD      B,$00
; *** GL2E: to loop for integer Divide HL by DE (quotient in B) ***
L22B5:  AND     A               ; Clear Carry
        SBC     HL,DE
        JP      M,L22BE         ; to GL2F if result has gone NEGATIVE
        INC     B
        JR      L22B5                   ; (-$09) loop to GL2E

; *** GL2F: when Divide has UnderFLOWed ***
L22BE:  ADD     HL,DE           ; back to last Positive result
        LD      (NLLNLN),HL     ; write it to Auto line number stuff
        LD      HL,NLLNZS       ; point at NLLN ?? Zero Suppress flag
        LD      A,B             ; test quotient
        AND     A
        JR      NZ,L22CE                ; (+$05) skip to GL2G if non-zero
        LD      A,(HL)          ; quotient was zero (DE was greater than HL)
        AND     A               ; sense Zero Suppress flag set?
        JR      Z,L2294                 ; (-$39) to GL2A if Yes, jump back
        XOR     A               ;
; *** GL2G: to Display one more LN digit ***
L22CE:  ADD     A,'0'           ; 48 ($30) make into ASCII number
        LD      (HL),A          ; set Zero non-Suppress flag
        JR      L22E4                   ; (+$11) to GL2D to prepare to ECHO

; *** GL2C: "Nothin Fancy" to Get NORMAL CHARACTER from keyboard ***
L22D3:  CALL    L3418           ; do CURSE to Draw CURSor ON
        CALL    L3BCB           ; do Vector to FKSCHKIO to read char
        CALL    L3427           ; do CUROFF to turn CURsor OFF
        POP     DE
        LD      (DE),A          ; stuff CHAR as delimiter
        PUSH    DE
        CP      EDKEY           ; is CHAR a 102 ($66) ascii 'PAUSE'?
        CALL    Z,L2263         ; do GLED if 'PAUSE' or <CTRL-E> pressed
; *** GL2D: to prepare to loop ***
L22E4:  POP     DE              ; restore environment
        POP     HL
        POP     BC
        LD      (DE),A          ; write CHARacter into position
        CP      RUBOUT          ; is CHAR 31 ($1F) ascii 'ERASE'?
        JR      NZ,L2321                ; (+$35) to GL4 if Not 'BackSpace'
        LD      A,E
        PUSH    HL
        LD      HL,BUFFER       ; point at 160 character line BUFFER
        CP      L               ; compare against BUFFER & $FF
        POP     HL
        JR      Z,L2291                 ; (-$64) to GL2 if at Beginning
        DEC     DE              ; else Erase it
        LD      A,(DE)
        CP      $68             ; is greater than or equal ascii 'LIST_token'?
        JR      NC,L2302                ; (+$07) to TOKIN if TOKEN to rub out
        CALL    L3BCE           ; do Vector to PNOTE
        LD      A,RUBOUT        ; set to Echo a 31 ($1F) ascii 'ERASE'
        JR      L228E                   ; (-$74) to GL1 to loop

; *** TOKIN: to erase entire TOKen IN DE [was GL3:] subroutine ***
L2302:  PUSH    DE
        CALL    L330E           ; do CONVTOK to Text String
; *** TOKR: TOKen delete Repeat loop ***
L2306:  LD      A,(HL)
        PUSH    HL
        AND     $7F             ; strip bit 7
        CALL    L3BCE           ; do Vector to PNOTE
        LD      A,RUBOUT        ; set to 31 ($1F) ascii 'ERASE'
        CALL    L332C           ; do VDM to output a 'BackSpace'
        POP     HL
        LD      A,(HL)
        INC     HL
        RLCA                    ; is it Final CHARacter flagged + $80 ?
        JR      NC,L2306                ; (-$12) to TOKER if Bit 7 set
        LD      A,RUBOUT        ; set to 31 ($1F) ascii 'ERASE' again
        CALL    L3BC8           ; do Vector to TV=(NT) a 'BackSpace'
        POP     DE
; *** JPTOGL2: to JumP to GL2 ***
L231E:  JP      L2291           ; to GL2 to continue Get a Line

; *** GL4: to ENTER New CHARacter or End Of Line ***
L2321:  CP      CR              ; 13 ($0D) ascii 'Carriage Return'
        JP      Z,L2334         ; to GL5 if it was one
        LD      A,E
        PUSH    HL
        LD      HL,BUFEND       ; point at BUFfer END (plus one)
        CP      L               ; compare position against BUFEND & $FF
        POP     HL
        JR      Z,L231E                 ; (-$11) to JPTOGL2 if passed End of BUFFER
        LD      A,(DE)          ; read CHARacter to ECHO
        INC     DE
        JP      L228E           ; to GL1 to continue

; *** GL5: to Terminate Line and FINISH ***
L2334:  INC     DE
        INC     DE
        LD      A,$FF
        LD      (DE),A
        DEC     DE
; ### conditional assembly ###
if VERSN = 0
        JP      L32E4           ; to OUTPUTCR [NOT L3965 TV=<cr> !!] and RETurn
else
        JP      L3965           ; to TV=<cr> and RETurn
endif ; ##### end conditional #########

; ****** MVUP: to MoVe a block UP starting at DE to start at BC until DE = HL routine ***
L233D:
        CALL    L3A2A           ; do COMP HL and DE
        RET     Z               ; conditional return if the same
        LD      A,(DE)          ; get one byte
        LD      (BC),A
        INC     DE              ; increase both pointers
        INC     BC
        JR      L233D                   ; (-$0a) to MVUP until done

; ****** MVDN:  to MoVe a block DowN starting at DE to start at HL until DE = BC routine ***
L2347:
        LD      A,B
        SUB     D               ; test if DE = BC
        JR      NZ,L234E                ; (+$03) to MD1 to Move if not done
        LD      A,C             ; maybe, other byte
        SUB     E
        RET     Z               ; conditional return if done
; *** MD1: to Move a byte Down ***
L234E:  DEC     DE              ; but first decrease both pointers
        DEC     HL
        LD      A,(DE)          ; and then do it
        LD      (HL),A
        JR      L2347                   ; (-$0d) to MVDN to Loop back

; ****** ERASEFND: to Save new text end [replaces a LD (TXTUNF),HL ??] routine ***
L2354:
        PUSH    BC
        PUSH    DE
        PUSH    HL
        EX      DE,HL
        LD      HL,(ENDTXT)     ; read current [eot]
        AND     A               ; clear Carry
        SBC     HL,DE           ; find Difference
        LD      C,L
        LD      B,H
        LD      HL,(TXTUNF)     ; read TeXT UNF [eop + 2] pointer
        AND     A
        SBC     HL,DE
        LD      DE,(ENDTXT)     ; read current [eot] in $6FFE again
        ADD     HL,DE
        LD      A,B
        OR      C
        JR      Z,L2371                 ; (+$02) skip to ?? if Byte Count was Zero
        LDDR                    ; Move all back because ERASE was found
L2371:  POP     HL
        LD      (TXTUNF),HL     ; save new TeXT UNF [eop + 2] pointer
        POP     DE
        POP     BC
        RET

; ??: [replaces one LD HL,(TXTUNF) ??]
L2378:  PUSH    BC
        PUSH    DE
        PUSH    HL
        EX      DE,HL
        LD      BC,(TXTUNF)     ; read TeXT UNF [eop + 2] pointer
        LD      HL,(ENDTXT)     ; read current [eot] in $6FFE
        AND     A
        SBC     HL,BC
        LD      C,L
        LD      B,H
        LD      HL,(TXTUNF)     ; read TeXT UNF [eop + 2] pointer again
        LD      A,B
        OR      C
        JR      Z,L2391                 ; (+$02) skip to ?? if BC was Zero
        LDIR                    ; Insert SPACE
L2391:  POP     HL
        LD      (TXTUNF),HL     ; save TeXT UNF [eop + 2] pointer
        POP     DE
        POP     BC
        RET

; ********* TBLDIV: 10x & Char Index TABLEs ***
L2398:
        DW      $0001           ;     1
        DW      $000A           ;    10
        DW      $0064           ;   100
        DW      $03E8           ;  1000
        DW      $2710           ; 10000

; ****** TOKJT: TOKEN shown in decimal (and HEX) Command Jump Table
; *** to Handle Command routines in ASCII order from $68 through $7F ***
L23A2:
        DW      L29DA           ; 104 ($68) on LIST_token
        DW      L3146           ; 105 ($69) on CLEAR_token
        DW      L243A           ; 106 ($6A) on RUN_token
        DW      L2B22           ; 107 ($6B) on NEXT_token
        DW      L315D           ; 108 ($6C) on LINE_token
        DW      L2B8B           ; 109 ($6D) on IF_token
        DW      L29CC           ; 110 ($6E) on GOTO_token
        DW      L2A71           ; 111 ($6F) on GOSUB_token
        DW      L2A93           ; 112 ($70) on RETURN_token
        DW      L2FB3           ; 113 ($71) on BOX_token
        DW      L2AAB           ; 114 ($72) on FOR_token
        DW      L2BA6           ; 115 ($73) on INPUT_token
        DW      L2A1C           ; 116 ($74) on PRINT_token
        DW      L3B53           ; 117 ($75) on STEP_token, to StoreDEthenASK_WHAT?
        DW      L3B53           ; 118 ($76) on RND_token, to StoreDEthenASK_WHAT?
        DW      L3B53           ; 119 ($77) on TO_token, to StoreDEthenASK_WHAT?
        DW      L3EDB           ; 120 ($78) on DATA_token
        DW      L2D05           ; 121 ($79) on CIRCLE_token
        DW      L2C92           ; 122 ($7A) on POINT_token
        DW      L2745           ; 123 ($7B) on DEFAULT_token
        DW      L2F2F           ; 124 ($7C) on SHOW_token
        DW      L2E89           ; 125 ($7D) on SNAP_token
        DW      L2755           ; 126 ($7E) on ZERO_token
        DW      L2E16           ; 127 ($7F) on SCROLL_token

; ****** FDCMDTKN: FinD ComMand ToKeN [was EXEC0: Direct Execute] routine ***
L23D2:
        CALL    L3A36           ; do SKIPSPC to Read next Character
        PUSH    DE              ; store pointer
        CP      $68             ; is she a token?
        JR      C,L23ED                 ; (+$13) to NOTOKN if less than LIST_token
        CP      $80
        JR      NC,L23ED                ; (+$0f) to NOTOKN if greater than SCROLL_token
; Handle CMD token 104 to 127, lookup in table and jump to it
        RLCA                    ; token times TWO for words
        LD      E,A
        LD      D,$00
        LD      HL,L23A2 - $D0  ; point at $22D2 for TOKJT table - (104 x 2) offset
        ADD     HL,DE
        LD      E,(HL)          ; get JUMP to handler address
        INC     HL
        LD      D,(HL)
        EX      DE,HL
        POP     DE
        INC     DE              ; skip past token
        JP      (HL)            ; to proper Command Handler

; *** NOTOKN: if NOT a TOKeN, Handle an EQUALS [was EXEC0A: a Variable perhaps?] subroutine ***
L23ED:  CALL    L285A           ; do CHKSTRNG to test for Variable
        JR      C,L23FE                 ; (+$0c) to CHK4CMD if not a Variable
        TSTC    '=',L23FE       ; macroMATCHorSKIP (+$07) to CHK4CMD if Not LET
        POP     BC              ; throw out old pointer
        CALL    L2844           ; do SETV1 assignment
        JP      L2460           ; to GETCHAR to Get Next Command

; ****** CHK4CMD: to CHecK For ComManD (was EXEC0B: ) in Jump Table routine
; look for command or $FF (for End of Table) and jump to address following it ***
L23FE:
        POP     DE
        LD      HL,L2477        ; point at CoMmaND jump TaBLe
; *** EXEC: entry point for additional tables to check in ***
L2402:  CALL    L3A36           ; do SKIPSPC to Read next Character
; *** EX1: for each Command string to test against ***
L2405:  PUSH    DE              ; store Text pointer
; *** EX2: loop for each letter in string ***
L2406:  LD      A,(DE)
        CP      '.'             ; found a 46 ($2E) ascii 'PERIOD'?
        JR      Z,L2432                 ; (+$27) to TOKENEND if Abbreviated
        BIT     7,(HL)          ; look for last character in COMMAND
        JR      NZ,L2425                ; (+$16) to EX5 if found
        CP      (HL)            ; is letter a match
        JR      NZ,L2416                ; (+$04) to EX3 if mis-match
        INC     HL              ; set up to check Next letter
        INC     DE
        JR      L2406                   ; (-$10) loop to EX2

; *** EX3: to find Last letter in Wrong string ***
L2416:  INC     HL
        BIT     7,(HL)          ; check for last char in COMND
        JR      Z,L2416                 ; (-$05) loop to EX3 until found
; *** EX4: if Last letter failed match ***
L241B:  INC     HL              ; skip over Last letter
        INC     HL              ; skip over vector addr
        INC     HL
        LD      A,(HL)          ; look for $FF End of Table flag
        POP     DE              ; back to start of Command in Text
        INC     A
        JR      Z,L242C                 ; (+$09) to EX7 if Flag found
        JR      L2405                   ; (-$20) to EX1 for Next Command to check

; *** EX5: when Last letter of Command string needs to be checked ***
L2425:  INC     DE              ; set Bit 7 before compare
        OR      $80
        CP      (HL)
        JR      NZ,L241B                ; (-$10) to EX4 if not a match
; *** EX6: Found the matching string ***
L242B:  POP     AF              ; throw out old Text pointer
; *** EX7: (or keep old DE if NOT Found) read Command HANDLER Address ***
L242C:  INC     HL
        LD      A,(HL)          ; load HL with the Jump address from table
        INC     HL
        LD      H,(HL)
        LD      L,A
        JP      (HL)            ; execute command Handler

; ****** TOKENEND: to look for TOKEN END if abbreviated ***
L2432:
        INC     DE              ; assume '.' was a match with anything
; *** TOKENLP: loop to look for flagged CHARacter ***
L2433:  BIT     7,(HL)
        JR      NZ,L242B                ; (-$0c) to EX6 if End flag found
        INC     HL
        JR      L2433                   ; (-$07) to TOKENLP

; ****** RUN: to START program execution with optional BEGINNING Line Number
; *** Handle "R." or RUN_token Command routine ***
L243A:
        LD      DE,(TXT)        ; read current [sot] in $6FFC
; *** RUNX1: entry point for RUn NeXt One ***
L243E:  LD      HL,$0000        ; load with NULL pointer
        CALL    L2248           ; do BCKHERE for Find next line
        JP      C,L21C3         ; to RSTART if Passed end; quit
; *** RUNTSL: to RUN The goSub Line (NOT the SAME line, see CONTINUE below) ***
L2447:  LD      (CURRNT),DE     ; write to set CURReNT to Line address
        CALL    L3810           ; do WHATSU to check for PAUSE, HALT or LIST
        JR      NZ,L2458                ; (+$08) skip to ?? if none of those
        PUSH    DE              ; TRACE does Display to screen
        CALL    L3B31           ; do PRTLN to PRinT Line Number
        CALL    L3AA7           ; do PRNSTRG (NULL terminated)
        POP     DE
L2458:  INC     DE
        INC     DE
; *** CONTINUE: found a semi-colon (or IF passed) so CONTINUE (was RUNSML) RUN of SaMe Line ***
L245A:  CALL    L3810           ; do WHATSU to check for PAUSE or HALT
        JP      L3BB3           ; to Vector to FDCMDTKN for next command to RUN

; ****** GETCHAR: to GET the CHARacter at FINISH of COMMAND and ASK_WHAT? if Bad stub ***
L2460:
        CALL    L3BB6           ; do Vector to GetNextCommand
        JP      L3B53           ; to StoreDEthenASK_WHAT?

; ****** GetNextCommand: to GET NEXT COMMAND after FINish stub ***
L2466:
        TSTC    ';',L246E       ; macroMATCHorSKIP (+$03) to GNCMD1
        POP     AF
        JR      L245A                   ; (-$14) to CONTINUE the SaMe Line

; *** GNCMD1: wasn't a ';', check for Carriage Return ***
L246E:  TSTCC   CR,L2476        ; macroMATCHorSKIP (+$03) to BADCMD
        POP     AF              ; purge Return Address
        JR      L243E                   ; (-$38) to RUNX1 for next line

; *** BADCMD: wasn't a ';' or CR, so BAD CoManD exit ***
L2476:  RET                     ; on improper entry

; ********* CMNDTBL: CoMmaND jump TaBLe [combines TinyBasic's TOKTXT and TOKJT in one]
; Shows the equivalant TOKEN ($68 through $7F) which should be used instead of the text.
; Finds the first match if terminated by a '.' (period) ie. "B." looks like "BYTE" ***
L2477:
        DB      $2E + $80       ; (1 char) '.' period for REMarks
        DW      L2B86           ; to .PERIOD for COMments

        DB      'T'
        DB      'V' + $80       ; (2 chars) "TV" or "T."
        DW      L32D2           ; to TV= (with MUsic if NT(lo byte) > 0)

        DB      'M'
        DB      'U' + $80       ; (2 chars) "MU" or "M."
        DW      L38D5           ; to MU= to play MUsic (no echo to TV)

        DB      '&' + $80       ; (1 char) '&' ampersand for OUTport
        DW      L27D0           ; to AMPRSND1()= to write Out Port &(x)=

        DB      'B','Y','T'
        DB      'E' + $80       ; (text only) "BYTE" or "B." text
        DW      L2782           ; to BYTE1(,)= to set lo or hi BYTE

        DB      'L','I','S'
        DB      'T' + $80       ; ($68) "LIST" or "L."
        DW      L29DA           ; to LIST program Lines

        DB      'C','L','E','A'
        DB      'R' + $80       ; ($69) "CLEAR" or "C."
        DW      L3146           ; to CLEAR Screen

        DB      'R','U'
        DB      'N' + $80       ; ($6A) "RUN" or "R."
        DW      L243A           ; to RUN a Program

        DB      'N','E','X'
        DB      'T' + $80       ; ($6B) "NEXT" or "N."
        DW      L2B22           ; to NEXT matching Variable FOR

        DB      'L','I','N'
        DB      'E' + $80       ; ($6C) "LINE" or "LIN."
        DW      L315D           ; to LINE to Draw one

        DB      'I'
        DB      'F' + $80       ; ($6D) "IF" or "I."
        DW      L2B8B           ; to IF for Conditional continuation

        DB      'G','O','T'
        DB      'O' + $80       ; ($6E) GOTO" or "G."
        DW      L29CC           ; to GOTO to Run different Line

        DB      'G','O','S','U'
        DB      'B' + $80       ; ($6F) "GOSUB" or "GOS."
        DW      L2A71           ; to GOSUB to Run new Line until RETURN

        DB      'R','E','T','U','R'
        DB      'N' + $80       ; ($70) "RETURN" or "RE."
        DW      L2A93           ; to RETURN to old Line and continue

        DB      'B','O'
        DB      'X' + $80       ; ($71) "BOX" or "BO."
        DW      L2FB3           ; to BOX to Draw a Rectangle

        DB      'F','O'
        DB      'R' + $80       ; ($72) "FOR" or "F."
        DW      L2AAB           ; to FOR to start a loop by Variable

        DB      'I','N','P','U'
        DB      'T' + $80       ; ($73) "INPUT" or "IN."
        DW      L2BA6           ; to INPUT to Prompt for User Entry

        DB      'P','R','I','N'
        DB      'T' + $80       ; ($74) "PRINT" or "P."
        DW      L2A1C           ; to PRINT a STRING to Screen

        DB      'C','A','L'
        DB      'L' + $80       ; (text only) "CALL" or "CA."
        DW      L27F7           ; to CALL machine code until RETurn

        DB      'C','I','R','C','L'
        DB      'E' + $80       ; ($79) "CIRCLE" or "CI."
        DW      L2D05           ; to CIRCLE to Draw an Oval

        DB      'P','O','I','N'
        DB      'T' + $80       ; ($7A) "POINT" or "PO."
        DW      L2C92           ; to POINT to Draw a 1 x 1 BOX

        DB      'S','N','A'
        DB      'P' + $80       ; ($7C) "SNAP" or "S."
        DW      L2E89           ; to SNAP to Save a Screen area

        DB      'S','H','O'
        DB      'W' + $80       ; ($7D) "SHOW" or "SH."
        DW      L2F2F           ; to SHOW to Display a SNAPped area

        DB      'S','C','R','O','L'
        DB      'L' + $80       ; ($7F) "SCROLL" or "SC."
        DW      L2E16           ; to SCROLL an area of the Screen

        DB      'D','A','T'
        DB      'A' + $80       ; ($78) "DATA" or "D."
        DW      L3EDB           ; to DATAVECT vector to Fill variables with Data

        DB      $24 + $80       ; ($24) '$' (dollar sign for BCD Math)
        DW      L28C9           ; to DOLLRSGN to invoke on-board CALCULATOR

        DB      ':'
        DB      $68 + $80       ; ($3A,$68) ':',LIST_token
        DW      L3DE0           ; to COLONLST to Verify 300/2000 baud tape
; shorter than
        DB      ':','L','I','S'
        DB      'T' + $80       ; ($3A and text) ":LIST" or ":L."
        DW      L3DE0           ; to COLONLST to Verify 300/2000 baud tape

        DB      ':'
        DB      $74 + $80       ; ($3A,$74) ':',PRINT_token
        DW      L3DF1           ; to COLONPRT to Write to 300/2000 baud tape
; shorter than
        DB      ':','P','R','I','N'
        DB      'T' + $80       ; ($3A and text) ":PRINT" or ":P."
        DW      L3DF1           ; to COLONPRT to Write to 300/2000 baud tape

        DB      ':'
        DB      $73 + $80       ; ($3A,$73) ':',INPUT_token
        DW      L3DC2           ; to COLONINP to Read from 300/2000 baud tape
; shorter than
        DB      ':','I','N','P','U'
        DB      'T' + $80       ; ($3A and text) ":INPUT" or ":I."
        DW      L3DC2           ; to COLONINP to Read from 300/2000 baud tape

        DB      ':'
        DB      $70 + $80       ; ($3A,$70) ':',RETURN_token
        DW      L2150           ; to COLONRET to Stop write to 300 baud tape
; shorter than
        DB      ':','R','E','T','U','R'
        DB      'N' + $80       ; ($3A and text) ":RETURN" or ":R."
        DW      L2150           ; to COLONRET to Stop write to 300 baud tape

        DB      ':'
        DB      $6A + $80       ; ($3A,$6A) ':',RUN_token
        DW      L39D7           ; to COLONRUN to Load 300 baud tape and Execute 128 bytes
; shorter than
        DB      ':','R','U'
        DB      'N' + $80       ; ($3A and 3 chars) ":RUN" or ":RU."
        DW      L39D7           ; to COLONRUN to Load 300 baud tape and Execute 128 bytes

        DB      '*'
        DB      $74 + $80       ; ($2A,$74) '*',PRINT_token
        DW      L39CC           ; to STARPRT to Start doing Write to Printer
; shorter than
        DB      '*','P','R','I','N'
        DB      'T' + $80       ; ($2A and text) "*PRINT" or "*P."
        DW      L39CC           ; to STARPRT to Start doing Write to Printer

        DB      'S','T','O'
        DB      'P' + $80       ; (text only) "STOP" or "ST."
        DW      L21C0           ; to STOP to Halt Program execution

        DB      'Z','E','R'
        DB      'O' + $80       ; ($7E) "ZERO" or "Z."
        DW      L2755           ; to ZERO to clear Variables from A through Z

        DB      'D','E','F','A','U','L'
        DB      'T' + $80       ; ($7B) "DEFAULT" or "DE."
        DW      L2745           ; to DEFAULT to reset Variables from BC thru RM

; three Commands inserted here for Blue Ram BASIC 1.0 !! [use 'RESET' for "NEW" !!]
        DB      'R','P'
        DB      'L' + $80       ; (3 chars only) "RPL"  or "RP." [NEW for BRB]
        DW      L3C29           ; to RPL to RePLace a String or Re-number a Line

        DB      'P','L','A'
        DB      'Y' + $80       ; (text only) "PLAY" or "PL." [NEW for BRB]
        DW      L3E48           ; to PLAY to Start playing a Music Score

        DB      'O'
        DB      'P' + $80       ; (2 chars only) "OP"  or "O." [NEW for BRB]
        DW      OPVECT          ; to JUMP to User OP command interpreter linkage vector in RAM

        DB      $FF             ; end of table ***

; *** Location of (Last TOKTXT Command table or) NOT a CoMmanD routine ***
; L2577:
        DW      L3BB9           ; to Vector to LASTTOK (LAST Command TOKen tests)

; ****** GRTREQU: return Math Relationship "GResTeR than or EQUal" between two Argumnets
; *** Handle ">=" (no token) MATH Symbol Evaluation routine ***
L2579:
        CALL    L25A2           ; do RELOPS to Compare to an <expr1>
        RET     C               ; No, conditional return HL = 0
        LD      L,A             ; Yes, return HL = 1
        RET

; ****** NMBRSGN: return Math Relationship "NOT EQUAL" between two Argumnets
; *** Handle '#' (no token) MATH Symbol Evaluation routine ***
L257F:
        CALL    L25A2           ; do RELOPS to Compare to an <expr1>
        RET     Z               ; False, conditional return HL = 0
        LD      L,A             ; True, HL = 1
        RET

; ****** GRTRTHAN: return Math Relationship "GReaTeR THAN" between two Argumnets
; *** Handle '>' (no token) MATH Symbol Evaluation routine ***
L2585:
        CALL    L25A2           ; do RELOPS to Compare to an <expr1>
        RET     Z               ; False, conditional return on Equal
        RET     C               ; or conditional return on Less than
        LD      L,A             ; True, return HL = 1
        RET

; ****** LESSEQU: return Math Relationship "LESS than or EQUal" between two Argumnets
; *** Handle "<=" (no token) MATH Symbol Evaluation routine ***
L258C:
        CALL    L25A2           ; do RELOPS to Compare to an <expr1>
        LD      L,A             ; Set HL = 1
        RET     Z               ; Rel. True, conditional return on Equal
        RET     C               ; or conditional return on Less than
        LD      L,H             ; else False, set HL = 0
        RET

; ****** EQUALS: return Math Relationship "EQUALS" between two Argumnets
; *** Handle '=' (no token) MATH Symbol Evaluation routine ***
L2594:
        CALL    L25A2           ; do RELOPS to Compare to an <expr1>
        RET     NZ              ; False, conditional return HL = 0
        LD      L,A             ; else True, set HL = 1
        RET

; ****** LESSTHAN: return Math Relationship "LESS THAN" between two Argumnets
; *** Handle '<' (no token) MATH Symbol Evaluation routine ***
L259A:
        CALL    L25A2           ; do RELOPS to Compare to an <expr1>
        RET     NC              ; False, conditional return HL = 0
        LD      L,A             ; else True, set HL = 1
        RET

; *** AFTERMATH: from Last MATHTXT Evaluation table if MATH REL-OP Symbol Not found ***
L25A0:  POP     HL              ; restore Original <expr1> value
        RET

; *** RELOPS: all Handle REL.OP.'s use this to COMPARE to second <expr1> (No more REL.OPs) ***
L25A2:  LD      A,C
        POP     HL              ; unstore Return Address (reverse Top of Stack)
        POP     BC              ; restore First <expr1> value
        PUSH    HL              ; re-store Return Address
        PUSH    BC              ; re-store First <expr1> value
        LD      C,A
        CALL    L25B7           ; do EVALEXP1 for 2nd <expr1>
        EX      DE,HL           ; swap Text Pointer with Second <expr1>
        EX      (SP),HL         ; swap First <expr1> with Text Pointer
        CALL    L3A24           ; do CKHLDE to ChecK 1st with 2nd
        POP     DE              ; restore Text Pointer
        LD      HL,$0000        ; preload with NULL result
        LD      A,$01           ; preload with TRUE return
        RET

; ********* EVALEXP1: to EVALuate EXPression 1 [updated] (see note on EVALEXPR) ***
L25B7:
        CALL    L25E2           ; do LEADING for UNARY Plus and Minus Sign tests
; *** XP12: (for expr1 step 2) ***
L25BA:  CALL    L25F4           ; do XP21 to Get 1st <expr2> value
        CALL    L25D5           ; do ADDSUB for BINARY Plus and Minus Sign tests
        RET     NZ              ; done if Neither found
        PUSH    HL              ; Save 1st <expr2> value
        PUSH    AF
        CALL    L25F1           ; do EXPR2 to Get 2nd <expr2>
        POP     AF
        CALL    C,L2E0E         ; do COMPHL to Two's COMPlement HL if SUBtract
        EX      DE,HL           ; 2nd in DE (or its Complement)
        EX      (SP),HL         ; 1st in HL
        XOR     A
        ADC     HL,DE           ; ADD (or fake SUBtract) with NO Carry
        POP     DE              ; restore Text pointer
        JP      PE,L3B90        ; to StoreDEthenASK_HOW? if OVERFLOW occured
        JR      L25BA                   ; (-$1b)

; *** ADDSUB: to Skip over SPACEs, and Flag plus or minus Sign subroutine ***
L25D5:  CALL    L3A36           ; do SKIPSPC to Read next Character
        CP      '+'             ; a 40 ($2B) ascii 'PLUS Sign'?
        JR      Z,L25E0                 ; (+$04) skip if found
        CP      '-'             ; or 45 ($2D) ascii 'MINUS Sign'?
        RET     NZ              ; conditional return if Not found
        SCF                     ; flag Unary MINUS
L25E0:  INC     DE              ; skip over '+' or '-'
        RET

; ****** LEADING: to Handle UNARY math on EXPRession Computed subroutine ***
L25E2:
        CALL    L25D5           ; do ADDSUB to Skip over SPACEs, and Flag Plus and Minus
        PUSH    AF
        CALL    L265A           ; do EXPR3 to find Function, Variable, Number or String Constant
        POP     AF
        RET     NZ              ; return if neither Plus or Minus signs were found
        CALL    C,L2E0E         ; do COMPHL to Two's COMPlement HL if MINUS was flagged
        RET

; L25EF: ?? not used ??
        CP      ':'             ; 58 ($3A) ascii 'COLON' for ??
; ****** EXPR2: to Get 1st <expr3> ***
L25F1:
        CALL    L265A           ; do EXPR3 to find Function, Variable, Number or String Constant
; *** XP21: loop here (for expr2 step 1) ***
L25F4:  CALL    L3A36           ; do SKIPSPC to Read next Character
        SUB     $5E             ; minus 94 (ascii 'UP Arrow')
        RET     C               ; if was less than or equal 93 ($5D) ascii 'Z'
        CP      $06
        RET     NC              ; if was greater than 94 + 5 (ascii 'DIVIDE Sign')
        INC     DE
        PUSH    HL
        PUSH    AF
        CALL    L25E2           ; do LEADING to "CHecK SiGN of 1st"
        POP     AF
        EX      DE,HL           ; 2nd <expr3> in DE
        EX      (SP),HL         ; get back 1st
        EX      DE,HL
        CP      $04             ; Compare to 94 + 4 (ascii 'MULTIPLY Sign')
        JR      C,L2652                 ; (+$47) to ARROW OPerations if less than that
        PUSH    AF
        LD      B,A
        CALL    L29B4           ; do CHKSGN to CHecK SiGN of HL
        EX      DE,HL
        CALL    L29B4           ; do CHKSGN to CHecK SiGN of HL
        POP     AF
        PUSH    BC
        JR      NZ,L263D                ; (+$25) to DIVISION if Not 'MULTIPLY Sign'
        LD      B,H             ; else MULTIPLICATION needed
        LD      C,L
        LD      HL,$0000        ; load with NULL pointer to Clear result
; *** MULTIPLY: loop for each bit while BC Not Zero ***
L261D:  SRL     B               ; Shift down BC word
        RR      C
        JR      NC,L2629                ; (+$06) skip to DOUBLE if BC bit 0 was Zero
        AND     A               ; ?? was already No CARRY ??
        ADC     HL,DE           ; ADD Power of Two to result
        JP      PE,L2639        ; to OVERFLOW if overflow occured
; *** DOUBLE: to Double DE for next Power of Two to ADD ***
L2629:  EX      DE,HL
        ADD     HL,HL           ; no Overflow test here ??
        EX      DE,HL
        LD      A,B
        OR      C
        JR      NZ,L261D                ; (-$13) loop to MULTIPLY until BC = 0
        POP     BC
; *** FIXHL: to finish Multiplication or Division ***
L2631:  BIT     7,B             ; HL must be +
        CALL    NZ,L29B7        ; do CHGSGN to CHanGe SiGN of HL if needed
; *** NEXTTERM: to finish an EXPR2 pass (goes from Left to Right) ***
L2636:  POP     DE
        JR      L25F4                   ; (-$45) to XP21 to Look for more TERMS

; *** OVERFLOW: on ERROR ***
L2639:  POP     BC
        JP      L3B91           ; to ASK_HOW?thenSTOP

; *** DIVISION: wrapper for DIVIDE subroutine ***
L263D:  LD      A,D
        OR      E
        JR      Z,L2639                 ; (-$08) to OVERFLOW on Divide by ZERO
        CALL    L299F           ; do JPtoDIVIDE HL by DE (results in BC)
        PUSH    BC              ; SIGN Stuff to DE
        POP     DE
        POP     BC              ; store DIVIDE result
        BIT     7,B             ; was Sign set?
        CALL    NZ,L3EFA        ; do CHGSGNthenFlag bit 7 of B ?? if Yep
        LD      (REMAIN),HL     ; write to REMAINder variable
        EX      DE,HL
        JR      L2631                   ; (-$21) to FIXHL then NEXTTERM

; *** ARROW: on (0 = UP, 1 = LEFT, 2 = DOWN, 3 = RIGHT) Arrow MATH OPeration stub ***
L2652:  XOR     $03             ; flip Arrows to 3 = UP, 2 = LEFT, 1 = DOWN, 0 = RIGHT
        JP      Z,L21A9         ; to ROTATE if A was RIGHT Arrow for Rotate
        JP      L29A2           ; else MOREARROW to continue

; ****** EXPR3: Find FUNCTION in TAB3 (or Variable, Number or String Constant) routine ***
L265A:
        LD      HL,L2694        ; point at FUNCTXT table
        JP      L2402           ; to EXEC to Go do it, else Vector to NOTAF (or LASTFUNC table)

; *** NOTFUNC: After Last FUNCTXT Function test, is it a Variable? subroutine ***
L2660:  CALL    L285A           ; do CHKSTRNG to test for MEMORY location
        JR      C,L266F                 ; (+$0a) to QUOTED if Not a Variable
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
L266F:  CALL    L3A50           ; do TSTNUM or is it a number?
        LD      A,B             ; # of digit
        OR      A
        RET     NZ              ; conditional return on OK, Number found
; is Single character Quoted CONSTANT found? (Must be terminated, Double-Quotes only)
        TSTCC   $22,L2683       ; macroMATCHorSKIP (+$09) on open quotes else to PARN
        LD      A,(DE)          ; Get "Constant"
        LD      L,A             ; failed TSTNUM set H to Zero
        INC     DE
        TSTCC   $22,L2691       ; macroMATCHorSKIP (+$0F) to JP_ASK_WHAT1 if No trailing
        RET

; ****** PARN: to Handle PAReNthesis (around an EXPression) subroutine ***
L2683:
        TSTC    '(',L2691       ; macroMATCHorSKIP (+$09) on open paren else JP_ASK_WHAT1
        CALL    L3BBF           ; do recursive Vector to EVALEXP
        TSTC    ')',L2691       ; macroMATCHorSKIP (+$01) on close paren else JP_ASK_WHAT1
        RET

; *** JP_ASK_WHAT1: ***
L2691:  JP      L3B53           ; to StoreDEthenASK_WHAT?

; ********* FUNCTXT: Non-TOKEN (except for RND) FUNCTion Jump Table
; *** FUNCTION TEXT and JUMP Table ***
L2694:
        DB      $76 + $80       ; ($76) RND_token
        DW      L2939           ; to =RND() to return a RaNDom number

        DB      'K'
        DB      'N' + $80       ; (2 chars only) "KN" or "K."
        DW      L27FF           ; to =KN() to read KNob(x)

        DB      'T'
        DB      'R' + $80       ; (2 chars only) "TR" or "T."
        DW      L280B           ; to =TR() to read TRigger(x)

        DB      'J'
        DB      'X' + $80       ; (2 chars only) "JX" or "J."
        DW      L2813           ; to =JX() to read Joystick(x) X-axis

        DB      'J'
        DB      'Y' + $80       ; (2 chars only) "JY"
        DW      L281F           ; to =JY() to read Joystick(x) Y-axis

        DB      'K'
        DB      'P' + $80       ; (2 chars only) "KP"
        DW      L3734           ; to =KP to Wait for a KeyPress

        DB      'P'
        DB      'X' + $80       ; (2 chars only) "PX" or "P."
        DW      L2C46           ; to =PX() to return value of a PiXel

        DB      $26 + $80       ; (1 char only) '&' ampersand for INport
        DW      L27EA           ; to =AMPRSND2() to read In Port =&(x)

        DB      'A','B'
        DB      'S' + $80       ; (text only) "ABS" or "A."
        DW      L2982           ; to =ABS() to return an ABSolute value

        DB      'S'
        DB      'Z' + $80       ; (2 chars only) "SZ" or "S."
        DW      L298B           ; to =SZ to return program FREE SiZe

        DB      'B','Y','T'
        DB      'E' + $80       ; (text only) "BYTE" or "B."
        DW      L2762           ; to =BYTE2(,) to read lo or hi BYTE

        DB      'L','A','R','G'
        DB      'E' + $80       ; (text only) "LARGE" or "L."
        DW      L32CE           ; to =LARGE to return LARGE C.F.D.B.

        DB      'S','M','A','L'
        DB      'L' + $80       ; (text only) "SMALL" or "SM."
        DW      L32CA           ; to =SMALL to return SMALL C.F.D.B.

; use RND_token instead
        DB      'R','N'
        DB      'D' + $80       ; (text, see comment) "RND" or "R."
        DW      L2939           ; to =RND() to return a RaNDom number

        DB      $5F + $80       ; (1 char only) 'Left Arrow' to GET variable ADDRESS
        DW      L27CA           ; to =BACKARRO to get address pointed from

        DB      $FF             ; end of table ***

; *** Location of (Last FUNCTXT Function table or) NOT a FUNCtion routine
; L26D8: [modify User Vector in RAM at L3BBC to add User Functions !!] ***
        DW      L3BBC           ; address of Vector to LASTFUNC (LAST FUNCtion tests)

; ********* MATHTXT: MATH RELation OPeration TeXT Evaluation and JUMP Table
; *** Like the other TOKTXT tables, but More "RELATIVE" ***
L26DA:
        DB      '>'
        DB      '=' + $80       ; ($3E,$3D) ">=" or ">." Evaluation Symbol
        DW      L2579           ; to GRTREQU for (greater-than-or-equal)

        DB      '#' + $80       ; ($23) '#' Evaluation Symbol
        DW      L257F           ; to NMBRSGN for (not-equal)

        DB      '>' + $80       ; ($3E) '>' Evaluation Symbol
        DW      L2585           ; to GRTRTHAN for (greater-than)

        DB      '=' + $80       ; ($3D) '=' Evaluation Symbol
        DW      L2594           ; to EQUALS for (equals)

        DB      '<'
        DB      '=' + $80       ; ($3C,$3D) "<=" or "<." Evaluation Symbol
        DW      L258C           ; to LESSEQU for (less-than-or-equal)

        DB      '<' + $80       ; ($3C) '<' Evaluation Symbol
        DW      L259A           ; to LESSTHAN for (less-than)

        DB      $FF             ; end of table ***

; *** Location of (Last MATHTXT Evaluation table or) AFTERMATH routine ***
; L26EF:
        DW      L25A0           ; address of AFTERMATH (on math not found)

; ****** INITIAL VALUES FOR PARAMETER VECTOR
; *** INIDEV copied to DEVVAR table as 38 or 42 bytes ***
L26F1:
        DW      $00EF           ; BC = 239   (Background Color is Light Blue)
        DW      $00A5           ; FA = 165   (Foreground Color #1 is Green)
        DW      $005B           ; FB =  91   (Foreground Color #2 is Red)
        DW      $00E9           ; FC = 233   (Foreground Color #3 is Blue)
        DW      $0050           ; XR =  80   (graphics X Right)
        DW      $FFB1           ; XL = -79   (graphics X Left)
        DW      $0033           ; YT =  51   (graphics Y Top)
        DW      $FFD0           ; YB = -48   (graphics Y Bottom)
        DW      $0003           ; NT =   3   (Note Timer with no flags)
        DW      $FFB1           ; CX = -79   (VDM X COORDINATE is Left)
        DW      $0033           ; CY =  51   (VDM Y COORDINATE is Top)
        DW      $0007           ; CC =   7   (Character is FC on BC)
        DW      $0000           ; LC =   0   (no Last Character)
        DW      ALTFON          ; CF = 27810 (L.arge Character Font at $6CA2)
        DW      $0050           ; CR =  80   (Character Right limit)
        DW      $FFB1           ; CL = -79   (Character Left limit)
        DW      $0033           ; CT =  51   (Character Top limit)
        DW      $FFD0           ; CB = -48   (Character Bottom limit)
        DW      $000A           ; NB =  10   (Decimal)
; last two only used when copied from LDIR in Handle DEFAULT_token Command
        DW      $0000           ; XY = 0     (OLDXY COORDINATE is center screen)
        DW      $0000           ; RM = 0     (no division, so no remainder)

; ****** DEVLST: DEVICE VARIABLE TABLE / Special 2-letter variables
; *** THIS TABLE IS IN INVERSE ORDER OF APPEARENCE IN MEMORY and
; has first character adjusted since CHKSTRNG already subtracted $40 ***
PARNUM  EQU     21              ; [was only 7 in bb]
L271B:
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
L2745:
        PUSH    DE
        LD      HL,L26F1        ; point at INItial DEVice values at INIDEV
        LD      DE,DEVVAR       ; start at DEVCL0 ($6CDE)
        LD      BC,$002A        ; byte count = 42
        LDIR
        POP     DE
        JP      L2460           ; to GETCHAR to Get Next Command

; ****** ZERO: to CLEAR all VARIABLES from A to Z to zero
; *** Handle "Z." or ZERO_token Command routine, naturally ***
L2755:
        LD      HL,VARBGN       ; clear ALL single-letter variables from $6CAA
        LD      B,$34
        XOR     A
L275B:  LD      (HL),A
        INC     HL
        DJNZ    L275B                   ; (-$04) ... through $6CDD
        JP      L2460           ; to GETCHAR to Get Next Command

; ****** =BYTE2(,): to Read one BYTE(of a word, 0 for lo or 1 for hi byte)
; *** Handle "B." or "BYTE" (no token) Function routine ***
L2762:
        TSTC    '(',L27A9       ; macroMATCHorSKIP (+$42) on open paren else JP_ASK_WHAT2
        CALL    L3BBF           ; do Vector to EVALEXP <arg1> for Word
        PUSH    HL
        TSTCC   COMMA,L27A9     ; macroMATCHorSKIP (+$39) to JP_ASK_WHAT2
        CALL    L3BBF           ; do Vector to EVALEXP <arg2> for Byte 0 or 1
        TSTC    ')',L27A9       ; macroMATCHorSKIP (+$31) on close paren else JP_ASK_WHAT2
        LD      A,L
        POP     HL
        AND     $01             ; MODulo 2
        JR      Z,L277F                 ; (+$01) to BSKIP if <arg2> was Even
        LD      L,H             ; or shift <arg1> Upper BYTE Down if Odd
; *** BSKIP: result of 0 through 256 is in Lower BYTE by definition ***
L277F:  LD      H,$00
        RET

; ****** BYTE1(,)=: to Write one BYTE(of a word, 0 for lo or 1 for hi byte, etc...)
; *** Handle "B." or "BYTE" (no token) Command routine *** Can also do INDEXed WRITE ***
L2782:
        TSTC    '(',L27A9       ; macroMATCHorSKIP (+$22) on open paren else JP_ASK_WHAT2
        CALL    L2853           ; do ADDRESSorASK_WHAT? <arg1> for WRITEABLE Word
        PUSH    HL
        TSTCC   COMMA,L27A9     ; macroMATCHorSKIP (+$19) to JP_ASK_WHAT2
        CALL    L3BBF           ; do Vector to EVALEXP <arg2> for Byte 0 or 1 (on up)
        PUSH    HL
        TSTC    ')',L27A9       ; macroMATCHorSKIP (+$10) on close paren else JP_ASK_WHAT2
        TSTC    '=',L27A9       ; macroMATCHorSKIP (+$0B) to JP_ASK_WHAT2
        CALL    L3BBF           ; do Vector to EVALEXP <arg3> 0 through 256
        LD      A,L             ; save result
        POP     BC              ; also can be Byte OFFSET
        POP     HL              ; can also be BASE Address
        ADD     HL,BC
        LD      (HL),A          ; Indexed Write of Lower BYTE of <arg3>
        JP      L2460           ; to GETCHAR to Get Next Command

; *** JP_ASK_WHAT2: ***
L27A9:  JP      L3B53           ; to StoreDEthenASK_WHAT?

; ****** DATA: to WRITE a series of WORDS beginning at LOCATION until DATA runs out
; *** Handle "D." or DATA_token Command SUB-routine *** [now called by Handle DATAVECT routine]
; also called (by EVALEXPthenCHECKforCOMMA) to Write DATA for a GOTO or GOSUB [new for BRB] ***
L27AC:
        CALL    L2853           ; do ADDRESSorASK_WHAT?
; *** DATA1: loop for each DATA Entry ***
L27AF:  LD      A,(DE)
        CALL    L3A30           ; do ZONATNL
        JR      Z,L27C7                 ; (+$12) to DATARET if on ';' or CR
        TSTCC   COMMA,L27E7     ; macroMATCHorSKIP (+$2D) to JP_ASK_WHAT3
        PUSH    HL
        CALL    L3BBF           ; do Vector to EVALEXP
        EX      DE,HL
        EX      (SP),HL
        LD      (HL),E
        INC     HL
        LD      (HL),D
        INC     HL
        POP     DE
        JR      L27AF                   ; (-$18) to DATA1 for more Data

; *** DATARET: [was DATAEX:] when done ***
L27C7:  RET                     ; [was a JP GETCHAR to GetNextCommand]
        DB      $00,$00         ; reserved for JP address

; *** BACKARRO: to Get address of VARiable following BACKARROw ***
L27CA:  PUSH    BC
        CALL    L2853           ; do ADDRESSorASK_WHAT?
        POP     BC
        RET

; ****** AMPRSND1()=: for AMPeRSaND &(x)= to Write to OUTport x
; *** Handle '&' (no token) Command routine ***
L27D0:
        CALL    L2683           ; do PARN to evaluate (EXPR)
        TSTC    '=',L27E7       ; macroMATCHorSKIP (+$0F) to JP_ASK_WHAT3
        PUSH    HL              ; store Port Number
        CALL    L3BBF           ; do Vector to EVALEXP
        LD      A,L             ; A = value to output
        POP     HL
        PUSH    BC
        LD      B,H             ; Hi byte for Upper Address
        LD      C,L             ; Lo byte for Port Number
        OUT     (C),A           ; write to OUTport(selected)
        POP     BC
; *** CLLRET: fake RETurn here for CLLRUTEEN when done ***
L27E4:  JP      L2460           ; to GETCHAR to Get Next Command

; *** JP_ASK_WHAT3: ***
L27E7:  JP      L3B53           ; to StoreDEthenASK_WHAT?

; ****** =AMPRSND2(): for AMPeRSaND =&(x) to Read INport x
; *** Handle "&" (no token) Function routine ***
L27EA:
        CALL    L2683           ; do PARN to evaluate (EXPR)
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
L27F7:
        LD      HL,L27E4        ; fake CLLRET return to GETCHAR to Get Next Command
        PUSH    HL
        CALL    L3BBF           ; do Vector to EVALEXP
        JP      (HL)            ; and do it

; ****** =KN(): to Return KNob position of selected joystick
; *** Handle "KN" (no token) Function routine *** 0 clockwise, 255 counterclockwise ***
L27FF:
        LD      A,POT0 - 1      ; $1B for KNOB Port base
        CALL    L282D           ; do CHKRNG to get PARM 1 to 4 and read Knob into A
        CPL
        SUB     $80             ; -128 to center +/- range
        LD      L,A
        JP      L2998           ; to KNOBEXT to continue [instead of SGNEXT ??]

; ****** =TR(): to Return TRigger switch of selected joystick
; *** Handle "TR" (no token) Function routine *** 0 un-pulled, 1 pulled ***
L280B:
        CALL    L282B           ; do CHKRN1 to get PARM 1 to 4 and read it into A
        AND     00010000B       ; mask off $10 for TRIGGER
        RET     Z               ; conditional return if False
        INC     L               ; else True
        RET

; ****** =JX(): to Return Horizontal position of selected joystick
; *** Handle "JX" (no token) Function routine *** -1 Left, 0 centered, +1 Right ***
L2813:
        CALL    L282B           ; do CHKRN1 to get PARM 1 to 4 and read it into A
        RRCA                    ; Shift bit 2 into Carry
        RRCA
        RRCA
        JR      C,L2829                 ; (+$0e) to GETJY3 if Bit 2 was set (LEFT)
        RRCA
        JR      C,L2825                 ; (+$07) to GETJY1 if Bit 3 was set (RIGHT)
        RET

; ****** =JY(): to Return Vertical position of selected joystick
; *** Handle "JY" (no token) Function routine *** -1 Down, 0 centered, +1 Up ***
L281F:
        CALL    L282B           ; do CHKRN1 to get PARM 1 to 4 and read it into A
        RRCA                    ; Shift bit 0 into Carry
        JR      NC,L2827                ; (+$02) to GETJY2 if Bit 0 cleared (NOT UP)
; *** GETJY1: Handle UP or RIGHT ***
L2825:  INC     HL
        RET

; *** GETJY2: Handle CENTERED (or Down) ***
L2827:  RRCA
        RET     NC               ; conditional return if Bit 1 was cleared (NOT DOWN)
; *** GETJY3: Handle DOWN or LEFT ***
L2829:  DEC     HL
        RET

; *** CHKRN1: to CHKRNG (and read into A) for Joystick functions ***
L282B:  LD      A,SW0 - 1       ; 15 ($0F) for JOYSTICK Port base
; ****** CHKRNG: to get (EXPRession) 1 to 4 plus Base and read it [does NOT CHecK RaNGe !!] ***
L282D:
        PUSH    BC
        PUSH    AF
        CALL    L2683           ; do PARN to evaluate (EXPR)
        POP     AF
        ADD     A,L             ; add number 1 - 4 to Port base
        LD      C,A
        IN      A,(C)           ; read INport(selected)
        POP     BC
        LD      HL,$0000        ; preload with NULL
        RET

; ****** SETVAL: to SET a Memory location with the VALue given ***
L283C:
        CALL    L2853           ; do ADDRESSorASK_WHAT?
        TSTC    '=',L2857       ; macroMATCHorSKIP (+$13) to JP_ASK_WHAT4
; *** SETV1: set by HL with the Value given ***
L2844:  PUSH    HL              ; store address
        CALL    L3BBF           ; do Vector to EVALEXP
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
L2853:  CALL    L285A           ; do CHKSTRNG to test for Variable
        RET     NC              ; RETurn if a MEMORY location given
; *** JP_ASK_WHAT4: ***
L2857:  JP      L3B53           ; to StoreDEthenASK_WHAT?

; ****** CHKSTRNG: to CHecK STRiNG (and test for Variable) routine
; returns Z on %(EXPR) or @(EXPR), C on NOT an Address, NZ & NC on VARiable ***
L285A:
        CALL    L3CD8           ; do GRTARTHN to SKIPSPCthenHandle '>' if found [new for BRB]
        CP      '%'             ; 37 ($25) ascii 'PERCENT'
        JR      Z,L2882                 ; (+$21) to PERCENT for PEEK-POKE Memory location
        SUB     '@'             ; 64 ($40) ascii 'Commercial AT'
        RET     C               ; RETurn CARRY if a Number or Other symbol
        JR      NZ,L2888                ; (+$22) if ALPHA or Token
        INC     DE              ; Handle AT(array) here
        CALL    L2683           ; do PARN to evaluate (EXPR)
        ADD     HL,HL           ; converteth to bytes
        JP      C,L3B90         ; to StoreDEthenASK_HOW? on absurd values
        PUSH    DE              ; save scan ptr
        EX      DE,HL
        CALL    L298B           ; do SZ to check for valid subscript
        CALL    L3A2A           ; do COMPare HL and DE
        JP      C,L3B8A         ; to SAY_SORRYthenSTOP for range err
        LD      HL,(TXTUNF)     ; read TeXT UNF [eop + 2] pointer
        ADD     HL,DE           ; [had INC  HL, INC  HL removed, which left the $00,$01 below]
        POP     DE
        AND     A               ; set flags off
        RET                     ; DE = INDEX Word, HL = Location of @(INDEX)

        DB      $00,$01         ; [see above]

; *** PERCENT: does %(addr) PEEK-POKE MEMORY Location call here ***
L2882:  INC     DE
        CALL    L2683           ; do PARN to get address (EXPR)
        XOR     A               ; no CY sh!t
        RET

; *** ALPHAorTOKEN: and already shifted down to 1 through 63 ***
L2888:  CALL    L3BC2           ; do Null Function vector
        CP      $1B             ; 27 (for ascii 'Z' - 64)
        CCF                     ; invert CARRY flag
        RET     C               ; return C flag if was Greater than "A - Z"
        INC     DE              ; Check if next character is a letter, too
        LD      L,A             ; save the first alpha
        LD      A,(DE)
        CP      'A'             ; 65 ($41) is second one also alpha ?
        JR      C,L28BC                 ; (+$26) skip to DEVV4 if Less than 'A'
        CP      'Z' + 1         ; 91 ($5B) open square bracket on up
        JR      NC,L28BC                ; (+$22) skip to DEVV4 if Greater than 'Z'
        PUSH    BC
        PUSH    DE
        LD      H,A             ; second char to H
        LD      B,PARNUM        ; B = 21 ($15) definition for NUMber of PARameters
        LD      DE,L271B        ; DEVLST for reversed LiST of DEVice VARiable NAMES
; *** DEVV1: get each entry loop ***
L28A2:  LD      A,(DE)          ; find TWO-LETTER name in list
        INC     DE
        CP      L
        LD      A,(DE)
        INC     DE
        JR      NZ,L28B4                ; (+$0b) to DEVV2 to try again if FIRST letter wrong
        CP      H
        JR      NZ,L28B4                ; (+$08) to DEVV2 to try again if SECOND letter wrong
        LD      A,B             ; FOUND IT - move above "A - Z" Variables
        ADD     A,$1A           ; +26 for OFFSET to 27 through 47 ($1B through $2F)
        LD      L,A
        POP     DE
        INC     DE              ; Bump char ptr
        JR      L28BB                   ; (+$07) to DEVV3

; *** DEVV2: mismatch - loop back until out of PARameters to check ***
L28B4:  DJNZ    L28A2                   ; (-$14) to DEVV1 until Not possible
        POP     DE
        POP     BC
        DEC     DE              ; backup to char start
        SCF                     ; set CARRY for Not a Variable
        RET

; *** DEVV3: on TWO-Letter Variable ***
L28BB:  POP     BC
; *** DEVV4: on SINGLE-Letter Variable ***
L28BC:  LD      A,L             ; range from 1 through 26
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
L28C9:
        CALL    L3A36           ; do SKIPSPC to Read next Character
        INC     DE
        PUSH    AF              ; save OPeration sign
        CALL    L2853           ; do ADDRESSorASK_WHAT? for <arg1>
        PUSH    DE
        LD      DE,BCDN1        ; point at first interpreter arguments (9 bytes)
        CALL    L292C           ; do BCDSET to insert <arg1>
        POP     DE
        TSTCC   COMMA,L2913     ; macroMATCHorSKIP (+$35) to JP_ASK_WHAT5
        CALL    L2853           ; do ADDRESSorASK_WHAT? for <arg2>
        POP     AF              ; Rearrange stack
        PUSH    DE
        LD      DE,BCDN2        ; point at second interpreter argument (9 bytes)
        PUSH    AF
        CALL    L292C           ; do BCDSET to insert <arg2>
        LD      DE,BCDN1        ; point at first interpreter arguments (9 bytes)
        POP     AF              ; regain OPeration sign
        LD      B,$09           ; for 18 digits
        CALL    L2916           ; do BCDDO the math
        POP     DE
        TSTCC   COMMA,L2913     ; macroMATCHorSKIP (+$1A) to JP_ASK_WHAT5
        CALL    L2853           ; do ADDRESSorASK_WHAT? for <arg3> VRBL storage adrs.
        PUSH    DE
        LD      DE,BCDN1        ; point at first interpreter arguments (9 bytes)
        LD      BC,$1200        ; for 18 digits
; *** DLOOP: to copy results into <arg3> ***
L2903:  EX      DE,HL
        SYSTEM  INDEXN          ; UPI INDEX Nibble by C
        ;
        ADD     A,$30           ; Convert BCD to ASCII
        EX      DE,HL
        LD      (HL),A          ; Save @ (HL)
        INC     HL
        INC     HL
        INC     C
        DJNZ    L2903                   ; (-$0c) to DLOOP
        POP     DE
        JP      L2460           ; to GETCHAR to Get Next Command

; *** JP_ASK_WHAT5: ***
L2913:  JP      L3B53           ; to StoreDEthenASK_WHAT?

; *** BCDDO: to BCD DO the math by OPeration sign in A ***
L2916:  CP      $62             ; 98 (ascii 'MULTIPLY Sign')
        JR      NC,L2924                ; (+$0a) to BCDX if Mult or Divide
        CP      '-'             ; 45 ($2D) ascii 'MINUS Sign'
        JR      Z,L2921                 ; (+$03) to BCDSB if a match
        SYSTEM  BCDADD          ; UPI BCD ADDition
        ;
        RET

; *** BCDSB: to BCD SuBtract ***
L2921:  SYSTEM  BCDSUB          ; UPI BCD SUBtraction
        ;
        RET

; *** BCDX: to BCD X or / ***
L2924:  JR      NZ,L2929                ; (+$03) to BCDDV if a match
        SYSTEM  BCDMUL          ; UPI BCD MULtiplication
        ;
        RET

; *** BCDDV: to BCD DiVide ***
L2929:  SYSTEM  BCDDIV          ; UPI BCD DIVision
        ;
        RET

; *** BCDSET: to insert an ARGument ***
L292C:  EX      DE,HL
        LD      BC,$1200        ; for 18 digits
; *** BCDLP: for each digit ***
L2930:  LD      A,(DE)          ; get BCD data from storage
        SYSTEM  STOREN          ; UPI STORE Nibble in A by C
        ;
        INC     C               ; next digit
        INC     DE              ; Next storage location
        INC     DE
        DJNZ    L2930                   ; (-$08) to BCDLP
        RET

; ****** =RND(): to Return a RaNDom number (from 0 to N-1) [RND(0) is NOT valid]
; *** Handle "RND" or RND_token Function routine *** also does a refresh ***
L2939:
        CALL    L2683           ; do PARN to evaluate (EXPR)
        LD      A,H
        OR      A
        JP      M,L3B90         ; to StoreDEthenASK_HOW? if NEGATIVE value
        OR      L
        JP      Z,L3B90         ; to StoreDEthenASK_HOW? if ZERO value, too
        PUSH    BC              ; store environment
        PUSH    DE
        PUSH    HL              ; store Range from HL
        CALL    L2953           ; do RNDNUM into HL
        POP     DE              ; restore Range into DE
        CALL    L299F           ; do JPtoDIVIDE for RND(N) = MOD(M,N) + 1
        POP     DE              ; restore environment
        POP     BC
        INC     HL              ; and add 1 to result
        RET

; *** RNDNUM: for RaNDom NUMber (instead of using SYSTEM RANGED) refreshed at 60 Hz ***
L2953:  LD      BC,(RNDLOW)     ; read rnd # seed 1st WORD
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
L2982:
        CALL    L2683           ; do PARN to evaluate (EXPR)
        DEC     DE
        CALL    L29B4           ; do CHKSGN to CHecK SiGN of HL
        INC     DE
        RET

; ****** =SZ: to return free SiZe (in Bytes) available for @(array) usage
; *** Handle "SZ" (no token) Function routine ***
L298B:
        LD      HL,(TXTUNF)     ; read TeXT UNF [eop + 2] pointer in $6C82
        PUSH    DE
        EX      DE,HL
        LD      HL,(ENDTXT)     ; read current [eot] in $6FFE
        AND     A               ; clear CARRY
        SBC     HL,DE           ; what's the difference?
        POP     DE
        RET

; *** KNOBEXT: used by KNOB to EXTend to a word (identical to SGNEXT ??) ***
L2998:  LD      H,$00
        LD      A,L
        AND     A
        RET     P               ; conditional return if Positive
        DEC     H               ; else change hi byte to $FF
        RET

; *** JPtoDIVIDE: [WHY ??] stub ***
L299F:  JP      L2192           ; to DIVIDE HL by DE to continue

; *** MOREARROW: continue (3 = AND, 2 = X-OR, 1 = OR) Arrow MATH OPeration stub ***
L29A2:  LD      B,A
        PUSH    BC              ; store OPeration
        LD      A,H
        CALL    L2E83           ; do APPLY to hi byte
        LD      H,A
        POP     BC              ; restore OPeration
        LD      A,L
        LD      D,E
        CALL    L2E83           ; do APPLY to lo byte
        LD      L,A
        NOP                     ; spare byte
L29B1:  JP      L2636           ; to NEXTTERM to continue

; ****** CHKSGN: to CHecK SiGN of HL routine (and CHGSGN if Negative) ***
L29B4:
        LD      A,H
        OR      A
        RET     P               ; leave if Positive already
; ****** CHGSGN: to CHanGe SiGN of HL (also flip sign of B) routine ***
L29B7:
        LD      A,B
        XOR     $80             ; toggle Sign bit of B for flag
        LD      B,A
        JP      L2E0E           ; to COMPHL to Two's COMPlement HL then RETurn

; *** MOREROT: to continue ROTate on RIGHT Arrow MATH OPeration stub ***
L29BE:  LD      B,L
        EX      DE,HL           ; 1st EXPRession in HL
        JP      M,L2003         ; to ROTLEFT on NEGATIVE Rotate value
; *** ROTRIGHT: else ROTate RIGHT loop for amount given [new for BRB] ***
L29C3:  LD      A,H
        RLA                     ; Bit 15 into Carry
        CALL    L2E07           ; do HALVEHL to Divide by Two
        DJNZ    L29C3                   ; (-$07) loop ROTRIGHT until amount done
        JR      L29B1                   ; (-$1b) to JPtoNEXTTERM

; ****** GOTO: to CONTINUE program execution at a DIFFERENT LINE
; *** Handle "G." or GOTO_token Command routine *** [with optional load DATA] ***
L29CC:
        CALL    L3EE1           ; do Vector to EVALEXP then CHECKforCOMMA [new for BRB]
        PUSH    DE              ; Save for error routine
        CALL    L223C           ; do FNDLN to Find target line
        JP      NZ,L3B91        ; to ASK_HOW?thenSTOP if No such line
        POP     AF              ; Clear stack
        JP      L2447           ; to RUNTSL to continue The Substitute Line

; ****** LIST: to DISPLAY the contents of program from an optional BEGINNING Line Number,
; *** Handle "L." or LIST_token Command routine *** with an optional Line Number COUNT ***
L29DA:
        LD      HL,$0000        ; Preset to list from beginning
        CALL    L3A36           ; do SKIPSPC to Read next Character
        CALL    L3A30           ; do ZONATNL
        JR      Z,L29EC                 ; (+$07) to LS1 if on ';' or CR
        CP      COMMA           ; Leading 44 ($2C) ascii 'Comma' found?
        JR      Z,L29EC                 ; (+$03) skip to LS1 if only # lines specified
; Not from first, get Starting Line Number
        CALL    L3BBF           ; do Vector to EVALEXP to get First EXPRession
; *** LS1: save first expression ***
L29EC:  PUSH    HL              ; save Line Number for start
        LD      HL,$FFFF        ; load with -1 for Maximum number of lines
        TSTCC   COMMA,L29F8     ; macroMATCHorSKIP (+$03) skip to LS2
; Not all, get number of lines
        CALL    L3BBF           ; do Vector to EVALEXP to get Second EXPRession
; *** LS2: save second expression ***
L29F8:  PUSH    DE              ; store Text Pointer in IY
        POP     IY
        EX      (SP),HL         ; store Number of lines
        CALL    L223C           ; do FNDLN to FiND HL Line Number in TeXT
; *** LS3: Loop for each Line ***
L29FF:  JR      C,L2A16                 ; (+$15) to LSQUIT if No More Lines
        EX      (SP),HL         ; restore Number of lines
        LD      A,H
        OR      L
        JR      Z,L2A16                 ; (+$10) to LSQUIT if HL Counted down
        DEC     HL
        EX      (SP),HL         ; re-store Number of lines - 1
        CALL    L3B31           ; do PRTLN to PRinT Line Number
        CALL    L3AA7           ; do PRNSTRG (NULL terminated)
        CALL    L3810           ; do WHATSU to check for PAUSE or HALT
        CALL    L2248           ; do BCKHERE for Find next line
        JR      L29FF                   ; (-$17) loop to LS3

; *** LSQUIT: to exit ***
L2A16:  PUSH    IY              ; restore Text Pointer from IY
        POP     DE
        JP      L2460           ; to GETCHAR to Get Next Command

; ****** PRINT: to DISPLAY a STRING on the TV Screen (NOT a PRINTer!)
; *** Handle "P." or PRINT_token Command routine ***
L2A1C:
        LD      C,$08           ; default Number of Spaces
        TSTC    ';',L2A29       ; macroMATCHorSKIP (+$06) on semicolon else PR1
; ### conditional assembly ###
if VERSN = 0
        CALL    L32E4           ; do OUTPUTCR [NOT TV=<cr> !!] if NULL List & ';'
else
        CALL    L3965           ; do TV=<cr> if NULL List & ';'
endif ; ##### end conditional #########
        JP      L245A           ; to CONTINUE the SaMe Line

; *** PR1: Keep printing? ***
L2A29:  TSTCC   CR,L2A50        ; macroMATCHorSKIP (+$22) to PR6
; ### conditional assembly ###
if VERSN = 0
        CALL    L32E4           ; do OUTPUTCR [NOT TV=<cr> !!] if NULL List
else
        CALL    L3965           ; do TV=<cr> if NULL List
endif ; ##### end conditional #########
        JP      L243E           ; to RUNX1 to go to Next Line if possible

; *** PR2: Loop for each Item ***
L2A34:  TSTC    '#',L2A46       ; macroMATCHorSKIP (+$0D) to PR4 unless pound sign
        CALL    L3BBF           ; do Vector to EVALEXP for FORMAT Number of Spaces
        LD      A,11000000B     ; limit to just bits 0 through 5 (for 0 to 63)
        AND     L
        OR      H
        JP      NZ,L3B90        ; to StoreDEthenASK_HOW? if Out of range
        LD      C,L             ; and save it in C
        JR      L2A4B                   ; (+$05) to PR5 to look for more to print

; *** PR4: or is it a String? ***
L2A46:  CALL    L3AB5           ; do QTSTG and Handle a QuoTed STrinG (to PR5 if OK)
        JR      L2A67                   ; (+$1c) else to PR9, must be an EXPRession

; *** PR5: after Printing (or QTSTG printed), found a Comma? stub ***
L2A4B:  TSTCC   COMMA,L2A61     ; macroMATCHorSKIP (+$11) to PR8
; ****** PR6: are there any Commas?  Print a SPACE for each ***
L2A50:  TSTCC   COMMA,L2A5C     ; macroMATCHorSKIP (+$07) to PR7
        LD      A,' '           ; 32 ($20) ascii 'SPACE'
        CALL    L3BC8           ; do Vector to TV=(NT) for SPace OUTput
        JR      L2A50                   ; (-$0c) to PR6 for any more

; *** PR7: in the List ***
L2A5C:  CALL    L3BB6           ; do Vector to GetNextCommand
        JR      L2A34                   ; (-$2d) to PR2 and the List continues

; *** PR8: when the List ends ***
; ### conditional assembly ###
if VERSN = 0
L2A61:  CALL    L32E4           ; do OUTPUT a <CR>
else
L2A61:  CALL    L3965           ; do TV=<cr>
endif ; ##### end conditional #########
        JP      L2460           ; to GETCHAR to Get Next Command

; *** PR9: to PRint EXPRession ***
L2A67:  CALL    L3BBF           ; do Vector to EVALEXP
        PUSH    BC
        CALL    L3ADC           ; do PRTNUM to PRinT NUMber in HL
        POP     BC
        JR      L2A4B                   ; (-$26) to PR5 Next value

; ****** GOSUB: to CONTINUE program at a DIFFERENT LINE until RETURN is encountered
; *** Handle "GOS." or GOSUB_token Command routine *** [with optional load DATA] ***
L2A71:
        CALL    L2C1F           ; do PUSHA to Save old "GOSUB" or "FOR" params
        CALL    L3EE1           ; do Vector to EVALEXP then CHECKforCOMMA [new for BRB]
        PUSH    DE              ; store Text pointer
        CALL    L223C           ; do FNDLN to Find target line
        JP      NZ,L3B91        ; to ASK_HOW?thenSTOP if Not there
        LD      HL,(CURRNT)     ; save old CURReNT Line address
        PUSH    HL
        LD      HL,(STKGOS)     ; and old STKGOS
        PUSH    HL
        LD      HL,$0000        ; load new ones with NULL pointer
        LD      (LOPVAR),HL     ; and load it up
        ADD     HL,SP
        LD      (STKGOS),HL     ; write to FOR/NEXT and GOSUB stack 2nd word
        JP      L2447           ; to RUNTSL to RUN that Line

; ****** RETURN: to RESUME program following original GOSUB (do NOT use without one)
; *** Handle "RE." or RETURN_token Command routine ***
L2A93:
        LD      HL,(STKGOS)     ; Old Stack Pointer
        LD      A,H             ; 0 means Not exist
        OR      L
        JP      Z,L3B53         ; to StoreDEthenASK_WHAT? if RETURN without GOSUB
        LD      SP,HL           ; else restore old Stack Pointer
        POP     HL
        LD      (STKGOS),HL     ; and the old STKGOS
        POP     HL
        LD      (CURRNT),HL     ; and the old CURReNT Line address
        POP     DE              ; restore Old Text pointer
        CALL    L2C04           ; do POPA level to restore old "FOR" or "GOSUB" params
        JP      L2460           ; to GETCHAR to Get Next Command

; ****** FOR: to START a LOOP by setting a VARIABLE to a BEGINNING value
; *** Handle "F." or FOR_token Command routine *** see also STEP, TO, and NEXT ***
L2AAB:
        CALL    L2C1F           ; do PUSHA to Save old "GOSUB" or "FOR" params
        CALL    L283C           ; do SETVAL to set the control Var.
        DEC     HL              ; HL is its address
        LD      (LOPVAR),HL     ; save that
        LD      HL,L2B0C        ; point at TOTOK token table
        JP      L2402           ; to EXEC to continue at TO, else ASK_WHAT?

; ****** TO: to set a TO value in a VARIABLE for ENDING value
; *** Handle "TO" or TO_token Command Routine *** see also FOR, STEP, and NEXT ***
L2ABB:
        CALL    L3BBF           ; do Vector to EVALEXP
        LD      (LOPLMT),HL     ; save that limit
        LD      HL,L2B16        ; point at STEPTOK token table
        JP      L2402           ; to EXEC to continue at STEP, else NOSTEP

; ****** STEP: to set a STEP increment value for a VARIABLE FOR loop
; *** Handle "S." or STEP_token Command Routine *** see also FOR, TO, and NEXT ***
L2AC7:
        CALL    L3BBF           ; do Vector to EVALEXP
        JR      L2ACF                   ; (+$03) to SETSTEP

; *** NOSTEP: from Last STEPTXT Command table failed stub ***
L2ACC:  LD      HL,$0001        ; preset step of 1
; ****** SETSTEP: to Set STEP value and Check for Previous Matching Loop subroutine ***
L2ACF:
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
        JR      L2AE9                   ; (+$01) to FR6 to Check OLD ones

; *** FR5: Loop for next Level ***
L2AE8:  ADD     HL,BC           ; each level is 10 deeper
; *** FR6: Check this Level against New LOOPVAR and DEACTIVATE any that match ***
L2AE9:  LD      A,(HL)          ; Get that Old LOPVAR
        INC     HL
        OR      (HL)
        JR      Z,L2B05                 ; (+$17) to FR7 if No more in it
        LD      A,(HL)
        DEC     HL
        CP      D               ; Same as this one?
        JR      NZ,L2AE8                ; (-$0b) to FR5 to Check next if Not
        LD      A,(HL)
        XOR     E               ; the other half too?
        JR      NZ,L2AE8                ; (-$0f) to FR5 to Check next if Not
        EX      DE,HL           ; Found one, Deactivate it
        LD      H,A
        LD      L,A
        ADD     HL,SP           ; Try to move SP
        LD      B,H
        LD      C,L
        LD      HL,$000A
        ADD     HL,DE
        CALL    L3BAA           ; do Vector to MVDN to Purge 10 words
        LD      SP,HL           ;  in the Stack.  Once is enough, so ...
; *** FR7: job done ***
L2B05:  LD      HL,(LOPPT)      ; restore DE
        EX      DE,HL
        JP      L2460           ; to GETCHAR to Get Next Command

; ********* TOTOK: for TO TOKEN and JUMP Command Table
; *** Like other TOKTXT tables but shortest ***
L2B0C:
        DB      $77 + $80       ; ($77) TO_token
        DW      L2ABB           ; to TO to set End value
; shorter than
        DB      'T'
        DB      'O' + $80       ; (2 chars) "TO" or "T."
        DW      L2ABB           ; to TO to set End value

        DB      $FF             ; end of table ***

; *** Location of (Last TOTOK Command table or) No TO found ***
; L2B14:
        DW      L3B53           ; address of StoreDEthenASK_WHAT?

; ********* STEPTOK: for STEP TOKEN and JUMP Command Table
; *** Like other TOKTXT tables but shorter ***
L2B16:
        DB      $75 + $80       ; ($75) TO_token
        DW      L2AC7           ; to STEP to set Increment value
; shorter than
        DB      'S','T','E'
        DB      'P' + $80       ; (text) "STEP" or "S."
        DW      L2AC7           ; to STEP to set Increment value

        DB      $FF             ; end of table ***

; *** Location of (Last STEPTOK Command table or) No STEP found ***
; L2B20:
          DW      L2ACC           ; address of NOSTEP text

; ****** NEXT: to ADD STEP to the VARIABLE and REPEAT LOOP if it is still less than the TO value
; *** Handle "N." or NEXT_token Command routine *** see also FOR, STEP, and TO ***
L2B22:
        CALL    L285A           ; do CHKSTRNG to test for Variable
        JP      C,L3B53         ; to StoreDEthenASK_WHAT? if No Variable given
        LD      (VARNXT),HL     ; Yes, save its address
; *** NX1: to PURGE all Levels that do NOT match Variable ***
L2B2B:  PUSH    DE              ; store Text pointer
        EX      DE,HL
        LD      HL,(LOPVAR)     ; get Variable in 'FOR'
        LD      A,H             ; 0 says never had one
        OR      L
        JP      Z,L3B54         ; to ASK_WHAT?thenSTOP if NEXT without FOR
        CALL    L3A2A           ; do COMP HL and DE to check them
        JR      Z,L2B43                 ; (+$09) to NX2 if OK they agree
        POP     DE              ; No agree, let's see
        CALL    L2C04           ; do POPA level to purge current loop
        LD      HL,(VARNXT)     ; and pop one level
        JR      L2B2B                   ; (-$18) to NX1 to Try again

; *** NX2: Come here when agreed ***
L2B43:  EX      DE,HL           ; DE = Variable address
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
        JP      M,L2B59         ; skip to NX3 if NEGATIVE (Cannot Overflow)
        XOR     H               ; May OVERFLOW
        JP      M,L2B7E         ; to NX5 if NEGATIVE and it DID
; *** NX3: with STEP added to LOOPVAR ***
L2B59:  EX      DE,HL
        LD      HL,(LOPVAR)     ; Put it back
        LD      A,E             ; Store DE word by HL
        LD      (HL),A
        INC     HL
        LD      A,D
        LD      (HL),A
        LD      HL,(LOPLMT)     ; HL = Limit
        POP     AF              ; Old HL
        OR      A               ; Examine Sign bit
        JP      P,L2B6B         ; to NX4 if POSITIVE Step > 0
        EX      DE,HL           ; Step < 0
; *** NX4: Compare with TO Limit ***
L2B6B:  CALL    L3A24           ; do CKHLDE to ChecK HL and DE
        POP     DE              ; restore Text pointer
        JR      C,L2B80                 ; (+$0f) to NX6 if Outside the Limit
        LD      HL,(LOPLN)      ; Within limit
        LD      (CURRNT),HL     ; Go back to the saved 'CURReNT'
        LD      HL,(LOPPT)      ; and the saved Text Pointer
        EX      DE,HL
        JP      L2460           ; to GETCHAR to Get Next Command

; *** NX5: Overflow, purge garbage in the Stack ***
L2B7E:  POP     HL
        POP     DE
; *** NX6: to Purge this loop ***
L2B80:  CALL    L2C04           ; do POPA level to restore old "FOR" or "GOSUB" params
        JP      L2460           ; to GETCHAR to Get Next Command

; ****** .PERIOD: for .REMarks and/or .COMments
; *** Handle '.' (no token) Command routine ***
L2B86:
        LD      HL,$0000        ; load with NULL pointer
        JR      L2B8E                   ; (+$03) to IF+3

; ****** IF: to CONTINUE execution of a COMMAND LINE only IF the EXPRESSION is TRUE
; *** Handle "I." or IF_token Command routine *** do NEXT LINE if inside a program ***
L2B8B:
        CALL    L3BBF           ; do Vector to EVALEXP
; *** IF+3:
L2B8E:  LD      A,H
        OR      L
        JP      NZ,L245A        ; to CONTINUE the SaMe Line if H or L is True
        CALL    L225B           ; else HL is False so do FNDSKP (LooK for CR)
        JP      NC,L2447        ; to RUNTSL if The Subsequent Line found
        JP      L21C3           ; to RSTART if no Next Line found

; ****** INPERR: on INPut ERRor (reprint the Prompt and Re-do the Input) routine
; Returns here after DISPlay error MeSsaGe finds a Negative Line Number flag ***
L2B9C:
        LD      HL,(STKINP)     ; restore old Stack Pointer
        LD      SP,HL
        POP     HL              ; and old 'CURReNT'
        LD      (CURRNT),HL
        POP     DE              ; and old Text pointer
        POP     DE              ; Redo Input
; ****** INPUT: to PRINT a '?' or optional PROMPT string and WAIT for NUMBERIC ENTRY
; *** Handle "IN." or INPUT_token Command routine ***
L2BA6:
        PUSH    DE              ; store in case of Error
        CALL    L3AB5           ; do QTSTG and Handle a QuoTed STrinG (to IP1 if OK)
        JR      L2BD1                   ; (+$25) to IP5 if Not

; *** IP1: on QTSTG printed ONLY! Yes, but followed by a M6IVariable? ***
        CALL    L285A           ; do CHKSTRNG to test for Variable
        JR      C,L2BC6                 ; (+$15) to IP3 if Not VRBL storage
; *** IP2: to Input Variable ***
L2BB1:  CALL    L2BE1           ; do IP7 to GET a LiNe get into BUFFER
        LD      DE,BUFFER       ; point at 160 character line BUFFER
        CALL    L3BBF           ; do Vector to EVALEXP input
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
L2BC6:  POP     AF              ; Purge junk in Stack
        TSTCC   COMMA,L2BCE     ; macroMATCHorSKIP (+$02) to IP4 to exit
        JR      L2BA6                   ; (-$28) back to Handle INPUT Command

; *** IP4: JPtoGetNextCommand to exit ***
L2BCE:  JP      L2460           ; to GETCHAR to Get Next Command

; *** IP5: if Not a "Prompt", is it really a Variable? ***
L2BD1:  PUSH    DE              ; store for Start of 'PRTCHS'
        CALL    L285A           ; do CHKSTRNG to test for Variable
        JR      NC,L2BDA                ; (+$03) to IP6 if a MEMORY location given
        JP      L3B53           ; else to StoreDEthenASK_WHAT?

; *** IP6: Yes, a Variable found, use its Name as Prompt ***
L2BDA:  LD      B,E             ; save position for End of 'PRTCHS'
        POP     DE
        CALL    L3AD2           ; do PRTCHS to PRinT CHaracterS as PROMPT
        JR      L2BB1                   ; (-$30) to IP2 Yes, Input Variable

; *** IP7: to Set up for NEXT LINE to GET a LiNe get into BUFFER ***
L2BE1:  POP     BC              ; restore Return Address
        PUSH    DE              ; store Text pointer in case of Error
        EX      DE,HL
        LD      HL,(CURRNT)     ; also store 'CURReNT'
        PUSH    HL
        LD      HL,L2BA6        ; point at Handle INPUT Command routine
        LD      (CURRNT),HL     ; a Negative ?? Line number used as a flag
        LD      HL,$0000        ; Save SP too
        ADD     HL,SP
        LD      (STKINP),HL
        PUSH    DE              ; store old HL
        PUSH    BC              ; re-store Return Address
        LD      A,' '           ; 32 ($20) ascii 'SPACE' after VaRiaBLe
        JP      L2288           ; to NEXTLINE to continue INPUT

; ****** NOTCMD: finalize here after searching TOKTXT table(s) and NOT finding a CoMmanD ***
L2BFC:
        LD      A,(DE)
        CP      CR              ; Is it 13 ($0D) for end-of-line marker?
        JR      Z,L2BCE                 ; (-$33) Yes, to IP4 to JPtoGetNextCommand
        JP      L3B53           ; No, to StoreDEthenASK_WHAT?

; ****** POPA: Un-Stacks the "FOR" or "GOSUB" variable save area from the Stack ***
L2C04:
        POP     BC              ; unstore Return Address
        POP     HL              ; unstore LOoP VARiable
        LD      (LOPVAR),HL     ; but LOPVAR = $0000 means No more
        LD      A,H
        OR      L
        JR      Z,L2C1D                 ; (+$10) to PPRET if ZERO go return
        POP     HL              ; Found LOPVAR, restore others
        LD      (LOPINC),HL
        POP     HL
        LD      (LOPLMT),HL
        POP     HL
        LD      (LOPLN),HL
        POP     HL
        LD      (LOPPT),HL
; *** PPRET: to exit ***
L2C1D:  PUSH    BC              ; re-store Return Address
        RET

; ****** PUSHA: Stacks the "FOR" or "GOSUB" variable save area into the Stack ***
L2C1F:
        LD      HL,STKLMT       ; point to $6DEC STacK LiMiT (bottom end of Z80 stack)
        POP     BC              ; unstore Return Address
        AND     A               ; clear CARRY flag to find difference
        SBC     HL,SP           ; is Stack near the top?
        JP      NC,L3B89        ; to StoreDEthenSAY_SORRY if Yep, no room on the Stack
; else save Loop Variables
        LD      HL,(LOPVAR)     ; but if LOPVAR is $0000 that will be all
        LD      A,H
        OR      L
        JR      Z,L2C43                 ; (+$13) exit to PURET if LOPVAR is NULL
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
L2C43:  PUSH    HL              ; store LOoP VARiable
        PUSH    BC              ; re-store Return Address
        RET

; ****** =PX(): to Return Color of selected PiXel on Screen
; *** Handle "PX" (no token) Function routine ***
L2C46:
        TSTC    '(',L2C8F       ; macroMATCHorSKIP (+$44) on open paren else JP_ASK_WHAT6
        PUSH    BC
        CALL    L3BBF           ; do Vector to EVALEXP
        PUSH    HL              ; store Y value
        TSTCC   COMMA,L2C8F     ; macroMATCHorSKIP (+$3A) to JP_ASK_WHAT6
        CALL    L3BBF           ; do Vector to EVALEXP
        TSTC    ')',L2C8F       ; macroMATCHorSKIP (+$32) on close paren else JP_ASK_WHAT6
        POP     BC
        PUSH    DE              ; store text pointer
        LD      D,L             ; D = Y
        LD      E,C             ; E = X
        CALL    L2C6A           ; do GETPIX to GET PIXel color
        LD      L,A
        LD      H,$00           ; sign extend value
        POP     DE
        POP     BC
        RET

; *** GETPIX: read Color value at RELative Screen location (A = 0 to 3, or 4 for error) ***
L2C6A:  CALL    L3211           ; do R2ACLP for Relative to ABSolute convert with CLiPping
        LD      B,A
        LD      A,$04
        RET     C               ; conditional return a 4 if OUTSIDE window
        INC     B
        LD      A,(HL)          ; get Byte from Screen
L2C73:  RLCA
        RLCA
        DJNZ    L2C73                   ; (-$04) loop until Pixel in position
        AND     00000011B       ; mask with $03 for desired Pixel only
        RET

; ****** GETARGS: to GET all ARGumentS (Everybody JUMPs here)
; *** with A = Number of EXPRessions to get and PUSH onto the Stack ***
L2C7A:
        PUSH    HL              ; store RETurn address (once for each A)
        PUSH    AF
        CALL    L3BBF           ; do Vector to EVALEXP
        POP     AF
        PUSH    AF
        DEC     A
        JR      Z,L2C89                 ; (+$05) No Comma if last ARGument
        TSTCC   COMMA,L2C8F     ; macroMATCHorSKIP (+$06) to JP_ASK_WHAT6
L2C89:  POP     AF
        EX      (SP),HL         ; put ARGument onto Stack (HL is RETurn)
        DEC     A
        JR      NZ,L2C7A                ; (-$14) go thru loop A times
        JP      (HL)            ; RETurn to passed xxxBACK Label

; *** JP_ASK_WHAT6: ***
L2C8F:  JP      L3B53           ; to StoreDEthenASK_WHAT?

; ****** POINT: to DRAW a 1 x 1 BOX at the Screen Offsets in COLOR Option
; *** Handle "PO." or POINT_token Command routine *** DRAWPX also used by LIN.e and CI.rcle ***
L2C92:
        LD      A,$03
        LD      HL,L2C9A        ; point to PNTBACK for fake RETurn
        JP      L2C7A           ; to GETARGS from next 3 EXPRessions

; *** PNTBACK: with X location, Y location, and color Mode on the STACK ***
L2C9A:
        POP     HL              ; unstore arg3 for color Mode
        LD      A,L
        POP     HL              ; unstore arg2 for Y location
        POP     BC              ; unstore arg1 for X location
        PUSH    DE              ; store text pointer
        LD      D,L             ; D = Y
        LD      E,C             ; E = X
        CALL    L2CA8           ; do DRAWPX to put pixel on screen
        POP     DE              ; restore text pointer
        JP      L2460           ; to GETCHAR to Get Next Command

; ****** DRAWPX: to DRAW a PiXel onscreen at XY in DE, by Color MODE in A routine ***
L2CA8:
        BIT     2,A             ; is color Mode is greater than 0 through 3
        JR      NZ,L2CCB                ; (+$1f) to PLOP if 4 through 7
        RLCA                    ; else shift Color up
        RLCA
        AND     11111100B       ; mask with $FC for ON color and ignored bits
        OUT     (XPAND),A       ; write to outport 25 ($19) for eXPAND register
        BIT     5,A             ; was bit 3 ?? undefined ??
        JR      NZ,L2CBE                ; (+$08) skip if ZERO flag cleared
        CALL    L3211           ; do R2ACLP for Relative to ABSolute convert with CLiPping
        RET     C               ; conditional return if outside window
        OR      00101000B       ; mix in $28 to set bits 3 and 5 for XOR and EXPAND
        JR      L2CC4                   ; (+$06) to continue

L2CBE:  CALL    L3211           ; do R2ACLP for Relative to ABSolute convert with CLiPping
        RET     C               ; conditional return if outside window
        OR      00011000B       ; mix in $18 to set bits 3 and 4 for OR and EXPAND
L2CC4:  OUT     (MAGIC),A       ; write to outport 12 ($0C) for MAGIC register
        RES     6,H             ; mask ABSolute address with 10111111 11111111 word
        LD      (HL),$80        ; set 1 pixel to eXPAND (may also be SHIFTed 0 to 3)
        RET

L2CCB:  BIT     3,A             ; for ?? undefined ??
        JR      NZ,L2CF8                ; (+$29) to ?? if ZERO flag cleared
        PUSH    BC              ; why ??
L2CD0:  OUT     (XPAND),A       ; write to outport 25 ($19) for eXPAND register
        LD      A,00001000B     ; set $08 for eXPAND only, and
        OUT     (MAGIC),A       ; write to outport 12 ($0C) for MAGIC register
        LD      (WASTE),A       ; MAGIC write to $0FFF and read back the result
        LD      A,(NORMEM + WASTE)
        LD      B,A             ; save first FLUSH result
        CALL    L3211           ; do R2ACLP for Relative to ABSolute convert with CLiPping
        JR      C,L2CF6                 ; (+$14) exit if outside window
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
L2CF6:  POP     BC              ; exit (why was BC saved ??)
        RET

L2CF8:  PUSH    BC              ; why ??
        AND     00000011B       ; mask with $03 for Color only
        LD      C,A             ; save new color
        CALL    L2C6A           ; do GETPIX to GET old PIXel color
        CP      C               ; is NEW pixel less than OLD pixel
        JR      NC,L2CF6                ; (-$0c) exit if less or equal
        LD      A,C             ; else NEW pixel color is greater than OLD
        JR      L2CD0                   ; (-$35) to continue with PLOP of pixel

; ****** CIRCLE: to DRAW a ROUND-ish OVAL at the Screen OFFSETs of RADIUS size in COLOR Option
; *** Handle "CI." or CIRCLE_token Command routine ***
L2D05:
        LD      A,$04
        LD      HL,L2D0D        ; point at CRCLBACK for fake RETurn
        JP      L2C7A           ; to GETARGS from next 4 EXPRessions

; *** CRCLBACK: with X, Y locations, RADIUS, and color Mode on the STACK ***
L2D0D:
        PUSH    IY              ; (SP offsets 0 and 1 used)
        LD      IY,$0000        ; load with NULL pointer
        ADD     IY,SP           ; reads Stack Pointer into IY
        PUSH    DE              ; (does not affect IY, still points at ARGs)
        LD      HL,$0001
        LD      ($6C96),HL      ; write to 2nd BYTE of CIRCLE command variables ??
        DEC     HL
        LD      E,(IY+$04)      ; indexed read Radius lo (from 5th byte of Stack) into E
        LD      D,(IY+$05)      ; indexed read Radius hi (from 6th byte of Stack) into D
        PUSH    DE              ; store Radius
        DEC     DE
        CALL    L2DDD           ; do CIRCLEE with Radius - 1
        EX      DE,HL
        CALL    L2E0E           ; do COMPHL to Two's COMPlement HL (really to DE)
        EX      DE,HL
        CALL    L2DDD           ; do CIRCLEE with Radius - 1
        POP     HL              ; restore Radius
        ADD     HL,HL
        DEC     HL              ; (Radius times 2) - 1
        LD      ($6C98),HL      ; write to 4th BYTE of CIRCLE command variables ??
        DEC     HL              ; (Radius times 2) - 2
        LD      ($6C9A),HL      ; write to 6th BYTE of CIRCLE command variables ??
; *** CIRCLEA:
L2D3A:  LD      HL,($6C9A)      ; read 6th BYTE of CIRCLE command variables ??
        ADD     HL,HL           ; Double ((Radius times 2) - 2)
        BIT     7,H
        JR      NZ,L2D5E                ; (+$1c) to CIRCLEB if ZERO flag cleared
        LD      DE,($6C98)      ; read 4th BYTE of CIRCLE command variables ??
        AND     A
        SBC     HL,DE
        BIT     7,H
        JR      NZ,L2D76                ; (+$29) to CIRCLEC if ZERO flag cleared
        LD      HL,($6C96)      ; read 2nd BYTE of CIRCLE command variables ??
        INC     HL
        INC     HL
        LD      ($6C96),HL      ; write to 2nd BYTE of CIRCLE command variables ??
        EX      DE,HL
        LD      HL,($6C9A)      ; read 6th BYTE of CIRCLE command variables ??
        AND     A
        SBC     HL,DE
        JR      L2D8F                   ; (+$31) to CIRCLEX

; *** CIRCLEB:
L2D5E:  LD      DE,($6C96)      ; read 2th BYTE of CIRCLE command variables ??
        ADD     HL,DE
        BIT     7,H
        JR      Z,L2D76                 ; (+$0f) to CIRCLEC if ZERO flag is set ??
        LD      HL,($6C98)      ; read 4th BYTE of CIRCLE command variables ??
        DEC     HL
        DEC     HL
        LD      ($6C98),HL      ; write to 4th BYTE of CIRCLE command variables ??
        EX      DE,HL
        LD      HL,($6C9A)      ; read 6th BYTE of CIRCLE command variables ??
        ADD     HL,DE
        JR      L2D8F                   ; (+$19) to CIRCLEX

; *** CIRCLEC:
L2D76:  LD      HL,($6C96)      ; read 2nd BYTE of CIRCLE command variables ??
        INC     HL
        INC     HL
        LD      ($6C96),HL      ; write to 2nd BYTE of CIRCLE command variables ??
        EX      DE,HL
        LD      HL,($6C98)      ; read 4th BYTE of CIRCLE command variables ??
        DEC     HL
        DEC     HL
        LD      ($6C98),HL      ; write to 4th BYTE of CIRCLE command variables ??
        LD      BC,($6C9A)      ; read 6th BYTE of CIRCLE command variables ??
        ADD     HL,BC
        AND     A
        SBC     HL,DE
; *** CIRCLEX: to EXit ***
L2D8F:  LD      ($6C9A),HL      ; write to 6th BYTE of CIRCLE command variables ??
        LD      HL,($6C98)      ; read 4th BYTE of CIRCLE command variables ??
        DEC     HL
        DEC     HL
        BIT     7,H
        JR      Z,L2DB7                 ; (+$1c) to CIRCLED if ZERO flag is set ??
        LD      DE,$0000        ; load with NULL pointer
        LD      L,(IY+$04)      ; indexed read Radius lo (from 5th byte of Stack) into L
        LD      H,(IY+$05)      ; indexed read Radius hi (from 6th byte of Stack) into H
        CALL    L2DDD           ; do CIRCLEE
        CALL    L2E0E           ; do COMPHL to Two's COMPlement HL
        CALL    L2DDD           ; do CIRCLEE
        POP     DE              ; restore environment
        POP     IY
        POP     HL              ; unstore 4 ARGuments
        POP     HL
        POP     HL
        POP     HL
        JP      L2460           ; to GETCHAR to Get Next Command

; *** CIRCLED:
L2DB7:  LD      HL,($6C98)      ; read 4th BYTE of CIRCLE command variables ??
        CALL    L2E06           ; do CIRCLEF to HALVE HL for ?? / 2
        PUSH    HL
        EX      DE,HL
        LD      HL,($6C96)      ; read 2nd BYTE of CIRCLE command variables ??
        CALL    L2E06           ; do CIRCLEF to HALVE HL for ?? / 2
        CALL    L2DDD           ; do CIRCLEE
        EX      DE,HL
        CALL    L2E0E           ; do COMPHL to Two's COMPlement HL
        EX      DE,HL
        CALL    L2DDD           ; do CIRCLEE
        CALL    L2E0E           ; do COMPHL to Two's COMPlement HL
        CALL    L2DDD           ; do CIRCLEE
        POP     DE
        CALL    L2DDD           ; do CIRCLEE
        JP      L2D3A           ; to CIRCLEA to continue

; *** CIRCLEE:
L2DDD:  PUSH    HL
        PUSH    DE
        LD      C,(IY+$08)      ; indexed read X loc lo (from 9th byte of Stack) into C
        LD      B,(IY+$09)      ; indexed read X loc hi (from 10th byte of Stack) into B
        ADD     HL,BC
        LD      A,L
        RLCA
        LD      A,H
        ADC     A,$00
        JR      NZ,L2E03                ; (+$16) to CIRCLER if ZERO flag cleared
        EX      DE,HL
        LD      C,(IY+$06)      ; indexed read Y loc lo (from 7th byte of Stack) into C
        LD      B,(IY+$07)      ; indexed read Y loc hi (from 8th byte of Stack) into B
        ADD     HL,BC
        LD      A,L
        RLCA
        LD      A,H
        ADC     A,$00
        JR      NZ,L2E03                ; (+$07) to CIRCLER if ZERO flag cleared
        LD      D,L
        LD      A,(IY+$02)      ; indexed read Color Mode lo (from 3rd byte of Stack)
        CALL    L2CA8           ; do DRAWPX to put pixel on screen
; *** CIRCLER: to Return ***
L2E03:  POP     DE
        POP     HL
        RET

; *** CIRCLEF: to HALVE HL (always Positive) subroutine ***
L2E06:  AND     A               ; clear CARRY flag
; ****** HALVEHL: and Set bit 15 to Carry flag subroutine ***
L2E07:
        LD      A,H
        RRA
        LD      H,A             ; divide H by 2 with Carry out
        LD      A,L
        RRA
        LD      L,A             ; divide L by 2 with Carry in
        RET

; ****** COMPHL: to find the Two's COMPlement of HL subroutine***
L2E0E:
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
L2E16:
        CALL    L2E1C           ; do SCROLLA (for real RETurn)
        JP      L2460           ; to GETCHAR to Get Next Command

; *** SCROLLA: (set up for a RETurn instead of Exit to Get Next Command) ***
L2E1C:  LD      A,$05
        LD      HL,L2E24        ; point at SCRLBACK for fake RETurn
        JP      L2C7A           ; to GETARGS from next 5 EXPRessions

; *** SCRLBACK: with X, Y locations, Width, Height, and Distance on the STACK ***
L2E24:
        PUSH    IY              ; (SP offsets 0 and 1 used)
        LD      IY,$0000        ; load with NULL pointer
        ADD     IY,SP           ; reads Stack Pointer into IY
        PUSH    DE              ; (does not affect IY, still points at ARGs)
        CALL    L3074           ; do INSIDE for window tests
        JR      C,L2E80                 ; (+$4e) to SCROLLR if Not Inside
        LD      A,(IY+$06)      ; indexed read Width lo (from 7th byte of Stack)
        ADD     A,$03           ; round up (Width + 3) / 4
        RRCA
        RRCA
        AND     00111111B       ; mask $3F to clean up stray bits
        LD      C,A             ; and save as BYTE Count
        LD      A,(IY+$02)      ; indexed read Distance lo (from 3rd byte of Stack)
        AND     A               ; set flags for Direction test
        JR      Z,L2E80                 ; (+$3e) to SCROLLR to Return if Distance is 0
        LD      DE,$FFD8        ; default -BYTESPL for Scroll UP 1 scanline
        LD      B,(IY+$04)      ; indexed read Height lo (from 5th byte of Stack) into B
        LD      A,(IY+$08)      ; indexed read Y location lo (from 9th byte of Stack)
        JP      M,L2E53         ; test to skip to SCROLLB if NEGATIVE Direction
        LD      DE,$0028        ; else POSITIVE BYTESPL for Scroll DOWN 1 scanline
        ADD     A,B
        DEC     A               ; and Y location up one line from BOTTOM of area
; *** SCROLLB:
L2E53:  DEC     B               ; Height - 1
        JR      Z,L2E80                 ; (+$2a) to SCROLLR to Return if Height is 0
        PUSH    DE
        LD      D,A
        LD      E,(IY+$0A)      ; indexed read X loc lo (from 11th byte of Stack) into E
        CALL    L3236           ; do REL2ABS to get ABSolute Address from X and Y OFFsets
        POP     DE
        LD      A,(IY+$02)      ; indexed read Distance lo (from 3rd byte of Stack) again
        CALL    L320C           ; do SABS to Set ABSoulute
; *** AGAIN: repeat 1-scanline Scrolls for Distance in A ***
L2E65:  PUSH    BC
        PUSH    HL
L2E67:  PUSH    BC
        PUSH    DE
        LD      B,$00
        EX      DE,HL
        ADD     HL,DE           ; +/- BYTESPL up or down a scanline
        PUSH    HL
        LDIR                    ; Scroll it !! copy for C BYTES wide
        POP     HL
        POP     DE
        POP     BC
        DJNZ    L2E67                   ; (-$0e) loop each scanline for Height - 1
; *** BLANK: to Blank final line (at Top or Bottom of area) ***
L2E75:  LD      (HL),$00        ; erase first (Left corner) byte
        INC     HL
        DEC     C
        JR      NZ,L2E75                ; (-$06) loop BLANK for C BYTES wide
        POP     HL
        POP     BC
        DEC     A
        JR      NZ,L2E65                ; (-$1b) loop AGAIN for Distance to Scroll
; *** SCROLLR: to Return ***
L2E80:  JP      L303E           ; to BOXRET to RETurn

; *** APPLY: Handle OR (or JumP for X-OR or AND) stubs [Arrow OPs new for BRB] ***
L2E83:  DJNZ    L2E86                   ; (+$01) to JPtoAPPLY2 if Not OR
        OR      D
; *** JPtoAPPLY2: JumP to Handle X-OR or AND stubs ***
L2E86:  JP      L2FAB           ; to APPLY2 to continue

; ****** SNAP: to take a SNAPSHOT of an AREA of the Screen and STORE it in a MEMORY block
; *** Handle "S." or SNAP_token Command routine *** needs (WIDTH/4 rounded up) x HEIGHT + 4 bytes ***
L2E89:
        LD      A,$04           ; (Storage address handled separate)
        LD      HL,L2E91        ; point at SNAPBACK for fake RETurn
        JP      L2C7A           ; to GETARGS from next 4 EXPRessions

; *** SNAPBACK: with X, Y Screen locations, Width, and Height on the STACK ***
L2E91:  TSTCC   COMMA,L2F05     ; macroMATCHorSKIP (+$6F) to JP_ASK_WHAT7
        CALL    L2853           ; do ADDRESSorASK_WHAT?
        PUSH    HL              ; (SP offsets 2 and 3 used) store Memory Location
        PUSH    IY              ; (SP offsets 0 and 1 used)
        LD      IY,$0000        ; load with NULL pointer
        ADD     IY,SP           ; reads Stack Pointer into IY
        PUSH    DE              ; (does not affect IY, still points at ARGs)
        CALL    L3074           ; do INSIDE for window tests
        JR      C,L2F24                 ; (+$7c) to SNAPEX if Not Inside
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
        CALL    L3236           ; do REL2ABS to get ABSolute Address from X and Y OFFsets
        PUSH    HL
        POP     IY              ; get Starting Screen address into Index Y
        LD      C,A             ; save Offset value
        POP     DE              ; restore Height and Bytes
        JR      Z,L2F08                 ; (+$2a) to GETSNAP if Offset is ZERO
; *** OUTER: get Height count of scanlines from Screen to Memory ***
L2EDE:  PUSH    DE
        PUSH    IY
        LD      H,(IY+$00)      ; indexed read First (Left side) BYTE of Screen data into H
; *** MIDDLE: get one scanline worth of Screen Data into Memory ***
L2EE4:  INC     IY
        LD      D,(IY+$00)      ; indexed read Next BYTE of Screen data into D
        LD      L,D             ; to shift into H while old data shifts out
        LD      B,C             ; Offset 1 to 3 for number of pixel shifts
; *** INNER: shift Data over by Offset (this goes slow) ***
L2EEB:  ADD     HL,HL           ; Keep quadrupling HL until B = 0
        ADD     HL,HL
        DJNZ    L2EEB                   ; (-$04) loop INNER to shift L up into H
        LD      (IX+$00),H      ; indexed write Shifted BYTE of Memory from H
        LD      H,D             ; old Next BYTE becomes Current Screen BYTE
        INC     IX              ; Next Memory location to store into
        DEC     E
        JR      NZ,L2EE4                ; (-$14) loop MIDDLE for BYTES wide
        POP     IY
        LD      DE,$0028        ; add BYTESPL for next scanline
        ADD     IY,DE
        POP     DE
        DEC     D
        JR      NZ,L2EDE                ; (-$25) loop OUTER for Height scanlines
        JR      L2F22                   ; (+$1d) to GETEX to exit

; *** JP_ASK_WHAT7: ***
L2F05:  JP      L3B53           ; to StoreDEthenASK_WHAT?

; *** GETSNAP: to GET the SNAP data into Memory location (if Byte ALIGNED to Screen only)
; with D = Height, E = Width in BYTES, IX = Memory, and IY = ABSolute Screen location ***
L2F08:  LD      BC,$0028        ; hold BYTESPL for next scanline
; *** GETOUTR: outer loop ***
L2F0B:  LD      A,E             ; for SNAP Width in Bytes
        PUSH    IY
; *** GETINNR: inner loop ***
L2F0E:  LD      L,(IY+$00)      ; indexed read a BYTE of Screen data into L
        LD      (IX+$00),L      ; indexed write BYTE to Storage address from L
        INC     IX              ; Next Memory location to store into
        INC     IY              ; Next Screen location to read from
        DEC     A
        JR      NZ,L2F0E                ; (-$0d) loop GETINNR for next Byte
        POP     IY
        ADD     IY,BC           ; add BYTESPL for next scanline
        DEC     D
        JR      NZ,L2F0B                ; (-$17) loop GETOUTR for next Scanline
; *** GETEX: to EXit ***
L2F22:  POP     IX              ; restore environment
; *** SNAPEX: to EXit ***
L2F24:  POP     DE              ; restore environment
        POP     IY
        POP     HL              ; unstore 5 ARGuments
        POP     HL
        POP     HL
        POP     HL
        POP     HL
        JP      L2460           ; to GETCHAR to Get Next Command

; ****** SHOW: to DISPLAY a previously SNAPped image at Screen OFFSETs from a MEMORY block
; *** Handle "SH." or SHOW_token Command routine *** WIDTH and HEIGHT are stored in the BLOCK ***
L2F2F:
        LD      A,$03           ; (Memory address handled separate)
        LD      HL,L2F37        ; point at SHOWBACK for fake RETurn
        JP      L2C7A           ; to GETARGS from next 3 EXPRessions

; *** SHOWBACK: with X, Y Screen locations, and Show Mode on the STACK ***
L2F37:  TSTCC   COMMA,L2F41     ; macroMATCHorSKIP (+$05) to JP_ASK_WHAT8
        CALL    L2853           ; do ADDRESSorASK_WHAT?
        JR      L2F44                   ; (+$03) to SHOWSNAP (if valid, else garbage)

; *** JP_ASK_WHAT8: ***
L2F41:  JP      L3B53           ; to StoreDEthenASK_WHAT?

; *** SHOWSNAP: to SHOW the SNAP but ONLY if it fits ENTIRELY inside the current GRaphics Window
; with HL = SNAP address, (SP offsets will be 8 and 9) = Y, (SP offsets will be 10 and 11) = X ***
L2F44:  POP     BC              ; unstore Show Mode setting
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
        CALL    L3074           ; do INSIDE for window tests
        POP     HL              ; restore one pointer to SNAP Height lo
        JR      C,L2FA6                 ; (+$45) to SHOWEX if Not Inside
        LD      A,(IY+$04)      ; indexed read Height lo (from 5th byte of Stack)
        CP      (HL)            ; has INSIDE changed Height to fit Window ?
        JR      NZ,L2FA6                ; (+$3f) to SHOWEX if too Tall to Show all
        LD      B,A             ; save Height lo
        DEC     HL              ; point at SNAP Width lo
        DEC     HL
        LD      A,(IY+$06)      ; indexed read Width lo (from 7th byte of Stack)
        CP      (HL)            ; has INSIDE changed Width to fit Window ?
        JR      NZ,L2FA6                ; (+$36) to SHOWEX if too Wide to Show all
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
        CALL    L3236           ; do REL2ABS to get ABSolute Address from X and Y OFFsets
        LD      D,A             ; save Offset value
        POP     AF              ; restore Show Mode
        RLCA                    ; times 16 to shift up to hi nibble
        RLCA
        RLCA
        RLCA
; ### conditional assembly ###
if VERSN = 0 ; ### in BRB1.0 ###
        AND     00110000B       ; mask with $30 for XOR/OR bits only [NO FLOP !!]
else ; ### in BRB1.1 ###
        AND     01110000B       ; mask with $70 for FLOP/XOR/OR bits only
endif ; ##### end conditional #########
        OR      D               ; mix in SHIFT Offset value
        OUT     (MAGIC),A       ; write to outport 12 ($0C) for MAGIC register
        RES     6,H             ; mask ABSolute address with 10111111 11111111 word
        POP     DE              ; restore other pointer to SNAP Height lo
        INC     DE              ; point at First Data byte
        INC     DE
        EX      DE,HL           ; now HL = Data byte, DE = Screen Address
; *** SHOWLP: put Height count of scanlines from Memory to Screen ***
L2F94:  XOR     A               ; clear Accum first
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
        DJNZ    L2F94                   ; (-$10) to SHOWLP for next Scanline
        JR      L2FA8                   ; (+$02) skip to JPtoSNAPEX

; *** SHOWEX: to EXit ***
L2FA6:  POP     AF              ; restore environment
        POP     AF
; *** JPtoSNAPEX: to EXit ***
L2FA8:  JP      L2F24           ; to JumP to SNAPEX to exit [folded for BRB]

; *** APPLY2: Handle XOR or AND stubs for Arrow MATH OPs [new for BRB] ***
L2FAB:  DJNZ    L2FAE                   ; (+$01) to APPLY3 if Not X-OR
        XOR     D
; *** APPLY3: Handle AND stub ***
L2FAE:  DJNZ    L2FB1                   ; (+$01) to APPLYRET if Not AND
        AND     D
; *** APPLYRET: APPLY done so RETurn stub ***
L2FB1:  RET

        NOP                     ; stray byte

; ****** BOX: to DRAW a filled RECTANGLE at Screen OFFSETs of WIDTH and HEIGHT in COLOR Option
; *** Handle "BO." or BOX_token Command routine *** Clipping is done if BOX exceeds the Screen ***
L2FB3:
        CALL    L2FB9           ; do BOXA (for real RETurn)
        JP      L2460           ; to GETCHAR to Get Next Command

; *** BOXA: (set up for a RETurn instead of EXit to Get Next Command)
L2FB9:  LD      A,$05
        LD      HL,L2FC1        ; point at BOXBACK for fake RETurn
        JP      L2C7A           ; to GETARGS from next 5 EXPRessions

; *** BOXBACK: with X, Y Screen locations, Width, Height, and color Mode on the STACK
; also entry point for SHOCUR to SHOw CURsor ***
L2FC1:
        PUSH    IY              ; (SP offsets 0 and 1 used)
        LD      IY,$0000        ; load with NULL pointer
        ADD     IY,SP           ; reads Stack Pointer into IY
        PUSH    DE              ; (does not affect IY, still points at ARGs)
        CALL    L3074           ; do INSIDE for window tests
        JR      C,L303E                 ; (+$6f) to BOXRET if Not Inside
        LD      C,(IY+$02)      ; indexed read Color Mode lo (from 3rd byte of Stack) into C
        LD      A,C
        AND     A               ; draw Nothing if Color Mode = 0
        JR      Z,L303E                 ; (+$68) to BOXRET if ZERO flag is set
        AND     00000100B       ; mask with $04 for 0 = XOR, 4 = PLOP
        LD      (GRFCTL),A      ; write to GRaFics ConTroL for LINE command
        LD      A,C             ; get Color Mode lo byte again
        AND     00000011B       ; mask with $03 for Color only
        LD      C,A
        LD      B,$00           ; sign extend
        LD      HL,L318D        ; point at TBLOF55X for Color bytes
        ADD     HL,BC
        LD      A,(HL)          ; lookup either $00, $55, $AA, or $FF
        LD      (PIXVAL),A      ; write Color BYTE to PIXel VALue
        LD      E,(IY+$06)      ; indexed read Width lo (from 7th byte of Stack) into E
; *** BOXB: loop to draw Stripes ***
L2FEC:  LD      A,E             ; read remaining Width
        AND     A
        JR      Z,L303E                 ; (+$4e) to BOXRET if ZERO Width
        LD      A,(IY+$0A)      ; indexed read X location lo (from 11th byte of Stack)
        AND     00000011B       ; mask with $03 for Offset only
        CP      $01             ; (ie. -79 and 77 both Byte Aligned)
        JR      NZ,L3007                ; (+$0e) to BOXC if NOT Offset 1
        LD      A,E             ; read remaining Width again
        CP      $04             ; do Last stripe if less than full Byte left
        JR      C,L3032                 ; (+$34) to BOXH if CARRY flag is set
        LD      C,$FF           ; else do a full Byte
; !!! start  of 2nd 4K  EPROM !!!
        CALL    L3047           ; do OVRHERE to Draw a STRIPE
        LD      D,$04           ; and get ready for next one
        JR      L3026                   ; (+$1f) to BOXG

; *** BOXC: if NOT Byte Aligned ***
L3007:  DEC     A               ; change X Offset to 1 through 3
        AND     $03
        LD      C,A             ; and then to 3 through 1
        LD      A,$04
        SUB     C
        CP      E               ; is the remaining Width more than that
        JR      C,L3012                 ; (+$01) skip to BOXD if CARRY flag is set
        LD      A,E             ; else just do the Width left
; *** BOXD:
L3012:  LD      B,A             ; Stripe width 3 through 1
        LD      D,A             ; Stripe width again
        XOR     A
; *** BOXE: to make Mask the Stripe width needed ***
L3015:  RRCA                    ; rotate Right one pixel
        RRCA
        OR      11000000B       ; set 192 ($C0) to Left-most pixel
        DJNZ    L3015                   ; (-$06) loop to BOXE until Mask built
        LD      B,C             ; X Offset to 1 through 3
; *** BOXF: to shift Mask towards Right side of byte ***
L301C:  RRCA                    ; rotate Right one pixel
        RRCA
        AND     00111111B       ; mask 63 ($3F) for stray CARRY bits
        DJNZ    L301C                   ; (-$06) loop to BOXF until Mask in position
        LD      C,A
        CALL    L3047           ; do OVRHERE to Draw a STRIPE
; *** BOXG: move over to Next Stripe (with D = Stripe width) ***
L3026:  LD      A,D             ; shift BOX Left edge over by D
        ADD     A,(IY+$0A)      ; indexed add with Old X loc lo (from 11th byte of Stack)
        LD      (IY+$0A),A      ; indexed write to New X loc lo (in 11th byte of Stack)
        LD      A,E             ; and reduce BOX Width by D
        SUB     D
        LD      E,A
        JR      L2FEC                   ; (-$46) to BOXB

; *** BOXH: to draw Last (less than full width) Stripe ***
L3032:  LD      B,A             ; Last width 1 through 3
        XOR     A
; *** BOXI: to make Mask the Stripe width needed ***
L3034:  RRCA                    ; rotate Right one pixel
        RRCA
        OR      11000000B       ; set 192 ($C0) to Left-most pixel
        DJNZ    L3034                   ; (-$06) loop to BOXI until Mask done
        LD      C,A
        CALL    L3047           ; do OVRHERE to Draw a STRIPE
; *** BOXRET: to RETurn ***
L303E:  POP     DE              ; restore environment
        POP     IY
        POP     HL              ; unstore 5 ARGuments
        POP     HL
        POP     HL
        POP     HL
        POP     HL
        RET

; *** OVRHERE: come OVeR HERE to Draw a STRIPE (with C = pixel Mask) subroutine ***
L3047:  PUSH    DE
        LD      D,(IY+$08)      ; indexed read Y loc lo (from 9th byte of Stack) into D
        LD      E,(IY+$0A)      ; indexed read X loc lo (from 11th byte of Stack) into E
        CALL    L3236           ; do REL2ABS to get ABSolute Address from X and Y OFFsets
        LD      DE,$FFD8        ; save -BYTESPL for move UP one scanline
        LD      B,(IY+$04)      ; indexed read Height lo (from 5th byte of Stack) into B
        LD      A,(GRFCTL)      ; read GRaFics ConTroL for LINE command
        AND     A               ; zero to XOR Stripe, non-zero to PLOP
        JR      NZ,L3068                ; (+$0b) to OVR2HER if PLOP selected
; *** OVR1HER: for each scanline to X-OR a Stripe loop ***
L305D:  LD      A,(PIXVAL)      ; read PIXel VALue to XOR with
        AND     C               ; mask off unchanged pixels, and
        XOR     (HL)            ; toggle only changed pixels
        LD      (HL),A          ; write it
        ADD     HL,DE           ; subtract BYTESPL to move UP a scanline
        DJNZ    L305D                   ; (-$09) loop to OVR1HER until Stripe XOR'ed
        POP     DE
        RET

; *** OVR2HER: loop OVeR to HERe to PLOP a Stripe subroutine ***
L3068:  LD      A,(PIXVAL)      ; draw with solid color PIXel VALue
        XOR     (HL)            ; toggle that with ALL old pixels
        AND     C               ; mask off unchanged pixels, and
        XOR     (HL)            ; toggle with ALL old data again
        LD      (HL),A          ; write it
        ADD     HL,DE           ; subtract BYTESPL to move UP a scanline
        DJNZ    L3068                   ; (-$0a) loop to OVR2HER until Stripe drawn
        POP     DE
        RET

; ****** INSIDE: for BOTH window tests (return CARRY if completely OUTSIDE) routine
; for SCROLL, SNAP, SHOW and BOX Commands, returns X,Y as BOTTOM LEFT corner, and
; with Width and Height adjusted to fit INSIDE Current Window limits ***
L3074:
        LD      HL,(GRFXPTR)    ; read current GRAPHICS/TEXT window pointer
        CALL    L308E           ; do WITHIN for X between Left/Right edges
        RET     C               ; conditional return if Not WITHIN
        PUSH    IY
        DEC     IY              ; offset to Align to Y location in STACK
        DEC     IY
        LD      HL,(GRFXPTR)    ; read current GRAPHICS/TEXT window pointer again
        INC     HL              ; bump to Top/Bottom limits
        INC     HL
        INC     HL
        INC     HL
        CALL    L308E           ; do WITHIN for Y between Top/Bottom edges
        POP     IY
        RET

; *** WITHIN: for a SINGLE X (or Y) axis Window Test (return CARRY if Not IN) routine
; converts X to LEFT (or Y to BOTTOM) and limits Width (or Height) to fit WITHIN ***
L308E:  LD      E,(HL)          ; read Right (or Top) limit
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
        CALL    L311D           ; do CHECKBC to validate Width (or Height) in BC
        JR      Z,L311A                 ; (+$73) to WTRET2 if Width (or Height) less than 1
        DEC     BC
        CALL    L312D           ; do HALVEBC for (Width - 1) / 2
        AND     A
        SBC     HL,BC
; save Old X - (Width / 2) for Left edge (or Old Y - (Height / 2) for Bottom edge)
        LD      (IY+$0A),L      ; indexed write to X loc lo (in 11th byte of Stack) from L
        LD      (IY+$0B),H      ; indexed write to X loc hi (in 12th byte of Stack) from H
        EX      DE,HL           ; new Left edge (or new Bottom edge) location is now in DE
        CALL    L3135           ; do BIGGER to Compare DE to HL for window Right (or Top)
        JR      C,L311A                 ; (+$60) to WTRET2 if Left edge is Bigger than window Right
        EX      (SP),HL         ; swap window Left (or Bottom) for window Right (or Top)
        CALL    L3135           ; do BIGGER to Compare DE to HL again for window Left (or Bottom)
        JR      C,L30DF                 ; (+$1f) skip to LEFTDONE if Left edge is Bigger than window Left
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
        CALL    L3126           ; do CHECKHL to validate Width (or Height) in HL [gets rechecked below ??]
        JR      Z,L3119                 ; (+$41) to WTRET1 if Width (or Height) is less than 1
        POP     HL              ; restore old window Left (or Bottom) for new X (or Y) location
        LD      (IY+$0A),L      ; indexed write to X loc lo (in 11th byte of Stack) from L
        LD      (IY+$0B),H      ; indexed write to X loc hi (in 12th byte of Stack) from H
; *** LEFTDONE: skip to here if there was No Overlap on Left (or Bottom) edge ***
L30DF:  EX      DE,HL           ; now DE is Left (or Bottom) edge, load HL with the same ??
        LD      L,(IY+$0A)      ; indexed read X loc lo (from 11th byte of Stack) into L
        LD      H,(IY+$0B)      ; indexed read X loc hi (from 12th byte of Stack) into H
        LD      C,(IY+$06)      ; indexed read Width lo (from 7th byte of Stack) into C
        LD      B,(IY+$07)      ; indexed read Width hi (from 8th byte of Stack) into B
        CALL    L311D           ; do CHECKBC to validate Width (or Height) in BC
        JR      Z,L311A                 ; (+$29) to WTRET2 if Width (or Height) is less than 1
        DEC     BC              ; get X loc + (Width - 1) for Right edge (or get ... Top edge)
        ADD     HL,BC
        EX      DE,HL           ; new Right edge (or new Top edge) is now in DE
        CALL    L3135           ; do BIGGER to Compare DE to HL for window Left (or Bottom)
        POP     HL              ; restore window Right (or Top)
        JR      Z,L3117                 ; (+$1d) to WTDONE if Right edge is the SAME as Left edge
        JR      NC,L311B                ; (+$1f) to WTRET3 if Right edge is NOT Bigger than Left edge
        CALL    L3135           ; do BIGGER to Compare DE to HL again for window Right (or Top)
        JR      NC,L3117                ; (+$16) to WTDONE if Right edge is NOT Bigger than window Right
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
        CALL    L3126           ; do CHECKHL to validate Width (or Height) in HL
        JR      Z,L311B                 ; (+$04) to WTRET3 if Width (or Height) less than 1
; *** WTDONE: Window Test all DONE (exit with ZERO flag set and Carry flag cleared on SUCCESS) ***
L3117:  AND     A
        RET

; *** WTRET1: for Window Test RETurns FAILURE (with various cleanup done) ***
L3119:  POP     HL
; *** WTRET2:
L311A:  POP     HL
; *** WTRET3:
L311B:  SCF                     ; return CARRY set
        RET

; *** CHECKBC: to CHECK that Width (or Height) in BC is Greater than 0 subroutine ***
L311D:  LD      A,B
        AND     A
        JP      M,L3124         ; to CHECKERR if Width (or Height) is NEGATIVE
        OR      C               ; mix lo and hi bytes of Width (or Height)
        RET

; *** CHECKERR: on CHECK ERRor return ZERO flag set ***
L3124:  XOR     A               ; clear A on value ERROR
        RET

; *** CHECKHL: to CHECK that Width (or Height) in HL is Greater than 0 subroutine ***
L3126:  LD      A,H
        AND     A
        JP      M,L3124         ; to CHECKERR if Width (or Height) is NEGATIVE
        OR      L               ; mix lo and hi bytes of Width (or Height)
        RET

; ****** HALVEBC: works like L2E06 on BC instead of HL (always Positive) subroutine ***
L312D:
        AND     A               ; clear CARRY flag
        LD      A,B
        RRA
        LD      B,A             ; divide B by 2 with Carry out
        LD      A,C
        RRA
        LD      C,A             ; Divide C by 2 with Carry in
        RET

; *** BIGGER: Compare DE to HL (return ZERO if the same and CARRY if DE is BIGGER) subroutine  ***
L3135:  LD      A,H             ; first compare Sign bits
        XOR     D
        JP      P,L3140         ; to MATCH if BOTH Signs match
        EX      DE,HL           ; else Not Matched so EXchange DE and HL
        CALL    L3140           ; do MATCH (with CARRY corrected)
        EX      DE,HL           ; reEXchange DE and HL back
        RET

; *** MATCH:  do COMPARE as if Signs MATCH (to be fixed if Not MAtched) subroutine ***
L3140:  LD      A,H             ; Compare hi bytes
        CP      D
        RET     NZ              ; conditional return if Not Equal
        LD      A,L             ; Compare lo bytes
        CP      E
        RET

; ****** CLEAR: to ERASE the Screen (use a BOX in Background Color to CLEAR an AREA)
; *** Handle "C." or CLEAR_token Command routine *** (also zeros ALL System RAM locations) ***
L3146:
        CALL    L3BC5           ; do Null Function vector
        PUSH    DE              ; store Text Pointer
        LD      HL,NORMEM       ; point to [som] at $4000
        LD      (HL),L          ; seed with Zero
        LD      DE,NORMEM + 1   ; copy to $4001
        LD      BC,$0FFF        ; byte count
        LDIR                    ; clear to $4FFF
        CALL    L34BC           ; do CURSORinCHaracterWindow
        POP     DE              ; restore Text Pointer
        JP      L2460           ; to GETCHAR to Get Next Command

; ****** LINE: to DRAW a LINE from LAST OFFSETs (or 0,0) to Screen OFFSETs in Color Option
; *** Handle "LIN." or LINE_token Command routine *** Clipping is done if LINE exceeds the Screen ***
L315D:
        LD      A,$03
        LD      HL,L3165        ; point to LINEBACK for fake RETurn
        JP      L2C7A           ; to GETARGS from next 3 EXPRessions

; *** LINEBACK: with X, Y Screen locations, and color Mode on the STACK ***
L3165:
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
        JR      Z,L3184                 ; (+$03) skip to LINEEX if ZERO flag is set
        CALL    L3191           ; do DVECT for LINE Drawing
; *** LINEEX: to EXit
L3184:  POP     DE              ; restore environment
        POP     IY
        POP     HL              ; unstore 3 ARGuments
        POP     HL
        POP     HL
        JP      L2460           ; to GETCHAR to Get Next Command

; ****** TBLOF55X: Color values (for BOX draw only) ***
L318D:
        DB      $00             ; BCBCBCBC
        DB      $55             ; FAFAFAFA
        DB      $AA             ; FBFBFBFB
        DB      $FF             ; FCFCFCFC

; ****** DVECT: Larry Livermore's VECTOR DRAWING Algorithm routine
; *** with H = New Y1, L = New X1, D = Old Y2, E = Old X2, and A = color Mode ***
L3191:
        PUSH    DE
        LD      B,L
        LD      C,E
        CALL    L31E3           ; do CDELTA for X
        LD      E,B
        LD      L,C
; now we have: L = SGN(DX)
        LD      B,H
        LD      C,D
        CALL    L31E3           ; do CDELTA for Y
        LD      H,C
        LD      D,B
; now we have: H = SGN(DY)
        LD      (INCRO),HL      ; read coordinate INCRements
; decide which delta is larger and call bigger MX, smaller MN
        LD      C,$00
        LD      A,D
        CP      E
        JR      C,L31AC                 ; (+$03) skip to VECT1 if D was larger
        LD      D,E             ; else swap em
        LD      E,A
        INC     C               ; flag swap
; *** VECT1:
L31AC:  LD      A,D             ; MX to A
        SRL     A
        LD      B,A
        EX      DE,HL
        LD      (MNMX),HL       ; write to MiN/MaX Deltas for Vector Draw
        POP     DE
        LD      A,L
        INC     A               ; make sure last pixel is written
; *** VECT2: the infamous pixel painting loop ***
L31B7:  PUSH    AF
        LD      A,(IY+$02)      ; indexed read Color Mode lo (from 3rd byte of Stack)
        CALL    L2CA8           ; do DRAWPX to put pixel on screen
; increment coordinates
        LD      HL,(MNMX)       ; read MiN/MaX Deltas for Vector Draw
        LD      A,B
        ADD     A,H
        CP      L               ; did wrap around universe?
        JR      C,L31D3                 ; (+$0d) to VECT4 if CARRY flag is set ??
        SUB     L
        LD      B,A
        LD      HL,(INCRO)      ; read Vector Draw coordinate INCRement
        LD      A,D             ; add to Y
        ADD     A,H
        LD      D,A             ; and ...
; *** VECT3:
L31CE:  LD      A,E             ; add to X
        ADD     A,L
        LD      E,A
        JR      L31DE                   ; (+$0b) to VECT5

; *** VECT4:
L31D3:  LD      B,A
        LD      HL,(INCRO)      ; read Vector Draw coordinate INCRement
        LD      A,C             ; read swap flag
        RRCA
        JR      NC,L31CE                ; (-$0d) to VECT3 if bit 0 was cleared
        LD      A,D             ; else add to Y
        ADD     A,H
        LD      D,A
; *** VECT5: end of loop ***
L31DE:  POP     AF
        DEC     A
        JR      NZ,L31B7                ; (-$2b) loop to VECT2 until MX is 0
        RET

; *** CDELTA: to Compute DELTA for one axis subroutine ***
L31E3:  PUSH    HL
        PUSH    DE
        LD      L,C
        CALL    L3205           ; do SGNEXT to SiGN EXTend to a word
        EX      DE,HL
        LD      L,B
        CALL    L3205           ; do SGNEXT to SiGN EXTend to a word
        XOR     A
        SBC     HL,DE
; compute sgn(delta) and abs(delta)
        OR      H
        JR      Z,L31FB                 ; (+$07) to CDELT1 if ZERO flag is set ??
        LD      C,A
        LD      A,L
        CPL
        INC     A
        LD      B,A
        JR      L3202                   ; (+$07) to CDELT3 to exit

; *** CDELT1:
L31FB:  OR      L               ; pos case 0?
        JR      Z,L3200                 ; (+$02) skip to CDELT2 if ZERO flag is set ??
        LD      A,$01
; *** CDELT2:
L3200:  LD      B,L
        LD      C,A
; *** CDELT3:
L3202:  POP     DE
        POP     HL
        RET

; ****** SGNEXT: to SiGN EXTend from L into H subroutine ***
L3205:
        LD      H,$00
        LD      A,L
        AND     A
        RET     P               ; conditional return if Positive
        DEC     H               ; else change hi byte to $FF
        RET

; ****** SABS: to Set A to ABSoulute value subroutine ***
L320C:
        AND     A
        RET     P               ; conditional return if already Positive
        CPL                     ; else Two's ComPLement
        INC     A
        RET

; ****** R2ACLP: Relative (in DE) to Absolute Conversion WITH Clipping routine ***
L3211:
        LD      HL,(GRFXPTR)    ; read current GRAPHICS/TEXT window pointer
        LD      A,E             ; get X location
        CALL    L3259           ; do SMALLER against WINdow Right value
        INC     HL              ; point at WINdow Left side
        INC     HL
        JR      Z,L3223                 ; (+$07) skip to CLIPY if on the Right edge
        JR      NC,L3234                ; (+$16) to OUTSIDE if RIGHT of Right edge
        CALL    L3259           ; do SMALLER against WINdow Left value
        JR      C,L3234                 ; (+$11) to OUTSIDE if LEFT of Left edge
; *** CLIPY:
L3223:  INC     HL              ; point at WINdow Top side
        INC     HL
        LD      A,D             ; get Y location
        CALL    L3259           ; do SMALLER against WINdow Top value
        JR      Z,L3236                 ; (+$0b) to REL2ABS if on the TOP edge
        JR      NC,L3234                ; (+$07) to OUTSIDE if ABOVE Top edge
        INC     HL              ; point at WINdow Bottom side
        INC     HL
        CALL    L3259           ; do SMALLER against WINdow Bottom value
        JR      NC,L3236                ; (+$02) to REL2ABS if ABOVE Bottom edge
; *** OUTSIDE: on ERROR ***
L3234:  SCF                     ; Set Carry Flag
        RET

; ****** REL2ABS: convert X and Y RELative offsets into ABSolute Address (remainder 0 to 3 in A) ***
L3236:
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
L3259:
        XOR     (HL)            ; first check Bit 7's
        JP      M,L3260         ; to NOMATCH if signs do Not Match
        XOR     (HL)            ; undo XOR
        CP      (HL)
        RET

; *** NOMATCH: if Positive and Negative COMPARED (or vice-versa) subroutine ***
L3260:  XOR     (HL)            ; undo XOR
        CP      (HL)            ; CARRY flag is wrong
        CCF                     ; Compliment Carry Flag
        RET

; ****** Command Print Table (terminated with Bit 7 of the last letter set)
; *** Here are the FULL Text strings to replace TOKENs or Shift-KEYs and CTRL-KEYs
; note: unlike TOKTXT, these are in ASCII order (from $68 to $7F) with no gaps ***
L3264:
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
L32CA:
        LD      HL,L331C       ; point at SM.all Character Font Descriptor Block
        RET

; ****** =LARGE: to Return address of LARGE Character Font (only) in RAM
; *** Handle "L." or "LARGE" (no token) Function routine *** (uses System Font)
; note: either edit the ALT FONt Table, or point CF at another valid Table ***
L32CE:
        LD      HL,ALTFON       ; point at L.arge Character Font Descriptor Block
        RET

; ****** TV=: Handle Output a character to the TeleVision set (Device Variable output)
; *** Handle "TV" or "T." (no token) Command routine ***
L32D2:
        TSTC    '=',L32E1       ; macroMATCHorSKIP (+$0A) to JP_ASK_WHAT9
        CALL    L3BBF           ; do Vector to EVALEXP
        LD      A,L
        CALL    L3BC8           ; do Vector to TV=(NT)
        JP      L2460           ; to GETCHAR to Get Next Command

; *** JP_ASK_WHAT9: ***
L32E1:  JP      L3B53           ; to StoreDEthenASK_WHAT?

; *** OUTPUTCR: to OUTPUT a <Carriage Return> routine ***
L32E4: ; !! replaced with L3965 TV=<cr> in BRB 1.1 !!
        LD      A,$0D
; ****** OUTPUT: to OUTPUT Character to (Tape and PRinTer and) TV Screen routine ***
L32E6:
        PUSH    HL
        PUSH    DE
        PUSH    BC
        PUSH    AF
        LD      D,A
        CALL    L39EA           ; do TOUTCH for Tape OUTput CHaracter if needed
        LD      A,D
        LD      (DEVLCHR),A     ; write to DEVLCHR for DEVice Last CHaRacter [replaces CALL L3DF1]
        CALL    L332C           ; do VDM output
        POP     AF
        POP     BC
        POP     DE
        POP     HL
        RET

; *** TOKEP: Handle TOKen to Print (in full form) ***
L32FA:  CALL    L330E           ; do CONVTOK for TOKEn PoinTer returned in HL
; *** TOKEP1: loop for each character ***
L32FD:  LD      A,(HL)
        AND     01111111B       ; Strip bit 7 off
        PUSH    HL
        CALL    L3E81           ; do PROUTCH to PRinter (if on) then OUTCHar to VDM
        POP     HL
        LD      A,(HL)
        INC     HL
        RLCA
        JR      NC,L32FD                ; (-$0d) loop to TOKEP1 for next character
        JP      L396A           ; to SPPROUTCH to put SPACE (and PRint) after token and RETurn

; L330D: leftover byte [was LD  A,$20; JR L3323 ; (+$15) to OUTCH and RETurn above]
        DB      $01

; ****** CONVTOK: to CONvert TOKens into TEXT Strings ***
L330E:
        LD      HL,L3264        ; point at Command Print Table
        SUB     $68             ; make 0 through 23
; *** CTO: Outer loop for each entry ***
L3313:  RET     Z               ; conditional return when HL = TOKen String
; *** CTI: Inner loop for each letter ***
L3314:  BIT     7,(HL)          ; search for End of String flag
        INC     HL
        JR      Z,L3314                 ; (-$05) to CTI to next char
        DEC     A
        JR      L3313                   ; (-$09) to CTO to next entry

; ****** SMFNSZTB: SMall FoNt SiZe & location TaBle
; *** SM.all 3 x 5 in a 4 x 6 frame Character Font Descriptor block  ***
L331C:
        DB      $20             ; FonT BASE character = 32 (Space)
        DB      $03             ; FonT X size character = 3 BITs
        DB      $05             ; FonT Y SIZe height in bits = 5
        DB      $04             ; FonT Frame X Size width = 4
        DB      $06             ; FonT Frame Y Size height = 6
        DW      L35E0           ; FonT Pattern Table address at SMGRAF (in ROM)

; ****** OUTCH: to simulate a VDM (Virtual Display Monitor) with CR and RUBOUT ***
L3323:
        LD      L,A
        LD      A,(CHMODE)      ; read 300 baud tape status indicator
        CP      $06             ; for <KBD in, PRT out>
        LD      A,L
        JR      Z,L32E6                 ; (-$46) to OUTPUT if set for PRT out
; ****** VDM: Some funny guys enter here for Virtual Display Monitor routine
; This routine is called repeatedly pushing the stack very deep. ***
L332C:
        PUSH    IX
        PUSH    IY
        LD      HL,(GRFXPTR)    ; store current GRAPHICS window pointer
        PUSH    HL
        CALL    L3E8C           ; do SCRONorTOK if SCReen is ON or TOKen found [replaces LD HL,DEVCWIN]
        LD      (GRFXPTR),HL    ; write as TEMPorary TEXT area window pointer
        LD      IY,VDMX         ; point to VDM X for CX variable
        LD      IX,(DEVCFNT)    ; read word Character Font variable
        CP      CR              ; look for $0D Carriage Return
        JR      NZ,L3351                ; (+$0b) to VDM1 if Not found
; New Line character, did we just wrap around
        CALL    L34E1           ; do ?? to move cursor HALF RIGHT ??
        CALL    L34F7           ; do NEWLINE if new line is needed ??
        CALL    L35B0           ; do LINEFEED to move cursor DOWN ??
        JR      L33A4                   ; (+$53) to VDMDON to quit

; *** VDM1: to Handle BACKSPACE key ***
L3351:  CP      RUBOUT
        JR      NZ,L3361                ; (+$0c) to FILT1 if not 31 ($1F) ERASE
; Rubout entered - so rub out
        LD      A,$08           ; load a back space
        CALL    L332C           ; do VDM an ASCII BackSpace
        LD      A,' '
        CALL    L332C           ; do VDM a 32 ($20) ascii 'SPACE'
        LD      A,$08           ; and load back space again
; *** FILT1: is it BackSpace ASCII character ***
L3361:  CP      $08
        JR      NZ,L3375                ; (+$10) to FILT2 if NOT a BackSpace
        CALL    L347A           ; do ?? to move cursor LEFT ??
        CALL    L3570           ; do ?? check for NL needed ??
        JR      NC,L33A4                ; (+$37) to VDMDON to quit if done
        CALL    L348F           ; do ?? to move cursor UP ??
        CALL    L34A2           ; do ?? to move cursor RIGHT until New Line ??
        JR      L33A4                   ; (+$2f) to VDMDON to quit

; *** FILT2: is it a Token ***
L3375:  CP      $68
        JR      C,L3382                 ; (+$09) to FILT3 if less than 104 (LIST_token)
        CP      $80
        JR      NC,L3386                ; (+$09) to OUTCHQ if greater than or equal to 128
        CALL    L32FA           ; do TOKEP for TOKEn to Print
        JR      L33A4                   ; (+$22) to VDMDON to quit

; *** FILT3: is it a normal character ***
L3382:  CP      ' '
        JR      NC,L3388                ; (+$02) to VDM2 if greater than or equal to 32 ($20) SPACE
; *** OUTCHQ: to VDM a Question mark ***
L3386:  LD      A,'?'           ; preset to 63 ($3F) Question Mark
; *** VDM2: Handle normal CHARacter ***
L3388:  CALL    L3BCE           ; do Vector to PNOTE to Play NOTE tone for key in A
        PUSH    AF
        CALL    L3570           ; do ?? check for NL needed ??
        JR      NC,L339A                ; (+$09) skip to VDM3 if CARRY flag cleared ??
        CALL    L34E1           ; do ?? to move cursor HALF RIGHT ??
        CALL    L3528           ; do ??
        CALL    L35B0           ; do LINEFEED to move cursor DOWN ??
; *** VDM3:
L339A:  CALL    L34F7           ; do NEWLINE to new line if needed ??
        POP     AF
        CALL    L33AD           ; do DISPIT to DISPlay IT
        CALL    L359D           ; do ?? to move cursor RIGHT ??
; *** VDMDON: for VDM DONe to quit ***
L33A4:  POP     HL
        LD      (GRFXPTR),HL    ; restore old GRAPHICS window pointer
        POP     IY
        POP     IX
        RET

; *** DISPIT: to DISPlay IT [much more involved than just a CHRDIS] ***
L33AD:  PUSH    AF              ; store CHARacter
        LD      A,$04
        BIT     2,(IY+$04)      ; indexed Bit test 2nd bit of var_CC lo (from 5th byte of Stack)
        CALL    NZ,L345C        ; do SHOCUR if ZERO flag cleared ??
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
L33DA:  PUSH    BC
L33DB:  ADD     HL,DE
        DJNZ    L33DB                   ; (-$03) to ?? until ??
        POP     BC
        DEC     C
        JR      NZ,L33DA                ; (-$08) to ?? if ZERO flag cleared
        PUSH    HL
        LD      A,(IX+$01)      ; indexed read Font WIDTH inside current CF table
        CALL    L35D5           ; do -ABS(A / 2) for ??
        ADD     A,(IY+$00)      ; indexed ADDition of var_CX lo (from 1st byte of Stack)
        LD      E,A
        LD      A,(IX+$02)      ; indexed read Font HEIGHT inside current CF table
        CALL    L35DC           ; do ABS(A / 2) for ??
        ADD     A,(IY+$02)      ; indexed ADDition of var_CY lo (from 3rd byte of Stack)
        LD      D,A
        CALL    L3236           ; do REL2ABS to get ABSolute Address from X and Y OFFsets
        OR      $28
        OUT     (MAGIC),A       ; write to outport 12 ($0C) for MAGIC register
        RES     6,H             ; mask ABSolute address with 10111111 11111111 word
        POP     DE
        POP     BC
L3402:  PUSH    BC
        PUSH    HL
L3404:  LD      A,(DE)
        INC     DE
        LD      (HL),A
        INC     HL
        LD      (HL),A
        INC     HL
        DJNZ    L3404                   ; (-$08) to ?? until ??
        LD      (HL),B
        INC     HL
        LD      (HL),B
        POP     HL
        LD      C,$28
        ADD     HL,BC
        POP     BC
        DEC     C
        JR      NZ,L3402                ; (-$15) to ?? if ZERO flag cleared
        RET

; ****** CURSE: to draw CURsor ON in Position ***
L3418:
        PUSH    AF
        LD      A,(CURSOR)      ; read CURSOR enable / disable
        AND     A
        CALL    Z,L3433         ; do DRWCUR if not on screen
        LD      A,$04           ; [was $01 ??] write a 4 to CURSOR enable
L3422:  LD      (CURSOR),A      ; write CURSOR enable / disable
        POP     AF
        RET

; ****** CUROFF: to erase the CURsor OFF the screen ***
L3427:
        PUSH    AF
        LD      A,(CURSOR)      ; read CURSOR enable / disable
        AND     A
        CALL    NZ,L3433        ; do DRWCUR if on screen
        XOR     A
        JP      L3422           ; to continue write a 0 to CURSOR disable ?? [folded to fix next s/r ??]

; *** DRWCUR: to DRaW CURsor (A = 0 for None, A = 1 for Green ??) ***
L3433:  XOR     00000111B       ; flip bottom 3 bits ?? [routine lengthened to add, was always $03 ??]
        PUSH    IX
        PUSH    IY
        LD      HL,(GRFXPTR)    ; store current GRAPHICS/TEXT window pointer
        PUSH    HL
        LD      HL,DEVCWIN      ; point at Character Window block
        LD      (GRFXPTR),HL    ; write as temp GRAPHICS/TEXT window pointer
        LD      IY,VDMX         ; point at var_CX
        LD      IX,(DEVCFNT)    ; read word Character Font variable
        LD      L,A
        LD      A,(DEVCCOL)     ; read var_CC for Character Color
        AND     L               ; mask off Bit 0 for Cursor Color
        CALL    L345C           ; do SHOCUR
        POP     HL
        LD      (GRFXPTR),HL    ; restore old GRAPHICS/TEXT window pointer
        POP     IY
        POP     IX
        RET

; *** SHOCUR: to SHOw CURsor (A = 0 for None, A = 1 for Green ??) ??
L345C:  LD      E,(IY+$00)      ; indexed read var_CX lo (from 1st byte of Stack) into E
        LD      D,(IY+$01)      ; indexed read var_CX hi (from 2nd byte of Stack) into D
        LD      L,(IY+$02)      ; indexed read var_CY lo (from 3rd byte of Stack) into L
        LD      H,(IY+$03)      ; indexed read var_CY hi (from 4th byte of Stack) into H
        PUSH    DE              ; store X location
        PUSH    HL              ; store Y location
        LD      E,(IX+$03)      ; indexed read Font FRAME Width inside current CF table
        LD      D,$00
        LD      L,(IX+$02)      ; [$04 ??] indexed read Font HEIGHT inside current CF table
        LD      H,D
        PUSH    DE              ; store Width
        PUSH    HL              ; store Height
        LD      L,A             ; store Cursor Color
        PUSH    HL
        JP      L2FC1           ; to BOXBACK to draw cursor

; *** to move cursor LEFT ??
L347A:  LD      L,(IY+$00)      ; indexed read var_CX lo (from 1st byte of Stack) into L
        LD      H,(IY+$01)      ; indexed read var_CX hi (from 2nd byte of Stack) into H
        LD      E,(IX+$03)      ; indexed read Font FRAME Width inside current CF table
        LD      D,$00
        AND     A               ; clear Carry
        SBC     HL,DE
        LD      (IY+$00),L      ; indexed write to var_CX lo (in 1st byte of Stack) from L
        LD      (IY+$01),H      ; indexed write to var_CX hi (1n 2nd byte of Stack) from H
        RET

; *** to move cursor UP ??
L348F:  LD      L,(IY+$02)      ; indexed read var_CY lo (from 3rd byte of Stack) into L
        LD      H,(IY+$03)      ; indexed read var_CY hi (from 4th byte of Stack) into H
        LD      E,(IX+$04)      ; indexed read Font FRAME Height inside current CF table
        LD      D,$00
        ADD     HL,DE
        LD      (IY+$02),L      ; indexed write to var_CY lo (in 3rd byte of Stack) from L
        LD      (IY+$03),H      ; indexed write to var_CY hi (in 4th byte of Stack) from H
        RET

; *** to move cursor ?? RIGHT until New Line ??
L34A2:  CALL    L34E1           ; do ?? to move cursor HALF RIGHT ??
; ??: loop for ??
L34A5:  LD      L,(IY+$00)      ; indexed read var_CX lo (from 1st byte of Stack) into L
        LD      H,(IY+$01)      ; indexed read var_CX hi (from 2nd byte of Stack) into H
        PUSH    HL
        CALL    L359D           ; do ?? to move cursor RIGHT ??
        CALL    L3570           ; do ?? check for NL needed ??
        POP     HL
        JR      NC,L34A5                ; (-$10) loop to ?? if CARRY flag cleared
        LD      (IY+$00),L      ; indexed write to var_CX lo (in 1st byte of Stack) from L
        LD      (IY+$01),H      ; indexed write to var_CX hi (in 2nd byte of Stack) from H
        RET

; ****** CURSORinCHaracterWindow: do CURSOR in Character Window routine ***
L34BC:
        PUSH    IX
        PUSH    IY
        LD      HL,(GRFXPTR)    ; store current GRAPHICS/TEXT window pointer
        PUSH    HL
        LD      HL,DEVCWIN      ; point at Character Window block
        LD      (GRFXPTR),HL    ; write as temp GRAPHICS/TEXT window pointer
        LD      IY,VDMX         ; point at var_CX
        LD      IX,(DEVCFNT)    ; read word Character Font variable
        CALL    L34E1           ; do ?? to move cursor ?? HALF RIGHT ??
        CALL    L3540           ; do ?? to ?? move cursor ?? HALF DOWN ?? subroutine ??
        POP     HL
        LD      (GRFXPTR),HL    ; restore old GRAPHICS/TEXT window pointer
        POP     IY
        POP     IX
        RET

; *** to ?? move cursor ?? HALF RIGHT ??
L34E1:  LD      A,(IX+$01)      ; indexed read Font WIDTH inside current CF table
        DEC     A
        CALL    L35DC           ; do ABS(A / 2) for ??
        LD      L,A
        LD      H,$00
        CALL    L35C5           ; do ?? read GRFXPTR + xx into DE for ??
        DB      $02             ; for read DEVGRXL (or DEVCHWL) for Left edge
        ;
        ADD     HL,DE
        LD      (IY+$00),L      ; indexed write to var_CX lo (in 1st byte of Stack) from L
        LD      (IY+$01),H      ; indexed write to var_CX hi (in 2nd byte of Stack) from H
        RET

; ****** NEWLINE: to new line ?? if needed ??
L34F7:
        CALL    L3528           ; do ??
        CALL    L3558           ; do ?? to ?? move cursor UP
        RET     NC              ; conditional return ??
        CALL    L3540           ; do ?? to ?? move cursor ?? HALF DOWN ??
L3501:  LD      L,(IY+$02)      ; indexed read var_CY lo (from 3rd byte of Stack) into L
        LD      H,(IY+$03)      ; indexed read var_CY hi (from 4th byte of Stack) into H
        PUSH    HL
        CALL    L35B0           ; do LINEFEED to move cursor DOWN ??
        CALL    L3558           ; do ??
        POP     HL
        JR      NC,L3501                ; (-$10) to ?? if CARRY flag cleared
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
        JP      L2E24           ; to SCRLBACK to continue ??

; *** ??; ?? move cursor ?? HALF UP ??
L3528:  LD      A,(IX+$02)      ; indexed read Font HEIGHT inside current CF table
        CALL    L35DC           ; do ABS(A / 2) for ??
        LD      E,A
        LD      D,$00
        LD      L,(IY+$02)      ; indexed read var_CY lo (from 3rd byte of Stack) into L
        LD      H,(IY+$03)      ; indexed read var_CY hi (from 4th byte of Stack) into H
        ADD     HL,DE
        CALL    L35C5           ; do ?? read GRFXPTR + xx into DE for ??
        DB      $04             ; for read DEVGRYT (or DEVCHWT) for Top edge
        ;
        CALL    L3135           ; do BIGGER to Compare DE to HL
        RET     C               ; conditional return if DE is Bigger than HL ??
; *** to ?? move cursor ?? HALF DOWN ?? subroutine ??
L3540:  CALL    L35C5           ; do ?? read GRFXPTR + xx into DE for ??
        DB      $04             ; for read DEVGRYT (or DEVCHWT) for Top edge
        ;
        EX      DE,HL
        LD      A,(IX+$02)      ; indexed read Font HEIGHT inside current CF table
        CALL    L35DC           ; do ABS(A / 2) for ??
        LD      E,A
        LD      D,$00
        AND     A               ; clear CARRY
        SBC     HL,DE
        LD      (IY+$02),L      ; indexed write to var_CY lo (in 3rd byte of Stack) from L
        LD      (IY+$03),H      ; indexed write to var_CY hi (in 4th byte of Stack) from H
        RET

; *** to ?? move cursor UP ??
L3558:  LD      A,(IX+$02)      ; indexed read Font HEIGHT inside current CF table
        CALL    L35D5           ; do -ABS(A / 2) for ??
        LD      E,A
        LD      D,$FF
        LD      L,(IY+$02)      ; indexed read var_CY lo (from 3rd byte of Stack) into L
        LD      H,(IY+$03)      ; indexed read var_CY hi (from 4th byte of Stack) into H
        ADD     HL,DE
        CALL    L35C5           ; do ?? read GRFXPTR + xx into DE for ??
        DB      $06             ; for read DEVGRYB (or DEVCHWB) for Bottom edge
        ;
        CALL    L3135           ; do BIGGER to Compare DE to HL
        RET                     ; RETurn Carry if DE is Bigger than HL ??

; ?? check for NL needed ??
L3570:  LD      L,(IY+$00)      ; indexed read var_CX lo (from 1st byte of Stack) into L
        LD      H,(IY+$01)      ; indexed read var_CX hi (from 2nd byte of Stack) into H
        LD      A,(IX+$01)      ; indexed read Font WIDTH inside current CF table
        CALL    L35DC           ; do ABS(A / 2) for ??
        LD      E,A
        LD      D,$00
        PUSH    HL
        ADD     HL,DE
        CALL    L35C5           ; do ?? read GRFXPTR + xx into DE for ??
        DB      $00             ; for read DEVGRXR (or DEVCHWR) for Right edge
        ;
        EX      DE,HL
        CALL    L3135           ; do BIGGER to Compare DE to HL
        POP     HL
        RET     C               ; conditional return if DE is Bigger than HL ??
;
        LD      A,(IX+$01)      ; indexed read Font WIDTH inside current CF table
        CALL    L35D5           ; do -ABS(A / 2) for ??
        LD      E,A
        LD      D,$FF
        ADD     HL,DE
        CALL    L35C5           ; do ?? read GRFXPTR + xx into DE for ??
        DB      $02             ; for read DEVGRXL (or DEVCHWL) for Left edge
        ;
        CALL    L3135           ; do BIGGER to Compare DE to HL
        RET                     ; return Carry if DE is Bigger than HL ??

; *** to move cursor RIGHT ??
L359D:  LD      E,(IX+$03)      ; indexed read Font FRAME Width inside current CF table
        LD      D,$00
        LD      L,(IY+$00)      ; indexed read var_CX lo (from 1st byte of Stack) into L
        LD      H,(IY+$01)      ; indexed read var_CX hi (from 2nd byte of Stack) into H
        ADD     HL,DE
        LD      (IY+$00),L      ; indexed write to var_CX lo (in 1st byte of Stack) from L
        LD      (IY+$01),H      ; indexed write to var_CX hi (in 2nd byte of Stack) from H
        RET

; *** LINEFEED: to move cursor DOWN ??
L35B0:  LD      E,(IX+$04)      ; indexed read Font FRAME Height inside current CF table
        LD      D,$00
        LD      L,(IY+$02)      ; indexed read var_CY lo (from 3rd byte of Stack) into L
        LD      H,(IY+$03)      ; indexed read var_CY hi (from 4th byte of Stack) into H
        AND     A
        SBC     HL,DE
        LD      (IY+$02),L      ; indexed write to var_CY lo (in 3rd byte of Stack) from L
        LD      (IY+$03),H      ; indexed write to var_CY hi (in 4th byte of Stack) from H
        RET

; ?? read next number, add it to GRFXPTR and save word there to DE for ??
L35C5:  EX      (SP),HL         ; read a number and skip past it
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
L35D5:  DEC     A
        RRCA
        AND     01111111B       ; $7F to strip off bit 7
        CPL
        INC     A
        RET

; *** compute ABS(A / 2) for ??
L35DC:  RRCA
        AND     01111111B       ; $7F to strip off Carry bit
        RET

; ****** SMGRAF: SM char fnt grafx table
; SM.all 3 x 5 pixel Font Pattern table ***
L35E0:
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

        DB      $60             ; . X X . . . . . ascii DOLLARS
        DB      $C0             ; X X . . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $60             ; . X X . . . . .
        DB      $C0             ; X X . . . . . .

        DB      $A0             ; X . X . . . . . ascii PERCENT
        DB      $20             ; . . X . . . . .
        DB      $40             ; . X . . . . . .
        DB      $80             ; X . . . . . . .
        DB      $A0             ; X . X . . . . .

        DB      $40             ; . X . . . . . . ascii AMPERSAND
        DB      $A0             ; X . X . . . . .
        DB      $40             ; . X . . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $C0             ; X X . . . . . .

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

        DB      $00             ; . . . . . . . . ascii ASTERISK
        DB      $E0             ; X X X . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $00             ; . . . . . . . .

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

        DB      $20             ; . . X . . . . . ascii SLASH
        DB      $20             ; . . X . . . . .
        DB      $40             ; . X . . . . . .
        DB      $80             ; X . . . . . . .
        DB      $80             ; X . . . . . . .

        DB      $40             ; . X . . . . . . ascii 0
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $40             ; . X . . . . . .

        DB      $40             ; . X . . . . . . ascii 1
        DB      $C0             ; X X . . . . . .
        DB      $40             ; . X . . . . . .
        DB      $40             ; . X . . . . . .
        DB      $E0             ; X X X . . . . .

        DB      $C0             ; X X . . . . . . ascii 2
        DB      $20             ; . . X . . . . .
        DB      $40             ; . X . . . . . .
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

        DB      $C0             ; X X . . . . . . ascii 5
        DB      $80             ; X . . . . . . .
        DB      $C0             ; X X . . . . . .
        DB      $20             ; . . X . . . . .
        DB      $C0             ; X X . . . . . .

        DB      $40             ; . X . . . . . . ascii 6
        DB      $80             ; X . . . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $E0             ; X X X . . . . .

        DB      $E0             ; X X X . . . . . ascii 7
        DB      $20             ; . . X . . . . .
        DB      $20             ; . . X . . . . .
        DB      $20             ; . . X . . . . .
        DB      $20             ; . . X . . . . .

        DB      $E0             ; X X X . . . . . ascii 8
        DB      $A0             ; X . X . . . . .
        DB      $40             ; . X . . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $E0             ; X X X . . . . .

        DB      $E0             ; X X X . . . . . ascii 9
        DB      $A0             ; X . X . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $20             ; . . X . . . . .
        DB      $40             ; . X . . . . . .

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

        DB      $60             ; . X X . . . . . ascii Commercial-AT
        DB      $A0             ; X . X . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $80             ; X . . . . . . .
        DB      $60             ; . X X . . . . .

        DB      $40             ; . X . . . . . . ascii A
        DB      $A0             ; X . X . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .

        DB      $C0             ; X X . . . . . . ascii B
        DB      $A0             ; X . X . . . . .
        DB      $C0             ; X X . . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $C0             ; X X . . . . . .

        DB      $60             ; . X X . . . . . ascii C
        DB      $80             ; X . . . . . . .
        DB      $80             ; X . . . . . . .
        DB      $80             ; X . . . . . . .
        DB      $60             ; . X X . . . . .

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
        DB      $40             ; . X . . . . . .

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
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .

        DB      $A0             ; X . X . . . . . ascii N
        DB      $E0             ; X X X . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $E0             ; X X X . . . . .
        DB      $A0             ; X . X . . . . .

        DB      $E0             ; X X X . . . . . ascii O
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $E0             ; X X X . . . . .

        DB      $C0             ; X X . . . . . . ascii P
        DB      $A0             ; X . X . . . . .
        DB      $C0             ; X X . . . . . .
        DB      $80             ; X . . . . . . .
        DB      $80             ; X . . . . . . .

        DB      $E0             ; X X X . . . . . ascii Q
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .
        DB      $C0             ; X X . . . . . .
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
        DB      $40             ; . X . . . . . .
        DB      $40             ; . X . . . . . .

        DB      $A0             ; X . X . . . . . ascii W
        DB      $A0             ; X . X . . . . .
        DB      $A0             ; X . X . . . . .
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

        DB      $80             ; X . . . . . . . ascii BACK-Slash
        DB      $80             ; X . . . . . . .
        DB      $40             ; . X . . . . . .
        DB      $20             ; . . X . . . . .
        DB      $20             ; . . X . . . . .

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
L3734:
        PUSH    BC
        PUSH    DE
        CALL    L3BCB           ; do Vector to FKSCHKIO to read char
        POP     DE
        POP     BC
        LD      L,A             ; HL is output register
        LD      H,$00
        RET

; ****** CHKIO: to Read a CHaracter from Keypad, Keyboard, or cassette tape (I/O ??) ***
L373F:
        LD      A,(CHMODE)      ; read 300 baud tape status indicator
        DEC     A               ; to check for <TAP in, VID out> setting
        JR      NZ,L3766                ; (+$21) to GETKEY unless CHMODE was a 1
        CALL    L3837           ; 1 = TAP input, do KEYSCN to chk for Abort
        JP      NZ,L2095        ; to RINIT, start over if ANY Key pressed
        LD      A,(HALTFLG)     ; read HALT flag (non-zero halts program)
        AND     A
        JP      NZ,L2095        ; to RINIT, Re-INITialize if HALT flag set
        LD      HL,(TAPINS)     ; read BOTH 300 baud TAPe buffer pointers
        LD      A,H             ; Get TAPe EXTract pointer
        CP      L               ; Compare to TAPe INSet pointer
        JR      Z,L373F                 ; (-$1a) back to CHKIO if No DATA yet
        LD      HL,TAPBUF       ; point at 300 baud TAPe input ring BUFfer
        LD      L,A             ; (TAPBUF >> 8) + TAPe EXTract pointer
        LD      C,(HL)          ; Get tape data
        CALL    L2149           ; do RAMPIT to adjust TAPe BUFfer
        LD      (TAPEXT),A      ; Update TAPe EXTract pointer
        LD      A,C             ; Get byte
        RET

; ****** GETKEY: to GET a KEYpress from Calculator style keypad or KEYboard BUFfer ***
L3766:
        CALL    L3837           ; do KEYSCN to Get keypad data
        JR      NZ,L3766                ; (-$05) to GETKEY to Wait till no key change
        LD      HL,KEYTMR       ; point at KEYboard scan TiMeR
        LD      (HL),$06        ; set it for keyboard debounce
; *** LOOPER: to Wait for timer to expire ***
L3770:  LD      A,(HL)          ; Timing Loop for 6 tix of
        AND     A               ; Keyboard scan timer (downcounted by Interrupts)
        JR      NZ,L3770                ; (-$04) loop to LOOPER until Zero
        LD      A,(DEVCL0)      ; read BC variable (to un-shift with)
        PUSH    AF              ; and store it
        LD      HL,L386D        ; point at FIRSTL for FIRST Level keycodes
; *** GETK1: to save table pointer ***
L377B:  PUSH    HL              ; store current un-shifted address
        LD      A,(HALTFLG)     ; read HALT flag
        AND     A
        JP      NZ,L2098        ; to RINIT if non-zero
        LD      HL,L38C0        ; point at KTBL4 to scan only for SHIFT KEYS
        LD      DE,$FFEB        ; -21 for size of LOOKUP TABLE (20 keys + color)
        LD      BC,$0414        ; B = Count, C = Port #20
; *** GETK2: to Scan all 4 Keypad columns ***
L378C:  IN      A,(C)           ; get input from ports 20 thru 23
        AND     00100000B       ; mask with $20 for Shift Key
        JR      NZ,L3799                ; (+$07) to SHIFT if Got one
        ADD     HL,DE           ; else Back up to previous table
        INC     C               ; and next port
        DJNZ    L378C                   ; (-$0a) loop to GETK2 to read all 4 ports
        POP     HL              ; restore un-shifted table address
        JR      L37A8                   ; (+$0f) to CHKKEYBUF

; *** SHIFT: to Handle SHIFT key [was GETK3:] Same old story? ***
L3799:  POP     DE              ; discard old beliefs
        LD      A,(DEVCL0)      ; see if it is already same as desired
        CP      (HL)
        JR      Z,L37A7                 ; (+$07) skip to GETK4 if it is
        LD      A,(HL)          ; read shift color from table
        LD      (DEVCL0),A      ; and set Background Color
        CALL    L37FA           ; do a short CLICK
; *** GETK4: to skip Color byte ***
L37A7:  INC     HL              ; Point to keys
; *** CHKKEYBUF: CHecK for KEYboard BUFfer data ***
L37A8:  PUSH    HL              ; store pointer to keys
        LD      HL,(KEYBIN)     ; read both KEYboard Buffer INdex pointers
        LD      A,H
        CP      L
        JR      Z,L37C6                 ; (+$16) skip to GETK5 if No chars added
        LD      E,H             ; find KEYBoard EXtraction location
        LD      D,$00
        LD      HL,KEYBUF       ; point at KEYboard BUFfer
        ADD     HL,DE
        LD      D,(HL)          ; read a NEW KEY from buffer
        CALL    L3867           ; do RAMPKB to adjust KEYBEX
        LD      (KEYBEX),A      ; write to KEYboard Buffer EXtraction pointer
        POP     AF              ; unstore KEYpad pointer from Stack
        POP     AF              ; restore Old BC variable
        LD      (DEVCL0),A      ; cancel shift color
        LD      A,D
        JR      L37EE                   ; (+$28) to GOPLUS10

; *** GETK5: now Scan for any Normal Key depression ***
L37C6:  POP     HL
        CALL    L3837           ; do KEYSCN to Get input
        JR      Z,L377B                 ; (-$51) back to GETK1 if no Key DOWN
        DEC     A               ; convert 0 to 23 to ASCII by Table lookup
        LD      C,A
        LD      B,$00
        ADD     HL,BC           ; Point to conversion
        POP     AF
        LD      (DEVCL0),A      ; Reset original BC color
        LD      A,(HL)          ; get Key code from Table
        AND     A
        JR      Z,L3831                 ; (+$58) to INIJMP to Reset if Key was HALT
        CP      $01             ; converts as a Meaningless unused key ?
        JP      Z,L373F         ; to CHKIO to Go Doit again if A was 1
        PUSH    AF              ; Good key... store Key code
        CP      NLLN            ; is $67 or greater? [last table entry is 99 ($63) ??]
        JR      NC,L37ED                ; (+$0a) skip to CHKI02 if a word
        SYSSUK  INDEXB          ; UPI INDEX Byte by A for TABLE POSITION
        DW      L3950 + 7       ; ... Base Address = 14679 (DICKY + 7)
        ;
        INC     A
        JR      NZ,L37ED                ; (+$03) skip to CHKI02 if was not -1
        CALL    L37FA           ; do CLICK for $FF (GO,ERASE,SPACE,+,-,0,x,divide)
; *** CHKI02: to exit ***
L37ED:  POP     AF              ; restore converted key
; *** GOPLUS10: to Handle GO+10 key or return ***
L37EE:  CP      NLLN
        RET     NZ              ; done unless 103 ($67) for GO+10
        LD      HL,$0005        ; Yes, digits = 5, Leading ZERO's Off
        LD      (NLLNCT),HL     ; write to set CounTer and Zero Supress
        LD      A,CR            ; set to Carriage Return as First Character
        RET

; *** CLICK: new CLICK routine (from Astro BASIC) ***
L37FA:  LD      A,(NEWTMR)      ; read NEW note TiMeR for current note
        AND     A
        JR      NZ,L37FA                ; (-$06) wait until NEW note TiMeR = 0
        LD      A,G0            ; value 253 ($FD) not "GO"
        LD      (MUZTON),A      ; write to MUSic TONe value
        LD      A,(DEVTEM)      ; read NT for note time
        AND     A
        RET     Z               ; Silence if Tempo = 0
        LD      A,$01           ; 1 beat delay
        LD      (NEWTMR),A      ; write to NEW note TiMeR for next note
        RET

; ****** WHATSU: Check for PAUSE or HALT key while Program is running ***
L3810:
        CALL    L3BD4           ; do Null Function vector
        PUSH    BC
        PUSH    DE
        LD      A,(HALTFLG)     ; read HALT flag (non-zero halts program)
        AND     A
        JP      NZ,L2098        ; to RINIT if Not Zero
        CALL    L3837           ; do KEYSCN to Get calculator input
        SUB     $02             ; Freeze?
        JR      Z,L382A                 ; (+$07) to FRZKEY if PAUSE key
        DEC     A
        JR      Z,L3831                 ; (+$0b) to INIJMP if HALT key
        CP      $01             ; set ZERO flag if 4 ??
        JR      L3834                   ; (+$0a) to FRZGBK to leave

; *** FRZKEY: wait for another key ***
L382A:  CALL    L3837           ; do KEYSCN for non-zero key to release
        JR      Z,L382A                 ; (-$05) loop FRZKEY until all keys released
        CP      $03             ; was another HALT nailed?
; *** INIJMP: to JuMP to INIT if so ***
L3831:  JP      Z,L2098         ; to RINIT if ZERO flag is set
; *** FRZGBK: else to eXit ***
L3834:  POP     DE
        POP     BC
        RET

; ****** KEYSCN: to run a KEYpad SCAN (all but shift) ***
L3837:
        LD      BC,$0414        ; B = Count, C = Port #20
        LD      DE,KEYTRK       ; read KEYboard debounce TRacKer
        PUSH    BC
        PUSH    DE
        PUSH    HL
        CALL    L2953           ; do RNDNUM to update 60 times per Second
        POP     HL
        POP     DE
        POP     BC
; *** KYSCN1: for all 4 input ports ***
L3846:  IN      A,(C)           ; for 20 through 23 (Scan Keypad)
        AND     00011111B       ; mask with $1F for all keys
        JR      NZ,L3852                ; (+$06) to KYSCN2 if one pressed
        INC     C
        DJNZ    L3846                   ; (-$09) to KYSCN1 for next column
        XOR     A
        LD      (DE),A          ; set last key = 0
        RET

; *** KEYSCN2: depression found, jump up and down ***
L3852:  DEC     B
        LD      C,$00          ; find the bit number
; *** KYSCN4: for each bit until located ***
L3855:  RRCA                   ; shift bit over
        JR      C,L385B                 ; (+$03) to KYSCN3 if the one
        INC     C              ; else count up
        JR      L3855                   ; (-$06) to KYSCN4 to try again

; *** KEYSCN3: found bit, assemble keycode ***
L385B:  LD      A,C             ; A & C has 1< # of times RRCA of L3855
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
L3867:
        INC     A
        CP      $28
        RET     NZ              ; if not to KEYBUF + 40 yet
        XOR     A               ; else Zero it
        RET

; ********* BASIC KEYPAD OVERLAY TABLE
; ****** FIRSTL: for TABLE OF FIST LEVEL KEYCODES
; *** CHARACTER TABLE, NO SHIFT KEYS ***
L386D:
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
; L3881:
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

; ****** KTBL2: for SECOND SHIFT KEY
; *** PORT 16 SHIFT KEY (RED BACKGROUND) ***
; L3896:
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

; ****** KTBL3: TABLE THE THIRD
; *** PORT 15 SHIFT KEY (BLUE BACKGROUND) ***
; L38AB:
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
L38C0:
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
L38D5:
        TSTC    '=',L38E4       ; macroMATCHorSKIP (+$0A) to JP_ASK_WHAT10
        CALL    L3BBF           ; do Vector to EVALEXP
        LD      A,L
        CALL    L3BCE           ; do Vector to PNOTE tone for key in A
        JP      L2460           ; to GETCHAR to Get Next Command

; *** JP_ASK_WHAT10: ***
L38E4:  JP      L3B53           ; to StoreDEthenASK_WHAT?

; ****** PNOTE: SUBROUTINE TO PLAY A NOTE
; *** NOTE OUTPUT *** Play NOTE tone for key in A ***
L38E7:
        PUSH    HL
        PUSH    DE
        PUSH    AF
        LD      H,A
; *** PRWAIT: to Wait for previous parameters to be eaten ***
L38EB:  LD      A,(NEWTMR)      ; read NEW note TiMeR for next note
        AND     A
        JR      NZ,L38EB                ; (-$06) to PRWAIT
        LD      A,H
        CP      $63
        JR      Z,L3924                 ; (+$2e) to PNOTDV if 99 (ascii 'DIVIDE Sign')
        CP      $62
        JR      Z,L392B                 ; (+$31) to PNOTML if 98 (ascii 'MULTIPLY Sign')
        CP      '+'
        JR      Z,L392F                 ; (+$31) to PNOTPL if 43 ($2B) ascii 'PLUS Sign'
        CP      '-'
        JR      Z,L3932                 ; (+$30) to PNOTMN if 45 ($2D) ascii 'MINUS Sign'
        CP      '0'
        JR      Z,L3936                 ; (+$30) to PNOTZ if 48 ($30) ascii 'ZERO'
        LD      HL,L3950 + 7    ; Offset past DICKS MUSIC SYSTEM NOTE LOOKUP Table to DICKY + 7
; *** TSTOR: Tone STORe routine by A from table at HL ***
L3909:  SYSTEM  INDEXB          ; UPI INDEX Byte by A
        ;
        INC     A
        JR      Z,L391C                 ; (+$0e) to PNOTCL if -1 ($FF) for CLICK sound
        INC     A
        JR      Z,L3942                 ; (+$31) to ANSW if -2 ($FE) for NUMBER key
        DEC     A
        DEC     A
        LD      (MUZTON),A      ; write next note to MUSic TONe value
        LD      A,(DEVTEM)      ; read NT variable
        LD      (NEWTMR),A      ; write to NEW note TiMeR for next note
; *** PNOTCL: to Play NOTe as a CLick only ***
L391C:  XOR     A               ; set for normal notes
; *** PSHARP: to save Play SHARP (or flat) for next note ***
L391D:  LD      (SHARPF),A      ; write to music note SHARP/Flat indicator
; *** LINKB: LINK Back to return ***
L3920:  POP     AF
        POP     DE
        POP     HL
        RET

; *** PNOTDV: to Play next NOTe lower after a DiVide sign ***
L3924:  LD      A,OA1           ; 143 ($8F) for Down an octave
; *** PMOSC: to save Play Master OSCillator for next note ***
L3926:  LD      (MUZMO),A       ; write to MUSic Master Oscillator setting
        JR      L3920                   ; (-$0b) to LINKB to return

; *** PNOTML: to Play next NOTe higher after a MuLtiply sign ***
L392B:  LD      A,OA3           ; 35 ($23) for Up an octave
        JR      L3926                   ; (-$09) to PMOSC to Save it

; *** PNOTPL: to Play next NOTe sharp after a PLus sign ***
L392F:  LD      A,$01           ; Set for sharps
        DB      $11             ; does a LD  DE,$023E to Skip 2 bytes
; *** PNOTMN: to Play next NOTe flat after a MiNus sign ***
L3932:  DB      $3E             ; does a LD A,$02 to Set for flats
        DB      $02
        JR      L391D                   ; (-$19) to PSHARP to save it

; *** PNOTZ: to Play NOTe Zero routine ***
L3936:  LD      HL,MUZTMR       ; point to MUSic TiMeR
        LD      A,(DEVTEM)      ; read NT for TEMpo variable
        DI
        ADD     A,(HL)          ; add NT to MUSic TiMeR
        LD      (HL),A          ; save as new MUSic TiMeR
        EI
        JR      L3920                   ; (-$22) to LINKB to LINK Back

; *** ANSW: for Dick AiNSWorth's NUMBER Key music ***
L3942:  LD      A,(SHARPF)      ; read music note SHARP/Flat indicator
        SYSSUK  INDEXW          ; UPI INDEX Word by A [not loaded!]
        DW      L3950           ; ... Base Address = 14672 (DICKY)
        ;
        EX      DE,HL           ; Entry looked up into HL
        POP     AF              ; restore Number
        PUSH    AF
        SUB     '1'             ; Set for proper increment
        JR      L3909                   ; (-$47) to TSTOR for HL+A to HL

; ****** DICKY: for DICKS MUSIC SYSTEM NOTE LOOKUP Table
; note: does a 1-tick CLICK if set to $FF ***
L3950:
        DW      L395D           ; NORMAL note table

        DW      L396F           ; SHARPS note table

        DW      L3956           ; FLATS note table

; *** FLATS: for FLAT 1-8 TABLE, also NULL and ASCII VALUE NOTE TABLE 0 to 5 ***
L3956:
        DB      $64,$59,$4F,$4A,$42,$3B,$34

; *** NORMAL: for NORMAL 1-8 TABLE, also ASCII VALUE NOTE TABLE 6 to 12 & 13 (Carriage return) ***
L395D:
        DB      $5E,$54,$4A,$46,$3E,$37,$31
        DB      $FF             ; DICKY + 7 + CR

; ### conditional assembly ###
if VERSN = 0
; *** NOT TV=<Carriage Return>: routine [BLANKS in BRB1.0 !!] ***
        DB      $00,$00,$00,$00,$00
else ; ### in BRB1.1 ###
; *** TV=<Carriage Return>: routine ***
L3965:  LD      A,$0D
        JP      L3BC8           ; to Vector to TV=(NT) and RETurn
endif ; ##### end conditional #########

; *** SPPROUTCH: SPace PRinter OUTput CHaracter [new for BRB] stub ***
L396A:  LD      A,' '           ; 32 ($20) ascii 'SPACE'
        JP      L3E81           ; do PROUTCH to PRinter then OUTCH to VDM to continue

; *** SHARPS: for SHARP 1-8 TABLE, also ASCII VALUE NOTE TABLE 24 to 30 ***
L396F:
        DB      $59,$4F,$46,$42,$3B,$34,$2E

; Each Letter has its own Note offset DICKY + 7 + ASCII
        DB      $FF             ; ASCII 31 (Erase aka RUBOUT)

; 16 SYMBOLS from Space ! " # $ % & ' ( ) * + , - . /
        DB      $FF,$E1,$D4,$C8,$BD,$B2,$A8,$9F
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
L39BB:
        CALL    L2179           ; do RUNA to Prepare for tape input
        JP      L2460           ; to GETCHAR to Get Next Command

; ****** CLST300: for 300 baud TAPE verification (echos to Screen until :RETURN entered)
; *** Handle ":L.300" or <':' and LIST_token and "300"> (no token) Command routine ***
L39C1: ; aka TVLIST: to LIST the data on tape
        CALL    L2179           ; do RUNA to Prepare for tape input
L39C4:  CALL    L3BCB           ; do Vector to FKSCHKIO to read char
        CALL    L3BC8           ; do Vector to TV=(NT)
        JR      L39C4                   ; (-$08) loop until COLONRST

; ****** STARPRT: for 300 baud (serial ??) PRINTER output (any TV= also goes to Printer)
; *** Handle "*P." or <'*' and PRINT_token> (no token) Command routine ***
L39CC:
        LD      A,$06           ; for <KBD in, PRT out>
        DB      $01             ; does a LD BC,$023E instead of LD A,$02
; *** CPRT300: entry point for <COLONPRT and "300"> (any TV= also goes to 300 baud Tape) ***
L39CF:  DB      $3E             ; does a LD A,$02
        DB      $02             ; for <KBD in, TAP out>
        LD      (CHMODE),A      ; write a 6 or 2 to 300 baud tape status indicator
        JP      L2460           ; to GETCHAR to Get Next Command

; ****** COLONRUN: for 300 baud TAPE input (until end) then execute program
; *** Handle ":RUN" (but NOT ":R.") or <':' and RUN_token> (no token) Command routine ***
L39D7:
        CALL    L2179           ; do RUNA to Prepare for tape input
        LD      HL,NORMEM       ; point to [som] at $4000
        PUSH    HL
; *** INBLK300: to INput a BLocK, HL = store addr ***
L39DE:  PUSH    HL              ; store storage addr.
        CALL    L3BCB           ; do Vector to FKSCHKIO to read char
        POP     HL              ; restore storage addr.
        LD      (HL),A
        INC     HL
        BIT     7,L
        JR      Z,L39DE                 ; (-$0b) loop to INBLK300 until $4080 reached
        RET

; ****** TOUTCH: for 300baud Tape OUTput CHaracter in D subroutine ***
L39EA:
        LD      A,(CHMODE)      ; read 300 baud tape status indicator
        CP      $06
        JR      Z,L3A1E                 ; (+$2d) to OUTX1 if set to PRT out
        AND     00000010B       ; mask with $02 for TAP out
        RET     Z               ; conditional return if bit 1 is OFF
; *** OUT1: Handle TAPe or PrinTeR OUTput ***
L39F4:  LD      C,D             ; copy 8 bits of data
        RLC     C               ; make a start bit
; *** OUT2: loop until clock high ***
L39F7:  IN      A,(SW2)         ; read inport 18 ($12) for JOYSTICK #3
        AND     00000010B       ; mask with $02 for DOWN
        JR      Z,L39F7                 ; (-$06) to OUT2 while clock low
        LD      B,$0A           ; for 10 bits
; *** OUT3: loop here for count of ten ***
L39FF:  LD      A,$C0
; for WASTEIT1: timing loop to Give clock some time ***
L3A01:  DEC     A
        JR      NZ,L3A01                ; (-$03) to WASTEIT1 [since macro is not defined yet]
        DEC     B               ; count output bits
        RET     Z               ; conditional return ?? when done
        IN      A,(SW2)         ; read inport 18 ($12) for JOYSTICK #3
        LD      E,A             ; save old value
; *** OUT4: inner loop for ?? ***
L3A09:  IN      A,(SW2)         ; read inport 18 ($12) for JOYSTICK #3
        XOR     E               ; look for change in direction
        AND     00000010B       ; mask with $02 for bit 1
        JR      Z,L3A09                 ; (-$07) loop to OUT4 until CHANGE
        LD      A,E             ; unsave old value
        XOR     C               ; toggle with CHAR data
        AND     00000010B       ; mask with $02 for DOWN
        JR      Z,L3A18                 ; (+$02) skip to OUT5 if clock low
        IN      A,(SW2)         ; read inport 18 ($12) for JOYSTICK #3
; *** OUT5: prepare for next bit to send ***
L3A18:  SET     1,C             ; mark old bit as sent
        RRC     C               ; align next bit
        JR      L39FF                   ; (-$1f) loop to OUT3 for next bit

; *** OUTX1: *PRINT process just blocks tokens from printing ***
L3A1E:  LD      A,D
        CP      $68             ; 104 (ascii 'LIST_token')
        JR      C,L39F4                 ; (-$2f) to OUT1 if not word
        RET

; ****** CKHLDE: to ChecK HL and DE registers then COMPare them ***
L3A24:
        LD      A,H
        XOR     D
        JP      P,L3A2A         ; to COMP if same sign
        EX      DE,HL           ; else EXchange first
; ****** COMP: to COMPare HL and DE (but old A is lost) routine
; *** Return with Z for HL = DE, CARRY set if DE > HL ***
L3A2A:
        LD      A,H
        CP      D
        RET     NZ
        LD      A,L
        CP      E
        RET

; ****** ZONATNL: returns Z-flag set ON if char was a NL or ';' ***
L3A30:
        CP      ';'             ; 59 ($3B) ascii 'SemiColon'
        RET     Z               ; conditional return if found
L3A33:  CP      CR              ; 13 ($0D) ascii 'Carriage Return'
        RET

; ****** SKIPSPC: read and SKIP ahead until not a SPaCe routine
; *** return the first non-blank character in A and pointed to by DE ***
L3A36:
        LD      A,(DE)
        CP      ' '             ; 32 ($20) ascii 'SPACE'
        RET     NZ              ; exit when no more spaces to eat
        INC     DE
        JR      L3A36                   ; (-$07) loop

; ****** TSTCH: TEST CHARacter (match inline char or jump relative 2nd inline byte) routine
; used only in TSTC and TSTCC macros [taken straight from TinyBASIC RST $08 routine] ***
L3A3D:
        EX      (SP),HL         ; Get (caller+1)
        CALL    L3A36           ; do SKIPSPC to put first non-blank in A
        CP      (HL)            ; is A the same as Byte that follows Call ?
        INC     HL              ; Next location past match byte
        JR      Z,L3A4C                 ; (+$07) skip if found a match
        PUSH    BC              ; store BC
        LD      C,(HL)          ; else Get # of bytes to skip
        LD      B,$00
        ADD     HL,BC           ; and add next byte to HL
        POP     BC              ; restore BC
        DEC     DE              ; Stay stuck on non-match
; *** TC1: if a match, skip those bytes ***
L3A4C:  INC     DE              ; Next char.
        INC     HL              ; set RETurn address past number
        EX      (SP),HL         ; and return farther along
        RET

; ****** TSTNUM: Get possible (line) number and returns Number in HL
; note: way different than TinyBASIC TSTNUM routine ***
L3A50:
        LD      HL,$0000        ; load with NULL pointer
        LD      B,H
        TSTC    '!',L3A81       ; macroMATCHorSKIP (+$28) to TNM2 if not Bang
; *** TNM1: loop for up to four HEX numerals ***
L3A59:  LD      A,(DE)          ; Get character from USER's BASIC program or BUFFER
        CP      '0'
        RET     C               ; return if less than 48 ($30) ascii 'ZERO'
        CP      'G'
        RET     NC              ; return if greater than or equal 71 ($47) ascii 'G'
        CP      ':'
        JR      C,L3A69                 ; (+$05) skip if less than 58 ($3A) ascii 'COLON'
        SUB     $37             ; minus 55 to make remaining ASCII into 3 through 15
        CP      $0A             ; keep 10 through 15 (was 'A' through 'F') and
        RET     C               ; throw out 3 through 9 (was ';' through '@')
; didn't bail so stuff a HEX digit
L3A69:  AND     00001111B       ; mask with $0F (not needed ??)
        PUSH    AF
        LD      A,H
        AND     11110000B       ; mask with $F0
        JP      NZ,L3B90        ; to StoreDEthenASK_HOW? if already a fourth digit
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
        JR      L3A59                   ; (-$28) to TNM1 for next Hex digit

; *** TNM2: if not a Bang! then read up to five decimal numbers ***
L3A81:  CP      '0'
        RET     C               ; conditional return if less than 48 ($30) ZERO
        CP      ':'
        RET     NC              ; conditional return if greater than or equal 58 ($3A) COLON
        LD      A,11110000B     ; mask $F0 with H if > 15 there is no room for next digit
        AND     H
        JP      NZ,L3B90        ; to StoreDEthenASK_HOW? if already has 4096 or greater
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
        JP      P,L3A81         ; to TNM2 loop unless it went over 32767
        JP      L3B90           ; to StoreDEthenASK_HOW?

; ********* PRNSTRG: to PRiNt STRinG in DE (terminated by NULL) routine ***
L3AA7:
        SUB     A               ; zero accumulator
; *** PS1: called by QTSTG to Print the String (terminated by Delimiter in A) ***
L3AA8:  LD      B,A             ; B = Delimiter
; *** PS2: for each CHARacter in the String ***
L3AA9:  LD      A,(DE)          ; Get USER's BASIC character
        INC     DE              ; Increment USER's Program Counter
        CP      B               ; See if character is Delimiter (last character of line #)
        RET     Z               ; conditional return if so
        CALL    L3BC8           ; do Vector to TV=(NT)
        CP      CR              ; check for Carriage Return
        JR      NZ,L3AA9                ; (-$0b) loop to PS2 if not CR
        RET

; ****** QTSTG: check for a QuoTed "STrinG" (and Handle it) routine ***
L3AB5:
        TSTCC   $22,L3AC8       ; macroMATCHorSKIP (+$0E) to SINGLE unless quotes found
        LD      A,'"'           ; 34 ($22) ascii 'QUOTES' for Opening Quotes
; *** QT1: re-entry point for SINGLE ***
L3ABC:  CALL    L3AA8           ; do PS1 with Delimiter in A
        CP      CR              ; check for Carriage Return (ignore omitted Closing Quotes)
        POP     HL              ; unstore Return Address
        JP      Z,L243E         ; to RUNX1 if it was a CR
        INC     HL              ; else returns 2 bytes late If Found
        INC     HL
        JP      (HL)            ; to Return Address PLUS TWO

; *** SINGLE: QTSTG also works with 'single-quotes' as well ***
L3AC8:  TSTCC   $27,L3AD1       ; macroMATCHorSKIP (+$04) to stub unless opening apostrophe
        LD      A,"'"           ; 39 ($27) ascii 'APOSTROPHE'
        JR      L3ABC                   ; (-$15) to QT1 to continue

; *** if Not a '"' or "'" then RETurn stub ***
L3AD1:  RET

; ****** PRTCHS: to PRinT the CHaracter String in DE (until Ending position) routine ***
L3AD2:
        LD      A,E             ; read current position
        CP      B
        RET     Z               ; conditional return if reached B
        LD      A,(DE)          ; else read a CHARacter
        CALL    L3BC8           ; do Vector to TV=(NT)
        INC     DE              ; for next Character
        JR      L3AD2                   ; (-$0a) loop to PRTCHS

; ****** PRTNUM: to PRinT the NUMber in HL (padded to C digits) routine ***
L3ADC:
        PUSH    DE
        LD      DE,$00FF
        PUSH    DE
        LD      A,(DEVNBAS)     ; read Number BASe variable
        AND     00111111B       ; mask with $3F to strip top 2 bits
; ### conditional assembly ###
if VERSN = 0
        CP      $02             ; test for Base 2 [for BRB1.0 ??]
        JR      NC,L3AEC                ; (+$02) if at least 2
        LD      A,$0A           ; else force Base 10
; *** PN0: [up to Base 31 allowed ??] ***
L3AEC:  LD      E,A
        LD      D,$00
else ; ### in BRB1.1 ###
        LD      E,A
        CP      $10             ; 16 for HEXadecimal numbers (no Sign)
        LD      D,$00
        LD      B,$00
        JR      Z,L3AFA                 ; (+$0b) skip to PN1 if HEX Numbers
endif ; ##### end conditional #########
        LD      B,$00
        CALL    L29B4           ; do CHKSGN to CHecK SiGN of HL
        JP      P,L3AFA         ; skip to PN1 if Number is POSITIVE
        LD      B,'-'           ; else B = 45 ($2D) ascii 'MINUS Sign'
        DEC     C               ; because '-' takes up space
; *** PN1: on Sign or No Sign ***
L3AFA:  DEC     C
        PUSH    BC
; *** PN2: DIVide HL by 10 ***
L3AFC:  CALL    L299F           ; do JPtoDIVIDE HL by DE
        LD      A,B             ; Result 0
        OR      C
        JP      Z,L3B0B         ; to PN3 if Yes, we got all
        EX      (SP),HL         ; else No, save Remainder
        DEC     L               ; and Count Space
        PUSH    HL              ; HL is old BC
        LD      H,B             ; Move Result to BC
        LD      L,C
        JR      L3AFC                   ; (-$0f) loop to PN2 to Divide by 10

; *** PN3: We got all digits in the Stack ***
L3B0B:  POP     BC
; *** PN4: if Space Count NEGative, no leading Blanks ***
L3B0C:  DEC     C
        LD      A,C
        OR      A
        JP      M,L3B19         ; to PN5 if Sign is NEGATIVE
        LD      A,' '           ; else 32 ($20) ascii 'SPACE'
        CALL    L3BC8           ; do Vector to TV=(NT) SPOUTCH
        JR      L3B0C                   ; (-$0d) to PN4 for more

; *** PN5: to Print Sign ***
L3B19:  LD      A,B
        OR      A
        CALL    NZ,L3BC8        ; maybe do Vector to TV=(NT) - or NULL
        LD      E,L             ; Last Remainder in E
; *** PN6: to Check digit in E ***
L3B1F:  LD      A,E
        CP      $FF             ; -1 is flag for No more
        POP     DE              ; restore DE or pull Next from Stack
        RET     Z               ; if done conditional return
        ADD     A,'0'           ; plus 48 ($30) to make ASCII
        CP      ':'             ; Still less than a 58 ($3A) ?
        JR      C,L3B2C                 ; (+$02) skip to PN7 if '0' to '9'
        ADD     A,$07           ; No, make into 'A' to 'F'
; *** PN7: and Print the digit ***
L3B2C:  CALL    L3BC8           ; do Vector to TV=(NT)
        JR      L3B1F                   ; (-$12) to PN6 to go back for more

; ****** PRTLN: to PRinT the Line Number ***
L3B31:
        LD      A,(DE)          ; Get USER's BASIC char
        LD      L,A             ; Low order Line #
        INC     DE              ; Set BASIC to next byte
        LD      A,(DE)          ; Get USER's BASIC char
        LD      H,A             ; High order Line #
        INC     DE              ; Set BASIC to next byte
; ### conditional assembly ###
if VERSN = 0 ; in BRB1.0 ###
        LD      C,$02           ; Print 2 digit (minimum) Line #
else ; ### in BRB1.1 ###
        LD      C,$04           ; Print 4 [was 2 in HRBB] digit (minimum) Line #
endif ; ##### end conditional #########
        CALL    L3ADC           ; do PRTNUM to PRinT NUMber in HL
        LD      A,' '           ; 32 ($20) ascii 'SPACE'
        CALL    L3BC8           ; do Vector to TV=(NT)
        RET

; ****** "WHAT?<cr>" unterminated text string ***
L3B42:
        DB      'W','H','A','T','?',CR

; ****** "HOW?<cr>" unterminated text string ***
L3B48:
        DB      'H','O','W','?',CR

; ****** "SORRY<cr>" unterminated text string ***
L3B4D:
        DB      'S','O','R','R','Y',CR

; *** StoreDEthenASK_WHAT?: to Store Text Pointer then ASK "WHAT?<cr>" stub ***
L3B53:  PUSH    DE
; ****** ASK_WHAT?thenSTOP: to ASK "WHAT?<cr>" and then STOP routine ***
L3B54:
        LD      DE,L3B42
        JP      L3BD1           ; to Vector to DISPMSG to Handle ERROR Message

; ****** DISPMSG: DISPlays error MesSaGe string in DE (then STOP)
; vectors here after ASK_WHAT?, ASK_HOW?, or SAY_SORRY ***
L3B5A:
; ### conditional assembly ###
if VERSN = 0
        CALL    L32E4           ; do OUTPUTCR
else
        CALL    L3965           ; do TV=<cr>
endif ; ##### end conditional #########
        CALL    L3AA7           ; do PRNSTRG (NULL terminated)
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
        JP      Z,L21C0         ; to STOP if 0, just restart
        EX      DE,HL
        LD      A,(DE)          ; read hi byte of Line Number
        EX      DE,HL
        OR      A
        JP      M,L2B9C         ; to INPERR (redo input) if NEGATIVE
        CALL    L3B31           ; else do PRTLN to PRinT Line Number
        POP     BC              ; BC = Error Addr.
        LD      B,C             ; save lo byte for End of 'PRTCHS'
        CALL    L3AD2           ; do PRTCHS to PRinT CHaracterS
        LD      A,'?'           ; 63 ($3F) ascii 'QUESTION Mark'
        CALL    L3BC8           ; do Vector to TV=(NT) a '?'
        CALL    L3AA7           ; do PRNSTRG (remainder of Line)
        JP      L21C0           ; to STOP to continue

; *** StoreDEthenSAY_SORRY: Store Text Pointer then SAY "SORRY<cr>" stub ***
L3B89:  PUSH    DE
; ****** SAY_SORRYthenSTOP: SAY "SORRY<cr>" and then STOP subroutine ***
L3B8A:
        LD      DE,L3B4D
        JP      L3BD1           ; to Vector to DISPMSG to Handle ERROR Message

; *** StoreDEthenASK_HOW?: Store TEXT Pointer then ASK "HOW?<cr>" stub ***
L3B90:  PUSH    DE
; ****** ASK_HOW?thenSTOP: ASK "HOW?<cr>" and then STOP subroutine ***
L3B91:
        LD      DE,L3B48
        JP      L3BD1           ; to Vector to DISPMSG to Handle ERROR Message

; ************ VECTOR to Blue Ram BASIC 1.x execution start ***
L3B97:
        JP      L2014           ; to START to begin

; ### conditional assembly ###
if VERSN = 0
; TXT: pointer at $3B9A in ROM !! [cannot be changed in BRB1.0] !!
L3B9A:    ; word start of TeXT area [sot] pointer (fixed at $6000)
        DW      EXTMEM          ; burned as start of EXTended MEMory

; ENDTXT: pointer at $3B9A in ROM !! [cannot be changed in BRB1.0] !!
L3B9C:  DW      DFTLMT          ; burned as $6C1E DeFault Text area LiMiT
else
; L3B9A: [Not used] OLD_TXT: in ROM !! [was TXT: !! Now at $6FFC above System Stack]
        DW      EXTMEM           ; burned as $6000 for start of EXTended MEMory

; L3B9C: [Not used] OLD_ENDTXT: [was ENDTXT: !! Now in RAM at $6FFE above Stack]
        DW      DFTLMT           ; burned as $6C1E for DeFault Text area LiMiT
endif ; ##### end conditional #########

; *** Null Function vector at Start of NLthenSTOP subroutine ***
L3B9E:  RET                     ; Null RETurn
        DB      $00,$00         ; reserved for JP address

; *** User Hook vector to CHK4BGP then continue to KEYBOARD SCAN routine [new for BRB] ***
L3BA1:  JP      L3E65           ; to CHK4BGP to CHecK for BackGround Proccess flag set

; *** Null Function vector at End of LPINT routine ***
L3BA4:  RET                     ; Null RETurn
        DB      $00,$00         ; reserved for JP address

; *** Null Function vector at Start of STOP routine ***
L3BA7:  RET                     ; Null RETurn
        DB      $00,$00         ; reserved for JP address

; *** User Hook vector to MVDN routine *** [only used once ??]
L3BAA:  JP      L2347           ; to MVDN to MoVe a block DowN

; *** User Hook vector to MVUP routine *** [not used ??]
; L7BAD:
        JP      L233D           ; to MVUP to MoVe a block UP

; *** Null Function vector at Start of FNDLN routine ***
L3BB0:  RET                     ; Null RETurn
        DB      $00,$00         ; reserved for JP address

; *** User Hook vector to FDCMDTKN routine ***
L3BB3:  JP      L23D2           ; to FDCMDTKN to FinD a CoMmandD ToKeN

; *** User Hook vector to GetNextCommand to Get Next Command routine ***
L3BB6:  JP      L2466           ; to GetNextCommand routine

; *** User Hook vector to LASTTOK following CMNDTBL TOKTXT table
; note: hook a User TOKTXT here or continue with NOTACMD After Command Not found ***
L3BB9:  JP      L2BFC           ; to NOTCMD (if NOT a CoMmanD) routine

; *** User Hook vector to LASTFUNC following FUNCTXT or GRTARTHN table
; note: hook a User FUNCTXT here or continue with NOTAF After Function Not found ***
L3BBC:  JP      L2660           ; to NOTFUNC (if NOT a FUNCtion) routine

; *** User Hook vector to EVALEXP routine ***
L3BBF:  JP      L3CCE           ; to EVALEXP to EVALuate EXPression

; *** Null Function vector at Start of ALPHAorTOKEN routine ***
L3BC2:  RET                     ; Null RETurn
        DB      $00,$00         ; reserved for JP address

; *** Null Function vector at Start of CLEAR routine ***
L3BC5:  RET                     ; Null RETurn
        DB      $00,$00         ; reserved for JP address

; *** User Hook vector to TV=(NT) routine ***
L3BC8:  JP      L3E70           ; to TV=(NT) and RETurn

; *** User Hook vector to FKSCHKIO Wrapper around CHKIO routine ***
L3BCB:  JP      L3FCC           ; to read FULL KEYBOARD SCAN char from KB or Tape

; *** User Hook vector to PNOTE to Play NOTE routine ***
L3BCE:  JP      L38E7           ; to PNOTE to continue

; *** User Hook vector to DISPMSG to Handle ERROR Message routine ***
L3BD1:  JP      L3B5A           ; to DISPlay MesSaGe "WHAT?", "HOW?", or "SORRY"

; *** Null Function vector at Start of WHATSU routine ***
L3BD4:  RET                     ; Null RETurn
        DB      $00,$00         ; reserved for JP address

; ****** OLD_KEYBOARD: to scan the KEYBOARD for input ***
; L3BD7: ?? Not used ??
        IN      A,($E1)         ; read inport 225
        AND     $02
        RET     Z
        IN      A,($E0)         ; read inport 224
; *** KEYBD1: to scan the KEYBOARD for input ***
L3BDE:  AND     01111111B       ; mask $7F to strip top bit
        CP      ' '             ; check for 32 ($20) ascii 'SPACE'
        JR      NC,L3BF4                ; (+$10) to ADDKEYB if greater than 'RUBOUT'
        CALL    L3E3C           ; do SKIPCTRL stub [was LD C,A; LD B,$00]
        LD      HL,L3C09        ; [else] point at Keyboard COMMAND Token table
        ADD     HL,BC           ; and translate $00 to $1F into TOKENs
        LD      A,(HL)
        AND     A
        JR      NZ,L3BF4                ; (+$05) to ADDKEYB if not ZERO
        INC     A
        LD      (HALTFLG),A     ; write a 1 to HALT flag for "HALT"
        RET

; ****** ADDKEYB: to ADD a CHARacter into the KEYboard ring Buffer ***
L3BF4:
        LD      E,A
        LD      HL,(KEYBIN)     ; read both KEYboard Buffer INdexes
        LD      A,L
        CALL    L3867           ; do RAMPKB to adjust KEYBIN pointer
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
L3C09:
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
        DB      RUBOUT          ; [US]  <CTRL + _> = backup [Not Divide ??]

; ************ Start of new code [exclusive to Blue Ram Basic] ***
; another macro

WASTEIT MACRO  TIME, ?LAB       ; was WASTE[TIME,%LAB]= originally
        LD      A,TIME
?LAB    DEC     A
        JR      NZ,?LAB
        ENDM

; ********* RPL: to RePLace a String or change a Line Number (Delimiter is NOT defined)
; *** Handle "RPL" (no token) Command routine *** [new for BRB] ***
L3C29:
        CALL    L3BBF           ; do Vector to EVALEXP
        CALL    L3A36           ; do SKIPSPC to Read next Character
        CP      CR              ; look for ascii Carriage Return
        JP      Z,L2460         ; to GETCHAR to Get Next Command if CARR RET
        PUSH    DE              ; store Text pointer 1
        CALL    L223C           ; do FNDLN to find wanted Line Number
        JP      NZ,L3B91        ; to ASK_HOW?thenSTOP if Line Not found
        POP     HL              ; unstore as Text pointer 2
        LD      A,(HL)          ; check first two bytes against each other
        INC     HL              ; Text pointer 2 + 1
        CP      (HL)
        JR      NZ,L3C87                ; (+$46) skip if Not the same character
        CP      CR              ; are both 13 ($0D) ascii 'Carriage Return'?
        EX      DE,HL           ; swap Text Pointers
        JR      Z,$3C4F                 ; (+$09) skip to ?? + 1 if double CR CR ??
; change Line Number and RE-ORDER Program in TXT area ***
        PUSH    HL              ; store Text pointer 1 again
        XOR     A
        INC     DE              ; Text pointer 2 + 2
        CALL    L3BBF           ; do Vector to EVALEXP to get NEW Line Number
        LD      A,H             ; and make sure it is not Zero
        OR      L
; *** JPtoStoreDEthenASK_HOW?: if Zero stub ***
L3C4E:  JP      Z,L3B90         ; to StoreDEthenASK_HOW? if ZERO flag is set
        XOR     A               ; clear Carry
        POP     DE              ; restore Text pointer 1
        PUSH    HL              ; store Text pointer 1 again
        SBC     HL,HL           ; result = 0
        PUSH    DE              ; re-store Text pointer 1
        CALL    L2259           ; do FNDNXT (DE + 2 then LooK for next CR)
        POP     HL              ; restore Text pointer 1
        EX      DE,HL           ; now DE = Start of Line, HL = End of Line
        LD      BC,BUFFER       ; point at 160 character line BUFFER
        PUSH    DE              ; re-store Text pointer 1
        CALL    L233D           ; do MVUP to MoVe a block (UP) into BUFFER
        POP     DE              ; re-restore Text pointer 1
        PUSH    BC              ; store End of BUFFERed Line
        SBC     HL,HL           ; result = 0 ??
        CALL    L3C77           ; do DELETE the OLD Line
        PUSH    BC              ; store New TXTUNF End of Program + 2 pointer
        POP     HL              ;  and read it into HL
        LD      (TXTUNF),HL     ; save TeXT UNF [eop + 2] pointer ?? just saved it ??
        POP     BC              ; restore End of BUFFERed Line
        POP     HL              ; re-restore Text pointer 1
        LD      DE,BUFFER + 2   ; point at 2nd word in Line BUFFER
        JP      L21F0           ; to XXST4 to re-insert as NEW Line ??

; *** DELETE: to set pointers to use MVUP ***
L3C77:  PUSH    DE              ; re-store Text pointer 1
        CALL    L2259           ; do FNDNXT (DE + 2 then LooK for next CR)
        POP     BC              ; re-restore Text pointer 1
; *** RPLDEL: use MVUP to MoVe UP everything through TXTUNF ***
L3C7C:  LD      HL,(TXTUNF)     ; read TeXT UNF [eop + 2] pointer
        CALL    L233D           ; do MVUP to MoVe a block UP
        LD      (TXTUNF),BC     ; save TeXT UNF [eop + 2] pointer
        RET

; find first instance of String to change (then second Delimiter) and String to change to ***
L3C87:  CP      CR              ; is second character 13 ($0D) ascii 'Carriage Return'?
        JR      Z,L3C4E                 ; (-$3d) to JPtoStoreDEthenASK_HOW? if found
        LD      C,A             ; save Delimiter
        INC     DE              ; past first Delimiter
; *** RPLOUT: OUTter loop to check eack location in BUFFER ***
L3C8D:  PUSH    HL              ; store Text pointer 2
        INC     DE
        PUSH    DE              ; store Text pointer 1 + 1
; *** RPLIN: INner loop for each Search CHARacter ***
L3C90:  LD      A,(HL)          ; get next Letter from BUFFER
        CP      C               ; Compare to Delimiter
        CALL    NZ,L3A33        ; do ZONATNL+3 if Not Second Delimiter
        JR      Z,L3CA5                 ; (+$0e) to RPLFND if ON A NL (not semi) or Delimiter
        LD      A,(DE)          ; get next Letter in Program
        CP      CR              ; 13 ($0D) ascii 'Carriage Return'
        JR      Z,L3C4E                 ; (-$4e) to JPtoStoreDEthenASK_HOW? if ON A CR
        CP      (HL)            ; Compare to next Search Character
        INC     HL
        INC     DE
        JR      Z,L3C90                 ; (-$11) to RPLIN if Letter matched Search character
        POP     DE              ; else mismatch, restore Text pointer 1
        POP     HL              ; restore Text pointer 2
        JR      L3C8D                   ; (-$18) loop to RPLOUT to Search next location

; *** RPLFND: Matching String FouND ***
L3CA5:  POP     BC
        EX      (SP),HL
        PUSH    BC
        CALL    L3C7C           ; do RPLDEL to MoVe UP everything through TXTUNF
        POP     DE
        POP     HL
        LD      A,(HL)
        CP      CR              ; look for CARR RET
; *** JPtoRSTART: if CR found ***
L3CB0:  JP      Z,L21C3         ; to RSTART if ZERO flag is set ??
        PUSH    HL
        XOR     A
; *** RPLLOP: to look for end of Line ***
L3CB5:  INC     HL
        PUSH    AF
        LD      A,(HL)
        CP      CR              ; 13 ($0D) ascii 'Carriage Return'
        JR      Z,L3CC0                 ; (+$04) if CR found
        POP     AF
        INC     A
        JR      L3CB5                   ; (-$0b) loop to RPLLOP

; *** RPLEND: END of String found ***
L3CC0:  POP     AF
        JR      Z,L3CB0                 ; (-$13) to JPtoRSTART if CR found
        EX      (SP),HL
        INC     HL
        PUSH    HL
        PUSH    BC
        PUSH    BC
        POP     HL
        PUSH    DE
        POP     BC
        JP      L221E           ; to XXST6 to continue ??

; ****** EVALEXP: to EVALuate an EXPression Left-to-Right and Recursive routine
; note: <expr> is <expr1> [REL.OP <expr1> [...] optional] lowest Hierarchy
;      <expr1> is [+/-] <expr2> [+ or - <expr2> [...]]   mnemonic "Aunt Sally"
;      <expr2> is <expr3> [* or / <expr3> [...]]   "My Dear" is highest Hierarchy except for
;      <expr3> is <Variable> or @(<expr>); <FUNCtion> or FUNCtion(<expr>); (PARN) or just number ***
L3CCE:
        CALL    L25B7           ; do EVALEXP1 for 2nd <expr1>
        PUSH    HL              ; store <expr1> value
        LD      HL,L26DA        ; point at RELative OPerations MATHTOK Text Table
        JP      L2402           ; to EXEC to Search for a match, else AFTERMATH (POP HL; RET)

; ****** GRTARTHN: [Not a REL.OP] Handle GReaTAR THeN (sic) for Look Up address of Line Number ***
L3CD8:
        CALL    L3A36           ; do SKIPSPC to Read next Character
        CP      '>'             ; is it 62 ($3E) ascii 'Greater Than'?
        RET     NZ              ; RETurn if NOT equal '>' for LOOKUP symbol
        POP     HL
        INC     DE
        CALL    L3BBC           ; do Vector to NOTFUNC (After FUNCtion NOT found)
        PUSH    DE
        PUSH    BC
        CALL    L223C           ; do FNDLN to FiND a Line Number
        POP     BC
        POP     HL
        EX      DE,HL
        INC     HL
        INC     HL
        JP      NZ,L3B90        ; to StoreDEthenASK_HOW? if Line Number Not found
        EX      (SP),HL
        LD      A,L
        CP      $63             ; 99 (ascii 'DIVIDE Sign')
        JR      Z,L3CF9                 ; (+$03) to GTRET if found
        XOR     A
        EX      (SP),HL
        RET

; *** GTRET: for GrtarThn RETurn ***
L3CF9:  POP     HL
        RET

; *** WRZERO: WRites one-half cycle of ZERO-bit (1/2400 sec.) as SHORT pulse ***
L3CFB:  LD      A,00010001B           ; $11 (also 17 for delay) Bits 0 and 4 hi
        JR      L3D01                   ; (+$02)

; *** WRONE: WRites one-half cycle of ONE-bit (1/1200 sec.) as LONG pulse ***
L3CFF:  LD      A,00100100B     ; $24 (also 36 for delay) Bits 2 and 5 hi
L3D01:  OUT     ($98),A         ; Out 36 to port 152 to change its state [for BANG1]
; then WASTEIT2 (can't use macro here)
L3D03:  DEC     A
        JR      NZ,L3D03                ; (-$03) to WASTEIT2 until done
        OUT     ($88),A         ; Out 00 to port 136 [for BANG0]
        RET

; *** LEADER: clobbers BC and A to write out some leader ***
L3D09:  LD      B,$0F           ; for BC = $0F00 ~ $0FFF approx 3 secs
; loop for 15 ??
L3D0B:  LD      A,$20           ; delay (not ' ' SPACE)
; *** WASTEIT3: timing loop and
; LEADER1: to write out some trailer ***
L3D0D:  DEC     A
        JR      NZ,L3D0D                ; (-$03) loop for WASTEIT3 timing
        NOP                     ; fine tuning
        CALL    L3CFF           ; do WRONE (leader/trailer is all ones)
        DEC     BC
        LD      A,B
        OR      C
        JR      NZ,L3D0B                ; (-$0e) loop until BC = 0 ?? for 3840 ~ 4095 ??
        LD      A,$1A
; *** WASTEIT4: timing loop counter and exit point for WRE ?? ***
L3D1B:  DEC     A
        JR      NZ,L3D1B                ; (-$03) to WASTEIT4 for timing
        RET

; *** OUTBYT: clobbers A, BC ***
L3D1F:  LD      C,A             ; get char from A
        ADD     A,B             ; add checksum accum
        LD      B,$03
L3D23:  DJNZ    L3D23                   ; (-$02) to HERE for brief Timing loop
        LD      B,A
        PUSH    BC              ; store checksum
        CALL    L3CFB           ; do WRZERO to write START bit
        LD      A,$0E
        LD      B,$08
; *** WASTEIT5: timing loop counter ***
L3D2E:  DEC     A
        JR      NZ,L3D2E                ; (-$03) to WASTEIT5 for timing
; *** WRL: loop here ***
L3D31:  SCF
        RR      C               ; get bit, insert 1 for STOP
        JR      C,L3D3F                 ; (+$09) to WR1 write one if one
        CALL    L3CFB           ; else do WRZERO write zero
        LD      A,$0C           ; 12 for SHORT delay
        JR      L3D3D                   ; (+$00) to NXT ??
; *** NXT: ?? would have come here anyway ??
L3D3D:  JR      L3D44                   ; (+$05) skip to WRE

; *** WR1: WRite a ONE and set timing for second half ***
L3D3F:  CALL    L3CFF           ; do WRONE write one-bit
        LD      A,$20           ; 32 for LONG delay
; *** WRE: timing loop counter for second-half of cycle ***
L3D44:  DEC     A
        JR      NZ,L3D44                ; (-$03) to WRE for timing
        DJNZ    L3D31                   ; (-$18) to WRL till 8 bits done
        POP     BC              ; restore checksum
        CALL    L3CFF           ; do WRONE write a one bit for STOP
        LD      A,$17
        JR      L3D1B                   ; (-$36) to WASTEIT4 then RETurn

; ****** INBIT: read tape, but first check for Abort Load key ***
L3D51:
        IN      A,(HLTPORT)     ; read inport 21 ($15) for KEYPAD column 3
        RRCA
        JP      C,L209F         ; to NLthenSTOP if HALT is pressed
        IN      A,($A1)         ; 161 get PORT B for Keyboard Strobe
        XOR     E               ; check for change
        RRCA                    ; Rotate bit 0 into CARRY
        JR      NC,L3D51                ; (-$0c) to INBIT loop if no change
        WASTEIT $17             ; macroWASTEIT timing loop
        IN      A,($A1)         ; 161 get PORT B
        AND     00000001B       ; mask with $01
        CP      E
        LD      E,A
        RET     Z               ; on LONG pulse for a 0
        SCF                     ; flag SHORT pulse for a 1
        RET

; ****** INCHAR: INput a CHARacter from tape (Clobbers A, BC, DE)
;  returns NZ if no timeout, Z if timeout, CHAR INC ***
L3D6B:
        IN      A,($A1)         ; 161 get PORT B
        AND     $01
        LD      E,A             ; prime the pump
        LD      BC,$0810        ; for 8 bits, 16 = timeout factor
; *** SBW: ?? ?? Wait loop ***
L3D73:  CALL    L3D51           ; do INBIT from tape to wait for START Bit
        JR      NC,L3D7C                ; (+$04) if LONG pulse seen
        DEC     C
        JR      NZ,L3D73                ; (-$08) to SBW loop if not timeout yet
        RET                     ; with Z flag set

; *** GETL: to GET Length of pulse ?? ***
L3D7C:  CALL    L3D51           ; do INBIT
        CALL    C,L3D51         ; do INBIT again to get another 1
        RR      C               ; Rotate CARRY into CHARacter byte
        DJNZ    L3D7C                   ; (-$0a) to get 8 BITS
        LD      A,C             ; update CHECKSUM
        ADD     A,D
        LD      D,A
        DEC     B               ; set non-zero
        LD      A,C             ; return CHARacter value
        RET

; *** COLONS:, COLONH:, or COLONT: to check for next ARGument subroutine
; from ":I.", ":L.", or ":P." routines *** [why does this have three different names ??] ***
L3D8C:  CALL    L3A36           ; do SKIPSPC to Read next Character
        CALL    L3A30           ; do ZONATNL to check for No Starting address
        JR      Z,L3D9F                 ; (+$0b) to COLONTXT if on ';' or CR
        CALL    L285A           ; do CHKSTRNG to test for Variable
        JR      C,L3DA4                 ; (+$0b) to CHK300 if Not a Variable
        OR      $01             ; else flag non-zero for a valid location
; *** COLONEND: [NOT SENtinel WAIt routine ??] ***
L3D9B:  DI
        SYSSUK  EMUSIC          ; UPI End playing MUSIC
        ;
        RET

; *** COLONTXT: use TXT for STARTing Address (if ';' or CR found) stub ***
L3D9F:  LD      HL,(TXT)        ; read current [sot] in $6FFC
        JR      L3D9B                   ; (-$09) to COLONEND

; *** CHK300: on Not a Variable, is it 300 baud [new for BRB] ***
L3DA4:  CALL    L3BBF           ; do Vector to EVALEXP
        DEC     H               ; expecting a 1 for 1*256 + 44 = 300
        JR      NZ,L3DAD                ; (+$03) skip to NOT300 if $01 Not found
        LD      A,L
        CP      $2C             ; now expecting the 44 remainder
; *** NOT300: to ERROR if Not 300 exactly ***
L3DAD:  JP      NZ,L3B90        ; to StoreDEthenASK_HOW? if $012C NOT found
        TSTCC   COMMA,L3DB5     ; macroMATCHorSKIP (+$00) then eat it
L3DB5:  SCF                     ; flag "300" or "300," identified
        RET

; ****** SENWAI: SENtinel WAIt from tape routine ***
L3DB7:
        CALL    L3D6B           ; do INCHAR
        JR      Z,L3DB7                 ; (-$05) to SENWAI if No byte yet
        CP      $A5             ; 165 for SENtinel
        JR      NZ,L3DB7                ; (-$09) to SENWAI if Not Sentinel byte
        LD      D,A
        RET

; ****** COLONINP: for 300/2000 baud TAPE input (data block on Tape copied to memory)
; *** Handle ":I." (Not just ":IN.") or <':' and INPUT_token> (no token) Command routine ***
L3DC2:
        CALL    L3D8C           ; do COLONS
        JP      C,L39BB         ; to CINP300 if CARRY flag is set
        PUSH    DE
        CALL    L3DB7           ; do SENWAI to WAIt for SENtinel
; *** INBLK: Loop to grab chars and store 'em ***
L3DCC:  CALL    L3D6B           ; do INCHAR to Read CHARacter from tape
        JR      Z,L3DD5                 ; (+$04) if ZZEOT if no more
        LD      (HL),A
        INC     HL
        JR      L3DCC                   ; (-$09) loop to INBLK

; *** ZZEOT: exit point for INBLK and TVLLNK ***
L3DD5:  RET     M
        INC     D               ; CHECKSUM should have been $FF
        JR      Z,L3DDE                 ; (+$05) skip if ZERO flag is set ??
        LD      A,'?'           ; 63 ($3F) ascii 'QUESTION Mark'
        CALL    L3BC8           ; do Vector to TV=(NT)
L3DDE:  JR      L3E30                   ; (+$50) to finish

; ****** COLONLST: for 300/2000 baud TAPE verification (silently computes checksum until end)
; *** Handle ":L." or <':' and LIST_token> (no token) Command routine *** displays '?' if bad ***
L3DE0: ; aka TVLIST: to LIST the data on tape
        CALL    L3D8C           ; do COLONH
        JP      C,L39C1         ; to CLST300 if CARRY flag is set
        PUSH    DE
        CALL    L3DB7           ; do SENWAI to WAIt for SENtinel
; *** TVLLNK: to Prepare for tape input [does most of VERIFY now as well] ***
L3DEA:  CALL    L3D6B           ; do INCHAR
        JR      NZ,L3DEA                ; (-$05) to TVLLNK if ZERO flag cleared ??
        JR      L3DD5                   ; (-$1c) to ZZEOT

; ****** COLONPRT: for 300/2000 baud TAPE output (with or without Start and Size given)
; *** Handle ":P." or <':' and PRINT_token> (no token) Command routine ***
L3DF1:
        CALL    L3D8C           ; do COLONT
        JP      C,L39CF         ; to CPRT300 if CARRY flag is set
        JR      Z,L3E35                 ; (+$3c) to ?? if ZERO flag is set ??
        PUSH    HL              ; store Starting LOCation
        LD      A,(DE)
        CP      COMMA           ; 44 ($2C) ascii 'Comma'
        EI
        JR      NZ,L3DAD                ; (-$53) if ZERO flag cleared ??
        INC     DE
        CALL    L3BBF           ; do Vector to EVALEXP
        DI
        SYSSUK  EMUSIC          ; UPI End playing MUSIC
        ;
        ADD     HL,HL           ; convert Size word to bytes
        EX      DE,HL
        EX      (SP),HL         ; store DE on Stack instead
        EX      DE,HL
; *** DMP2TAPE: : entry point for :PRINT with DE = Start, HL = Size
; This sets up the BR tape interface for output (:PRINT or :LIST) ***
L3E0B:  LD      A,00000001B     ; $01 for Bit 0 OUTput, all others INput
        OUT     ($A3),A         ; Out 01 to port 163 to setup Port(B)
        CALL    L3D09           ; do LEADER to write out some leader
        LD      A,$A5
        CALL    L3D1F           ; do OUTBYA to write SENTINEL to tape
; *** OBL: Output Block Loop ***
L3E17:  LD      A,(DE)
        CALL    L3D1F           ; do OUTBYA to "TWEEDLE" a byte to tape
        INC     DE              ; bump block ptr
        DEC     HL              ; decrement block size
        LD      A,H
        OR      L
        JR      NZ,L3E17                ; (-$0a) to OBL loop end yet?
        LD      A,B             ; output checksum
        CPL                     ; ComPLement for later test
        CALL    L3D1F           ; do OUTBYA to write checksum to tape
        LD      B,$02           ; length of trailer = approx 0.4 secs ??
        LD      A,$06           ; for timing loop set to 6 ??
        CALL    L3D0D           ; do LEADER1 to write out some TRAILER
        XOR     A
        OUT     ($A3),A         ; 163 set PORT(B) as INPUT only device.
L3E30:  POP     DE
        EI
L3E32:  JP      L2460           ; to GETCHAR to Get Next Command

; *** for :PRINT %(loc), size ??
L3E35:  PUSH    DE
        EX      DE,HL
        LD      HL,$0D08
        JR      L3E0B                   ; (-$31) to DMP2TAPE Outputer

; ****** SKIPCTRL: SKIP ConTRoL bytes translate if set [new for BRB] stub ***
L3E3C:
        LD      C,A             ; replace these
        LD      B,$00
        LD      HL,BRBMODE      ; point at NT hi byte [new for BRB]
        BIT     0,(HL)          ; if set ASCII $00 to $1F yield the actual CTRL characters,
        RET     Z               ; else return and do ConTRoL bytes lookup.
        JP      L3FC0           ; to POPHLthenADDKEYB directly to continue

; ****** PLAY: to PLAY at Location (or to STOP PLAYing) a music score routine
; *** Handle "PL." or "PLAY" (no token) Command routine *** [new for BRB] ***
L3E48:
        CALL    L3A36           ; do SKIPSPC to Read next Character
        CALL    L285A           ; do CHKSTRNG to test for Variable
        JR      NC,L3E54                ; (+$04) to PLAYIT if a MEMORY location given
        SYSSUK  EMUSIC          ; UPI End playing MUSIC
        ;
        JR      L3E32                   ; (-$22) to Get Next Command

; ****** PLAYIT: to PLAY a music score routine ***
; [new for BRB ??]
L3E54:
        PUSH    HL
        LD      HL,BRBMODE      ; point at NT hi byte [new for BRB]
        SET     6,(HL)          ; regular Arcade background processor will operate off of the screen interrupt.
        POP     HL
        LD      A,11000000B     ; $C0 for Voice A only (to start off)
        LD      IX,(ENDTXT)     ; point MUZSP to current [eot] in $6FFE
        SYSTEM  BMUSIC          ; UPI Begin playing MUSIC
        ;
        JR      L3E32                   ; (-$33) to Get Next Command

; ****** CHK4BGP: CHecK for BackGround Proccess then continue to KEYBOARD SCAN stub ***
L3E65:
        LD      A,(BRBMODE)     ; read NT hi byte [new for BRB]
        BIT     5,A             ; if set another user-defined background processor has been established.
        CALL    NZ,BGPROC       ; user background process interpreter linkage vector at $6DCF in RAM
        JP      L3FD9           ; to KEYBOARD to continue

; ****** TV=(NT): to Handle TOKens and Output Character to (PRinTer and) TV Screen routine ***
L3E70:
        CP      $68             ; 104 (ascii 'LIST_token') for TOKENs
        PUSH    HL
        CALL    L3EEF           ; do LD HL,BRBMODEthenCHECKTOK [new for BRB ??]
        JR      C,L3E7A                 ; (+$02) if CHARacter < 128 ?? always
        BIT     1,(HL)          ; if set the printer will print lower case characters
L3E7A:  CALL    NZ,L3E9D        ; do PRTOUT if bit set, else convert to token words.
        POP     HL
        JP      L32E6           ; to OUTPUT to continue with Output

; ****** PROUTCH: check if PRinter is on, else just OUT CHar it [new for BRB ??] stub ***
L3E81:
        LD      HL,BRBMODE      ; point at NT hi byte [new for BRB]
        BIT     1,(HL)          ; if set printer will print lower case characters as opposed to token “words”.
        CALL    Z,L3E9D         ; do PRTOUT if enabled
        JP      L3323           ; to OUTCH to VDM to continue

; *** SCONorTOK: return if SCreen is ON, else return if TOKen [new for BRB ??] stub ***
L3E8C:
        LD      HL,BRBMODE      ; point at NT hi byte [new for BRB]
        BIT     4,(HL)          ; if set disables screen printing as well as the associated sound.
        LD      HL,DEVCWIN      ; point at Character WINdow block [replaced]
        RET     Z
        CP      $68             ; 104 (ascii 'LIST_token') for TOKENs
        CALL    L3EF2           ; do CHECKTOK
        RET     NC              ; conditional return if TOKen found
        JR      L3EF7                   ; (+$5a) to PopHLthenVDMDON to quit

; *** PRTOUT: to PRint an OUTput CHaracter to PRINTER if on subroutine ***
L3E9D:  PUSH    AF              ; has TV char
        BIT     3,(HL)          ; has NT hi byte [new for BRB]
        JR      Z,L3ED4                 ; (+$32) to OutPutCHARacter if ZERO flag is set ??
        DI                      ; disable interupts
        LD      A,00100000B
        OUT     ($A1),A         ; write a 32 ($20) to outport 161. Make PORT(B) bit 5 only an OUTPUT
        OUT     ($A3),A         ; write a 32 ($20) to outport 163. Set PORT(B) bit 5 to HI (others are inputs)
; loop here until ?? forever ??
L3EA9:  IN      A,($A1)         ; read inport(B) of 8154 (bit 5 reflects output)
        CP      11000000B       ; Look for 192 ($C0) all 0's except bit 6 and bit 7
        JR      NC,L3EC6                ; (+$17) to ?? if bit 6 and bit 7 HI for ??
        RLCA                    ; Rotate bit 7 into bit 0 and carry
        JR      NC,L3EBE                ; (+$0c) if Bit 7 was cleared ??
        LD      A,$FF
        OUT     ($A2),A         ; out FF to port 162. This configures ALL bits of PORT(A) as an OUTPUT device.
        POP     AF              ; if positive ret to 3E7D ?? say what ??
        PUSH    AF
        OUT     ($A0),A         ; out FF to port 160. This is PORT(A) of the 8154 set up for ALL bits HI.
        OUT     ($8D),A         ; out FF to port 141. This is PORT(B) bit 5. It is set to zero. (turns it OFF)
        OUT     ($9D),A         ; out FF to port 157. This is PORT(B) bit 5. It is set to one. (turns it ON)
L3EBE:  XOR     A
        OUT     ($A2),A         ; out 0 to port 162. This configures PORT(A) for all bits as input.
        OUT     ($A3),A         ; out 0 to port 163. This configures PORT(B) for all bits as input.
        EI                      ; enable interupts
        JR      L3ED4                   ; (+$0e) to OutPutCHARacter

L3EC6:  IN      A,(HLTPORT)     ; read inport 21 ($15) to acc. This checks the BLUE column.
        RLCA                    ; [should be RRCA ??] Why do this command? The highest bit set here is 5.
        JR      NC,L3EA9                ; (-$22) How can the Carry flag ever get set? ??
        XOR     A               ; so never gets here ??
        OUT     ($A2),A         ; out 0 to port 162. This configures PORT(A) for all bits as INPUT.
        OUT     ($A3),A         ; out 0 to port 163. This configures PORT(B) for all bits as INPUT.
        EI                      ; enable interupts
        JP      L209C           ; to UNHALTthenLFthenSTOP to continue ??

; ****** OPCHAR: to OutPut CHARacter (nothing to do with OP user expansion hook) ***
L3ED4:
        BIT     2,(HL)
        CALL    NZ,OUTCH        ; do Usr opt char trp lnk vec at $6DD8 in RAM
        POP     AF
        RET

; ****** DATAVECT: VECTOR to JUMP to Handle DATA Command ?? [new for BRB for following routines]
; *** Handle "D." or DATA_token Command Vector ***
L3EDB:
        CALL    L27AC           ; do Handle DATA Command
        JP      L2460           ; to GETCHAR to Get Next Command

; ****** EVALEXPthenCHECKforCOMMA: do Vector to EVALEXP then CHECK for a COMMA and if found get DATA
; *** used instead of a regular Vector to EVALEXP in GOTO or GOSUB only [new for BRB] ***
L3EE1:
        CALL    L3BBF           ; do Vector to EVALEXP
        LD      A,(DE)
        CP      COMMA           ; if Next CHARacter is a 44 ($2C)
        RET     NZ
        INC     DE              ; treat a series of DATA
        PUSH    HL
        CALL    L27AC           ; do Handle DATA Command
        POP     HL
        RET

; [new for BRB ??]
L3EEF:  LD      HL,BRBMODE      ; point at NT hi byte [new for BRB]
; ****** CHECKTOK: to CHECK if TOKen is somehow Greater than 127 subroutine ***
; entry with HL = DEVCWIN for ?? on No CARRY = TOKen
L3EF2:
        RET     C               ; both entries did a CP $68 of ?? for TOKENS
        AND     A
        RET     P               ; if Bit 7 of TOKEN cleared, CARRY flag = 0
        SCF                     ; else CARRY flag = 1
        RET

; *** PopHLthenVDMDON: Pop HL then Jump Relative to VDMDON stub ***
L3EF7:  POP     HL
        JR      L3F00                   ; (+$06) to JPtoVDMDON to quit

; *** CHGSGNthenFlag: to CHGSGN then Flag B for ?? [new for BRB]
L3EFA:  CALL    L29B7           ; do CHGSGN to CHanGe SiGN of HL
        SET     7,B             ; flag ?? for DIVISION routine ??
        RET

; *** JPtoVDMDON: (restores old GRAPHICS window pointer) routine ***
L3F00:  JP      L33A4           ; to VDMDON for VDM DONe to quit

; L3F03: ?? unused ??
        DB      $FF,$FF,$FF

; *** ??: stub ??
L3F06:  OR      B               ; to mask off ?? and set flags
        LD      A,$00
        JP      Z,L3F8B         ; to ?? if ZERO flag is set ??
        JP      L3FAC           ; to JP_LOCKMR by E ??

; ****** FKBSCAN: do Full Keyboard Scan as opposed to only a scan of the BREAK and ESC keys. ***
L3F0F:
        LD      HL,MRLOCK       ; point to system Magic Register LOCK out flag at $4FF7
        LD      E,(HL)          ; save flag for ??
        LD      A,(CHMODE)      ; read 300 baud tape status indicator
        DEC     A
        RET     Z               ; bail if it was a 1 for <TAP in, VID out>
        LD      A,00111111B     ; else a <KBD in> mode selected, so ...
        OUT     ($A2),A         ; write $3F to outport 162 to set PORT(A) bits 6 & 7 only as INPUT
        LD      BC,$3D00        ; B = 61 for Key Count, C = 0
        LD      D,C             ; and D = 0 for No assorted SHIFT/CTRL/ALT keys
; *** SCAN1: loop for each Key ***
L3F20:  LD      A,B             ; read Key Count
; *** SCAN2: loop for Next Key in A ***
L3F21:  DEC     A               ; scan Keys down to 0
        OUT     ($A0),A         ; write to outport 160 to write to PORT(A) OUTPUT bits 0 to 5 only
        IN      A,($86)         ; read inport 134 for Port(A) INPUT bit 6 only
        OR      A               ; set flags by KEY DOWN strobe
        JR      Z,L3F3A                 ; (+$11) to PRESSED stub if bit 6 was LO
; *** SCAN3: to scan Next Key ***
L3F29:  DJNZ    L3F20                   ; (-$0b) loop to SCAN1 until Key Count = 0
; *** SCAN4: ??
L3F2B:  XOR     A
        OUT     ($A2),A         ; out 0 to port 162. This configures PORT(A) as an INPUT device.
        BIT     6,C
        JR      NZ,L3F5F                ; (+$2d) to ?? if ZERO flag cleared ??
        LD      E,A
        BIT     0,D
        JR      NZ,L3F8B                ; (+$54) to ?? if ZERO flag cleared ??
        INC     E
        JR      L3FAC                   ; (+$72) to JP_LOCKMR by E ??

; *** PRESSED: when KEY in A returns DOWN Strobe ***
L3F3A:  LD      A,$38           ; for KEY #56 (happens to be marked as ascii 'Z')
        SUB     B               ; minus key being scanned when press found
        JP      P,L3F51         ; to ALPHA if Scan Code up to ascii 'Z' key
        NEG                     ; else underflowed so make POSitive
        LD      B,A             ; loop counter 1 to 5
        LD      A,10000000B     ; $80 for single Bit 7
L3F45:  RLCA                    ; times 2
        DJNZ    L3F45                   ; (-$03) loop to ?? to Rotate Left B Times
        OR      D               ; save ?? for various SHIFT/CTRL/
        LD      D,A
        IN      A,($A0)         ; read inport 160 for last PORT(A) OUTPUT value ??
        AND     00111111B       ; mask with $3F for current SCAN CODE only
        LD      B,A
        JR      L3F21                   ; (-$30) to SCAN2 for Next key

; *** ALPHA: when Key Pressed was Apostrophe or A through Z ***
L3F51:  BIT     6,C
        JR      NZ,L3F5C                ; (+$07) if ZERO flag cleared ??
        IN      A,($A0)         ; read inport 160 for last PORT(A) OUTPUT value ??
        OR      $40
        LD      C,A
        JR      L3F29                   ; (-$33) to SCAN3 to ??

; *** ??: stub ??
L3F5C:  LD      E,A
        JR      L3F2B                   ; (-$34) to SCAN4 to ??

; *** ??: subroutine ??
L3F5F:  BIT     0,D
        JR      NZ,L3F06                ; (-$5d) to ?? if ZERO flag cleared ??
        OR      E
        JR      NZ,L3FA8                ; (+$42) to ?? if ZERO flag cleared ??
        DEC     A
        BIT     3,D
        JR      Z,L3F6D                 ; (+$02) skip to ?? if ZERO flag is set ??
L3F6B:  LD      A,$06
L3F6D:  LD      E,A
        LD      A,C
        SUB     $10             ; minus 16 for ??
        CP      $60
        JR      NC,L3FB6                ; (+$41) to ?? if greater than 96 (ascii 'DOWN Arrow')
        CP      '<'
        JR      C,L3F7F                 ; (+$06) skip to ?? if greater than 60 ($3C) ascii 'LESS THAN'
        CP      '@'
        JR      NC,L3F96                ; (+$19) to ?? if greater than 64 ($40) ascii 'Commercial AT'
        SUB     $10
L3F7F:  BIT     1,D
        JR      Z,L3F85                 ; (+$02) to ?? if ZERO flag is set ??
        XOR     00010000B       ; 16 ($10) to TOGGLE bit 1 for ??
L3F85:  BIT     4,D
        JR      Z,L3F8B                 ; (+$02) skip to ?? if ZERO flag is set ??
        XOR     01000000B       ; 64 ($40) to TOGGLE bit 6 for ??
L3F8B:  CALL    L3F91           ; do LOCKMR by E ??
        JP      L3BDE           ; to KEYBD1 to continue

; ****** LOCKMR: to LOCK out Magic Register by E ?? [new for BRB] ***
L3F91:
        LD      HL,MRLOCK       ; point to system Magic Register LOCK out flag at $4FF7
        LD      (HL),E
        RET

; *** ??: stub ??
L3F96:  BIT     2,D
        JR      NZ,L3FA2                ; (+$08) to ?? if ZERO flag cleared ??
        BIT     1,D
        JR      NZ,L3F85                ; (-$19) to ?? if ZERO flag cleared ??
L3F9E:  ADD     A,' '           ; add 32 ($20) ascii 'SPACE' for ??
        JR      L3F85                   ; (-$1d) to ??

; *** ??: stub ??
L3FA2:  BIT     1,D
        JR      Z,L3F85                 ; (-$21) to ?? if ZERO flag is set ??
        JR      L3F9E                   ; (-$0a) to ??

; *** ??: stub ??
L3FA8:  INC     A
        JR      Z,L3FB0                 ; (+$05) to ?? if ZERO flag is set ??
        DEC     E
L3FAC:  JP      L3F91           ; to LOCKMR by E and RETurn

        NOP                     ; not used ??

; *** ??: stub ??
L3FB0:  BIT     3,D
        JR      Z,L3FAC                 ; (-$08) to JP_LOCKMR by E ?? if ZERO flag is set ??
        JR      L3F6B                   ; (-$4b) to ??

; ?? on ASCII '' through '' [new for BRB]
L3FB6:  SUB     $60            ; make 0 to 7
        LD      HL,L3FC4       ; point at CTRLCON for ??
        ADD     A,L
        LD      L,A
        LD      A,(HL)         ; read replacement entry
        JR      L3F8B                   ; (-$35) to ??

; *** POPHLthenADDKEYB: [overlooks ascii 'NUL' writes a 1 to HALT flag for "HALT" ??] stub ***
L3FC0:  POP     HL              ; unstore Return Address
        JP      L3BF4           ; to ADDKEYB without translating CTRL bytes

; ********* CTRLCON: ConTRoL Key CONversion Table used by L3FB6 routine ?? [new for BRB] ***
L3FC4:
        DB      ' '             ; 32 ($20) ascii 'SPACE'
        DB      $09             ; ascii [HT]
        DB      $0A             ; ascii [LF]
        DB      $0E             ; ascii [SO]
        DB      $0F             ; ascii [SI]
        DB      CR              ; 13 ($0D) ascii 'Carriage Return'
        DB      $1B             ; ascii [ESC]
        DB      RUBOUT          ; 31 ($1F) ascii [US] for 'BackSpace'

; ****** FKSCHKIO: a WRAPPER to set FULL KEYBOARD SCAN then CHKIO routine ***
L3FCC:
        LD      HL,BRBMODE      ; point at NT hi byte [new for BRB]
        SET     7,(HL)          ; for Full keyboard scan is to be done.
        PUSH    HL
        CALL    L373F           ; do CHKIO to read char
        POP     HL
        RES     7,(HL)          ; for Only scan the BREAK and ESC keys.
        RET

; ****** KEYBOARD: to scan KEYBOARD for input [new for BRB ASCII KeyBoard] ***
L3FD9:
        LD      A,00111111B
        OUT     ($A2),A         ; write $3F to outport 162 to set PORT A as INPUT / OUTPUT
        LD      A,00110110B
        OUT     ($A0),A         ; write $36 to outport 160 to write to PORT A bits 0 to 5 only
        IN      A,($86)         ; read (or write) to 134 sets PORT A, BIT 6 to LO
        LD      B,A
        LD      A,00111000B
        OUT     ($A0),A         ; write $38 to outport 160 to write to PORT A bits 0 to 5 only
        IN      A,($86)         ; read (or write) to 134 sets PORT A, BIT 6 to LO
        XOR     B               ; to TOGGLE ?? for ??
        OUT     ($A2),A         ; write ?? to outport 162 to set PORT A as INPUT / OUTPUT
        LD      HL,BRBMODE      ; point at NT hi byte [new for BRB]
        OR      (HL)
        PUSH    HL
        CALL    M,L3F0F         ; do FKBSCAN if Full Keyboard Scan is enabled
        POP     HL
        BIT     6,(HL)          ; test for regular Arcade background processor set
        PUSH    HL
        CALL    NZ,$04A0        ; do SYSTEM ?? if regular Arcade background processor enabled
        POP     HL
        RET

; ********************* End of BLUE RAM BASIC 1.x Interpreter Z80 Source Code
; Two filler bytes needed
        DB      $00
        DB      $00
                              ; $3FFF = End of Code
