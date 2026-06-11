; ============================================================
; CIS-11: Test Score Calculator
; TEAM: CALC IS SHORT FOR CALCULATOR
; AUTHORS: Irving Gonzalez, Agustin Tapia, David Morales
; Inputs 5 scores, outputs min, max, average, letter grade
; ============================================================

        .ORIG x3000

; ------------------------------------------------------------
; MAIN
; ------------------------------------------------------------
MAIN    LEA R0, WELCOME     ; Prints welcome message
        PUTS

        ; Init stack pointer to base address
        LD R6, BASE

        ; Init score pointer to start of SCORES array
        LEA R1, SCORES
        ST R1, SPTR

        ; Init loop counter = 5
        LD R2, FIVE
        ST R2, CNT

        ; Init MIN = 101, MAX = 0, SUM = 0
        LD R3, C101
        ST R3, MIN
        AND R3, R3, #0
        ST R3, MAX
        ST R3, SUM

; -----------------------------------------------------------
; INPUT LOOP: read 5 scores
; ------------------------------------------------------------
INLP    LD R2, CNT
        BRz INDONE          ; if counter == 0, done inputting

        LEA R0, PROMPT
        PUTS

        JSR GETSCORE        ; read score -> R0

        ; store score via pointer
        LD R1, SPTR
        STR R0, R1, #0
        ADD R1, R1, #1
        ST R1, SPTR

        ; SUM += score
        LD R3, SUM
        ADD R3, R3, R0
        ST R3, SUM

        ; if score < MIN then MIN = score
        LD R3, MIN
        NOT R4, R0
        ADD R4, R4, #1      ; R4 = -score
        ADD R4, R3, R4      ; R4 = MIN - score
        BRn SKPMIN          ; MIN < score, skip
        ST R0, MIN
SKPMIN

        ; if score > MAX then MAX = score
        LD R3, MAX
        NOT R4, R3
        ADD R4, R4, #1      ; R4 = -MAX
        ADD R4, R0, R4      ; R4 = score - MAX
        BRnz SKPMAX         ; score <= MAX, skip
        ST R0, MAX
SKPMAX

        LD R2, CNT
        ADD R2, R2, #-1
        ST R2, CNT
        BR INLP

INDONE

; ------------------------------------------------------------
; COMPUTE AVERAGE: AVG = SUM / 5 using DIV subroutine
; ------------------------------------------------------------
        LD R3, SUM          ; R3 = dividend
        LD R2, FIVE         ; R2 = divisor (5)
        JSR DIV             ; -> R4 = quotient, R5 = remainder
        ST R4, AVG

; ------------------------------------------------------------
; PRINT RESULTS
; ------------------------------------------------------------
        LEA R0, RLINE
        PUTS

        ; Print MIN
        LEA R0, SMIN
        PUTS
        LD R3, MIN
        JSR PRINTNUM
        LD R0, LF
        OUT

        ; Print MAX
        LEA R0, SMAX
        PUTS
        LD R3, MAX
        JSR PRINTNUM
        LD R0, LF
        OUT

        ; Print AVG
        LEA R0, SAVG
        PUTS
        LD R3, AVG
        JSR PRINTNUM
        LD R0, LF
        OUT

        ; Print Grade
        LEA R0, SGRADE
        PUTS
        JSR PRINTGRADE
        LD R0, LF
        OUT

        HALT

; ------------------------------------------------------------
; CONSTANTS AND DATA  (right after HALT, close to MAIN)
; ------------------------------------------------------------
BASE    .FILL xFE00         ; stack base
FIVE    .FILL #5
C101    .FILL #101
LF      .FILL #10
NEGLF   .FILL #-10
NEGZRO  .FILL #-48          ; -ASCII '0'
SPTR    .BLKW 1
CNT     .BLKW 1
MIN     .BLKW 1
MAX     .BLKW 1
SUM     .BLKW 1
AVG     .BLKW 1
SCORES  .BLKW 5

WELCOME .STRINGZ "WELCOME! PLEASE ENTER YOUR SCORES!\n\n"
PROMPT  .STRINGZ "Enter score: "
RLINE   .STRINGZ "\n-- Results --\n"
SMIN    .STRINGZ "Min: "
SMAX    .STRINGZ "Max: "
SAVG    .STRINGZ "Avg: "
SGRADE  .STRINGZ "Grade: "

; ------------------------------------------------------------
; SUBROUTINE: GETSCORE
;   Reads digits from keyboard until Enter, builds integer
;   Returns value in R0
;   Uses stack to save/restore R1 R2 R3 R7
; ------------------------------------------------------------
GETSCORE
        ADD R6, R6, #-1
        STR R7, R6, #0
        ADD R6, R6, #-1
        STR R1, R6, #0
        ADD R6, R6, #-1
        STR R2, R6, #0
        ADD R6, R6, #-1
        STR R3, R6, #0

        AND R1, R1, #0      ; R1 = accumulated value

GSLOOP  GETC
        OUT                 ; display character to console

        ; check for Enter (newline = 10)
        LD R2, GS_NEGLF
        ADD R3, R0, R2
        BRz GSDONE

        ; convert ASCII digit -> number: digit = char - 48
        LD R2, GS_NEGZRO
        ADD R0, R0, R2      ; R0 = digit value

        ; R1 = R1*10 + digit
        ADD R2, R1, R1      ; R2 = R1*2
        ADD R3, R2, R2      ; R3 = R1*4
        ADD R3, R3, R3      ; R3 = R1*8
        ADD R1, R3, R2      ; R1 = R1*10
        ADD R1, R1, R0      ; R1 = R1*10 + digit

        BR GSLOOP

GSDONE  LD R0, GS_LF
        OUT
        ADD R0, R1, #0      ; return value in R0

        LDR R3, R6, #0
        ADD R6, R6, #1
        LDR R2, R6, #0
        ADD R6, R6, #1
        LDR R1, R6, #0
        ADD R6, R6, #1
        LDR R7, R6, #0
        ADD R6, R6, #1
        RET

; Local constants for GETSCORE
GS_NEGLF  .FILL #-10
GS_NEGZRO .FILL #-48
GS_LF     .FILL #10

; ------------------------------------------------------------
; SUBROUTINE: DIV
;   Divides R2 by R3
;   Returns quotient in R4, remainder in R5
;   Saves/restores R2 R3 via SAVE1/SAVE2
; ------------------------------------------------------------
DIV     ST R2, SAVE1
        ST R3, SAVE2
        AND R4, R4, #0      ; quotient = 0
        NOT R2, R2
        ADD R2, R2, #1      ; R2 = -dividend (2s complement)
DVLOOP  AND R5, R5, #0      ; clear R5
        ADD R4, R4, #1
        ADD R5, R3, #0      ; R5 = current divisor value
        ADD R3, R3, R2      ; R3 = R3 - dividend_abs... 
        ; Note: DIV here divides R3 by |R2|
        ; We need dividend/divisor, so we swap: divide R3(divisor role) by negated R2
        BRzp DVLOOP
        ADD R4, R4, #-1
        LD R2, SAVE1
        LD R3, SAVE2
        RET

SAVE1   .FILL #0
SAVE2   .FILL #0

; ------------------------------------------------------------
; SUBROUTINE: PRINTNUM
;   Prints value in R3 as decimal (0-100)
;   Uses PUSH/POP stack to reverse digits
;   Saves/restores R1 R2 R3 R4 R5 R7
; ------------------------------------------------------------
PRINTNUM
        ADD R6, R6, #-1
        STR R7, R6, #0
        ADD R6, R6, #-1
        STR R1, R6, #0
        ADD R6, R6, #-1
        STR R2, R6, #0
        ADD R6, R6, #-1
        STR R3, R6, #0
        ADD R6, R6, #-1
        STR R4, R6, #0
        ADD R6, R6, #-1
        STR R5, R6, #0

        ; Saves top of stack position so we know where digits start
        ST R6, PN_STKTOP

        ; Push digits onto stack (LSB first) using DIV by 10
        
PNPUSH  AND R2, R2, #0
        ADD R2, R2, #10     ; divisor = 10
        ; DIV inline (can't JSR DIV, get error with saves)
        ; so we do it inline here
        ADD R4, R3, #0      ; R4 = working value
        AND R1, R1, #0      ; R1 = quotient
        LD R5, PN_NEG10
PNDVLP  ADD R4, R4, R5      ; R4 -= 10
        BRn PNDVDN
        ADD R1, R1, #1
        BR PNDVLP
PNDVDN  ; remainder = R4 + 10
        LD R5, PN_TEN
        ADD R5, R4, R5      ; R5 = remainder (ones digit of this pass)

        ; DECODE: add 48 to convert digit to ASCII
        ADD R0, R5, #0
        ADD R0, R0, #15
        ADD R0, R0, #15
        ADD R0, R0, #15
        ADD R0, R0, #3      ; R0 = ASCII digit

        ; PUSH digit onto stack
        ADD R6, R6, #-1
        STR R0, R6, #0

        ADD R3, R1, #0      ; R3 = quotient, next iteration
        BRp PNPUSH          ; if quotient > 0, keep going

        ; POP and print digits (now in correct order)
PNPOP   LD R4, PN_STKTOP    ; R4 = saved stack top
        NOT R4, R4
        ADD R4, R4, #1      ; R4 = -stack top
        ADD R4, R6, R4      ; R4 = SP - stack top (negative if more digits remain)
        BRzp PNDONE         ; if SP >= stack top, stack is empty

        LDR R0, R6, #0      ; POP
        ADD R6, R6, #1
        OUT
        BR PNPOP

PNDONE
        LDR R5, R6, #0
        ADD R6, R6, #1
        LDR R4, R6, #0
        ADD R6, R6, #1
        LDR R3, R6, #0
        ADD R6, R6, #1
        LDR R2, R6, #0
        ADD R6, R6, #1
        LDR R1, R6, #0
        ADD R6, R6, #1
        LDR R7, R6, #0
        ADD R6, R6, #1
        RET

; Local constants for PRINTNUM
PN_NEG10  .FILL #-10
PN_TEN    .FILL #10
PN_STKTOP .BLKW 1

; ------------------------------------------------------------
; SUBROUTINE: PRINTGRADE
;   Loads AVG, prints letter grade
;   90-100=A  80-89=B  70-79=C  60-69=D  0-59=F
;   Saves/restores R0 R1 R2 R7
; ------------------------------------------------------------
PRINTGRADE
        ADD R6, R6, #-1
        STR R7, R6, #0
        ADD R6, R6, #-1
        STR R0, R6, #0
        ADD R6, R6, #-1
        STR R1, R6, #0
        ADD R6, R6, #-1
        STR R2, R6, #0

        LD R0, AVG          ; load average

        LD R1, PG_N90
        ADD R2, R0, R1      ; avg - 90
        BRn PGB
        LD R0, PG_A
        OUT
        BR PGDONE

PGB     LD R1, PG_N80
        ADD R2, R0, R1
        BRn PGC
        LD R0, PG_B
        OUT
        BR PGDONE

PGC     LD R1, PG_N70
        ADD R2, R0, R1
        BRn PGD
        LD R0, PG_C
        OUT
        BR PGDONE

PGD     LD R1, PG_N60
        ADD R2, R0, R1
        BRn PGF
        LD R0, PG_D
        OUT
        BR PGDONE

PGF     LD R0, PG_F
        OUT

PGDONE
        LDR R2, R6, #0
        ADD R6, R6, #1
        LDR R1, R6, #0
        ADD R6, R6, #1
        LDR R0, R6, #0
        ADD R6, R6, #1
        LDR R7, R6, #0
        ADD R6, R6, #1
        RET

; Local constants for PRINTGRADE
PG_N90  .FILL #-90
PG_N80  .FILL #-80
PG_N70  .FILL #-70
PG_N60  .FILL #-60
PG_A    .FILL #65
PG_B    .FILL #66
PG_C    .FILL #67
PG_D    .FILL #68
PG_F    .FILL #70

        .END
