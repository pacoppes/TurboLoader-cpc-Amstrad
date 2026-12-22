; Turbo bueno para agregar cargas sin cabecera tipo 16 a 4000 kbps o 4200 kbps

cpantalla equ 0 ; 0 No tiene pantalla; 1 con pantalla
DIR_INICIAL_CODE EQU &0258
LONG_CODE EQU &a500
DIR_EJEC_CODE EQU &89b3

LONG_CADENA	EQU Fin_mensaje-mensaje
MITAD_CADENA	EQU LONG_CADENA/2
POS_TEXTO	EQU 20-MITAD_CADENA

org &ae00
jp Inicio

mensaje:
    DB "Titus Classiques Volume 1"
Fin_mensaje:
    DB 0          ; Byte nulo para marcar el final del texto
;Colores pantalla de carga si existe
.colores			

db &54,&4b,&40,&56  ; Pone tintas 0, 1, 2, 3
; Tiene los bits 7–6 = 01 (INKR, asignar color) y los bits 4–0 = &14 (20) negro
; &54 = Negro, &4C = Rojo brillante, &53 = cian brillante, &43 = Amarillo pastel

Inicio:
PUSH AF
PUSH BC
PUSH DE
PUSH HL
PUSH IX

call pantalla
di

call motor_on	; motor on

if cpantalla

ld ix,#4000	; dir inicial carga pantalla en buffer &4000
ld a,#16	; id=16 turbo load
ld de,#4000	; Longitud de datos
call carga_cinta	; rutina de carga turbo
jp nc,#0000 ; Si hay error, hace reset

ld bc,#7f00	; Pone los colores de tinta para la pantalla
ld hl,colores
ld a,#04	; número de colores de tinta
.l3028
out (c),c
outi
inc b
inc c
dec a
jr nz,l3028

LD HL,#4000 ; Movemos pantalla a su sitio.
LD DE,#C000 ; Destino
LD BC,#4000 ; Longitud
LDIR

endif

ld ix,DIR_INICIAL_CODE		; Dirección destino codigo
ld a,&0016		; Id=16
ld de,LONG_CODE		; Longitud de datos	
call carga_cinta		; Carga de cinta
jp nc,&0000

CALL motor_off
EI
POP IX
POP HL
POP DE
POP BC
POP AF
jp DIR_EJEC_CODE




.carga_cinta

EXX
PUSH BC
PUSH DE
PUSH HL
CALL inicio_cinta
POP HL
POP DE
POP BC
EXX
RET

.inicio_cinta
ld bc,#7f10
out (c),c
ld c,a
ld hl,#534c
exx
.l3061
push de
call l30af
pop de
jr nc,l3061
exx
ld hl,#4a44
exx
ld bc,#ffff
ld (l3092),bc
inc b
.l3075
call l30ef
ret nc
ld (ix+#00),a
inc ix
dec b
call z,l3091
ret nc
dec de
ld a,d
or e
jr nz,l3075
cp b
scf
ret z
.l308b
call l30ef
ret nc
djnz l308b
.l3093 equ $ + 2
.l3092 equ $ + 1
.l3091
ld bc,#0000
call l30ef
ret nc
or b
inc a
jr nz,l30ab
call l30ef
ret nc
or c
ld (l3092),a
ld (l3093),a
inc a
ld b,a
scf
ret z
.l30ab
ld a,#02
or a
ret
.l30af
ld l,#55
call l3120
ret nc
ld de,#0000
ld h,d
.l30b9
call l3120
ret nc
ex de,hl
ld b,#00
add hl,bc
ex de,hl
dec h
jr nz,l30b9
.l30c5
ld h,c
ld a,c
sub d
ld c,a
sbc a
ld b,a
ex de,hl
add hl,bc
ex de,hl
call l3120
ret nc
ld a,d
srl a
srl a
adc d
sub h
jr c,l30c5
sub c
jr c,l30c5
ld a,d
rra
adc d
ld h,a
ld (l30f4),hl
call l30ef
ret nc
exx
xor c
exx
ret nz
scf
ret
.l30ef
push de
push bc
ld e,#08
.l30f4 equ $ + 1
.l30f3
ld hl,#0000
call l3120
call c,l3128
jr nc,l311d
ld a,h
sub c
sbc a
rl d
ld hl,(l3092)
xor h
jp p,l3113
ld a,h
xor #08
ld h,a
ld a,l
xor #10
ld l,a
scf
.l3113
adc hl,hl
ld (l3092),hl
dec e
jr nz,l30f3
ld a,d
scf
.l311d
pop bc
pop de
ret
.l3120
ld a,r
rrca
rrca
inc a
and #1f
ld c,a
.l3128
ld b,#f5
.l312a
ld a,c
add #02
ld c,a
jr c,l3147
in a,(c)
xor l
and #80
jr nz,l312a
ld r,a
rrc l
exx
jr c,l3143
out (c),l
exx
scf
ret
.l3143
out (c),h
exx
ret
.l3147
xor a
inc a
ret
.motor_off		; Motor off
ld bc,#f708
out (c),c
ret
.motor_on			; Motor on
ld bc,#f709
out (c),c
ret

.pantalla
LD A,1
CALL &BC0E 	; Mode 1

LD BC,&0000
CALL &BC38 	; Borde a 0

LD A,1
CALL &BB90 ; Pone pen a 1

	LD H, POS_TEXTO        ; Columna depende de la longitud del texto
    LD L, 11         ; Fila 11 (Y)
    CALL &BB75 ; Posiciona el cursor
LD HL, mensaje      ; Apunta HL al inicio de la cadena de texto

buclet:
    LD A, (HL)      ; Carga en A el carácter actual
    OR A            ; Comprueba si A es 0 (equivalente a CP 0, pero más rápido)
    RET Z           ; Si es 0, termina la subrutina y vuelve 
    CALL &BB5A      ; Llama al firmware para imprimir el carácter en pantalla
    INC HL          ; Avanza al siguiente byte del mensaje
    JR buclet        ; Repite el proceso
	
	; Tabla de colores

; Firmware	Hardware (&7F00)	Color	RGB (%)	Hex
; 0	54h	Black	0 / 0 / 0	#000000
; 1	44h (50h)	Blue	0 / 0 / 50	#000080
; 2	55h	Bright Blue	0 / 0 / 100	#0000FF
; 3	5Ch	Red	50 / 0 / 0	#800000
; 4	58h	Magenta	50 / 0 / 50	#800080
; 5	5Dh	Mauve	50 / 0 / 100	#8000FF
; 6	4Ch	Bright Red	100 / 0 / 0	#FF0000
; 7	45h (48h)	Purple	100 / 0 / 50	#FF0080
; 8	4Dh	Bright Magenta	100 / 0 / 100	#FF00FF
; 9	56h	Green	0 / 50 / 0	#008000
; 10    46h	Cyan	0 / 50 / 50	#008080
; 11	57h	Sky Blue	0 / 50 / 100	#0080FF
; 12	5Eh	Yellow	50 / 50 / 0	#808000
; 13	40h (41h)	White	50 / 50 / 50	#808080
; 14	5Fh	Pastel Blue	50 / 50 / 100	#8080FF
; 15	4Eh	Orange	100 / 50 / 0	#FF8000
; 16	47h	Pink	100 / 50 / 50	#FF8080
; 17	4Fh	Pastel Magenta	100 / 50 / 100	#FF80FF
; 18	52h	Bright Green	0 / 100 / 0	#00FF00
; 19	42h (51h)	Sea Green	0 / 100 / 50	#00FF80
; 20	53h	Bright Cyan	0 / 100 / 100	#00FFFF
; 21	5Ah	Lime	50 / 100 / 0	#80FF00
; 22	59h	Pastel Green	50 / 100 / 50	#80FF80
; 23	5Bh	Pastel Cyan	50 / 100 / 100	#80FFFF
; 24	4Ah	Bright Yellow	100 / 100 / 0	#FFFF00
; 25	43h (49h)	Pastel Yellow	100 / 100 / 50	#FFFF80
; 26	4Bh	Bright White	100 / 100 / 100	#FFFFFF
