STACK    EQU   $00C3
INTVEC   EQU   $00EB
PROG     EQU   $0000
PORTB    EQU   $1004
DDRC     EQU   $1007
TMSK2    EQU   $1024
TFLG2    EQU   $1025
PACTL    EQU   $1026
RTI_ACK  EQU   $40

         ORG   PROG
START    LDS   #STACK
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

VAR1     FCB   #$FF

RTI_ISR  LDAA  #RTI_ACK
         STAA  TFLG2        
         LDAA  VAR1
         EORA  #$03
         STAA  VAR1
         STAA  PORTB
INTRET   RTI

         ORG   INTVEC
         JMP   RTI_ISR

         ORG   $BFF0        ; RTI vector (bootstrap mode)
         FDB   INTVEC

