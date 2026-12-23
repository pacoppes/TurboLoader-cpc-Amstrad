; Turbo bueno para agregar cargas sin cabecera tipo 16 a 4000 kbps o 4200 kbps
cpantalla equ 1 ; 0 No tiene pantalla; 1 con pantalla
DIR_INICIAL_CODE EQU &0258
LONG_CODE EQU 42000
DIR_EJEC_CODE EQU &89b3
DIR_FINAL_CODE EQU DIR_INICIAL_CODE+LONG_CODE-1 

DELTA EQU 2 ; Delta que nos da el compresor, en este caso 2.

LONG_CODE_ZX0 EQU 20315		; Longitud codigo comprimido
DIR_INICIAL_ZX0 EQU DIR_FINAL_CODE+DELTA-LONG_CODE_ZX0+2	; Aquí ponemos dir_inicial codigo comprimido, delta 2
DIR_FINAL_ZX0 EQU DIR_INICIAL_ZX0+LONG_CODE_ZX0-1 

DIR_INICIAL_LOADER EQU DIR_FINAL_ZX0+1
DIR_FINAL_LOADER EQU final-1
; Comprobar que DIR_FINAL_ZX0-DIR_FINAL_CODE sea superior al delta, en nuestro caso 2.

LONG_PANTALLA_ZX0 EQU 4380 ; Aquí ponemos la longitud de la pantalla comprimida

;para comprobar


LONG_CADENA	EQU Fin_mensaje-mensaje
MITAD_CADENA	EQU LONG_CADENA/2
POS_TEXTO	EQU 10-MITAD_CADENA
org DIR_INICIAL_LOADER	; Ponemos el loader 1 posicion mas del code comprimido
jp Inicio

mensaje:
    DB "1942"
Fin_mensaje:
    DB 0          ; Byte nulo para marcar el final del texto
;Colores pantalla de carga si existe
.colores			

db &54,&40,&4b,&5e,&4a,&56,&52,&46,&53,&44,&55,&57,&58,&4e,&5c,&4c  ; Pone tintas 0, 1, 2, 3
;0,13,26,12,24,9,18,10,20,1,2,11,4,15,3,6
; Tiene los bits 7â€“6 = 01 (INKR, asignar color) y los bits 4â€“0 = &14 (20) negro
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
ld de,LONG_PANTALLA_ZX0	; Longitud de datos
call carga_cinta	; rutina de carga turbo
jp nc,#0000 ; Si hay error, hace reset

ld bc,#7f00	; Pone los colores de tinta para la pantalla
ld hl,colores
ld a,#10	; nÃºmero de colores de tinta
.l3028
out (c),c
outi
inc b
inc c
dec a
jr nz,l3028

ld hl, &4000	; Descomprimimos la pantalla 
ld de, &c000	; En &c000
call dzx0_standard


endif

ld ix,DIR_INICIAL_ZX0		; DirecciÃ³n destino codigo
ld a,&0016		; Id=16
ld de,LONG_CODE_ZX0		; Longitud de datos	
call carga_cinta		; Carga de cinta
jp nc,&0000


ld hl, DIR_INICIAL_ZX0	; Descomprimimos el código
ld de, DIR_INICIAL_CODE
call dzx0_standard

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
LD A,0
CALL &BC0E 	; Mode 0

LD BC,&0202
CALL &BC38 	; Borde a 0

LD A,1
CALL &BB90 ; Pone pen a 1

	LD H, POS_TEXTO        ; Columna depende de la longitud del texto
    LD L, 11         ; Fila 11 (Y)
    CALL &BB75 ; Posiciona el cursor
LD HL, mensaje      ; Apunta HL al inicio de la cadena de texto

buclet:
    LD A, (HL)      ; Carga en A el carÃ¡cter actual
    OR A            ; Comprueba si A es 0 (equivalente a CP 0, pero mÃ¡s rÃ¡pido)
    RET Z           ; Si es 0, termina la subrutina y vuelve 
    CALL &BB5A      ; Llama al firmware para imprimir el carÃ¡cter en pantalla
    INC HL          ; Avanza al siguiente byte del mensaje
    JR buclet        ; Repite el proceso

dzx0_standard:
        ld      bc, &ffff               ; preserve default offset 1
        push    bc
        inc     bc
        ld      a, &80
dzx0s_literals:
        call    dzx0s_elias             ; obtain length
        ldir                            ; copy literals
        add     a, a                    ; copy from last offset or new offset?
        jr      c, dzx0s_new_offset
        call    dzx0s_elias             ; obtain length
dzx0s_copy:
        ex      (sp), hl                ; preserve source, restore offset
        push    hl                      ; preserve offset
        add     hl, de                  ; calculate destination - offset
        ldir                            ; copy from offset
        pop     hl                      ; restore offset
        ex      (sp), hl                ; preserve offset, restore source
        add     a, a                    ; copy from literals or new offset?
        jr      nc, dzx0s_literals
dzx0s_new_offset:
        pop     bc                      ; discard last offset
        ld      c, &fe                  ; prepare negative offset
        call    dzx0s_elias_loop        ; obtain offset MSB
        inc     c
        ret     z                       ; check end marker
        ld      b, c
        ld      c, (hl)                 ; obtain offset LSB
        inc     hl
        rr      b                       ; last offset bit becomes first length bit
        rr      c
        push    bc                      ; preserve new offset
        ld      bc, 1                   ; obtain length
        call    nc, dzx0s_elias_backtrack
        inc     bc
        jr      dzx0s_copy
dzx0s_elias:
        inc     c                       ; interlaced Elias gamma coding
dzx0s_elias_loop:
        add     a, a
        jr      nz, dzx0s_elias_skip
        ld      a, (hl)                 ; load another group of 8 bits
        inc     hl
        rla
dzx0s_elias_skip:
        ret     c
dzx0s_elias_backtrack:
        add     a, a
        rl      c
        rl      b
        jr      dzx0s_elias_loop
; -----------------------------------------------------------------------------
.final

; Tabla de equivalencia Firmware (BASIC) vs. Hardware (Gate Array)


; Tinta BASIC / Firmware	Valor Hardware (Hex)	Nombre del color	RGB (%)
; 0	&54	Black (Negro)	0 / 0 / 0
; 1	&44 (o &50)	Blue (Azul)	0 / 0 / 50
; 2	&55	Bright Blue (Azul brillante)	0 / 0 / 100
; 3	&5C	Red (Rojo)	50 / 0 / 0
; 4	&58	Magenta	50 / 0 / 50
; 5	&5D	Mauve (Malva)	50 / 0 / 100
; 6	&4C	Bright Red (Rojo brillante)	100 / 0 / 0
; 7	&45 (o &48)	Purple (Púrpura)	100 / 0 / 50
; 8	&4D	Bright Magenta (Magenta brillante)	100 / 0 / 100
; 9	&56	Green (Verde)	0 / 50 / 0
; 10	&46	Cyan (Cian)	0 / 50 / 50
; 11	&57	Sky Blue (Azul cielo)	0 / 50 / 100
; 12	&5E	Yellow (Amarillo)	50 / 50 / 0
; 13	&40 (o &41)	White (Blanco/Gris)	50 / 50 / 50
; 14	&5F	Pastel Blue (Azul pastel)	50 / 50 / 100
; 15	&4E	Orange (Naranja)	100 / 50 / 0
; 16	&47	Pink (Rosa)	100 / 50 / 50
; 17	&4F	Pastel Magenta (Magenta pastel)	100 / 50 / 100
; 18	&52	Bright Green (Verde brillante)	0 / 100 / 0
; 19	&42 (o &51)	Sea Green (Verde mar)	0 / 100 / 50
; 20	&53	Bright Cyan (Cian brillante)	0 / 100 / 100
; 21	&5A	Lime (Lima)	50 / 100 / 0
; 22	&59	Pastel Green (Verde pastel)	50 / 100 / 50
; 23	&5B	Pastel Cyan (Cian pastel)	50 / 100 / 100
; 24	&4A	Bright Yellow (Amarillo brillante)	100 / 100 / 0
; 25	&43 (o &49)	Pastel Yellow (Amarillo pastel)	100 / 100 / 50
; 26	&4B	Bright White (Blanco brillante)	100 / 100 / 100
