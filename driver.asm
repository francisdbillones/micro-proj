STACK          EQU   $00C3
INTVEC         EQU   $00EB
PROG           EQU   $0000
PORTB          EQU   $1004
DDRC           EQU   $1007
TMSK2          EQU   $1024
TFLG2          EQU   $1025
PACTL          EQU   $1026
RTI_ACK        EQU   $40
SECOND_PERIOD  EQU   244
COMP_PERIODS   EQU   7
COMPENSATION   EQU   1

STARTING_TIME     EQU   $00A0
RUNNING_SECS      EQU   $00A1
TICKS             EQU   $00A3
SECOND_PERIODS    EQU   $00A4

         ORG   PROG
START    LDS   #STACK
         CLR   STARTING_TIME
         LDX   #$0000
         STX   RUNNING_SECS
         LDAA  #SECOND_PERIOD
         STAA  TICKS
         LDAA  #COMP_PERIODS
         STAA  SECOND_PERIODS
         LDAA  #$FF
         STAA  PORTB
         STAA  DDRC
         LDAA  #RTI_ACK
         STAA  TFLG2
         LDAA  #$00
         STAA  PACTL
         LDAA  #RTI_ACK
         STAA  TMSK2
         CLI
AGAIN    NOP
         BRA   AGAIN

RTI_ISR  LDAA  #RTI_ACK
         STAA  TFLG2
         DEC   TICKS
         BNE   INTRET
         DEC   SECOND_PERIODS
         BNE   PERIOD
         LDAA  #COMP_PERIODS
         STAA  SECOND_PERIODS
         LDAA  #COMPENSATION
         STAA  TICKS
         RTI
PERIOD   LDX   RUNNING_SECS
         INX
         STX   RUNNING_SECS
         LDAA  #SECOND_PERIOD
         STAA  TICKS
INTRET   RTI

         ORG   INTVEC
         JMP   RTI_ISR

         ORG   $BFF0
         FDB   INTVEC
