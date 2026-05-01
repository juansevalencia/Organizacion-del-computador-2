#include "ej1.h"

list_t* listNew(){
  list_t* l = (list_t*) malloc(sizeof(list_t));
  l->first=NULL;
  l->last=NULL;
  return l;
}

void listAddLast(list_t* pList, pago_t* data){
    listElem_t* new_elem= (listElem_t*) malloc(sizeof(listElem_t));
    new_elem->data=data;
    new_elem->next=NULL;
    new_elem->prev=NULL;
    if(pList->first==NULL){
        pList->first=new_elem;
        pList->last=new_elem;
    } else {
        pList->last->next=new_elem;
        new_elem->prev=pList->last;
        pList->last=new_elem;
    }
}


void listDelete(list_t* pList){
    listElem_t* actual= (pList->first);
    listElem_t* next;
    while(actual != NULL){
        next=actual->next;
        free(actual);
        actual=next;
    }
    free(pList);
}

uint8_t contar_pagos_aprobados(list_t* pList, char* usuario){
    uint8_t res = 0;
    listElem_t* actual = pList->first;   
    while(actual != NULL){
        if((actual->data->cobrador == usuario) & (actual->data->aprobado == 1)){
            res += 1;
        }
        actual = actual->next;
    }
    return res;
}

uint8_t contar_pagos_rechazados(list_t* pList, char* usuario){
    uint8_t res = 0;
    listElem_t* actual = pList->first;   
    while(actual != NULL){
        if((actual->data->cobrador == usuario) & (actual->data->aprobado == 0)){
            res += 1;
        }
        actual = actual->next;
    }
    return res;
}

pagoSplitted_t* split_pagos_usuario(list_t* pList, char* usuario){
    uint8_t cant_aprobados = contar_pagos_aprobados(pList, usuario);
    uint8_t cant_rechazados = contar_pagos_rechazados(pList, usuario);
    pagoSplitted_t* res = malloc(sizeof(pagoSplitted_t));
    res->cant_aprobados = cant_aprobados;
    res->cant_rechazados = cant_rechazados;
    pago_t **aprobados = malloc(cant_aprobados*sizeof(pago_t));
    pago_t **rechazados = malloc(cant_rechazados*sizeof(pago_t));  
    //para iterar
    listElem_t* actual = pList->first;
    int i = 0;
    while(i != cant_aprobados){
        if(((actual->data)->cobrador == *usuario) & (actual->data->aprobado == 1)){
            *aprobados[i] = *actual->data; 
            i = i + 1;
        }
        actual = actual->next;
    }
    res->aprobados = aprobados;
    listElem_t* actual1 = pList->first;
    int j = 0;
    while(j != cant_rechazados){
        if(actual1->data->cobrador == *usuario & actual1->data->aprobado == 0){
            *rechazados[j] = *actual1->data; 
            i = i - 1;
        }
        actual1 = actual1->next;
    }
    res->rechazados = rechazados;
    return res;
}   