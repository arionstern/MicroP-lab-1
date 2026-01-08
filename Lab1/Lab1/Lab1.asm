;
; Lab1.asm
;
; Created: 9/9/2025 4:18:13 PM
; Author : arist
;

;Lab 1, Section 22
;Name: Arion Stern
;Class #: 11303
;PI Name: Ian Santamauro
;Description: This program filters data stored in a predefined input table
;			  according to specified conditions and stores the resulting
;			  subset of values into an output table.


; Replace with your application code
;************************************************************************
;  File name: lab1.asm
;  Author:  Christopher Crary
;  Last Modified By: Dr. Schwartz
;  Last Modified On: 27 Aug 2025
;  Description: To filter data stored within a predefined input table 
;				based on a set of given conditions and store 
;				a subset of filtered values into an output table.
;************************************************************************
;*********************************INCLUDES*******************************
.include "ATxmega128a1udef.inc"
;***********END OF INCLUDES******************************
;*********************************EQUATES********************************
; potentially useful expressions
.equ NULL = 0
.equ ThirtySeven = 3*7 + 37/3 - (3-7)  ; 21 + 12 + 4
.equ Inputs = 0xDADD
.equ outputs = 0x3744

.def Inpt_r16 = r16
.def EOT_r17 = r17
;.def bit7_r18 = r18
;.def temp_r19 = r19


;***********END OF EQUATES*******************************
;***********MEMORY CONFIGURATION*************************
; program memory constants (if necessary)
.cseg
.org Inputs
IN_TABLE:
.db 33, 0xB4, 0b00110100, '8', 218, 0b11100100, 0xB8, 0b01000111, 'n', 118, '.', 0xD0, 0xCC, 062, 0b01111101, NULL
; label below is used to calculate size of input table
IN_TABLE_END:

; data memory allocation (if necessary)
.dseg
; initialize the output table starting address
.org outputs

OUT_TABLE:
.byte (IN_TABLE_END - IN_TABLE)
;***********END OF MEMORY CONFIGURATION***************
;***********MAIN PROGRAM*******************************
.cseg
; configure the reset vector 
;	(ignore meaning of "reset vector" for now)
.org 0x0
	rjmp MAIN

; place main program after interrupt vectors 
;	(ignore meaning of "interrupt vectors" for now)
.org 0x100
MAIN:
; point appropriate indices to input/output tables (is RAMP needed?)
ldi ZL, low(IN_TABLE<<1)
ldi ZH, high(IN_TABLE<<1)
ldi r16, byte3(IN_TABLE<<1) 
out CPU_RAMPZ, r16

ldi YL, low(OUT_TABLE)
ldi YH, high(OUT_TABLE)
; loop through input table, performing filtering and storing conditions
LOOP:
	; load value from input table into an appropriate register
	elpm inpt_r16, Z+
	ldi EOT_R17, NULL

	; determine if the end of table has been reached (perform general check)
	cp inpt_r16, eot_r17
	

	; if end of table (EOT) has been reached, i.e., the NULL character was 
	; encountered, the program should branch to the relevant label used to
	; terminate the program (e.g., DONE)
	BREQ DONE

	; if EOT was not encountered, perform the first specified 
	; overall conditional check on loaded value (CONDITION_1)
CHECK_1:
	; check if the CONDITION_1 is met (bit 7 of # is cleared); 
	;   if not, branch to FAILED_CHECK1

	sbrc Inpt_r16, 7
	rjmp FAILED_CHECK1
	
	
	; since the CONDITION_1 is met, perform the specified operation
	;   (multiply # by 2, unsigned)
	LSL inpt_r16


	; check if CONDITION_1a is met (result < 111); if so, then 
	;   jump to LESS_THAN_111; else store nothing and go back to LOOP
	ldi  r20, 111
	cp inpt_r16, r20
	BRLO LESS_THAN_111

	rjmp LOOP

LESS_THAN_111:
	; add 12 and store the result
	ldi r22, 12
	add inpt_r16, r22
	st Y+, inpt_r16

	rjmp LOOP

	
FAILED_CHECK1:
	; since the CONDITION_1 is NOT met (bit 7 of # is set),
	;    perform the second specified operation 
	;    (divide by 2 [unsigned])
	LSR inpt_r16
	



	; check if CONDITION_2b is met (result >= 71); if so, jump to
	;    GREATER_EQUAL_71 (and do the next specified operation);
	;    else store nothing and go back to LOOP	
	ldi r21, 71
	cp inpt_r16, r21
	BRSH GREATER_EQUAL_71

	rjmp LOOP
	
GREATER_EQUAL_71:
	; add 7 and store the result 
	ldi r23, 7
	ADD inpt_r16, r23
	st Y+, inpt_r16


	;go back to LOOP
	rjmp LOOP
	
; end of program (infinite loop)
DONE: 
	ldi r24, 0
	st Y, r24
	rjmp DONE
;***********END OF MAIN PROGRAM **********************
