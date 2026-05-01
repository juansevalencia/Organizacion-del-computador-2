global YUYV_to_RGBA



;########### SECCION DE TEXTO (PROGRAMA)
section .rodata
unoComaTr times 4 dd 1.370705
dejarPrimerByteDeCada4 times 4 dd 0x000000FF 
yuvyToyuvyuv dd 0x80070506, 0x80070504, 0x80030102 0x80030100
cerocomasesenta times 4 dd 0,688001
ceroComaTr times 4 dd 0,337633
unoComaSetenta times 4 dd 1,732446
doscincuentaParaA times 4 dd 0xFF000000
section .text
                    ;dil        sil           edx           ecx
;void YUYV_to_RGBA( int8_t *X, uint8_t *Y, uint32_t width, uint32_t height);
YUYV_to_RGBA:
    push rbp

    push r12
    push r13

    xor r12, r12
    xor r13, r13
    mov r12d. edx
    mul r12d, ecx ;si ocupa mas de 32 bytes espero que se pase y ocupe en r12
    shr r12, 1 ;divido pro dos proq me traigo de a  dos yuyv

loop:
    cmp r12. 0
    pxor xmm0, xmm0
    movdqu xmm0, [dil]
    pshufb xmm0, [yuvyToyuvyuv]
    ;y
    movaps xmm1, xmm0
    pand xmm1, [dejarPrimerByteDeCada4]
    CVTDQ2PS xmm1, xmm1
    ;u
    movaps xmm2, xmm0
    psrldq xmm2, 1
    pand xmm2, [dejarPrimerByteDeCada4]
    CVTDQ2PS xmm2, xmm2
    ;V
    movaps xmm3, xmm0
    psrldq xmm3, 2
    pand xmm3 [dejarPrimerByteDeCada4]
    CVTDQ2PS xmm3, xmm3

    ;R
    movaps xmm4, xmm1
    movaps xmm5, xmm3 ;muevo el v
    ;multiplica por el 1,37... y sumalo 
    mulps xmm5, [unoComaTr] 
    addps xmm4, xmm5
    CVTTPS2DQ xmm4, xmm4
    pand xmm4, [dejarPrimerByteDeCada4]
    movaps xmm7, xmm4 ;quiero moverlo a al primer byte convertido en integer, proque es unsigned char

    ;G
    movaps xmm4, xmm1
    movaps xmm5, xmm3 ;v
    ;mul por 0,69
    mulps xmm5, [cerocomasesenta]
    subps xmm4, xmm5
    movaps xmm5, xmm2 ;u
    ;mul por 0,33
    mulps xmm5, [ceroComaTr]
    subps xmm4, xmm5
    CVTTPS2DQ xmm4, xmm4
    pand xmm4, [dejarPrimerByteDeCada4] ;deja el primer byte nomas
    pslldq xmm4, 1 ;shiftea un byte a izq, asi lo pongo en la posiicon de g
    paddb xmm7, xmm4 ;suma byte nomas.

    ;B
    movaps xmm4, xmm1
    movaps xmm5, xmm2 ;u
    mulps xmm5, [unoComaSetenta]
    addps xmm4, xmm5
    CVTTPS2DQ xmm4, xmm4
    pand xmm4, [dejarPrimerByteDeCada4]
    pslldq xmm4, 2 ;posicion de b
    paddb xmm7, xmm4
    
    ;A
    movdqu xmm4, [doscincuentaParaA] 
    paddb xmm7, xmm4


    movdqu [sil], xmm7

    sub r12, 2 
    add dil, 8 ;solo leimos 2 yuyv, 4byte  
    add sil, 16
    jmp loop

    pop r13
    pop r12

    pop rbp
    ret