global mezclarColores


section .rodata
dejarB: dd 0x00FF0000, 0x00FF0000, 0x00FF0000, 0x00FF0000
dejarR: dd 0xFF, 0xFF , 0xFF, 0xFF
dejarG: dd 0xFF00, 0xFF00, 0xFF00, 0xFF00
ceros: dd 0, 0 , 0 ,0
;########### SECCION DE TEXTO (PROGRAMA)
section .text

;void mezclarColores( uint8_t *X, uint8_t *Y, uint32_t width, uint32_t height);
mezclarColores:
    push rbp
    mov rbp, rsp
    ;acordate de iterar, pasar al siguiente osea sumar al puntero, sumar o restar al contador
    pxor xmm7, xmm7
    imul edx, ecx 
    shl edx, 2
    mov r8d, 0
.loop:
    cmp r8d, edx 
    je .fin
    movdqu xmm0, [rdi] ;en xmm0 me traigo 4 rgba 

;dejemos listo el primer caso

;en xmm1 tengo mi Y del rimer caso
    ;yr
    movaps xmm1, xmm0 ;trae todo
    pand xmm1, [dejarB]
    pslldq xmm1, 2 ;shiftea dos izq
    ;b en r listo
    movaps xmm2, xmm0
    pand xmm2, [dejarR]
    psrldq xmm2, 1 
    paddb xmm1, xmm2
    ;ta tengo r en g
    movaps xmm2, xmm0
    pand xmm2, [dejarG]
    pslldq xmm2, 1
    paddb xmm1, xmm2
    ;agrb listo. FALTA APLICAR MASCARA dsps de VERIFICAR QUE SEA ASÍ Y SUMAR A XMM7 siendo res
    
    ;verifica que r sea mayor a g 
    movaps xmm2, xmm0
    pand xmm2, [dejarR] ;deja solo r
    movaps xmm3, xmm0
    pand xmm3, [dejarG]
    movaps xmm4, xmm0
    pand xmm4, [dejarB]

    pcmpgtd xmm2, xmm3
    pcmpgtd xmm3, xmm4

    pand xmm2, xmm3
    pand xmm1, xmm2
    paddb xmm7, xmm1 ;si paso todos los and se suma.

;lo mismo para el caso 2
    movaps xmm1, xmm0
    pand xmm1, [dejarG]
    psrldq xmm1, 1 
    ;g listo
    movaps xmm2, xmm0
    pand xmm2, [dejarB]
    psrldq xmm2, 1
    paddb xmm1, xmm2
    ;b listo
    movaps xmm2, xmm0
    pand xmm2, [dejarR]
    pslldq xmm2, 2
    paddb xmm1, xmm2
    ;r listo
    ;arbg listo

    movaps xmm2, xmm0
    pand xmm2, [dejarR] ;deja solo r
    movaps xmm3, xmm0
    pand xmm3, [dejarG]
    movaps xmm4, xmm0
    pand xmm4, [dejarB]

    pcmpgtd xmm4, xmm3
    pcmpgtd xmm3, xmm2

    pand xmm4, xmm3
    pand xmm1, xmm4
    paddb xmm7, xmm1

    ;ahora comparemos cuales de 0 son xmm7

    movdqu xmm6, [ceros]
    pcmpeqd xmm6, xmm7
    pand xmm6, xmm0
    paddd xmm7, xmm6 

    movdqu [rsi] ,xmm7
    add rsi, 16 ;paso a  los sig 16 bytes
    add rdi, 16
    add r8d, 1
    jmp .loop

.fin:
    pop rbp
    ret