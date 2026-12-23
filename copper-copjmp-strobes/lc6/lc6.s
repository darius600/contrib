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
; lc6: Copper DMA is on during VSYNC. copper0 runs from the top of the frame,
; draws the legend and waits for line $C0. In line $70, the CPU switches
; Copper DMA off and strobes COPJMP1 and COPJMP2 with a single long-word
; write: MOVE.L #0,COPJMP1 writes $DFF088 first and $DFF08A two colour clocks
; later. In line $80, Copper DMA is switched on again. Which list does the
; Copper run?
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

	; Install Copper lists
	lea    	copper0(pc),a0
	move.l	a0,COP1LC(a1)
	lea    	copper2(pc),a0
	move.l	a0,COP2LC(a1)
	move.w  COPJMP1(a1),d0

	; Enable Copper DMA
	move.w  #$8280,DMACON(a1)

.mainLoop:
	lea     VHPOSR(a1),a3
.loop1
	move.w  (a3),d2             ; Wait for rasterline $60
	and     #$FF00,d2
	cmp.w   #$6000,d2
	bne     .loop1
	and     #1,VPOSR(a1)
	bne     .loop1

	lea    	copper1(pc),a0      ; The Copper waits in copper0. Load the
	move.l	a0,COP1LC(a1)       ; location registers for the test.
	lea    	copper2(pc),a0
	move.l	a0,COP2LC(a1)

.loop2
	move.w  (a3),d2             ; Wait for rasterline $70
	and     #$FF00,d2
	cmp.w   #$7000,d2
	bne     .loop2
	and     #1,VPOSR(a1)
	bne     .loop2

	move.w  #$0080,DMACON(a1)   ; Copper DMA off
	move.w  #$888,COLOR00(a1)   ; Stays grey if the Copper does not restart
	move.l  #0,COPJMP1(a1)      ; Strobe COPJMP1, then COPJMP2

.loop3
	move.w  (a3),d2             ; Wait for rasterline $80
	and     #$FF00,d2
	cmp.w   #$8000,d2
	bne     .loop3
	and     #1,VPOSR(a1)
	bne     .loop3

	move.w  #$8080,DMACON(a1)   ; Copper DMA on

.loop4
	move.w  (a3),d2             ; Wait for rasterline $90
	and     #$FF00,d2
	cmp.w   #$9000,d2
	bne     .loop4
	and     #1,VPOSR(a1)
	bne     .loop4

	lea    	copper0(pc),a0      ; Start the next frame with copper0 again
	move.l	a0,COP1LC(a1)

	bra	.mainLoop

;
; Copper lists
;
; copper0 runs from the top of every frame. It draws the legend and waits for
; line $C0. If the Copper resumes this list after Copper DMA has been switched
; on again, the screen turns magenta in line $C0.
;

copper0:
	LEGEND
	dc.w	$C007,$FFFE
	dc.w	COLOR00,$F0F
	dc.w	$FFFF,$FFFE

;
; During the test, COP1LC points to copper1 and COP2LC to copper2. 'coppers'
; is a multiple of $400, so the four candidate start addresses hold four
; different lists:
;
;   coppers+$000  copperAnd  yellow  COP1LC & COP2LC
;   coppers+$100  copper1    red     COP1LC
;   coppers+$200  copper2    green   COP2LC
;   coppers+$300  copperOr   blue    COP1LC | COP2LC
;

	cnop	0,$400
coppers:

copperAnd:
	dc.w	COLOR00,$FF0
	dc.w	$FFFF,$FFFE
	GAP	$100

copper1:
	dc.w	COLOR00,$F00
	dc.w	$FFFF,$FFFE
	GAP	$200

copper2:
	dc.w	COLOR00,$0F0
	dc.w	$FFFF,$FFFE
	GAP	$300

copperOr:
	dc.w	COLOR00,$00F
	dc.w	$FFFF,$FFFE
