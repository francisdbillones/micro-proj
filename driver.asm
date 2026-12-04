RAM_BASE       EQU   $0000
STACK          EQU   $00FF
EPROM_BASE     EQU   $E000
DISP_LATCH     EQU   $A000
VECTORS        EQU   $FFD6

TMSK2          EQU   $1024
TFLG2          EQU   $1025
PACTL          EQU   $1026
SECOND_PERIOD  EQU   244
COMP_PERIODS   EQU   7
COMPENSATION   EQU   1
MS_LIMIT       EQU   60
HRS_LIMIT      EQU   24
DIG_RIGHT      EQU   $80
RTI_ACK        EQU   $40
SEG_BLANK      EQU   $7F

INTRVL_ONE        EQU   488
INTRVL_TWO        EQU   549
INTRVL_THREE      EQU   1038
INTRVL_FOUR       EQU   1099
INTRVL_FIVE       EQU   1587
INTRVL_SIX        EQU   1831

         ORG   RAM_BASE
TICKS          RMB   1
SECOND_PERIODS RMB   1
HRS            RMB   1
MINS           RMB   1
SECS           RMB   1
DISP_TICKS     RMB   2

         ORG   EPROM_BASE
START    LDS   #STACK
         LDAA  #SECOND_PERIOD
         STAA  TICKS
         LDAA  #COMP_PERIODS
         STAA  SECOND_PERIODS
         LDAA  #12
         STAA  HRS
         LDAA  #34
         STAA  MINS
         LDAA  #52
         STAA  SECS
         CLRA
         STAA  DISP_TICKS
         STAA  DISP_TICKS+1
         LDAA  #RTI_ACK
         STAA  TFLG2
         STAA  TMSK2
         CLI
AGAIN    BRA   AGAIN

RTI_ISR  LDAA  #RTI_ACK
         STAA  TFLG2
         LDX   DISP_TICKS
         INX   
         STX   DISP_TICKS
         BSR   DISPLAY
         DEC   TICKS
         BNE   INTRET
         DEC   SECOND_PERIODS
         BNE   PERIOD
         LDAA  #COMP_PERIODS+1
         STAA  SECOND_PERIODS
         LDAA  #COMPENSATION
         STAA  TICKS
         RTI
PERIOD   BSR   INC_TIME
         LDAA  #SECOND_PERIOD
         STAA  TICKS
INTRET   RTI


INC_TIME LDX   #SECS
ITLOOP   INC   0,X
         LDAA  0,X
         CPX   #HRS
         BEQ   HOURS
         CMPA  #MS_LIMIT
         BLO   OK
         CLR   0,X
         DEX
         BRA   ITLOOP
HOURS    CMPA  #HRS_LIMIT
         BLO   OK
         CLR   0,X
OK       RTS

DISPLAY  LDAB  HRS
         CPX   #INTRVL_ONE
         BLO   SHOWVAL
         CPX   #INTRVL_TWO
         BLO   SHOWNOP
         LDAB  MINS
         CPX   #INTRVL_THREE
         BLO   SHOWVAL
         CPX   #INTRVL_FOUR
         BLO   SHOWNOP
         LDAB  SECS
         CPX   #INTRVL_FIVE
         BLO   SHOWVAL
         CPX   #INTRVL_SIX
         BLO   SHOWNOP
         CLR   DISP_TICKS
         CLR   DISP_TICKS+1
         RTS

SHOWVAL  CLRA
         LDX   #10
         IDIV
         LDAA  DISP_TICKS+1
         LSRA
         LDAA  #DIG_RIGHT
         BCC   LOOKUP
         XGDX
LOOKUP   LDX   #SEGTAB
         ABX
         ORAA  0,X
         STAA  DISP_LATCH
         RTS

SHOWNOP  LDAA  #SEG_BLANK
         STAA  DISP_LATCH
         RTS

SEGTAB   FCB   $08,$6D,$42,$44,$25,$14,$10,$4D,$00,$04

         ORG   VECTORS
         FDB   START
         FDB   START
         FDB   START
         FDB   START
         FDB   START
         FDB   START
         FDB   START
         FDB   START
         FDB   START
         FDB   START
         FDB   START
         FDB   START
         FDB   START
         FDB   RTI_ISR
         FDB   START
         FDB   START
         FDB   START
         FDB   START
         FDB   START
         FDB   START
         FDB   START
