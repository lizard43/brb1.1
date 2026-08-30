# Blue RAM BASIC 1.1 Disassembly

Complete, rebuildable Z80 source for Perkins Engineering Blue RAM BASIC 1.1 on the Bally Astrocade.

The Blue RAM is an external expansion for the Bally Professional Arcade and Astrocade. It connects to the rear 50-pin expansion port and combines switchable expansion memory with an INS8154 providing 128 bytes of scratchpad RAM and two eight-bit bidirectional I/O ports. The original unit contained 4K of expansion RAM; Perkins later produced 16K and 32K models with a built-in 2000-baud EAR/MIC cassette interface.

## Provenance

Perkins Engineering's period advertising credits Blue RAM Super Extended BASIC to Jay Fenton and John Perkins. The accompanying manual describes it as the result of work by Jay Fenton and Perkins Engineering. The cartridge was published by Perkins Engineering in 1982 and derives from Hot Rod Bally BASIC
and Bally BASIC, with ancestry in Li-Chen Wang's Palo Alto Tiny BASIC. Clyde Perkins authored supporting Blue RAM technical material, including the 1983 program-memory article reproduced in this archive.

Richard C. Degler began disassembling and commenting the extended BASIC ROMs in 2009 and consolidated his Blue RAM BASIC 1.0/1.1 work in 2014. Degler credited Ken Lill's memory-allocation work and Jay Fenton's AstroBASIC source for part of the historical naming. The Degler files are reverse-engineered disassemblies, not recovered Perkins source.

This source uses the Degler, Ken Lill, and AstroBASIC names where they agree with the BRB 1.1 ROM and its call graph. ROM behavior determines code and data classification, entry points, and routine scope. Unidentified locations retain address-based labels.

## ROM Layout

The 16K/32K memory map places expansion RAM at `$6000-$9FFF`, with a second 16K at `$A000-$DFFF` on the 32K model. The INS8154 scratchpad appears at `$A000-$A07F` on the 16K model and `$E000-$E07F` on the 32K model. Its I/O registers occupy ports `$A0-$A4`; ports `$80-$9F` address individual port bits.

Blue RAM Super Extended BASIC is an 8K cartridge designed to use this hardware. Perkins material describes version 1.1 as expanded for the 16K and 32K Blue RAM models. It provides a 3100-byte default program area, relocatable program bounds for larger configurations, four-color graphics, two character fonts,
external keyboard and parallel-printer drivers, and both 300- and 2000-baud cassette paths.

![Blue ROM memory map](images/blue_ram_basic_1_1_rom_map.svg)

## RAM Configuration

### Program storage and long-program setup

Cold start initializes `PROGRAM_START_POINTER` at `$6FFC` to `$6000` and `PROGRAM_LIMIT_POINTER` at `$6FFE` to `$6C1E`. An empty program has `PROGRAM_END_PLUS_2` equal to `$6002`, so `SZ` reports 3100 free bytes.

The start and limit pointers are writable. Perkins's long-program setup changes the program start to `$7000`, resets `PROGRAM_END_PLUS_2` to `$7002`, and sets
the upper limit to `$A072` on the 16K model or `$E070` on the 32K model. `SZ` then reports 12400 or 28782 free bytes, respectively. The fixed interpreter workspace remains at `$6C20-$6FFF`.

This diagram shows the normal 6K-RAM configuration for the 16K and 32K Blue RAM models, the fixed Blue RAM BASIC 1.1 workspace, the long-program configurations, and the INS8154 I/O-port space. 

Exact RAM symbols and addresses are defined in `blue_ram_basic_1_1.asm`.

![Blue RAM memory map](images/blue_ram_basic_1_1_memory_map.svg)

## Two-letter system variables

The ROM initializes 21 two-letter variables from `DEFAULT_DEVICE_VALUES`, and the `DEFAULT` statement restores the same table. The assembly uses the established Degler names for their fixed RAM locations and the Perkins manual for their meanings and defaults.

| RAM range | BASIC variable(s) | Function and `DEFAULT` value |
| --- | --- | --- |
| `$6CDE` | `BC` | Background color, 239 |
| `$6CE0-$6CE4` | `FA`, `FB`, `FC` | Foreground colors, 165, 91, and 233 |
| `$6CE6-$6CEC` | `XR`, `XL`, `YT`, `YB` | Graphics window: 80, -79, 51, -48 |
| `$6CEE-$6CEF` | `NT` | Note interval 3 in the low byte; `BRBMODE` initially zero in the high byte |
| `$6CF0-$6CF2` | `CX`, `CY` | Current screen coordinates, -79 and 51 |
| `$6CF4-$6CF8` | `CC`, `LC`, `CF` | Character color 7, last character 0, large-font descriptor |
| `$6CFA-$6D00` | `CR`, `CL`, `CT`, `CB` | Text window: 80, -79, 51, -48 |
| `$6D02-$6D06` | `NB`, `XY`, `RM` | Number base 10, saved vector coordinates 0, division remainder 0 |

`BRBMODE` is the high byte of the user-visible `NT` word. Each set bit has an
independent effect confirmed by the manual and the ROM tests.

| Bit | Effect when set |
| ---: | --- |
| 7 | Request a full Blue RAM keyboard scan instead of the BREAK/ESC-only scan |
| 6 | Run the Astrocade background processor; `PLAY` sets this bit for background sound |
| 5 | Call the user background routine through `USER_BACKGROUND_VECTOR` at `$6DCF` |
| 4 | Suppress screen character output and its associated print-note sound |
| 3 | Enable the Blue RAM parallel-printer driver |
| 2 | Call `USER_OUTPUT_TRAP_VECTOR` at `$6DD8` with the output byte in `A` |
| 1 | Send raw one-byte BASIC tokens to the printer instead of expanded keyword text |
| 0 | Insert ASCII control bytes directly instead of translating them to BASIC shortcuts |

### Blue RAM I/O used by the ROM

| Port | Assembly name | Use in BRB 1.1 |
| ---: | --- | --- |
| `$A0` | `BLUERAM_PORT_A_DATA` | Full-keyboard matrix selection and parallel-printer data |
| `$A1` | `BLUERAM_PORT_B_DATA` | 2000-baud cassette input and printer handshaking |
| `$A2` | `BLUERAM_PORT_A_DIRECTION` | Port A input/output direction |
| `$A3` | `BLUERAM_PORT_B_DIRECTION` | Port B direction; bit 0 becomes output during 2000-baud writes |
| `$86` | `BLUERAM_PORT_A_BIT6` | Individually addressed Port A bit 6 used by the keyboard scanner |
| `$88` / `$98` | `BLUERAM_PORT_B_BIT0_CLEAR` / `SET` | Drive the 2000-baud cassette waveform low/high |
| `$8D` / `$9D` | `BLUERAM_PORT_B_BIT5_CLEAR` / `SET` | Pulse the printer interface handshake line |

### Cassette implementations and commands

The ROM contains two independent cassette implementations. `TAPEINT` at
`$2110` receives 300-baud data through the Astrocade light-pen interrupt slot
and stores bytes in `TAPBUF`. The polling codec at `$3CFB-$3E31` uses Blue RAM
Port B bit 0 for the 2000-baud block path. `COLONS` selects that path or the
separate 300-baud command handlers.

| Command | BRB 1.1 behavior |
| --- | --- |
| `:PRINT` | Write `$0D08` bytes beginning at the current program-start pointer at 2000 baud |
| `:PRINT %(address),count` | Write `count` 16-bit words beginning at `address`; the ROM doubles the count before output |
| `:INPUT` | Load a 2000-baud block at the current program-start pointer |
| `:INPUT %(address)` | Load a 2000-baud block beginning at `address` |
| `:LIST` | Read and checksum a 2000-baud block without storing it; print `?` on checksum failure |
| `:PRINT 300`, `:INPUT 300`, `:LIST 300` | Select the Astrocade 300-baud serial tape path |

## Syntax shortcuts

Blue RAM BASIC implements dotted keyword abbreviations with one ordered table
matcher. The complete shortcut set below is derived directly from the ROM
tables.

| Source location | Function |
| --- | --- |
| `$23FF` | `EXECUTE_STATEMENT` loads `STATEMENT_KEYWORD_TABLE` at `$2477` |
| `$2402` | `MATCH_KEYWORD` removes leading spaces and begins the ordered search |
| `$2405-$2431` | Compares the source text with each table entry and dispatches through its address |
| `$2407` | Tests the next source character for period (`$2E`) |
| `$2432-$2438` | `ACCEPT_DOTTED_PREFIX` advances to the current entry's high-bit-marked final byte |
| `$265A` | `DISPATCH_EXPRESSION_FUNCTION` selects `EXPRESSION_FUNCTION_TABLE` at `$2694` |
| `$2AB5` and `$2AC1` | `CMD_FOR` selects the TO and STEP tables at `$2B0C` and `$2B16` |
| `$3CCE` | Selects `RELATIONAL_OPERATOR_TABLE` at `$26DA` |
| `$3C09` | `CONTROL_KEY_TOKEN_TABLE`, 32 control-character mappings |
| `$3F18` | Blue RAM keyboard scan, modifier processing, and control-character generation |

<p align="center">
  <img src="docs/blue_ram_keyword_parser.svg" alt="Blue RAM BASIC dotted-keyword parser flow" width="100%">
</p>

The four textual parser contexts load their respective tables and converge on
`MATCH_KEYWORD`. At `$2432`, a dotted-prefix match consumes the period before
advancing to the table entry's high-bit-marked final byte. Control-key
shortcuts use the separate keyboard path documented below.

A dotted form consists of a proper leading prefix followed by a period. Table
order resolves collisions: the first matching entry wins. A full keyword
followed by a period is not an abbreviation; the full keyword dispatches and
leaves the period in the input stream.

The compact source forms `C.`, `CI.`, `R.(6)`, `T.`, and `S.` therefore expand
to CLEAR, CIRCLE, RND(6), TO, and STEP in their respective parser contexts.

### Statement keywords

The single-character statements `.`, `&`, and `$` are already complete and
have no shorter dotted form.

| Keyword | Accepted dotted form(s) |
| --- | --- |
| `TV` | `T.` |
| `MU` | `M.` |
| `BYTE` | `B.`, `BY.`, `BYT.` |
| `LIST` | `L.`, `LI.`, `LIS.` |
| `CLEAR` | `C.`, `CL.`, `CLE.`, `CLEA.` |
| `RUN` | `R.`, `RU.` |
| `NEXT` | `N.`, `NE.`, `NEX.` |
| `LINE` | `LIN.` (`L.` and `LI.` select LIST) |
| `IF` | `I.` |
| `GOTO` | `G.`, `GO.`, `GOT.` |
| `GOSUB` | `GOS.`, `GOSU.` (`G.` and `GO.` select GOTO) |
| `RETURN` | `RE.`, `RET.`, `RETU.`, `RETUR.` |
| `BOX` | `BO.` (`B.` selects BYTE) |
| `FOR` | `F.`, `FO.` |
| `INPUT` | `IN.`, `INP.`, `INPU.` (`I.` selects IF) |
| `PRINT` | `P.`, `PR.`, `PRI.`, `PRIN.` |
| `CALL` | `CA.`, `CAL.` (`C.` selects CLEAR) |
| `CIRCLE` | `CI.`, `CIR.`, `CIRC.`, `CIRCL.` |
| `POINT` | `PO.`, `POI.`, `POIN.` (`P.` selects PRINT) |
| `SNAP` | `S.`, `SN.`, `SNA.` |
| `SHOW` | `SH.`, `SHO.` |
| `SCROLL` | `SC.`, `SCR.`, `SCRO.`, `SCROL.` |
| `DATA` | `D.`, `DA.`, `DAT.` |
| `:LIST` | `:.`, `:L.`, `:LI.`, `:LIS.` |
| `:PRINT` | `:P.`, `:PR.`, `:PRI.`, `:PRIN.` |
| `:INPUT` | `:I.`, `:IN.`, `:INP.`, `:INPU.` |
| `:RETURN` | `:R.`, `:RE.`, `:RET.`, `:RETU.`, `:RETUR.` |
| `:RUN` | `:RU.` (`:R.` selects `:RETURN`) |
| `*PRINT` | `*.`, `*P.`, `*PR.`, `*PRI.`, `*PRIN.` |
| `STOP` | `ST.`, `STO.` (`S.` selects SNAP) |
| `ZERO` | `Z.`, `ZE.`, `ZER.` |
| `DEFAULT` | `DE.`, `DEF.`, `DEFA.`, `DEFAU.`, `DEFAUL.` |
| `RPL` | `RP.` (`R.` selects RUN) |
| `PLAY` | `PL.`, `PLA.` (`P.` selects PRINT) |
| `OP` | `O.` |

The colon and asterisk tables contain paired tokenized and textual entries.
Bytes such as `$E8` and `$F4` are the high-bit-marked LIST and PRINT tokens;
they are not lowercase `h` or `t` command aliases.

### Expression functions

| Function | Accepted dotted form(s) |
| --- | --- |
| `RND` | `.`, `R.`, `RN.` |
| `KN` | `K.` |
| `TR` | `T.` |
| `JX` | `J.` |
| `JY` | none (`J.` selects JX) |
| `KP` | none (`K.` selects KN) |
| `PX` | `P.` |
| `&` | none; already one character |
| `ABS` | `A.`, `AB.` |
| `SZ` | `S.` |
| `BYTE` | `B.`, `BY.`, `BYT.` |
| `LARGE` | `L.`, `LA.`, `LAR.`, `LARG.` |
| `SMALL` | `SM.`, `SMA.`, `SMAL.` (`S.` selects SZ) |
| `_` | none; already one character |

The expression form `.` selects RND because the tokenized RND entry is first
in `EXPRESSION_FUNCTION_TABLE` and the matcher tests for period before testing
the current table byte.

### FOR clauses and relational operators

| Parser context | Keyword/operator | Accepted dotted form(s) |
| --- | --- | --- |
| FOR limit clause | `TO` | `.`, `T.` |
| FOR increment clause | `STEP` | `.`, `S.`, `ST.`, `STE.` |
| Relational operator | `>=` | `.`, `>.` |
| Relational operator | `<=` | `<.` |

The zero-character `.` forms are context-dependent. They select the first
entry in the table active at that point in the grammar.

### Control-key shortcuts

The internal Blue RAM keyboard and the external-keyboard input converge at
`KEYBD1`. Printable bytes enter the keyboard ring buffer directly. Control
bytes follow either the translated or raw-control path selected by `BRBMODE`
bit 0.

<p align="center">
  <img src="docs/blue_ram_control_key_flow.svg" alt="Blue RAM BASIC control-key input flow" width="92%">
</p>

In the default translated mode, `CONTROL_KEY_TOKEN_TABLE` maps every ASCII
control character `$00-$1F` as follows.

| Control key | Mapped byte | Default translated result |
| --- | --- | --- |
| `Ctrl-@` | `$00` | Set `HALT_FLAG`; insert nothing |
| `Ctrl-A` | `$76` | RND |
| `Ctrl-B` | `$71` | BOX |
| `Ctrl-C` | `$69` | CLEAR |
| `Ctrl-D` | `$78` | DATA |
| `Ctrl-E` | `$66` | Pause/edit key |
| `Ctrl-F` | `$72` | FOR |
| `Ctrl-G` | `$6F` | GOSUB |
| `Ctrl-H` | `$1F` | Rubout |
| `Ctrl-I` | `$73` | INPUT |
| `Ctrl-J` | `$67` | Automatic line number (+10) |
| `Ctrl-K` | `$6D` | IF |
| `Ctrl-L` | `$68` | LIST |
| `Ctrl-M` | `$0D` | Carriage return |
| `Ctrl-N` | `$6B` | NEXT |
| `Ctrl-O` | `$79` | CIRCLE |
| `Ctrl-P` | `$74` | PRINT |
| `Ctrl-Q` | `$7D` | SNAP |
| `Ctrl-R` | `$70` | RETURN |
| `Ctrl-S` | `$75` | STEP |
| `Ctrl-T` | `$77` | TO |
| `Ctrl-U` | `$7A` | POINT |
| `Ctrl-V` | `$7B` | DEFAULT |
| `Ctrl-W` | `$7C` | SHOW |
| `Ctrl-X` | `$6A` | RUN |
| `Ctrl-Y` | `$7F` | SCROLL |
| `Ctrl-Z` | `$7E` | ZERO |
| `Ctrl-[` | `$00` | Set `HALT_FLAG`; insert nothing |
| `Ctrl-\` | `$6C` | LINE |
| `Ctrl-]` | `$67` | Automatic line number (+10) |
| `Ctrl-^` | `$62` | Multiply character |
| `Ctrl-_` | `$1F` | Rubout |

In raw-control mode, bytes `$00-$1F` bypass the table and are inserted
unchanged. In that mode, for example, `Ctrl-[` inserts `$1B` instead of setting
`HALT_FLAG`.

## Encoding details

- `$2003-$200B` is executable `ROTLEFT` code entered from the right-arrow
  arithmetic path; `$200C` is the following NOP.
- The cold-start Astrocade `INTPC` program is emitted as structured inline
  data at `$2049-$2065`.
- Inline `INDEXW` and `INDEXB` table pointers are emitted as words following
  their system calls.
- Six calls to `WINDOW_TABLE_LOOKUP` carry a one-byte selector in the return
  stream; each selector is emitted and labeled as data.
- Intentional dual-entry sequences at `$3931/$3932`, `$39CE/$39CF`, and
  `$3C4E/$3C4F` preserve instructions that also execute through operand bytes.
- Statement, expression, FOR-clause, relational, control-key, font, note,
  keypad, and keyboard tables remain explicit rather than being rendered as
  instructions.

## Build

Assemble with zmac 1.3:

```sh
zmac blue_ram_basic_1_1.asm
```
Outputs:
|  |  |
| --- | --- |
| `blue_ram_basic_1_1.bin` | Raw 8192-byte BRB 1.1 ROM image. |
| `blue_ram_basic_1_1.lst` | Assembly listing with addresses, generated bytes, symbols, and source. |

Verify the raw ROM image against the known BRB 1.1 identity:

```sh
sha1sum blue_ram_basic_1_1.bin
```

Expected result:

```text
9c6759075c2e99d261d0b48b49983ae195d8fda4  blue_ram_basic_1_1.bin
```

## Documentation and references

The `docs` directory preserves both primary Perkins material and later
reverse-engineering work. Their roles in this source are:

- The [Blue RAM Super-Extended BASIC manual](<docs/perkins_blue_ram_super_extended_basic.pdf>)
  supplies command syntax, system variables, mode flags, keyboard behavior,
  and the version 1.1 16K/32K addendum.
- The [16K/32K Blue RAM advertisement](<docs/16K-32K Blue Ram Ad (Accessories)(Ad).pdf>)
  and [Perkins letter](<docs/Perkins_Letter_(3).pdf>) establish period
  authorship, cartridge features, hardware specifications, and accessory
  context.
- The [16K/32K preliminary instructions](<docs/16K-32K Blue Ram Preliminary Instructions (Perkins Engineering).pdf>)
  and [A Few Well Aimed POKES](<docs/A Few Well Aimed POKES (1983)(Clyde Perkins)(Arcadian Page 179).pdf>)
  document writable program bounds, 16K/32K relocation, segmented tape dumps,
  and the fixed interpreter workspace.
- The [Blue RAM 16K owner's manual](<docs/Blue Ram 16K Owner's Manual.pdf>),
  [operations manual](<docs/Blue Ram Operations Manual (Perkins)(8-Pages).pdf>),
  schematic archive, and assembly instructions document the memory map,
  INS8154 registers, bit-addressed I/O, switches, and 2000-baud hardware.
- `docs/Astrocade_Extended_BASIC_Disassemblies` contains Richard Degler's BRB
  1.0/1.1 and related BASIC disassemblies. Historical symbols are used where
  the BRB 1.1 ROM confirms them.
- BASIC OS, the BSR controller, diagnostic, Utility 3, correspondence, command
  summary, and John Perkins notebook provide related software, application,
  and product-development context. They do not define BRB 1.1 ROM symbols.

### External references

- [Blue RAM Super-Extended BASIC manual](https://ballyalley.com/perkins/perkins_blue_ram_super_extended_basic.pdf)
- [Instruction Book for the UltiMulti Cartridge, Version 1.5.1](https://ballyalley.com/documentation/multicarts/multicart_%28GaMBITS%29/Instruction_book_for_the_UltiMulti_Cartridge_Version_1_5_1.pdf)
- [New Blue RAM BASIC Commands](https://ballyalley.com/perkins/New_Blue_Ram_BASIC_Commands.pdf)
- [Blue RAM BASIC Detailed Memory Allocation, Ken Lill](https://ballyalley.com/perkins/BRB%20Detailed%20Memory%20Allocation%20%282011%29%28Ken%20Lill%29.pdf)
- [Perkins Engineering archive](https://ballyalley.com/perkins/perkins.html)
- [Bally Alley machine-language source archive](https://ballyalley.com/ml/ml_source/ml_source.html)
- [Jay Fenton's AstroBASIC source](https://ballyalley.com/ml/ml_source/AstroBASIC%20%28listing%29.asm)
- [Richard Degler's Blue RAM keyboard-driver disassembly](https://ballyalley.com/ml/ml_source/Blue_Ram_Keyboard_Driver.zip)
- [MAME Astrocade software list](https://github.com/mamedev/mame/blob/master/hash/astrocde.xml), entry `brb11`
