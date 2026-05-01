section .text

global contar_pagos_aprobados_asm
global contar_pagos_rechazados_asm

global split_pagos_usuario_asm

extern malloc
extern free
extern strcmp


;########### SECCION DE TEXTO (PROGRAMA)
                                        ;rdi        ;rsi
; uint8_t contar_pagos_aprobados_asm(list_t* pList, char* usuario);
contar_pagos_aprobados_asm:
    push rbp
    mov rbp, rsp

    push r15
    push r12
    push r13
    push r14

    xor r15, r15
    xor r12, r12
    xor r13, r13
    xor r14, r14

    mov r12, [rdi] ;ahora en r12 tengo el puntero a first
    
    mov r15, 0 ;res
    mov r13, rsi

.loopA:
    cmp r12, 0
    je .finA

    mov rcx, [r12] ;puntero a pago
    mov cl, [rcx + 1 ]
    cmp cl, 0
    je .siguienteA

    mov rcx, [r12]
    mov rdi, [rcx + 10] ;Accedo al cobrador
    mov rsi, r13
    call strcmp
    cmp rax, 0
    je .siguienteA
    add r15, 1 ;caso en q es 


.siguienteA:
    mov r12, [r12 + 8]
    jmp .loopA

.finA:
    mov rax, r15 ;Res

    pop r14
    pop r13
    pop r12
    pop r15
    pop rbp 
    ret 

contar_pagos_rechazados_asm:
    push rbp
    mov rbp, rsp

    push r15
    push r12
    push r13
    push r14

    xor r15, r15
    xor r12, r12
    xor r13, r13
    xor r14, r14

    mov r12, [rdi] ;ahora en r12 tengo el puntero a first
    
    mov r15, 0 ;res
    mov r13, rsi

.loopR:
    cmp r12, 0
    je .finR

    mov rcx, [r12] ;puntero a pago
    mov cl, [rcx + 1 ]
    cmp cl, 1
    je .siguienteR

    mov rcx, [r12]
    mov rdi, [rcx + 10] ;Accedo al cobrador
    mov rsi, r13
    call strcmp
    cmp rax, 0
    je .siguienteR
    add r15, 1 ;caso en q es 


.siguienteR:
    mov r12, [r12 + 8]
    jmp .loopR

.finR:
    mov rax, r15 ;Res

    pop r14
    pop r13
    pop r12
    pop r15
    pop rbp 
    ret 
                                            ;rdi            ;rsi
; pagoSplitted_t* split_pagos_usuario_asm(list_t* pList, char* usuario);
split_pagos_usuario_asm:
    push rbp
    mov rbp, rsp

    push r12
    push r13
    push r14
    push r15

    xor r12, r12
    xor r13, r13
    xor r14, r14
    xor r15, r15

    mov r12, rdi 
    mov r13, rsi

    call split_pagos_usuario_asm
    mov r14b, al ;en r14b tenog la cantidad total de pagos aprobados para mi usuario, como cobrador


    mov rdi, 18
    call malloc
    ;en rax tengo mi puntero hacia res, osea hacia mi pagoSplitted

    mov [rax], r14b 
    mov r15, rax;/guardo en r15 puntero a mi pagoSPlitt

    mov [r15], r14b ;cant aprobados

    mov rdx, 18 ;pago_T
    imul edx, r14d 
    mov rdi, rdx ;pago_t 18*cant_aprobados
    call malloc ;tengo punteor aprobados en rax
    
    ;ahhora rellena, aprobados

    mov r8, [r12] ;n r8 tengo actual, accedi con first
    mov r9, 0 ;i
.iMas1:
    cmp r9, r14
    je termine_aprobados
.noSumoi:
    mov dl, [r8 + 1] ;ahora en rdx/dl tengo info si fue  aprobado
    cmp dl, 0 ;si no fue aprobado salta al siguiente
    je .noEra

    mov rdx, [r8 + 10] ;move puntero a cobrador
    push rax ;como llamo a str cmp voy a perder el rax, r8, r9
    push r8
    push r9
    mov rdi, rdx
    mov rsi, r13
    call strcmp  ;comparo con r13
    pop r9
    pop r8
    cmp rax, 0
    pop rax
    jne .noEra ;Si no son iguales no salto
    ;si son iguales lineko aprobados
    ;linkeo a aprobados
    mov rdx, [r12]
    mov [rax + r9], rdx
    add r9, r14 ;sumo uno a i
    mov r8, [r8 + 8] ;paso al siguiente 
    jmp .iMas1

;o no es el usuario el cobrador o no esta aprobado
.noEra:
    mov r8, [r8 + 8]
    jmp .noSumoi

    
termine_aprobados:
    mov [r15 + 2], rax ;en rax tenia el puntero a aprobados

;ahora lo mismo pero para rechazados  

    mov rdi, r12
    mov rsi, r13
    call contar_pagos_rechazados_asm
    mov r14b, al ;en r14b tengo la cantidad total de pagos rechazados 

    mov rdi, 18
    call malloc
    ;en rax tengo mi puntero hacia res, osea hacia mi pagoSplitted

    mov [rax], r14b 
    mov r15, rax ;guardo en r15 puntero a mi pagoSPlitt

    mov [r15], r14b ;cant aprobados

    mov rdx, 18 ;pago_T
    imul edx, r14d 
    mov rdi, rdx ;pago_t 18*cant_aprobados
    call malloc ;tengo punteor aprobados en rax
    
    ;ahhora rellena, aprobados

    mov r8, [r12] ;n r8 tengo actual, accedi con first
    mov r9, 0 ;j
.jMas1:
    cmp r9, r14
    je termine_rechazados
.noSumoj:
    mov dl, [r8 + 1] ;ahora en rdx/dl tengo info si fue  aprobado
    cmp dl, 0 ;si no fue aprobado salta al siguiente
    je .noEra2

    mov rdx, [r8 + 10] ;move puntero a cobrador
    push rax ;como llamo a str cmp voy a perder el rax, r8, r9
    push r8
    push r9
    mov rdi, rdx
    mov rsi, r13
    call strcmp  ;comparo con r13
    pop r9
    pop r8
    cmp rax, 0
    pop rax
    jne .noEra2 ;Si no son iguales no salto
    ;si son iguales lineko aprobados
    ;linkeo a aprobados
    mov rdx, [r12]
    mov [rax + r9], rdx
    add r9, r14 ;sumo uno a i
    mov r8, [r8 + 8] ;paso al siguiente 
    jmp .jMas1

;o no es el usuario el cobrador o no esta aprobado
.noEra2:
    mov r8, [r8 + 8]
    jmp .noSumoj

    
termine_rechazados:
    mov [r15 + 2], rax ;en rax tenia el puntero a aprobados

    mov rax, r15


    pop r15
    pop r14
    pop r13
    pop r12

    pop rbp
    ret
