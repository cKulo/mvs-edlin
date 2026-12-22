&WTOC    SETC  'EDLIN  Line oriented Editor       '                     00010037
&WHO     SETC  'EDLIN, by Christian Kulovits  1993'                     00020037
&LSTHDR2 SETC  '... ----+----1----+----2----+----3----+----4----+----5-X00040037
               ---+----6----+--'                                        00050037
&SEPRTR  SETC  '-------------------------------------------------------X00060037
               ----------------'                                        00070037
*                                                                       00080037
EDLIN    CSECT                                                          00090000
EDLIN    AMODE 24                                                       00100001
EDLIN    RMODE 24                                                       00110001
         SAVE  (14,12),,EDLIN-&SYSDATE-&SYSTIME-----KULOVITS-CHRISTIAN  00120028
         LR    10,15                                                    00130000
         LA    15,2048                                                  00140044
         SLL   15,1                                                     00150044
         LA    11,0(15,10)                                              00160044
         USING EDLIN,10,11                                              00170044
         LA    15,LSA                                                   00180000
         ST    15,8(13)                SAVE IN HSA                      00190000
         ST    13,4(15)                SAVE IN LSA                      00200000
         LR    13,15                                                    00210000
*                                                                       00220000
         EXTRACT EXTANSW,FIELDS=(COMM,TSO)                              00230043
*                                                                       00240043
         L     14,TSO                                                   00250043
         TM    0(14),X'80'             RUNNING UNDER TSO ?              00260043
         BNO   NOTSO                   NO ...                           00270043
         OI    MYFLAG,TPG              SWITCH TO TPG MODE               00280043
         B     OPEN                                                     00290043
*                                                                       00300043
NOTSO    DS    0H                                                       00310043
         RACSTAT                                                        00310199
         SPACE 2                                                        00310299
         C     R15,=F'12'                RACF INACTIVE ?                00310399
         BE    FAILSOFT                                                 00310499
         XC    UID(9),UID                                               00310573
         XC    PWD(9),PWD                                               00310673
         XC    WTORECB,WTORECB                                          00310773
         WTOR  'EDLIN  Enter userid',UID+1,8,WTORECB                    00310899
         WAIT  ECB=WTORECB                                              00310970
         LA    0,8                                                      00311070
         LA    1,UID+1                                                  00311170
UID010   DS    0H                                                       00311270
         CLI   0(1),X'00'                                               00311374
         BE    UID020                                                   00311470
         OI    0(1),X'40'                                               00311576
         LA    1,1(,1)                                                  00311676
         BCT   0,UID010                                                 00311771
UID020   DS    0H                                                       00311870
         LA    1,8                                                      00311970
         SR    1,0                                                      00312070
         STC   1,UID                                                    00312170
         XC    WTORECB,WTORECB                                          00312273
         WTOR  'EDLIN  Enter password',PWD+1,8,WTORECB                  00312399
         WAIT  ECB=WTORECB                                              00312470
         LA    0,8                                                      00312570
         LA    1,PWD+1                                                  00312670
PWD010   DS    0H                                                       00312770
         CLI   0(1),X'00'                                               00312874
         BE    PWD020                                                   00312970
         OI    0(1),X'40'                                               00313076
         LA    1,1(,1)                                                  00313176
         BCT   0,PWD010                                                 00313271
PWD020   DS    0H                                                       00313370
         LA    1,8                                                      00313470
         SR    1,0                                                      00313570
         STC   1,PWD                                                    00313670
RACINIT  RACINIT USERID=UID,PASSWRD=PWD                                 00313775
         LTR   15,15                                                    00313870
         BNZ   RETURN                                                   00314070
FAILSOFT DS    0H                                                       00314199
         XC    UID(9),UID                                               00315070
         XC    PWD(9),PWD                                               00316070
         L     5,COMM                                                   00320000
         USING COMLIST,5                                                00330000
         L     3,COMCIBPT                                               00340000
         USING CIBNEXT,3                                                00350000
*                                                                       00360000
         LTR   3,3                                                      00370000
         BZ    SETCOUNT                                                 00380000
         CLI   CIBVERB,CIBSTART                                         00390000
         BNE   DELSCIB                                                  00400017
*                                                                       00410003
         LH    15,CIBDATLN                                              00420015
         LTR   15,15                                                    00430015
         BZ    DELSCIB                                                  00440017
         LA    0,4+7(,15)                                               00450015
         STH   0,WTOL                                                   00460015
         BCTR  15,0                                                     00470015
         MVC   WTOL+4+7(0),CIBDATA                                      00480003
         EX    15,*-6                                                   00490015
         WTO   MF=(E,WTOL)                                              00500003
*                                                                       00500199
         B     DELSCIB                                                  00500299
         L     1,DSNL                  GET LENGTH OF DSN                00501099
         STH   1,TU02+4                SET LENGTH IN TEXT UNIT          00502099
         L     15,DSNA                 GET A(DSN)                       00503099
         BCTR  1,0                                                      00504099
         EX    1,MOVEDSN               MOVE DSN INTO TEXT UNIT          00505099
*                                                                       00506099
         MVC   TU55+6(8),=CL8' '                                        00507099
*                                                                       00508099
         LA    1,DYNRBPTR                                               00509099
         SVC   99                      PERFORM DYNALLOC                 00509199
*                                                                       00509299
         LTR   15,15                   ALLOCATION ERROR ?               00509399
*                                                                       00510003
DELSCIB  QEDIT ORIGIN=COMCIBPT,BLOCK=(3)                                00520017
         LTR   15,15                                                    00530000
         BZ    SETCOUNT                                                 00540000
         HEX   SCIBDEL+36(8),(15)                                       00550001
         WTO   MF=(E,SCIBDEL),ROUTCDE=11                                00560000
*                                                                       00570000
SETCOUNT QEDIT ORIGIN=COMCIBPT,CIBCTR=1                                 00580000
*                                                                       00590043
OPEN     DS    0H                                                       00600043
         LA    8,FILE                                                   00610022
         USING IHADCB,8                                                 00620022
         OPEN  ((8),INPUT)                                              00630022
         TM    DCBOFLGS,DCBOFOPN       OPEN COMPLETED ?                 00640022
         BO    READ                                                     00650021
         MVC   LRECL,DCBLRECL                                           00650199
         TM    MYFLAG,TPG                                               00651099
         BO    OPN010                                                   00652099
         WTO   MF=(E,WTONEW),ROUTCDE=11                                 00653099
         B     WAIT                                                     00654099
OPN010   DS    0H                                                       00654199
         LA    1,WTONEW+4                                               00655099
         LH    0,WTONEW                                                 00656099
         SH    0,=H'4'                                                  00657099
         TPUT  (1),(0),R                                                00658099
         B     WAIT                                                     00659099
READ     DS    0H                                                       00680021
         LA    9,LN1ST                                                  00691085
REA000   DS    0H                                                       00700021
         LH    2,DCBLRECL              get lrecl                        00710022
         LA    2,LNHDRL(,2)            add length of header             00720021
         GETMAIN R,LV=(2)              and request some storage         00730021
         ST    1,LNNXT-LN(,9)                                           00740023
         ST    9,LNPRV-LN(,1)                                           00750023
         LR    9,1                                                      00760021
*        LR    0,1                     A(FIRST OPERAND)                 00761099
*        LR    1,2                     L'FIRST OPERAND                  00762099
*        SR    14,14                                                    00763099
*        SR    15,15                                                    00764099
*        MVCL  0,14                    CLEAR STORAGE                    00765099
         LA    2,LNDATA-LN(,9)                                          00770023
         GET   (8),(2)                                                  00780022
         OI    LNFLG-LN(9),LNINUSE                                      00781052
         B     REA000                                                   00790021
EOF      DS    0H                                                       00800021
         MVC   LRECL,DCBLRECL                                           00801099
         CLOSE ((8))                                                    00810022
         LA    9,LN1ST                                                  00810199
         LH    0,LRECL                                                  00811099
         LTR   0,0                                                      00812099
         BNZ   EOF010                                                   00813099
         TM    MYFLAG,TPG                                               00814099
         BO    DMY010                                                   00815099
         WTO   MF=(E,WTODMY),ROUTCDE=11                                 00816099
         B     STOPCIB                                                  00817099
DMY010   DS    0H                                                       00818099
         LA    1,WTODMY+4                                               00819099
         LH    0,WTODMY                                                 00820099
         SH    0,=H'4'                                                  00821099
         TPUT  (1),(0),R                                                00822099
         B     STOPCIB                                                  00823099
EOF010   DS    0H                                                       00824099
         WTO   MF=(E,WTOREAD),ROUTCDE=11                                00824199
*                                                                       00826099
WAIT     DS    0H                                                       00830009
         XC    CMDPBLK(CMDPBLKL),CMDPBLK                                00840037
         TM    MYFLAG,TPG                                               00850043
         BNO   WAIT010                                                  00860043
         TPUT  PROMPT,L'PROMPT                                          00870043
         TGET  BUFFER,L'BUFFER                                          00880045
         LR    2,1                     GET LENGTH                       00890049
         LA    6,BUFFER                                                 00900049
         B     PRS001                                                   00910046
WAIT010  DS    0H                                                       00920043
         WTO   'EDLIN  Waiting for requests',ROUTCDE=11                 00930099
         L     1,COMECBPT                                               00940015
         WAIT  ECB=(1)                                                  00950015
         L     3,COMCIBPT                                               00960000
*                                                                       00970014
MODIFY   CLI   CIBVERB,CIBMODFY                                         00980000
         BNE   STOP                                                     00990000
*                                                                       01010000
*        SOME  COMMAND PROCESSING                                       01020000
*                                                                       01030000
         LH    15,CIBDATLN                                              01040015
         LTR   15,15                                                    01050015
         BZ    DELCIB                                                   01060002
         LA    0,4+7(,15)                                               01070015
         STH   0,WTOL                                                   01080015
         BCTR  15,0                                                     01090015
         MVC   WTOL+4+7(0),CIBDATA                                      01100002
         EX    15,*-6                                                   01110015
*DEBUG   WTO   MF=(E,WTOL)                                              01120077
*                                                                       01130002
PRS000   DS    0H                                                       01140040
         LH    2,CIBDATLN                                               01150049
         LA    6,CIBDATA                                                01160049
PRS001   DS    0H                                                       01170046
         XC    PRSFLG,PRSFLG                                            01180046
         LR    4,6                                                      01190049
PRS010   DS    0H                                                       01200040
         CLI   0(6),C' '                                                01210049
         BE    PRS012                                                   01220040
         CLI   0(6),C','                                                01230049
         BE    PRS014                                                   01240040
         CLI   0(6),C'0'                                                01250049
         BL    PRS016                                                   01260040
         CLI   0(6),C'9'                                                01270049
         BH    PRS016                                                   01280040
         OI    PRSFLG,PRSNUM                                            01290040
         B     PRS020                                                   01300040
PRS012   DS    0H                                                       01310040
         TM    PRSFLG,PRSNUM           BLANK TERMINATES NUMBER ?        01320063
         BO    PRS016                  YES ...                          01330068
         TM    PRSFLG,PRSNUM+PRSCMD    LEADING BLANKS ?                 01331063
         BNZ   PRS080                  NO ...                           01332063
         LA    4,1(,6)                                                  01340049
         B     PRS020                                                   01350040
PRS014   DS    0H                                                       01360040
         SR    0,0                                                      01361055
         TM    PRSFLG,PRSNUM                                            01370040
         BNO   PRS014A                                                  01380056
         NI    PRSFLG,255-PRSNUM       RESET FLAG                       01381055
         LR    14,6                                                     01390049
         SR    14,4                                                     01400040
         CH    14,=H'16'               MAX LENGTH EXCEEDED ?            01410040
         BH    PRS080                  YES ...                          01420040
         BCTR  14,0                                                     01430040
         PACK  D,0(0,4)                                                 01440040
         EX    14,*-6                                                   01450040
         CVB   0,D                                                      01460040
PRS014A  DS    0H                                                       01461056
         LA    4,1(,6)                                                  01470049
PRS014F  DS    0H                                                       01480040
         TM    PRSFLG,PRSFST           FIRST ROW OPERAND ?              01490040
         BO    PRS014L                 NO ...                           01500040
         OI    PRSFLG,PRSFST                                            01510040
         STH   0,CMDRANGE                                               01520040
         B     PRS014N                                                  01530040
PRS014L  DS    0H                                                       01540040
         TM    PRSFLG,PRSLST           LAST ROW OPERAND ?               01550040
         BO    PRS014B                 NO ...                           01560040
         OI    PRSFLG,PRSLST                                            01570040
         STH   0,CMDRANGE+2                                             01580040
         B     PRS014N                                                  01590040
PRS014B  DS    0H                                                       01600040
         TM    PRSFLG,PRSBFR           BEFORE ROW OPERAND ?             01610040
         BO    PRS014C                 NO ...                           01620040
         OI    PRSFLG,PRSBFR                                            01630040
         STH   0,CMDBFORE                                               01640040
         B     PRS014N                                                  01650040
PRS014C  DS    0H                                                       01660040
         TM    PRSFLG,PRSCNT           COUNT ROW OPERAND ?              01670040
         BO    PRS080                  NO ...                           01680040
         OI    PRSFLG,PRSCNT                                            01690040
         STH   0,CMDCOUNT                                               01700040
PRS014N  DS    0H                                                       01710040
         TM    PRSFLG,PRSCMD                                            01720040
         BNO   PRS020                                                   01730049
         B     PRS016A                                                  01740063
*                                                                       01750040
PRS016   DS    0H                                                       01760040
         OI    PRSFLG,PRSCMD                                            01770040
         MVC   CMD,0(6)                SET COMMAND                      01780099
         TM    PRSFLG,PRSNUM           COMMAND TERMINATES OPERAND ?     01800099
         BO    PRS014                  YES ...                          01810099
PRS016A  DS    0H                                                       01812063
         LA    4,1(,6)                                                  01812169
         BCTR  2,0                                                      01812263
         LTR   2,2                     END OF COMMAND LINE ?            01812399
         BZ    PRS018                  YES ...                          01812499
         ST    4,CMDDATA               SET A(REMAINING COMMAND LINE)    01812599
         STH   2,CMDLNG                SET LENGTH OF COMMAND LINE       01813099
*                                                                       01820099
PRS018   DS    0H                                                       01920040
         OI    CMD,C' '                                                 01921099
         CLI   CMD,C' '                EDIT LINE                        01930063
         BE    PRS018A                                                  01940063
         CLI   CMD,C'C'                COPY                             01941063
         BE    PRS018C                                                  01942063
         CLI   CMD,C'D'                DELETE                           01950040
         BE    PRS018D                                                  01960040
         CLI   CMD,C'E'                END                              01970040
         BE    PRS018E                                                  01980040
         CLI   CMD,C'I'                INSERT                           01990040
         BE    PRS018I                                                  02000040
         CLI   CMD,C'L'                LIST                             02010040
         BE    PRS018L                                                  02020040
         CLI   CMD,C'M'                MOVE                             02030040
         BE    PRS018M                                                  02040040
         CLI   CMD,C'P'                PAGE                             02050040
         BE    PRS018L                                                  02060040
         CLI   CMD,C'Q'                QUIT                             02070040
         BE    PRS018Q                                                  02080040
         CLI   CMD,C'R'                REPLACE                          02090040
         BE    PRS018R                                                  02100040
         CLI   CMD,C'?'                HELP / SEARCH                    02110040
         BE    PRS018S                                                  02120040
         CLI   CMD,C'W'                WRITE                            02130040
         BE    PRS018W                                                  02140040
         B     PRS080                                                   02150040
*                                                                       02160040
PRS018A  DS    0H                                                       02170063
         BAL   14,WTODBG                                                02171050
         B     EDIT                                                     02180063
PRS018C  DS    0H                                                       02181063
         BAL   14,WTODBG                                                02182063
PRS018C  DS    0H
         BAL   14,WTODBG
         CLC   CMDRANGE,=H'0'
         BH    PRS018C1
         LH    0,LNCURN
         LTR   0,0
         BZ    PRS080
         STH   0,CMDRANGE
PRS018C1 DS    0H
         CLC   CMDRANGE+2,=H'0'
         BH    PRS018C2
         LH    0,LNCURN
         LTR   0,0
         BZ    PRS080
         STH   0,CMDRANGE+2
PRS018C2 DS    0H
         CLC   CMDRANGE,CMDRANGE+2
         BH    PRS080
         CLC   CMDBFORE,=H'0'
         BE    PRS081
         B     COPY                                                     02183063
PRS018D  DS    0H                                                       02190040
         BAL   14,WTODBG                                                02190199
         CLC   CMDRANGE,=H'0'                                           02190299
         BE    PRS018D1                                                 02190399
         LH    0,CMDRANGE+2                                             02190499
         LTR   0,0                                                      02190599
         BZ    PRS018D1                                                 02190699
         CLC   CMDRANGE,CMDRANGE+2                                      02190999
         BH    PRS080                                                   02191099
PRS018D1 DS    0H                                                       02191199
         CLC   CMDBFORE,=H'0'          3RD POS PARM SPECIFIED ?         02191299
         BNE   PRS080                  YES ... IS INVALID               02192099
         B     DELETE                                                   02200040
PRS018E  DS    0H                                                       02210040
         BAL   14,WTODBG                                                02211050
         CLC   CMDRANGE,=H'0'                                           02212099
         BNE   PRS080                                                   02212199
         CLC   CMDRANGE+2,=H'0'                                         02213099
         BNE   PRS080                                                   02214099
         CLC   CMDBFORE,=H'0'                                           02215099
         BNE   PRS080                                                   02216099
         B     END                                                      02220040
PRS018I  DS    0H                                                       02230040
         BAL   14,WTODBG                                                02231050
         CLC   CMDRANGE+2,=H'0'        2ND POS PARM SPECIFIED ?         02232099
         BNE   PRS080                  YES ... IS INVALID               02233099
         CLC   CMDBFORE,=H'0'          3RD POS PARM SPECIFIED ?         02234099
         BNE   PRS080                  YES ... IS INVALID               02235099
         B     INSERT                                                   02240040
*                                                                       02250040
PRS018L  DS    0H                                                       02260040
         BAL   14,WTODBG                                                02260199
         LH    0,CMDRANGE+2                                             02261059
         LTR   0,0                                                      02262059
         BNZ   PRS018L1                                                 02263059
         MVC   CMDRANGE+2,=H'32767'                                     02264059
PRS018L1 DS    0H                                                       02265059
         CLC   CMDRANGE,CMDRANGE+2                                      02266099
         BH    PRS080                                                   02267099
         LH    0,CMDBFORE                                               02270051
         CH    0,LRECL                                                  02470099
         BH    PRS080                                                   02480057
         LTR   0,0                                                      02490054
         BZ    PRS018L9                                                 02491054
         BCTR  0,0                                                      02492054
         STH   0,CMDCOL                                                 02500050
PRS018L9 DS    0H                                                       02510040
         CLI   CMD,C'L'                LIST                             02520040
         BE    LIST                                                     02530040
         B     PAGE                                                     02540050
*                                                                       02550040
PRS018M  DS    0H                                                       02560040
         BAL   14,WTODBG                                                02560199
         CLC   CMDRANGE,=H'0'                                           02560299
         BH    PRS018M1                                                 02560399
         LH    0,LNCURN                                                 02560499
         LTR   0,0                                                      02560599
         BZ    PRS080                                                   02560699
         STH   0,CMDRANGE                                               02560799
PRS018M1 DS    0H                                                       02560899
         CLC   CMDRANGE+2,=H'0'                                         02560999
         BH    PRS018M2                                                 02561099
         LH    0,LNCURN                                                 02561199
         LTR   0,0                                                      02561299
         BZ    PRS080                                                   02561399
         STH   0,CMDRANGE+2                                             02561499
PRS018M2 DS    0H                                                       02561599
         CLC   CMDRANGE,CMDRANGE+2                                      02561699
         BH    PRS080                                                   02561799
         CLC   CMDBFORE,=H'0'                                           02561999
         BE    PRS081                                                   02562099
         CLC   CMDBFORE,CMDRANGE                                        02562799
         BL    MOVE                                                     02562899
         CLC   CMDBFORE,CMDRANGE+2                                      02562999
         BH    MOVE                                                     02563099
         B     PRS080                                                   02570099
*                                                                       02571099
*RS018P  DS    0H                                                       02580050
*        B     PAGE                                                     02590050
*                                                                       02591099
PRS018Q  DS    0H                                                       02600040
         BAL   14,WTODBG                                                02600199
         CLC   CMDRANGE,=H'0'          1ST POS PARM SPECIFIED ?         02601099
         BNE   PRS080                  YES ... IS INVALID               02602099
         CLC   CMDRANGE+2,=H'0'        2ND POS PARM SPECIFIED ?         02602199
         BNE   PRS080                  YES ... IS INVALID               02602299
         CLC   CMDBFORE,=H'0'          3RD POS PARM SPECIFIED ?         02603099
         BNE   PRS080                  YES ... IS INVALID               02604099
         B     QUIT                                                     02610040
PRS018R  DS    0H                                                       02620040
         BAL   14,WTODBG                                                02621050
         CLC   CMDRANGE+2,=H'0'        2ND POS PARM SPECIFIED ?         02622099
         BNE   PRS080                  YES ... IS INVALID               02623099
         CLC   CMDBFORE,=H'0'          3RD POS PARM SPECIFIED ?         02624099
         BNE   PRS080                  YES ... IS INVALID               02625099
         B     REPLACE                                                  02630040
PRS018S  DS    0H                                                       02640040
         BAL   14,WTODBG                                                02641050
         CLC   CMDRANGE+2,=H'0'        2ND POS PARM SPECIFIED ?         02642099
         BNE   PRS080                  YES ... IS INVALID               02643099
         CLC   CMDBFORE,=H'0'          3RD POS PARM SPECIFIED ?         02644099
         BNE   PRS080                  YES ... IS INVALID               02645099
         LH    0,CMDLNG                                                 02650040
         LTR   0,0                                                      02660040
         BZ    HELP                                                     02670040
         B     SEARCH                                                   02680040
PRS018W  DS    0H                                                       02690040
         BAL   14,WTODBG                                                02691050
         LH    0,CMDRANGE                                               02692099
         LTR   0,0                                                      02693099
         BNZ   PRS018W9                                                 02696063
         LH    0,=H'32767'                                              02697163
PRS018W9 DS    0H                                                       02699063
         STH   0,CMDCOUNT                                               02699163
         CLC   CMDRANGE+2,=H'0'        2ND POS PARM SPECIFIED ?         02699299
         BNE   PRS080                  YES ... IS INVALID               02699399
         CLC   CMDBFORE,=H'0'          3RD POS PARM SPECIFIED ?         02699499
         BNE   PRS080                  YES ... IS INVALID               02699599
         B     WRITE                                                    02700040
*                                                                       02710040
PRS020   DS    0H                                                       02720040
         LA    6,1(,6)                 VERIFY NEXT BYTE OF COMMAND      02730049
         BCT   2,PRS010                                                 02740040
*                                                                       02750040
PRS080   DS    0H                                                       02760040
         TM    MYFLAG,TPG                                               02761099
         BO    PRS080A                                                  02762099
         WTO   MF=(E,WTOINERR),ROUTCDE=11                               02770050
         B     DELCIB                                                   02780040
PRS080A  DS    0H                                                       02780199
         LA    1,WTOINERR+4                                             02780299
         LH    0,WTOINERR                                               02780399
         SH    0,=H'4'                                                  02780499
         TPUT  (1),(0),R                                                02780599
         B     DELCIB                                                   02780699
*                                                                       02790014
PRS081   DS    0H                                                       02791099
         TM    MYFLAG,TPG                                               02792099
         BO    PRS081A                                                  02793099
         WTO   MF=(E,WTONDEST),ROUTCDE=11                               02794099
         B     DELCIB                                                   02795099
PRS081A  DS    0H                                                       02796099
         LA    1,WTONDEST+4                                             02797099
         LH    0,WTONDEST                                               02798099
         SH    0,=H'4'                                                  02799099
         TPUT  (1),(0),R                                                02799199
         B     DELCIB                                                   02799299
WTONDEST WTO   'EDLIN  Must specify destination line number',MF=L       02799399
*                                                                       02799499
EDIT     DS    0H                                                       02800033
         LA    7,0                                                      02801063
         LA    9,LN1ST                                                  02802063
EDT010   DS    0H                                                       02803063
         L     9,LNNXT-LN(,9)                                           02804063
         LTR   9,9                                                      02806063
         BZ    EDT090                                                   02807063
         TM    LNFLG-LN(9),LNINUSE                                      02808063
         BNO   EDT010                                                   02809066
         LA    7,1(,7)                                                  02809163
         CH    7,CMDRANGE                                               02809263
         BL    EDT010                                                   02809363
         OI    LNFLG-LN(9),LNCUR                                        02809485
         L     15,LNCURA                                                02809599
         LTR   15,15                                                    02809685
         BZ    EDT012                                                   02809785
         NI    LNFLG-LN(15),255-LNCUR                                   02809885
EDT012   DS    0H                                                       02809985
         ST    9,LNCURA                                                 02810099
         STH   7,LNCURN                                                 02810199
         LH    15,CMDLNG                                                02810284
         LTR   15,15                                                    02810384
         BZ    EDT090                                                   02810484
         LH    15,LRECL                                                 02810563
         BCTR  15,0                                                     02810663
         MVI   LNDATA-LN(9),C' '                                        02810764
         MVC   LNDATA-LN+1(0,9),LNDATA-LN(9)                            02810863
         EX    15,*-6                                                   02810963
         LH    15,CMDLNG                                                02811063
         BCTR  15,0                                                     02811163
         L     14,CMDDATA                                               02811265
         MVC   LNDATA-LN(,9),0(14)                                      02811363
         EX    15,*-6                                                   02811463
EDT090   DS    0H                                                       02811563
         B     DELCIB                                                   02811636
*                                                                       02812063
COPY     DS    0H                                                       02950040
*---------------------------------------------------------------------*
*        COPY: [1st],[last],destC                                     *
*---------------------------------------------------------------------*
         LH    0,CMDRANGE
         BAL   14,LOCATE               LOCATE 1ST ROW OF SOURCE BLOCK
         LR    5,1                     R5 = FIRST SOURCE LINE
*
         LH    0,CMDRANGE+2
         BAL   14,LOCATE               LOCATE LAST ROW OF SOURCE BLOCK
         LR    6,1                     R6 = LAST SOURCE LINE
*
         LH    0,CMDBFORE
         BAL   14,LOCATE               LOCATE DESTINATION LINE
         LR    7,1                     R7 = TARGET LINE (OR LAST)
         LR    3,15                    R3 = 0 (BEFORE R7), <>0 (AT EOF)
*
         SR    4,4                     R4 = FIRST NEW COPIED LINE
CPY010   DS    0H
         TM    LNFLG-LN(5),LNINUSE     LINE IN USE ?
         BNO   CPY020                  NO ... SKIP
         LH    2,LRECL
         LA    2,LNHDRL(,2)
         GETMAIN R,LV=(2)              ALLOC NEW LINE BLOCK
         LR    8,1
         LR    0,1
         LR    1,2
         SR    14,14
         SR    15,15
         MVCL  0,14                    CLEAR NEW LINE BLOCK
         OI    LNFLG-LN(8),LNINUSE
         LH    15,LRECL
         BCTR  15,0
         MVC   LNDATA-LN(0,8),LNDATA-LN(5)
         EX    15,*-6                  COPY LINE TEXT
*
         LTR   4,4                     FIRST COPIED LINE ?
         BNZ   CPY012                  NO ...
         LR    4,8                     REMEMBER FIRST COPIED LINE
CPY012   DS    0H
         LTR   3,3                     INSERT AT EOF ?
         BNZ   CPY015                  YES ...
         L     14,LNPRV-LN(,7)         INSERT BEFORE R7
         ST    8,LNNXT-LN(,14)
         ST    8,LNPRV-LN(,7)
         ST    7,LNNXT-LN(,8)
         ST    14,LNPRV-LN(,8)
         B     CPY020
CPY015   DS    0H                      APPEND AFTER R7 (AT EOF)
         ST    8,LNPRV-LN(,7)
         ST    7,LNNXT-LN(,8)
         XC    LNNXT-LN(,8),LNNXT-LN(8)
         LR    7,8                     ADVANCE TAIL POINTER
*
CPY020   DS    0H
         CR    5,6                     LAST SOURCE LINE REACHED ?
         BE    CPY030                  YES ...
         L     5,LNNXT-LN(,5)
         LTR   5,5
         BNZ   CPY010
*
CPY030   DS    0H
         LTR   4,4                     ANY LINE COPIED ?
         BZ    CPY090                  NO ...
         L     1,LNCURA
         LTR   1,1
         BZ    CPY032
         NI    LNFLG-LN(1),255-LNCUR   RESET OLD CURRENT FLAG
CPY032   DS    0H
         OI    LNFLG-LN(4),LNCUR       FIRST COPIED LINE = NEW CURRENT
         ST    4,LNCURA
         LTR   3,3
         BZ    CPY034
         LA    2,1(,2)
CPY034   DS    0H
         STH   2,LNCURN
CPY090   DS    0H
         B     DELCIB                                                   02951059
*                                                                       02952059
DELETE   DS    0H                                                       02960040
         LA    7,0                                                      02960259
         LA    9,LN1ST                                                  02960359
DEL010   DS    0H                                                       02960559
         L     9,LNNXT-LN(,9)                                           02960661
DEL012   DS    0H                                                       02960761
         LTR   9,9                                                      02960859
         BZ    DEL090                                                   02960959
         TM    LNFLG-LN(9),LNINUSE                                      02961059
         BNO   DEL010                                                   02961178
         LA    7,1(,7)                                                  02961259
         CH    7,CMDRANGE                                               02961359
         BL    DEL010                                                   02961459
         TM    LNFLG-LN(9),LNCUR                                        02961599
         BNO   DEL014                                                   02961699
         SR    0,0                                                      02961799
         ST    0,LNCURA                                                 02961899
         STH   0,LNCURN                                                 02961999
DEL014   DS    0H                                                       02962099
         L     14,LNPRV-LN(,9)                                          02962559
         L     15,LNNXT-LN(,9)                                          02962659
         ST    15,LNNXT-LN(,14)                                         02962759
         LTR   15,15                                                    02962859
         BZ    DEL020                                                   02962959
         ST    14,LNPRV-LN(,15)                                         02963059
DEL020   DS    0H                                                       02963159
         LR    1,9                                                      02963269
         L     9,LNNXT-LN(,9)                                           02963359
         LH    2,LRECL                 get lrecl                        02963459
         LA    2,LNHDRL(,2)            add length of header             02963559
         FREEMAIN R,A=(1),LV=(2)                                        02963669
         CH    7,CMDRANGE+2                                             02963760
         BL    DEL012                                                   02963861
DEL030   DS    0H                                                       02963999
         L     15,LNCURA                                                02964099
         LTR   15,15                                                    02964199
         BZ    DEL032                                                   02964299
         NI    LNFLG-LN(15),255-LNCUR                                   02964399
DEL032   DS    0H                                                       02964499
         LTR   9,9                                                      02964585
         BZ    DEL032A                                                  02964699
         OI    LNFLG-LN(9),LNCUR                                        02964785
         ST    9,LNCURA                                                 02964899
         STH   7,LNCURN                                                 02964999
         B     DEL090                                                   02965099
DEL032A  DS    0H                                                       02965199
         SR    0,0                                                      02965299
         ST    0,LNCURA                                                 02965399
         STH   0,LNCURN                                                 02965499
DEL090   DS    0H                                                       02965559
         B     DELCIB                                                   02965658
*                                                                       02966058
END      DS    0H                                                       02970040
         LA    8,FILE                                                   02971058
         USING IHADCB,8                                                 02972058
         MVC   DCBDDNAM,FILENAME                                        02972199
         OPEN  ((8),OUTPUT)                                             02973058
         TM    DCBOFLGS,DCBOFOPN       OPEN COMPLETED ?                 02974058
         BO    END010                                                   02975058
         WTO   'EDLIN  open output failed',ROUTCDE=11                   02976058
         B     WAIT                                                     02977058
END010   DS    0H                                                       02978058
         LA    9,LN1ST                                                  02979058
         L     9,LNNXT-LN(,9)                                           02979162
END012   DS    0H                                                       02979258
         LTR   9,9                                                      02979558
         BZ    END090                                                   02979658
         TM    LNFLG-LN(9),LNINUSE                                      02979758
         BNO   END020                                                   02979862
         LA    2,LNDATA-LN(,9)                                          02981358
         PUT   (8),(2)                                                  02981458
END020   DS    0H                                                       02981562
         LR    1,9                                                      02981669
         L     9,LNNXT-LN(,9)                                           02981762
         LH    2,LRECL                 get lrecl                        02981862
         LA    2,LNHDRL(,2)            add length of header             02981962
         FREEMAIN R,A=(1),LV=(2)                                        02982069
         B     END012                                                   02982158
END090   DS    0H                                                       02982258
         CLOSE ((8))                                                    02982358
         B     STOPCIB                                                  02982458
         DROP  8                                                        02982558
*                                                                       02982658
INSERT   DS    0H                                                       02982740
         LH    2,LRECL                                                  02982983
         LA    2,LNHDRL(,2)                                             02983083
         GETMAIN R,LV=(2)                                               02983183
         LR    9,1                                                      02983299
         LR    0,1                     A(FIRST OPERAND)                 02983399
         LR    1,2                     L'FIRST OPERAND                  02983499
         SR    14,14                                                    02983599
         SR    15,15                                                    02983699
         MVCL  0,14                    CLEAR SQLDSECT                   02983799
         LR    1,9                                                      02983899
         OI    LNFLG-LN(1),LNINUSE                                      02983983
         LH    15,LRECL                                                 02984083
         BCTR  15,0                                                     02984183
         MVI   LNDATA-LN(1),C' '                                        02984283
         MVC   LNDATA-LN+1(0,1),LNDATA-LN(1)                            02984383
         EX    15,*-6                                                   02984483
         LH    15,CMDLNG                                                02984583
         LTR   15,15                                                    02984683
         BZ    INS001                                                   02984791
         BCTR  15,0                                                     02984883
         L     14,CMDDATA                                               02984983
         MVC   LNDATA-LN(,1),0(14)                                      02985083
         EX    15,*-6                                                   02985183
*                                                                       02985291
INS001   DS    0H                                                       02985391
         L     9,LNCURA                                                 02985499
         LTR   9,9                     current record set ?             02985592
         BZ    INS002                  no ...                           02985692
         LH    14,CMDRANGE                                              02985785
         LTR   14,14                   range specified ?                02985892
         BZ    INS012                  no ...                           02985992
*                                                                       02986985
INS002   DS    0H                                                       02987083
         LA    7,0                                                      02987178
         LA    9,LN1ST                                                  02987278
INS010   DS    0H                                                       02987378
         L     0,LNNXT-LN(,9)          get next record                  02987492
         LTR   0,0                     was last in chain ?              02987592
         BZ    INS020                  yes ...                          02987692
         LR    9,0                                                      02987796
         CLC   CMDRANGE,=H'0'          range specified ?                02987895
         BE    INS010                  no ...                           02987995
         TM    LNFLG-LN(9),LNINUSE     line in use ?                    02988194
         BNO   INS010                  no ...                           02988292
         LA    7,1(,7)                 increase line number             02988392
         CH    7,CMDRANGE              begin of range ?                 02988492
         BL    INS010                  no ...                           02988592
*                                                                       02988699
         CLC   CMDRANGE,=H'0'          range specified ?                02988799
         BE    INS012                  no ...                           02988899
         L     15,LNCURA               get a(current record)            02988999
         LTR   15,15                   current record set ?             02989099
         BZ    INS010A                 no ...                           02989199
         NI    LNFLG-LN(15),255-LNCUR  reset "current record" flag      02989299
INS010A  DS    0H                                                       02989399
         OI    LNFLG-LN(9),LNCUR       set "current flag"               02989499
         ST    9,LNCURA                set a(current record)            02989599
         STH   7,LNCURN                                                 02989699
*                                                                       02989899
INS012   DS    0H                                                       02989992
         L     2,LNPRV-LN(,9)                                           02990083
         ST    1,LNNXT-LN(,2)                                           02990183
         ST    1,LNPRV-LN(,9)                                           02990283
         ST    9,LNNXT-LN(,1)                                           02990383
         ST    2,LNPRV-LN(,1)                                           02990483
         B     INS090                                                   02990583
INS020   DS    0H                                                       02990678
         L     15,LNCURA               get a(current record)            02990799
         LTR   15,15                   current record set ?             02990897
         BZ    INS020A                 no ...                           02990997
         NI    LNFLG-LN(15),255-LNCUR  reset "current record" flag      02991097
INS020A  DS    0H                                                       02991197
         LA    0,0                                                      02991299
         ST    0,LNCURA                SET A(CURRENT RECORD)            02991399
         STH   0,LNCURN                                                 02991499
         ST    9,LNPRV-LN(,1)                                           02991583
         XC    LNNXT-LN(,1),LNNXT-LN(1)                                 02991683
         ST    1,LNNXT-LN(,9)                                           02991783
INS090   DS    0H                                                       02991878
         B     DELCIB                                                   02991949
*                                                                       02992093
         EJECT                                                          02994040
LIST     DS    0H                                                       03000040
         TM    MYFLAG,TPG                                               03001050
         BO    LST002                                                   03002050
         SR    0,0                                                      03010040
         IC    0,CIBCONID                                               03020040
         WTO   ('&WTOC',C),                                            X03030040
               ('List Output                         &WHO',L),         X03040040
               AREAID=A,DESC=(8,9),MCSFLAG=(REG0,RESP)                  03050040
         ST    1,CONNID                                                 03060040
LST002   DS    0H                                                       03061050
         LA    15,79                                                    03070040
         SH    15,CMDCOL                                                03080040
         CH    15,=H'65'                                                03090040
         BNH   LST008                                                   03100040
         LH    15,=H'65'                                                03110040
LST008   DS    0H                                                       03120040
         LA    14,COLS                                                  03130040
         AH    14,CMDCOL                                                03140040
         MVI   LABEL2+8,C' '                                            03150040
         MVC   LABEL2+9(65),LABEL2+8                                    03160040
         MVC   LABEL2+8(0),0(14)                                        03170040
         EX    15,*-6                                                   03180040
         TM    MYFLAG,TPG                                               03181050
         BO    LST008A                                                  03182050
         SR    0,0                                                      03190040
         IC    0,CIBCONID                                               03200040
         WTO   MF=(E,LABEL2),                                          X03210040
               CONNECT=CONNID,                                         X03220040
               AREAID=A,DESC=(8,9),MCSFLAG=(REG0,RESP)                  03230040
         B     LST008B                                                  03230150
LST008A  DS    0H                                                       03231050
         LA    1,LABEL2+4                                               03231150
         LH    0,LABEL2                                                 03231250
         SH    0,=H'4'                                                  03231351
         TPUT  (1),(0),R                                                03231450
LST008B  DS    0H                                                       03232050
         LA    7,0                                                      03240040
         LA    9,LN1ST                                                  03250040
LST010   DS    0H                                                       03260040
         L     9,LNNXT-LN(,9)                                           03270040
         LTR   9,9                                                      03280040
         BZ    LST090                                                   03290040
         TM    LNFLG-LN(9),LNINUSE                                      03291052
         BNO   LST010                                                   03292080
         LA    7,1(,7)                                                  03293059
         CH    7,CMDRANGE                                               03294059
         BL    LST010                                                   03295059
         CH    7,CMDRANGE+2                                             03296059
         BH    LST090                                                   03297059
LST020   DS    0H                                                       03300040
         LA    15,79                                                    03310040
         SH    15,CMDCOL                                                03320040
         CH    15,=H'65'                                                03330040
         BNH   LST028                                                   03340040
         LH    15,=H'65'                                                03350040
LST028   DS    0H                                                       03360040
         LA    14,LNDATA-LN(9)                                          03370040
         AH    14,CMDCOL                                                03380040
         MVI   WTOLINE+8,C' '                                           03390040
         MVC   WTOLINE+9(65),WTOLINE+8                                  03400040
         MVC   WTOLINE+8(0),0(14)                                       03410040
         EX    15,*-6                                                   03420040
*                                                                       03430040
         CVD   7,D                                                      03450040
         OI    D+7,X'0F'                                                03460040
         MVC   WTOLINE+4(4),=X'40202020'                                03470051
         ED    WTOLINE+4(4),D+6                                         03480051
         MVC   WTOLINE+4(3),WTOLINE+5                                   03481051
*                                                                       03481185
         MVI   WTOLINE+7,C' '                                           03482051
         TM    LNFLG-LN(9),LNCUR                                        03490185
         BNO   LST028A                                                  03490285
         MVI   WTOLINE+7,C'*'                                           03490385
*                                                                       03490485
LST028A  DS    0H                                                       03490585
         TM    MYFLAG,TPG                                               03491050
         BO    LST028B                                                  03492085
         SR    0,0                                                      03500040
         IC    0,CIBCONID                                               03510040
         WTO   MF=(E,WTOLINE),                                         X03520040
               CONNECT=CONNID,                                         X03530040
               AREAID=A,DESC=(8,9),MCSFLAG=(REG0,RESP)                  03540040
         B     LST010                                                   03550040
LST028B  DS    0H                                                       03551085
         LA    1,WTOLINE+4                                              03552050
         LH    0,WTOLINE                                                03553050
         SH    0,=H'4'                                                  03553151
         TPUT  (1),(0),R                                                03554050
         B     LST010                                                   03555050
LST090   DS    0H                                                       03560040
         TM    MYFLAG,TPG                                               03561050
         BO    LST090A                                                  03562050
         SR    0,0                                                      03570040
         IC    0,CIBCONID                                               03580040
         WTO   MF=(E,WTOBOD),                                          X03590050
               CONNECT=CONNID,                                         X03590350
               AREAID=A,DESC=(8,9),MCSFLAG=(REG0,RESP)                  03590450
         B     DELCIB                                                   03590550
LST090A  DS    0H                                                       03631050
         LA    1,WTOBOD+4                                               03631150
         LH    0,WTOBOD                                                 03631250
         SH    0,=H'4'                                                  03631351
         TPUT  (1),(0),R                                                03631450
         B     DELCIB                                                   03632050
*                                                                       03640040
MOVE     DS    0H                                                       03650040
BRNG     EQU   5                                                        03650299
ERNG     EQU   6                                                        03650399
BFR      EQU   7                                                        03650499
         LH    0,CMDRANGE                                               03650699
         BAL   14,LOCATE               LOCATE 1ST ROW OF BLOCK          03651499
         LR    BRNG,1                                                   03651799
*                                                                       03651899
         LH    0,CMDRANGE+2                                             03651999
         BAL   14,LOCATE               LOCATE 1ST ROW OF BLOCK          03652599
         LR    ERNG,1                                                   03652899
*                                                                       03652999
         LH    0,CMDBFORE                                               03653099
         BAL   14,LOCATE                                                03653199
         LR    BFR,1                                                    03653299
         LR    3,15                                                     03653399
*                                                                       03653499
MOV030   DS    0H                                                       03653799
PRV      EQU   14                                                       03653899
NXT      EQU   15                                                       03653999
         L     NXT,LNNXT-LN(,ERNG)                                      03654099
         L     PRV,LNPRV-LN(,BRNG)                                      03654199
         ST    NXT,LNNXT-LN(,PRV)                                       03654299
         LTR   NXT,NXT                                                  03654399
         BZ    MOV030A                                                  03654499
         ST    PRV,LNPRV-LN(,NXT)                                       03654599
MOV030A  DS    0H                                                       03654699
*        LH    0,CMDBFORE                                               03654799
*        BAL   14,LOCATE                                                03654899
*        LR    BFR,1                                                    03654999
         LTR   15,3                                                     03655199
         BNZ   MOV030B                                                  03655299
         L     PRV,LNPRV-LN(,BFR)                                       03655399
         ST    ERNG,LNPRV-LN(,BFR)                                      03655499
         ST    PRV,LNPRV-LN(,BRNG)                                      03655599
         ST    BRNG,LNNXT-LN(,PRV)                                      03655699
         ST    BFR,LNNXT-LN(,ERNG)                                      03655799
         L     1,LNCURA                                                 03655899
         LTR   1,1                                                      03655999
         BZ    MOV030A1                                                 03656099
         NI    LNFLG-LN(1),255-LNCUR                                    03656199
MOV030A1 DS    0H                                                       03656299
         OI    LNFLG-LN(BFR),LNCUR                                      03656399
         ST    BFR,LNCURA                                               03656499
         STH   2,LNCURN                                                 03656599
         B     MOV090                                                   03656699
MOV030B  DS    0H                                                       03656799
         ST    BFR,LNPRV-LN(,BRNG)                                      03656899
         ST    BRNG,LNNXT-LN(,BFR)                                      03656999
         LA    0,0                                                      03657099
         ST    0,LNNXT-LN(,ERNG)                                        03657199
         L     1,LNCURA                                                 03657299
         LTR   1,1                                                      03657399
         BZ    MOV030B1                                                 03657499
         NI    LNFLG-LN(1),255-LNCUR                                    03657599
MOV030B1 DS    0H                                                       03657699
         OI    LNFLG-LN(BRNG),LNCUR                                     03657799
         LA    2,1(,2)                                                  03657899
         STH   2,LNCURN                                                 03657999
         ST    BRNG,LNCURA                                              03658099
MOV090   DS    0H                                                       03659099
         B     DELCIB                                                   03660099
*                                                                       03661099
PAGE     DS    0H                                                       03666040
*---------------------------------------------------------------------*
*        PAGE: [1st][,last][,col]P  (DEFAULT: 20 LINES FROM CURRENT)  *
*---------------------------------------------------------------------*
         CLC   CMDRANGE,=H'0'          1ST ROW SPECIFIED ?
         BH    PAG010                  YES ...
         LH    0,LNCURN                START AT CURRENT LINE
         LTR   0,0
         BH    PAG005
         LA    0,1                     FALLBACK TO LINE 1
PAG005   DS    0H
         STH   0,CMDRANGE
PAG010   DS    0H
         CLC   CMDRANGE+2,=H'32767'    DEFAULT RANGE FROM PRS018L ?
         BNE   PAG020                  NO ... EXPLICIT END SPECIFIED
         LH    0,CMDRANGE
         AH    0,=H'19'                DISPLAY 20 LINES (1 PAGE)
         STH   0,CMDRANGE+2
PAG020   DS    0H
         B     LIST                    REUSE LIST ROUTINE
*        B     DELCIB                                                   03667099
*                                                                       03668099
QUIT     DS    0H                                                       03670040
         TM    MYFLAG,TPG                                               03671057
         BO    QUITSO                                                   03672058
         XC    WTORECB,WTORECB                                          03680040
         WTOR  'EDLIN  Do you want to end the edit (Y/N)?',            X03690099
               REPLY,L'REPLY,WTORECB                                    03691099
         WAIT  ECB=WTORECB                                              03700040
         B     QUIT010                                                  03701057
QUITSO   DS    0H                                                       03701157
         TPUT  QUITMSG,L'QUITMSG                                        03701257
         TGET  REPLY,L'REPLY                                            03701357
         OI    REPLY,X'40'                                              03701457
QUIT010  DS    0H                                                       03702057
         CLI   REPLY,C'Y'                                               03710040
         BE    STOPCIB                                                  03720040
         CLI   REPLY,C'N'                                               03730040
         BE    DELCIB                                                   03740040
         B     QUIT                                                     03750040
QUITMSG  DC    C'Do you want to end the edit (Y/N)?'                    03755099
*                                                                       03756099
REPLACE  DS    0H                                                       03760040
*---------------------------------------------------------------------*
*        REPLACE: [row]R old_text<SEP>new_text  (E.G. R /OLD/NEW/)    *
*---------------------------------------------------------------------*
         LH    2,CMDLNG
         CH    2,=H'3'                 MIN: <DELIM><OLD><DELIM>
         BL    PRS080
         L     3,CMDDATA               A(COMMAND OPERAND)
         IC    4,0(,3)                 R4 = DELIMITER CHAR (E.G. '/')
         LA    3,1(,3)                 POINT TO OLD STRING
         BCTR  2,0
         LR    5,3                     R5 = START OF OLD STRING
         SR    6,6                     R6 = LENGTH OF OLD STRING
RPL010   DS    0H
         EX    4,RPLCLI                DELIMITER FOUND ?
         BE    RPL020                  YES ...
         LA    3,1(,3)
         LA    6,1(,6)
         BCT   2,RPL010
         B     PRS080                  MISSING SECOND DELIMITER
RPL020   DS    0H
         LTR   6,6                     EMPTY SEARCH STRING ?
         BZ    PRS080                  YES ... INVALID
         LA    3,1(,3)                 POINT TO NEW STRING
         BCTR  2,0
         LR    7,3                     R7 = START OF NEW STRING
         SR    8,8                     R8 = LENGTH OF NEW STRING
         LTR   2,2
         BZ    RPL030                  EMPTY REPLACEMENT STRING OK
RPL025   DS    0H
         EX    4,RPLCLI                OPTIONAL TRAILING DELIMITER ?
         BE    RPL030                  YES ...
         LA    3,1(,3)
         LA    8,1(,8)
         BCT   2,RPL025
RPL030   DS    0H
         LH    0,CMDRANGE              TARGET LINE SPECIFIED ?
         LTR   0,0
         BH    RPL035                  YES ...
         LH    0,LNCURN                USE CURRENT LINE
         LTR   0,0
         BZ    PRS080
         STH   0,CMDRANGE
RPL035   DS    0H
         BAL   14,LOCATE               LOCATE TARGET LINE
         LTR   15,15
         BNZ   PRS080                  LINE NOT FOUND
         LR    9,1                     R9 = TARGET LINE POINTER
         LH    10,LRECL                R10 = RECORD LENGTH
         SR    10,6                    MAX START OFFSET = LRECL - OLDLEN
         BM    DELCIB
         LA    10,1(,10)
         LA    11,LNDATA-LN(,9)        R11 = SCAN POINTER IN LINE
         LR    1,6
         BCTR  1,0                     R1 = EXECUTABLE OLD LENGTH
RPL040   DS    0H
         EX    1,RPLCLC                MATCH AT CURRENT POSITION ?
         BE    RPL050                  YES ...
         LA    11,1(,11)
         BCT   10,RPL040
         B     DELCIB                  NOT FOUND IN LINE -> DONE
RPL050   DS    0H                      SHIFT TAIL & INSERT NEW STRING
         LA    14,LNDATA-LN(,9)
         AH    14,LRECL                R14 = END OF RECORD + 1
         LR    15,11
         AR    15,6                    R15 = CHAR AFTER OLD STRING
         SR    14,15                   R14 = REMAINING TAIL LENGTH
         CR    8,6                     COMPARE NEWLEN : OLDLEN
         BE    RPL070                  SAME LENGTH -> NO SHIFT NEEDED
         BH    RPL060                  NEWLEN > OLDLEN -> SHIFT RIGHT
         LTR   14,14                   NEWLEN < OLDLEN -> SHIFT LEFT
         BZ    RPL055
         BCTR  14,0
         LR    1,11
         AR    1,8
         MVC   0(0,1),0(15)
         EX    14,*-6
RPL055   DS    0H                      PAD TRAILING BYTES WITH BLANKS
         LR    14,6
         SR    14,8                    NUMBER OF BLANKS TO PAD
         BCTR  14,0
         LA    1,LNDATA-LN(,9)
         AH    1,LRECL
         SR    1,6
         AR    1,8
         MVI   0(1),C' '
         LTR   14,14
         BZ    RPL070
         BCTR  14,0
         MVC   1(0,1),0(1)
         EX    14,*-6
         B     RPL070
RPL060   DS    0H                      SHIFT RIGHT (NEWLEN > OLDLEN)
         LR    15,8
         SR    15,6                    R15 = SHIFT DELTA
         SR    14,15                   TRUNCATE BYTES PAST LRECL
         BNP   RPL070
         LA    1,LNDATA-LN(,9)
         AH    1,LRECL
         BCTR  1,0                     R1 = LAST BYTE OF RECORD
         LR    0,1
         SR    0,15                    R0 = SOURCE BYTE
RPL062   DS    0H
         MVC   0(1,1),0(0)
         BCTR  1,0
         BCTR  0,0
         BCT   14,RPL062
RPL070   DS    0H                      COPY NEW STRING INTO GAP
         LTR   8,8
         BZ    RPL080
         LA    1,LNDATA-LN(,9)
         AH    1,LRECL
         SR    1,11                    MAX SPACE LEFT IN RECORD
         CR    8,1
         BNH   RPL072
         LR    8,1                     CLAMP TO RECORD BOUNDARY
RPL072   DS    0H
         BCTR  8,0
         MVC   0(0,11),0(7)
         EX    8,*-6
RPL080   DS    0H                      SET LINE AS CURRENT & DISPLAY
         L     1,LNCURA
         LTR   1,1
         BZ    RPL082
         NI    LNFLG-LN(1),255-LNCUR
RPL082   DS    0H
         OI    LNFLG-LN(9),LNCUR
         ST    9,LNCURA
         LH    0,CMDRANGE
         STH   0,LNCURN
         STH   0,CMDRANGE+2
         B     LIST
RPLCLI   CLI   0(3),X'00'
RPLCLC   CLC   0(0,11),0(5)
*                                                                       03761099
SEARCH   DS    0H                                                       03770040
*---------------------------------------------------------------------*
*        SEARCH: [row]?search_text                                    *
*---------------------------------------------------------------------*
         LH    6,CMDLNG
         LTR   6,6
         BZ    HELP
         CH    6,LRECL
         BH    DELCIB
         L     5,CMDDATA               R5 = SEARCH STRING
         LH    3,CMDRANGE              START ROW SPECIFIED ?
         LTR   3,3
         BH    SRC005                  YES ...
         LH    3,LNCURN                START AFTER CURRENT LINE
         LA    3,1(,3)
SRC005   DS    0H
         LA    7,0                     R7 = LINE COUNTER
         LA    9,LN1ST
         LR    8,6
         BCTR  8,0                     R8 = EXECUTABLE SEARCH LENGTH
SRC010   DS    0H
         L     9,LNNXT-LN(,9)
         LTR   9,9
         BZ    SRC090                  END OF BUFFER -> NOT FOUND
         TM    LNFLG-LN(9),LNINUSE
         BNO   SRC010
         LA    7,1(,7)
         CR    7,3                     REACHED START LINE ?
         BL    SRC010                  NO ...
*
         LH    10,LRECL
         SR    10,6
         LA    10,1(,10)               NUMBER OF SCAN POSITIONS
         LA    11,LNDATA-LN(,9)
SRC020   DS    0H
         EX    8,SRCCLC                MATCH FOUND ?
         BE    SRC050                  YES ...
         LA    11,1(,11)
         BCT   10,SRC020
         B     SRC010                  CHECK NEXT LINE
*
SRC050   DS    0H                      MATCH FOUND AT LINE R7
         L     1,LNCURA
         LTR   1,1
         BZ    SRC052
         NI    LNFLG-LN(1),255-LNCUR
SRC052   DS    0H
         OI    LNFLG-LN(9),LNCUR
         ST    9,LNCURA
         STH   7,LNCURN
         STH   7,CMDRANGE
         STH   7,CMDRANGE+2
         B     LIST                    DISPLAY MATCHING LINE
SRC090   DS    0H
         B     DELCIB
SRCCLC   CLC   0(0,11),0(5)
         B     DELCIB                                                   03771062
*                                                                       03772062
WRITE    DS    0H                                                       03780040
         LA    8,FILE                                                   03782062
         USING IHADCB,8                                                 03783062
         OPEN  ((8),OUTPUT)                                             03784062
         TM    DCBOFLGS,DCBOFOPN       OPEN COMPLETED ?                 03785062
         BO    WRT010                                                   03786062
         WTO   'EDLIN  Open output failed',ROUTCDE=11                   03787099
         B     DELCIB                                                   03788062
WRT010   DS    0H                                                       03789062
         LA    7,0                                                      03789162
         LA    9,LN1ST                                                  03789262
WRT012   DS    0H                                                       03789462
         L     9,LNNXT-LN(,9)                                           03789562
         LTR   9,9                                                      03789662
         BZ    WRT090                                                   03789762
         TM    LNFLG-LN(9),LNINUSE                                      03789862
         BNO   WRT012                                                   03789962
         LA    7,1(,7)                                                  03790062
         CH    7,CMDCOUNT                                               03790162
         BH    WRT090                                                   03790262
         LA    2,LNDATA-LN(,9)                                          03790462
         PUT   (8),(2)                                                  03790562
         B     WRT012                                                   03790662
WRT090   DS    0H                                                       03791162
         CLOSE ((8))                                                    03791262
         B     DELCIB                                                   03792040
*                                                                       03800036
HELP     DS    0H                                                       03810036
         SR    0,0                                                      03820019
         IC    0,CIBCONID                                               03830019
         WTO   ('&WTOC',C),                                            X03840033
               ('Command Overview                    &WHO',L),         X03850033
               ('&SEPRTR',L),                                          X03860033
               ('Edit           row data',D),                          X03870070
               ('Copy           (1st row),(last row),rowC',D),         X03880014
               ('Delete         (1st row)(,last row)D',D),             X03890036
               ('End            E',D),                                 X03900014
               ('Help           ?',D),                                 X03910014
               ('Insert         (row)I(data)',D),                      X03920099
               ('List           (1st row)(,last row)(,column)L',D),    X03930052
               ('Move           (1st row),(last row),rowM',D),         X03940014
               ('Page           (1st row)(,last row)(,column)P',D),    X03950099
               ('Quit           Q',D),                                 X03960014
               ('Replace        (row)R /old value/new value)',D),      X03970070
               ('Search         (row)?string',D),                      X03990036
               ('Save           (rows)W',DE),                          X04000014
               AREAID=A,DESC=(8,9),MCSFLAG=(REG0,RESP)                  04010018
*                                                                       04020040
DELCIB   DS    0H                                                       04030043
         TM    MYFLAG,TPG                                               04040043
         BO    WAIT                                                     04050043
         L     5,COMM                                                   04051099
         USING COMLIST,5                                                04052099
         L     3,COMCIBPT                                               04053099
         USING CIBNEXT,3                                                04054099
         QEDIT ORIGIN=COMCIBPT,BLOCK=(3)     DELETE CIB                 04060043
         LTR   15,15                                                    04070000
         BZ    WAIT                                                     04080000
         HEX   CIBDEL+30(8),(15)                                        04090001
         WTO   MF=(E,CIBDEL),ROUTCDE=11                                 04100000
         B     RETURN                                                   04110000
*                                                                       04120000
STOP     CLI   CIBVERB,CIBSTOP                                          04130000
         BE    STOPIT                                                   04140000
         HEX   BADVERB+34(2),CIBVERB                                    04150018
         WTO   MF=(E,BADVERB),ROUTCDE=11                                04160018
         B     STOPCIB                                                  04170000
STOPIT   DS    0H                                                       04180036
         WTO   'EDLIN  Stop command received',ROUTCDE=11                04190099
         B     QUIT                                                     04200036
*                                                                       04210036
STOPCIB  DS    0H                                                       04220043
         TM    MYFLAG,TPG                                               04230043
         BO    RETURN                                                   04240043
         QEDIT ORIGIN=COMCIBPT,BLOCK=(3)     DELETE CIB                 04250043
         LTR   15,15                                                    04260000
         BZ    RETURN                                                   04270000
         HEX   CIBDEL+30(8),(15)                                        04280001
         WTO   MF=(E,CIBDEL),ROUTCDE=11                                 04290000
RETURN   L     13,4(13)                                                 04300000
         RETURN (14,12),RC=0                                            04310000
*                                                                       04320000
WTODBG   DS    0H                                                       04320150
         BR    14                                                       04320277
         ST    14,WTODBGR                                               04320350
         HEX   WTOCMD+11(4),CMDRANGE                                    04321050
         HEX   WTOCMD+16(4),CMDRANGE+2                                  04322050
         HEX   WTOCMD+21(4),CMDBFORE                                    04323050
         HEX   WTOCMD+26(4),CMDCOUNT                                    04324050
         MVC   WTOCMD+31(1),CMD                                         04325050
         HEX   WTOCMD+33(4),CMDCOL                                      04326050
         HEX   WTOCMD+38(4),CMDLNG                                      04327050
         WTO   MF=(E,WTOCMD),ROUTCDE=11                                 04328050
         L     14,WTODBGR                                               04328150
         BR    14                                                       04328250
WTODBGR  DS    F                                                        04328350
*                                                                       04328499
LOCATE   DS    0H                      locate a row by number           04328599
         STM   14,12,LOCLSA                                             04328699
         LA    2,0                                                      04329699
         LA    3,LN1ST                                                  04329799
LOC010   DS    0H                                                       04329899
         L     1,LNNXT-LN(,3)          get next record                  04329999
         LTR   1,1                     was last in chain ?              04330099
         BZ    LOC024                  yes ...                          04330199
         LR    3,1                                                      04330299
         TM    LNFLG-LN(1),LNINUSE     line in use ?                    04330599
         BNO   LOC010                  no ...                           04330699
         LA    2,1(,2)                 increase line number             04330799
         CR    2,0                     row located ?                    04330899
         BL    LOC010                  no ...                           04330999
         LA    15,0                                                     04331499
         B     LOC090                                                   04331599
LOC024   DS    0H                                                       04331699
         LR    1,3                                                      04331799
         LA    15,4                                                     04331899
LOC090   DS    0H                                                       04331999
         L     14,LOCLSA                                                04332099
*              15 .. return code                                        04332199
         L     0,LOCLSA+8                                               04332299
*              1 ... a(row located)                                     04332399
*              2 ... number of row located                              04332499
         LM    3,12,LOCLSA+20                                           04332599
         BR    14                                                       04332699
LOCLSA   DS    15F                                                      04332799
*                                                                       04332850
LSA      DC    18F'0'                                                   04333000
EXTANSW  DS    0A                                                       04340043
COMM     DS    A                                                        04350043
TSO      DS    A                                                        04360043
WTORECB  DS    F                                                        04370036
SCIBDEL  WTO   'EDLIN  Start CIB not freed  RC=''........''',MF=L       04380099
CIBDEL   WTO   'EDLIN  CIB not freed  RC=''........''',MF=L             04390099
BADVERB  WTO   'EDLIN  Unknown command verb x''..''',MF=L               04400099
BADWTO   WTO   'EDLIN  Bad return code from WTO R15=x''........''',MF=L 04410099
WTOREAD  WTO   'EDLIN  The entire input file has been read',MF=L        04410199
WTONEW   WTO   'EDLIN  New dataset or member',MF=L                      04411099
WTOCMD   WTO   'EDLIN  .... .... .... .... . .... ....',MF=L            04420041
WTODMY   WTO   'EDLIN  IEFRDER error, is DUMMY or has LRECL = 0',MF=L   04421099
WTOINERR WTO   'EDLIN  cannot continue because of a syntax error',MF=L  04422099
*                                                                       04430000
UID      DS    X,CL8                                                    04431070
PWD      DS    X,CL8                                                    04432070
REPLY    DS    C                                                        04440040
LN1ST    DC    2A(0)                                                    04450021
LNCURA   DC    A(0)                                                     04451099
LNCURN   DS    H                                                        04452099
CONNID   DS    F                                                        04460022
PROMPT   DC    C'EDLIN'                                                 04470044
D        DS    D                                                        04480038
LRECL    DS    H                                                        04481057
*                                                                       04490021
WTOL     WTO   'EDLIN  ................................................X04500002
               ........................................................X04510002
               .........',MF=L                                          04520002
COLS     DC    C'----+----1----+----2----+----3----+----4----+----5----X04530040
               +----6----+----7----+----8'                              04540040
WTOLINE  WTO   ('... ..................................................X04550040
               ................',D),MF=L,CONNECT=                       04560040
LABEL2   WTO   ('... ----+----1----+----2----+----3----+----4----+----5X04570040
               ----+----6----+-',L),MF=L,CONNECT=                       04580040
WTOBOD   WTO   ('--------------------------- Bottom of data -----------X04581052
               ----------------',DE),                                  X04582052
               CONNECT=,MF=L                                            04583052
*                                                                       04590002
FILENAME DC    CL8'IEFRDER'                                             04591098
FILE     DCB   DDNAME=IEFRDER,DSORG=PS,MACRF=(PM,GM),                  X04600009
               EODAD=EOF,EXLST=EXLST                                    04610010
*                                                                       04620005
EXLST    DS    0H                                                       04630010
         DC    AL1(X'80'+X'11'),AL3(ABENDXIT)                           04640010
ABENDXIT DS    0H                                                       04650010
         USING ABXITL,1                                                 04660012
         CLC   ABXABEND,=X'013018'                                      04670013
         BNE   ABX090                                                   04680012
         MVI   ABXMASK,4               IGNORE ABEND                     04690012
         BR    14                                                       04700012
ABX090   DS    0H                                                       04710012
         MVI   ABXMASK,8               DELAY ABEND                      04720012
         BR    14                                                       04730010
         DROP  ,                                                        04740012
*                                                                       04750036
CMDPBLK  DS    0A                                                       04760040
CMD      DS    C                                                        04770040
         DS    X                                                        04780040
CMDRANGE DS    H,H                                                      04790040
CMDBFORE DS    H                                                        04820040
CMDCOUNT DS    H                                                        04821051
CMDCOL   DS    H                                                        04822051
CMDLNG   DS    H                                                        04830040
CMDDATA  DS    A                                                        04840040
CMDPBLKL EQU   *-CMDPBLK                                                04850040
*                                                                       04860040
BUFFER   DS    CL128                                                    04870045
*                                                                       04880045
MYFLAG   DC    X'00'                                                    04890043
TPG      EQU   X'80'                                                    04900043
*                                                                       04910043
PRSFLG   DS    X                                                        04920043
PRSNUM   EQU   X'01'                                                    04930040
PRSCMD   EQU   X'80'                                                    04940040
PRSFST   EQU   X'40'                                                    04950040
PRSLST   EQU   X'20'                                                    04960040
PRSBFR   EQU   X'10'                                                    04970040
PRSCNT   EQU   X'08'                                                    04980040
*                                                                       04980199
DYNRBPTR DC    A(DYNRB+X'80000000')                                     04981099
*                                                                       04982099
DYNRB    DS    0A                      SVC99 REQUEST BLOCK              04983099
         DC    AL1(20)                 LENGTH OF RB                     04984099
         DC    AL1(S99VRBAL)                                            04985099
         DC    H'0'                    FLAG1                            04986099
         DC    H'0'                    S99ERROR                         04987099
         DC    H'0'                    S99INFO                          04988099
         DC    A(DYNTUPL)              A(TEXT UNIT POINTER LIST)        04989099
         DC    F'0'                    RESERVED                         04989199
         DC    F'0'                    FLAG2                            04989299
*                                                                       04989399
DYNTUPL  DS    0F                      TEXT UNIT POINTER LIST           04989499
DYNTU1   DC    A(TU02)                                                  04989599
         DC    A(TU04)                                                  04989699
         DC    A(TU55+X'80000000')                                      04989799
*                                                                       04989899
TU02     DC    X'0002',AL2(1),AL2(0),CL54' '       DSN=...              04989999
TU04     DC    AL2(DALSTATS),AL2(1),AL2(1),X'08'   DISP=SHR             04990099
TU55     DC    X'0055',AL2(1),AL2(8),CL8' '        RETRIEVE DDNAME      04990199
*                                                                       04990299
MOVEDSN  MVC   TU02+6(0),0(15)                                          04990399
*                                                                       04991008
         LTORG                                                          05000045
*                                                                       05010045
ABXITL   DSECT                                                          05020012
ABXABEND DS    XL3                     SYSTEM COMPLETION CODE,RC        05030013
ABXMASK  DS    X                       OPTION MASK                      05040012
ABXRECOK EQU   X'08'                   OK TO RECOVER                    05050012
ABXIGNOK EQU   X'04'                   OK TO IGNORE                     05060012
ABXDLYOK EQU   X'02'                   OK TO DELAY                      05070012
ABXDCBAD DS    A                       A(DCB)                           05080012
ABXWKA   DS    A                       A(OPEN/CLOSE/EOV WORK AREA)      05090012
         DS    X                                                        05100012
ABXRWKA  DS    AL3                     A(OPEN/CLOSE/EOV WORK AREA)      05110012
*                                                                       05120012
LN       DSECT                                                          05130045
LNPRV    DS    A                       POINT TO PREV LINE               05140021
LNNXT    DS    A                       POINT TO NEXT LINE               05150021
LNFLG    DS    X                       FLAGS                            05151052
LNINUSE  EQU   X'80'                   LINE IN USE                      05152085
LNCUR    EQU   X'40'                   CURRENT LINE                     05153085
LNHDRL   EQU   *-LN                    LENGTH OF HEADER                 05160021
LNDATA   DS    0C                                                       05170021
*                                                                       05180021
         IEFZB4D0                                                       05182099
         IEFZB4D2                                                       05183099
*                                                                       05184099
         DSECT                                                          05190000
         IEZCOM                                                         05200000
         DSECT                                                          05210000
         IEZCIB                                                         05220000
         DCBD  DEVD=DA,DSORG=PS                                         05230007
         END   EDLIN                                                    05240001
