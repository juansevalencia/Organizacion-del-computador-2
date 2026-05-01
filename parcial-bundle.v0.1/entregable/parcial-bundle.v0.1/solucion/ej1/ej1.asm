section .data 

%define OFFSET_PUNTERO_FUNCION_VALOR_Z 0
%DEFINE OFFSET_VALOR_X 8
%DEFINE OFFSET_VALOR_Y 9
%DEFINE OFFSET_VALOR_Z 10 ;tenes 5 padding acordate que es byte
%DEFINE OFFSET_PUNTERO_SIGUIENTE 16
%DEFINE OFFSET_FIN_NODO_DISPLAY_LIST_T 24

%DEFINE OFFSET_PUNTERO_DISPLAY_ELEMENT 0
%DEFINE OFFSET_PUNTERO_SIGUIENTE 8 
%define OFFSET_FIN_NODO_OT_T 16

%DEFINE OFFSET_TAMAÑO_TABLA 0
%DEFINE OFFSET_PUNTERO_A_TABLA 8
%DEFINE OFFSET_FIN_ORDERING_TABLE_T 16
section .text

global inicializar_OT_asm
global calcular_z_asm
global ordenar_display_list_asm

extern malloc
extern free
extern calloc



;########### SECCION DE TEXTO (PROGRAMA)
;rdi ,tengo el tamaño de mi table size , en realidad seria dil ya que 1 byte
; ordering_table_t* inicializar_OT(uint8_t table_size);
inicializar_OT_asm:
    push rbp
    mov rbp, rsp

    push r12 
    push r13
    xor rax, rax ;pongo rax en 0
    xor r12, r12 ;me aseguro que r12 este toda en 0, ya que solo voy a mover el byte    
    xor r13, r13
    mov r12b, dil  ;me guardo el table size

    mov rdi, OFFSET_FIN_NODO_OT_T ;quiero reservar el tamaño que tiene el struct asi que uso el fin 
    call malloc 
    mov r13, rax ;me guardo el puntero a donde empieza mi rax

    mov [r13 + OFFSET_TAMAÑO_TABLA], r12b ;muevo el table_size , hace falta byte?
    
    xor rdi, rdi ;borro x si hay basura porque solo le voy a mover un byte
    mov dil, r12b ;paso mi table_size a dil
    xor rsi, rsi ;borro la basura de rsi
    mov rsi, 8 ;ya que vamos a tener punteros y ocupan 8 bytes cada uno
    
    call calloc ;calloc para que llene en 0

    mov [r13 + OFFSET_PUNTERO_A_TABLA], rax ;muevo la direccion que esta en rax de mi tabla incializada en 0

    mov rax, r13 ;pongo en rax la direccion donde empieza el OT
    pop r13
    pop r12
    pop rbp
    
    ret
;en rdi tengo el punteor a mi nodo
;en sil tengo el z_size
; void* calcular_z(nodo_display_list_t* display_list , uint8_t z_size) ;
calcular_z_asm:
    push rbp
    mov rbp, rsp

    push r12 
    push r13
 

    xor r12, r12
    xor r13, r13

    mov r12, rdi ;guardo mi punter a nodo
    mov r13b, sil ;guardo mi z_size  ,esto no se si lo necesito

    xor rdx, rdx ;inicializo rdx en 0 ya que le voy a pasar al llamado a primitiva y lo va  abuscar en rdx
    mov dl, r13b ;a la parte baja de rdx

    xor rsi, rsi ;inicializo rsi en 0 
    mov sil, byte[r12 + OFFSET_VALOR_Y] ;la parte baja de rsi le traigo Y

    xor rdi, rdi ;incializo rdi en 0
    mov dil, byte[r12 + OFFSET_VALOR_X] ;la parte baja de rdi le pongo x

    call [r12 + OFFSET_PUNTERO_FUNCION_VALOR_Z]
    ;me vevuelve en rax ,pero yo solo quiero el byte de rax y ponerlo en z del nod

    mov [r12 + OFFSET_VALOR_Z], al
 
    pop r13    
    pop r12
    pop rbp
    ret

;rdi tenemos el puntero a ot ,que primero tiene el size ojo!!
;rsi tiene el puntero a mi primer display   
; void* ordenar_display_list(ordering_table_t* ot, nodo_display_list_t* display_list) ;
ordenar_display_list_asm:
    push rbp
    mov rbp, rsp

    push r12
    push r13
    push r14
    push r15

    xor r12, r12
    xor r13, r13 ;inicializo con el que me voy a mover 
    xor r14, r14
    xor r15, r15

    ;me traigo la direccion al primer display 
    mov r12, rsi ;me traigo mi primer elemento del display 
    
    mov r14,rdi

loopdisplay:
    mov r14, r12
    cmp r14, 0 ;comparo si estoy apuntando a nulo 
    je fin  

    mov rdi, r12
    mov rsi, [r14 + OFFSET_TAMAÑO_TABLA] ;ME TRAIGO EL LARGO DE LA TABLA
     ;llamo a la funcion calcular_z_asm para este en particular   
    call calcular_z_asm
    
    ;me creo mi nodo nuevo 

    mov rdi, 16
    call malloc  

    mov [rax + OFFSET_PUNTERO_DISPLAY_ELEMENT], r14 ;le muevo el display que  le calcule z
    mov [rax + OFFSET_PUNTERO_SIGUIENTE], 0 ;


    
    ;aca tengo que ver donde lo voy a clavar
.clavalo:    
    mov r15, [r14 + OFFSET_PUNTERO_A_TABLA ] ;uso r15 para crearme mi nodo que se fije si donde colocarlo 
    mov r15, [r15 + z] ;me paro en mi z que me interesa
    cmp r15, 0
    je vacio  
    ;si no es el caso quiero iterar hasta encontrar el siguiente ,para eso necesito mas registros asi que pushearia lo que tengo e iteraria dentro
    ;(sigo aca) de mi lista hasta que el siguiente sea nulll, al siguiente que sea null moviendome con el offset respectivo le asingo el nuevo

;no lllego con el tiempo pero lo podria hacer ne el coloquio en persona


vacio: 
    mov r15, rax ;quiero traerme el puntero a ese nodo que lo tenia en rax ,y dejarlo ahi 
    ;
    ;paso al siguiente display 
    
    add r14, OFFSET_PUNTERO_SIGUIENTE
    jmp loopdisplay


fin_    
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    ret
