org #0600

destino equ &40

LD HL,loader ; Movemos pantalla a su sitio.
LD DE,destino ; Destino
LD BC,fin_loader-loader ; Longitud
LDIR
jp Destino

loader:
; Aquí va el loader con db


fin_loader:
