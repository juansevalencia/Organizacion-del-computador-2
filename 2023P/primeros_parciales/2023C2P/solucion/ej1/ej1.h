#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <ctype.h>
#include <string.h>
#include <assert.h>
#include <math.h>
#include <stdbool.h>
#include <unistd.h>
#define USE_ASM_IMPL 1

/* Payments */
typedef struct
{
    uint8_t monto; //0- - 1
    uint8_t aprobado; //1 - 2
    char *pagador; //2 -10 
    char *cobrador; //10 - 18
} pago_t;

typedef struct
{
    uint8_t cant_aprobados; //0 - 1
    uint8_t cant_rechazados; // 1- 2
    pago_t **aprobados; //2 - 10
    pago_t **rechazados; //10-18
} pagoSplitted_t;

/* List */

typedef struct s_listElem
{
    pago_t *data; //0-8
    struct s_listElem *next; //8-16
    struct s_listElem *prev; //16-24
} listElem_t;

typedef struct s_list
{
    struct s_listElem *first;
    struct s_listElem *last;
} list_t;

list_t *listNew();
void listAddLast(list_t *pList, pago_t *data);
void listDelete(list_t *pList);

uint8_t contar_pagos_aprobados(list_t *pList, char *usuario);
uint8_t contar_pagos_aprobados_asm(list_t *pList, char *usuario);

uint8_t contar_pagos_rechazados(list_t *pList, char *usuario);
uint8_t contar_pagos_rechazados_asm(list_t *pList, char *usuario);

pagoSplitted_t *split_pagos_usuario(list_t *pList, char *usuario);

pagoSplitted_t *split_pagos_usuario_asm(list_t *pList, char *usuario);
