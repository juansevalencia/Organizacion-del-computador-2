#include "lista_enlazada.h"
#include <stdlib.h>
#include <stdio.h>
#include <string.h>


lista_t* nueva_lista(void) {
    lista_t *ptrListaEnlazada;
    ptrListaEnlazada == malloc(sizeof(lista_t));

    if(ptrListaEnlazada == NULL){
        return NULL;
    }
    ptrListaEnlazada->head = NULL;
    return ptrListaEnlazada;

}

uint32_t longitud(lista_t* lista) { 
    uint32_t res = 0;
    if(lista->head = NULL){
        return res;
    }
    nodo_t* actual = lista->head;
    while(actual != NULL){
        res++;
        actual->next;
    }
    return res;

}





void agregar_al_final(lista_t* lista, uint32_t* arreglo, uint64_t longitud) {
    
    nodo_t *Nuevo = malloc(sizeof(nodo_t));
    Nuevo-> longitud = longitud;
    Nuevo-> next = NULL;
    Nuevo->arreglo = malloc(longitud*sizeof(arreglo));

    for(uint64_t i = 0; i < longitud ; i++){
        Nuevo->arreglo[i] = arreglo[i];
    }


    if(lista->head == NULL){
        lista->head = Nuevo;   
    }else{
        nodo_t* actual = lista->head;
        while(actual->next != NULL){
            actual->next;
        }
        actual->next = Nuevo;        
    }
}

nodo_t* iesimo(lista_t* lista, uint32_t i) {
   nodo_t* res = lista->head;
    while(i>=0){
        res = res->next;
    }    i--;
    return res; 
}




uint64_t cantidad_total_de_elementos(lista_t* lista) {
    uint64_t res = 0;
    nodo_t* actual = lista->head;
    while(actual != NULL ){
        for(uint64_t i = 0; i < actual->longitud; i++){
            res += actual->arreglo[i];    
        }
        actual = actual->next;
    }
    return res;
}

void imprimir_lista(lista_t* lista) {   
    nodo_t* actual = lista->head;
    while( actual != NULL){
        printf("| " , actual->longitud , " | -> ");
        actual = actual-> next;
    }
    printf( "null" );
}


// Función auxiliar para lista_contiene_elemento
int array_contiene_elemento(uint32_t* array, uint64_t size_of_array, uint32_t elemento_a_buscar) {
    for(uint64_t i = 0; i < size_of_array ; i++){
        if(array[i] == elemento_a_buscar){
            return 1;
        }    
    }
    return 0;
}

int lista_contiene_elemento(lista_t* lista, uint32_t elemento_a_buscar) {
    nodo_t* actual = lista->head;
    while(actual != NULL){
        if(lista_contiene_elemento(actual->arreglo, actual->longitud ,elemento_a_buscar )== 1){
            return 1;
        }
        actual = actual-> next;
        
    }
    return 0;
}


// Devuelve la memoria otorgada para construir la lista indicada por el primer argumento.
// Tener en cuenta que ademas, se debe liberar la memoria correspondiente a cada array de cada elemento de la lista.
void destruir_lista(lista_t* lista) {
    nodo_t* actual = lista->head;
    nodo_t* tmp;
    while (actual != NULL)
    {
        tmp = actual->next;
        free(actual);
        actual = tmp;
    }
    
    free(lista);
}