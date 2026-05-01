; ** por compatibilidad se omiten tildes **
; ==============================================================================
; TALLER System Programming - ORGANIZACION DE COMPUTADOR II - FCEN
; ==============================================================================

%include "print.mac"

global start


; COMPLETAR - Agreguen declaraciones extern según vayan necesitando
extern a20.asm
extern GDT_DESC
extern GDT_CODE_0_SEL
extern screen_draw_layout
extern VIDEO_COLS
extern VIDEO_FILS
extern idt_init
extern IDT_DESC
extern pic_reset
extern pic_enable
extern mmu_init_kernel_dir
extern copy_page
extern mmu_init_task_dir
extern tss_init
extern tasks_screen_draw
extern tasks_init
extern sched_init
extern create_task
extern idle.asm

%define atr 0x00000003

%define prenderPG 0x80000000

; COMPLETAR - Definan correctamente estas constantes cuando las necesiten
%define CS_RING_0_SEL 0x0008
%define DS_RING_0_SEL 0x0018   

%define TASK_INIT_SEL (11 << 3)
%define TASK_IDLE_SEL (12 << 3)


BITS 16
;; Saltear seccion de datos
jmp start

;;
;; Seccion de datos.
;; -------------------------------------------------------------------------- ;;
start_rm_msg db     'Iniciando kernel en Modo Real'
start_rm_len equ    $ - start_rm_msg

start_pm_msg db     'Iniciando kernel en Modo Protegido'
start_pm_len equ    $ - start_pm_msg

;;
;; Seccion de código.
;; -------------------------------------------------------------------------- ;;

;; Punto de entrada del kernel.
BITS 16
start:
    ; COMPLETAR - Deshabilitar interrupciones
    cli ;clear interrupt flag

    ; Cambiar modo de video a 80 X 50
    mov ax, 0003h
    int 10h ; set mode 03h
    xor bx, bx
    mov ax, 1112h
    int 10h ; load 8x8 font

    ; COMPLETAR - Imprimir mensaje de bienvenida - MODO REAL
    print_text_rm start_rm_msg, start_rm_len, (0x0 << 4 || 0x2), 0 ,0 

    ; (revisar las funciones definidas en print.mac y los mensajes se encuentran en la
    ; sección de datos)

    ; COMPLETAR - Habilitar A20
    ; (revisar las funciones definidas en a20.asm)
    call A20_enable

    ; COMPLETAR - Cargar la GDT
    lgdt [GDT_DESC] 

    ; COMPLETAR - Setear el bit PE del registro CR0
    xor eax, eax
    mov eax, cr0
    or eax, 1
    mov cr0, eax
    ; COMPLETAR - Saltar a modo protegido (far jump)
    ; (recuerden que un far jmp se especifica como jmp CS_selector:address)
    ; Pueden usar la constante CS_RING_0_SEL definida en este archivo
    jmp CS_RING_0_SEL:modo_protegido



BITS 32
modo_protegido:
    ; COMPLETAR - A partir de aca, todo el codigo se va a ejectutar en modo protegido
    ; Establecer selectores de segmentos DS, ES, GS, FS y SS en el segmento de datos de nivel 0
    ; Pueden usar la constante DS_RING_0_SEL definida en este archivo
    xor eax, eax
    mov eax, DS_RING_0_SEL
    mov ds, eax
    mov es, eax
    mov gs, eax
    mov fs, eax
    mov ss, eax

    ; COMPLETAR - Establecer el tope y la base de la pila
    mov ebp, 0x25000
    mov esp, 0x25000
    ; COMPLETAR - Imprimir mensaje de bienvenida - MODO PROTEGIDO
    print_text_pm start_pm_msg, start_pm_len, (0x0 << 4 || 0x2), 0 ,0

    call idt_init
    lidt [IDT_DESC]

    ; COMPLETAR - Inicializar pantalla

    call pic_reset

    call pic_enable

    call mmu_init_kernel_dir

    mov cr3, eax

    xor eax, eax

    mov eax, cr0

    or eax, prenderPG ;prenemos el bit mas significativo, el PE

    mov cr0, eax
;pag

    mov eax, 0x18000

    push eax

    call mmu_init_task_dir

    call tss_init

    call tasks_screen_draw

    mov eax, TASK_INIT_SEL ;GDT_IDX_TASK_INITIAL << 3 || 0x0 (TI = GDT , RDL = 0)

    ltr ax

    call sched_init

    call tasks_init

    ;USAMOS jmp para pasar de un tss a otro. Saltando hacia el selector de segmento correspondiente
    jmp TASK_IDLE_SEL:0 ;el procesador interpeta al selector como una referencia a una entrada de la Gdt o ldt y actualiza respecto al tss relacionado a ese selector
    ;queremos intercambiar la tss desde la tarea inicial a la idle, 
    
    sti 
    
    ; Ciclar infinitamente 
    mov eax, 0xFFFF
    mov ebx, 0xFFFF
    mov ecx, 0xFFFF
    mov edx, 0xFFFF
    jmp $

;; -------------------------------------------------------------------------- ;;

%include "a20.asm"
