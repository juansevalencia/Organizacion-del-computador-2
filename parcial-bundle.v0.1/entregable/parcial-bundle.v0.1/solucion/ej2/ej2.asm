global YUYV_to_RGBA

%define YUYV_SIZE 4
section .rodata
align 16
mask_128: dd 0,-128,0,-128
mask_mul1: dd 1.0,1.732446,-0.698001,0.0
mask_mul2: dd 1.370705,1.0,-0.337633,0.0
mask_y_mul3: dd 0,0,0xFFFFFFFF,0
mask_shuf_p1: db 0,4,8,12,0x80,0x80,0x80,0x80,0x80,0x80,0x80,0x80,0x80,0x80,0x80,0x80
mask_shuf_p2: db 0x80,0x80,0x80,0x80,0,4,8,12,0x80,0x80,0x80,0x80,0x80,0x80,0x80,0x80

mask_error: dq -1,0

mask_error_p: times 4 db 127,255,0,255

mask_a: times 4 db 0,0,0,255 


;########### SECCION DE TEXTO (PROGRAMA)
section .text

;void YUYV_to_RGBA( int8_t *X, uint8_t *Y, uint32_t width, uint32_t height);
; X [rdi], y [rsi], width [edx], height [ecx]

YUYV_to_RGBA:

    xor r11,r11 ; Contador absoluto
    movq xmm15, [mask_a]
    movdqa xmm14, [mask_128]
    movdqa xmm13, [mask_mul1]
    movdqa xmm12, [mask_mul2]
    movdqa xmm11, [mask_y_mul3]
    movdqa xmm10, [mask_shuf_p1]
    movdqa xmm9, [mask_shuf_p2]
    
    .loopFila:
        xor r10, r10 ; Contador de columna
        .loopColumna:
            pmovsxbd xmm0, [rdi + r11] ; Se carga una estructura YUYV (2 pixeles) en xmm0 
            paddd xmm0, xmm14
            
    