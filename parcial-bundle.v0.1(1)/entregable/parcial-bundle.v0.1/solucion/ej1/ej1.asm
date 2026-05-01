section .text

global inicializar_OT_asm
global calcular_z_asm
global ordenar_display_list_asm

extern malloc
extern free
extern calloc

;########### SECCION DE TEXTO (PROGRAMA)

; ordering_table_t* inicializar_OT(uint8_t table_size);
inicializar_OT_asm:
    push rbp
    mov rbp, rsp

    push r12
    push r13
    xor r12, r12
    xor r13, r13

    mov r12b, dil ;me aseguro de guardarme el tbale size

    mov rdi, 16;table_size y puntero
    call malloc ;pido memoria mpara mi ordering_list
    mov r13, rax

    mov [r13], r12b ;table_size

    mov rdi, r12
    mov rsi, 8 ;size of noodo_ot_t*
    call calloc
    mov [r13 + 8], rax ;ptr a table

    pop r13
    pop r12

    pop rbp
    ret

; void* calcular_z(nodo_display_list_t* display_list) ;
calcular_z_asm:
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
    mov r14b, sil ;table_size
    mov r12, rdi ;en r12 me guardo puntero a mi display list
    mov r13, [rdi] ;punteor a la funcion primitiva
    ;vamos a llamar a  la funcion primitiva
    xor rdi, rdi
    mov rdi, [r12 + 8] ;X
    mov rsi, [r12 + 16]
    mov rdx, r14b
    call r13 ;llamo a la funcion asi? si
    mov [r12 + 24], rax

    pop r15
    pop r14
    pop r13
    pop r12

pop rbp
ret
                            ;rdi                    ;rsi
; void* ordenar_display_list(ordering_table_t* ot, nodo_display_list_t* display_list) ;
ordenar_display_list_asm:
    push rbp
    mov rbp, rsp

    push r12 
    push r13
    xor r12, r12
    xor r13, r13
    mov r12, rdi ;*OT
    mov r13, rsi ;*NODO_DISPLAY_LIST

.loop:
    cmp r13, 0
    je finish

    mov rdi, r13 ;puntero a nodo_display_list
    mov sil, byte [r12];z_size
    call calcular_z_asm ;tengo el valor de z ya ne el nodo_display_list , osea en [r13 + 24]
    mov rdi, 16 
    call malloc
    mov [rax], r13
    mov [rax + 8], 0 ;quiero que 64 bits apunten a nulo porque es sig

    ;vemos en donde ponerla
    mov rcx, [r12 + 8] ;muevo el puntero a table
    mov rdx, [r13 + 24] ;z
    add rcx, rdx
    cmp [rcx], 0 ;comparo para ver si hay un puntero a un nodo_ot o si es nulo
    je .no_hay_nodo_ot
    jmp .hay_nodo_ot ;osea que tengo que recorrer hasta encontrarlo


    .no_hay_nodo_ot:
        mov [r12 + 8], rax
        jmp sig_nodo_en_display_list
    
    .hay_nodo_ot: ;quiero encontrar el q tenga sig null
        mov r8, [rcx] ;en r8 tengo el puntero a nodo_ot_t
        .loop_buscar_sig_null:
        cmp [r8 + 64], 0
        jne no_encontre
        mov [r8 + 64], rax ;caso q encontre el ultimo, osea el que en sig aputna  anull 
        jmp sig_nodo_en_display_list

        no_encontre:
            mov r8, [r8 + 64]
            jmp .loop_buscar_sig_null



    .sig_nodo_en_display_list    
         
        mov r13, [r13 + 32] ;paso a sig
        jmp .loop

finish:
    pop r12
    pop r13
    pop rbp
    ret
