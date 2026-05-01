section .text

; Marca un ejercicio como aún no completado (esto hace que no corran sus tests)
FALSE EQU 0
; Marca un ejercicio como hecho
TRUE  EQU 1

; Marca el ejercicio 2A como hecho (`true`) o pendiente (`false`).
;
; Funciones a implementar:
;   - ej2a
global EJERCICIO_2A_HECHO
EJERCICIO_2A_HECHO: db TRUE ; Cambiar por `TRUE` para correr los tests.

; Dada una imagen origen escribe en el destino `scale * px + offset` por cada
; píxel en la imagen.
;
; Parámetros:
;   - dst_depth: La imagen destino (mapa de profundidad). Está en escala de
;                grises a 32 bits con signo por canal.
;   - src_depth: La imagen origen (mapa de profundidad). Está en escala de
;                grises a 8 bits sin signo por canal.
;   - scale:     El factor de escala. Es un entero con signo de 32 bits.
;                Multiplica a cada pixel de la entrada.
;   - offset:    El factor de corrimiento. Es un entero con signo de 32 bits.
;                Se suma a todos los píxeles luego de escalarlos.
;   - width:     El ancho en píxeles de `src_depth` y `dst_depth`.
;   - height:    El alto en píxeles de `src_depth` y `dst_depth`.
global ej2a
ej2a:
	; Te recomendamos llenar una tablita acá con cada parámetro y su
	; ubicación según la convención de llamada. Prestá atención a qué
	; valores son de 64 bits y qué valores son de 32 bits.
	;
	; r/m64 = int32_t* dst_depth rdi
	; r/m64 = uint8_t* src_depth rsi
	; r/m32 = int32_t  scale edx
	; r/m32 = int32_t  offset edc
	; r/m32 = int      width r8d
	; r/m32 = int      height r9d
	push rbp
	mov rbp, rsp

	push r12
	push r13

	xor r12, r12
	xor r13, r13

	mov r12d, r8d
	mov r13d, r9d 

	imul r12, r13 

	shr r12, 2 ;dividio por 4 porq me traigo de  a 4

.loopA:
	cmp r12, 0
	je .finA

	pmovzxbd xmm0, [rsi] ;src

	pinsrd xmm1, edx, 0
	pinsrd xmm1, edx, 1
	pinsrd xmm1, edx, 2
	pinsrd xmm1, edx, 3

	pmulld xmm0, xmm1

	pxor xmm1, xmm1
	pinsrd xmm1, ecx, 0
	pinsrd xmm1, ecx, 1
	pinsrd xmm1, ecx, 2
	pinsrd xmm1, ecx, 3

	paddd xmm0, xmm1
	
	movdqu [rdi], xmm0

	add rdi, 16
	add rsi, 4
	sub r12, 1
	jmp .loopA

.finA:
	pop r13
	pop r12

	pop rbp
	ret

; Marca el ejercicio 2B como hecho (`true`) o pendiente (`false`).
;
; Funciones a implementar:
;   - ej2b
global EJERCICIO_2B_HECHO
EJERCICIO_2B_HECHO: db TRUE ; Cambiar por `TRUE` para correr los tests.

; Dadas dos imágenes de origen (`a` y `b`) en conjunto con sus mapas de
; profundidad escribe en el destino el pixel de menor profundidad por cada
; píxel de la imagen. En caso de empate se escribe el píxel de `b`.
;
; Parámetros:
;   - dst:     La imagen destino. Está a color (RGBA) en 8 bits sin signo por
;              canal.
;   - a:       La imagen origen A. Está a color (RGBA) en 8 bits sin signo por
;              canal.
;   - depth_a: El mapa de profundidad de A. Está en escala de grises a 32 bits
;              con signo por canal.
;   - b:       La imagen origen B. Está a color (RGBA) en 8 bits sin signo por
;              canal.
;   - depth_b: El mapa de profundidad de B. Está en escala de grises a 32 bits
;              con signo por canal.
;   - width:  El ancho en píxeles de todas las imágenes parámetro.
;   - height: El alto en píxeles de todas las imágenes parámetro.
global ej2b
ej2b:
	; Te recomendamos llenar una tablita acá con cada parámetro y su
	; ubicación según la convención de llamada. Prestá atención a qué
	; valores son de 64 bits y qué valores son de 32 bits.
	;
	; r/m64 = rgba_t*  dst ;rdi
	; r/m64 = rgba_t*  a ;rsi
	; r/m64 = int32_t* depth_a ;rdx
	; r/m64 = rgba_t*  b ;rcx
	; r/m64 = int32_t* depth_b ;r8
	; r/m32 = int      width :r9
	; r/m32 = int      height ;por pila?
	push rbp
	mov rbp, rsp

	push r12
	push r13

	xor r12, r12
	xor r13, r13

	mov r12d, dword [rbp + 16] ;esta bien?quiero guardarme el alto
	
	imul r12d, r9d ;ancho x alto
	shr r12, 2 ;tomo d e a 4 divido x dos

.loopB:
	cmp r12, 0
	je .finB
	pxor xmm7, xmm7

	movdqu xmm0, [rsi]
	movdqu xmm1, [rcx]

	movdqu xmm2, [rdx]
	movdqu xmm3, [r8]
	
	pcmpgtd xmm3, xmm2

	pand xmm0, xmm3 ;borro en a los q no son mayores al depth de b
	paddd xmm7, xmm0 ;lo sumo

	;invierto la mascara (xmm2) y aplico and
	pandn xmm3, xmm1
	paddd xmm7, xmm3 ;agrega xmm7

	
	movdqu [rdi], xmm7	;movelo a dst
	
	add rdi, 16
	add rsi, 16
	add rdx, 16
	add rcx, 16
	add r8, 16;paso a los sigs respectivamente

	sub r12, 1
	jmp .loopB

.finB:
	pop r13
	pop r12

	pop rbp
	ret
