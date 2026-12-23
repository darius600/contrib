	include "../../../../include/registers.i"
	include "hardware/dmabits.i"
	include "hardware/intbits.i"
	include "ministartup.s"

LVL1_INT_VECTOR		equ $64
LVL2_INT_VECTOR	    equ $68
LVL3_INT_VECTOR		equ $6c
LVL4_INT_VECTOR		equ $70
LVL5_INT_VECTOR		equ $74
LVL6_INT_VECTOR		equ $78

;
; lc5: Copper DMA is off during VSYNC, so the restart from COP1LC at the
; beginning of the frame is still pending. The VBLANK interrupt handler
; strobes COPJMP2 and switches Copper DMA on. Which list does the Copper run?
;
; Same situation as in lc1b, but COP2LC is not modified after the strobe, and
; the Copper lists are placed at addresses that tell COP1LC, COP2LC,
; COP1LC|COP2LC and COP1LC&COP2LC apart (see the end of this file).
;

; Legend: four bars in the colours that identify the start address
LEGEND	macro
	dc.w	COLOR00,$000
	dc.w	$3007,$FFFE
	dc.w	COLOR00,$F00		; red:    COP1LC
	dc.w	$3807,$FFFE
	dc.w	COLOR00,$0F0		; green:  COP2LC
	dc.w	$4007,$FFFE
	dc.w	COLOR00,$00F		; blue:   COP1LC | COP2LC
	dc.w	$4807,$FFFE
	dc.w	COLOR00,$FF0		; yellow: COP1LC & COP2LC
	dc.w	$5007,$FFFE
	dc.w	COLOR00,$000
	endm

; Fills the space up to coppers+\1 with 'MOVE #$FFF,COLOR00' instructions and
; puts an END right in front of the next list. A Copper that starts anywhere
; inside the gap turns the background white and stops.
GAP	macro
	dcb.l	(\1-4-(*-coppers))/4,(COLOR00<<16)|$FFF
	dc.w	$FFFF,$FFFE
	endm

MAIN:
	; Load OCS base address into a1
	lea CUSTOM,a1

	; Disable interrupts and DMA
	move.w  #$7FFF,INTENA(a1)
	move.w  #$7FFF,DMACON(a1)

	; Disable all bitplanes
	move.w  #$200,BPLCON0(a1)

	; Install interrupt handlers
	lea	    irq3(pc),a2
 	move.l	a2,LVL3_INT_VECTOR

	; Install Copper lists (the location registers are never changed again)
	lea    	copper1(pc),a0
	move.l	a0,COP1LC(a1)
	lea    	copper2(pc),a0
	move.l	a0,COP2LC(a1)
	move.w  COPJMP1(a1),d0

	; Enable Copper DMA
	move.w  #$8280,DMACON(a1)

	; Enable interrupts
	move.w	#$C020,INTENA(a1)

.mainLoop:
	lea     VHPOSR(a1),a3
.loop
	move.w  (a3),d2             ; Wait for rasterline $F0
	and     #$FF00,d2
	cmp.w   #$F000,d2
	bne     .loop
	and     #1,VPOSR(a1)
	bne     .loop

	move.w  #$888,COLOR00(a1)
	move.w  #$0080,DMACON(a1)   ; Copper DMA off (until the next VBLANK)

	bra.b	.mainLoop

irq3:
	move.w  #$0020,INTREQ(a1)   ; Acknowledge

	move.w  #0,COPJMP2(a1)      ; Strobe COPJMP2 while Copper DMA is off

	move.w  #$888,COLOR00(a1)   ; Stays grey if the Copper does not start
	move.w  #$8080,DMACON(a1)   ; Copper DMA on
	rte

;
; Copper lists
;
; COP1LC points to copper1 and COP2LC to copper2. 'coppers' is a multiple of
; $400, so the four candidate start addresses hold four different lists:
;
;   coppers+$000  copperAnd  yellow  COP1LC & COP2LC
;   coppers+$100  copper1    red     COP1LC
;   coppers+$200  copper2    green   COP2LC
;   coppers+$300  copperOr   blue    COP1LC | COP2LC
;
; Each list draws the legend and paints the frame from line $60 on in its own
; colour.
;

	cnop	0,$400
coppers:

copperAnd:
	LEGEND
	dc.w	$6007,$FFFE
	dc.w	COLOR00,$FF0
	dc.w	$FFFF,$FFFE
	GAP	$100

copper1:
	LEGEND
	dc.w	$6007,$FFFE
	dc.w	COLOR00,$F00
	dc.w	$FFFF,$FFFE
	GAP	$200

copper2:
	LEGEND
	dc.w	$6007,$FFFE
	dc.w	COLOR00,$0F0
	dc.w	$FFFF,$FFFE
	GAP	$300

copperOr:
	LEGEND
	dc.w	$6007,$FFFE
	dc.w	COLOR00,$00F
	dc.w	$FFFF,$FFFE
