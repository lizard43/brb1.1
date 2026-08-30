# Blue RAM BASIC 1.1 Language Reference

ROM-derived dotted-keyword abbreviations and control-key mappings for Blue RAM
BASIC 1.1. See the [project README](../README.md) for the disassembly, build,
memory maps, hardware interfaces, and provenance.

## Contents

- [Dotted-keyword matching](#dotted-keyword-matching)
- [Statement keywords](#statement-keywords)
- [Expression functions](#expression-functions)
- [FOR clauses and relational operators](#for-clauses-and-relational-operators)
- [Control-key shortcuts](#control-key-shortcuts)

## Dotted-keyword matching

Blue RAM BASIC implements dotted abbreviations with one ordered table matcher.
The complete shortcut set is derived directly from the ROM tables.

| Source location | Function |
| --- | --- |
| `$23FF` | `EXECUTE_STATEMENT` loads `STATEMENT_KEYWORD_TABLE` at `$2477` |
| `$2402` | `MATCH_KEYWORD` removes leading spaces and begins the ordered search |
| `$2405-$2431` | Compares source text with each table entry and dispatches through its address |
| `$2407` | Tests the next source character for period (`$2E`) |
| `$2432-$2438` | `ACCEPT_DOTTED_PREFIX` consumes the period and advances to the entry's high-bit-marked final byte |
| `$265A` | `DISPATCH_EXPRESSION_FUNCTION` selects `EXPRESSION_FUNCTION_TABLE` at `$2694` |
| `$2AB5` and `$2AC1` | `CMD_FOR` selects the TO and STEP tables at `$2B0C` and `$2B16` |
| `$3CCE` | Selects `RELATIONAL_OPERATOR_TABLE` at `$26DA` |
| `$3C09` | `CONTROL_KEY_TOKEN_TABLE`, containing 32 control-character mappings |
| `$3F0F/$3F18` | `FKBSCAN` entry and the Blue RAM keyboard matrix-scanning body |

<p align="center">
  <img src="blue_ram_keyword_parser.svg" alt="Blue RAM BASIC dotted-keyword parser flow" width="100%">
</p>

The four textual parser contexts load their respective tables and converge on
`MATCH_KEYWORD`. A dotted form consists of a proper leading prefix followed by
a period. Table order resolves collisions: the first matching entry wins. A
full keyword followed by a period dispatches the keyword and leaves the period
in the input stream.

The compact forms `C.`, `CI.`, `R.(6)`, `T.`, and `S.` therefore select CLEAR,
CIRCLE, RND(6), TO, and STEP in their respective parser contexts.

## Statement keywords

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

## Expression functions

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

## FOR clauses and relational operators

| Parser context | Keyword/operator | Accepted dotted form(s) |
| --- | --- | --- |
| FOR limit clause | `TO` | `.`, `T.` |
| FOR increment clause | `STEP` | `.`, `S.`, `ST.`, `STE.` |
| Relational operator | `>=` | `.`, `>.` |
| Relational operator | `<=` | `<.` |

The zero-character `.` forms are context-dependent. They select the first
entry in the table active at that point in the grammar.

## Control-key shortcuts

The internal Blue RAM keyboard and external-keyboard input converge at
`KEYBD1`. Printable bytes enter the keyboard ring buffer directly. Control
bytes follow either the translated or raw-control path selected by `BRBMODE`
bit 0.

<p align="center">
  <img src="blue_ram_control_key_flow.svg" alt="Blue RAM BASIC control-key input flow" width="92%">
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
unchanged. For example, `Ctrl-[` inserts `$1B` instead of setting `HALT_FLAG`.
