#include "ej1.h"

nodo_display_list_t* inicializar_nodo(
  uint8_t (*primitiva)(uint8_t x, uint8_t y, uint8_t z_size),
  uint8_t x, uint8_t y, nodo_display_list_t* siguiente) {
    nodo_display_list_t* nodo = malloc(sizeof(nodo_display_list_t));
    nodo->primitiva = primitiva;
    nodo->x = x;
    nodo->y = y;
    nodo->z = 255;
    nodo->siguiente = siguiente;
    return nodo;
}

ordering_table_t* inicializar_OT(uint8_t table_size) {
    ordering_table_t *res = malloc(16);  //queremos inicalizar ot, osea que tenemos que hacer un struct
    res->table_size = table_size;
    nodo_ot_t **table = calloc(table_size , 8);
    res->table = table;
    return res;
}

void calcular_z(nodo_display_list_t* nodo, uint8_t z_size) {
    uint8_t z = nodo->primitiva(nodo->x, nodo->y , z_size);
    nodo->z = z;
}

void ordenar_display_list(ordering_table_t* ot, nodo_display_list_t* display_list) {
    int i = 0;
    nodo_display_list_t* display = &display_list[0];
    while(display != NULL){ 
        calcular_z(display , ot->table_size);
        uint8_t z = display->z;
        nodo_ot_t* nuevo = malloc(16); //
        nuevo->display_element = display; //
        nuevo->siguiente = NULL; // ME CREO EL NUEVO 
        nodo_ot_t* nodo = ot->table[z];
        if(nodo != NULL){ //si se llega a dar que no es vacio de una hasta que encuentre el ultimo movete
          while(nodo->siguiente != NULL){
              nodo = nodo->siguiente;
          }
          nodo->siguiente = nuevo;    
        }else{ //si se dio el caso que era vacio  pone directamente ese
          ot->table[z] = nuevo;
        }
        
        display= display->siguiente; //quiero pasar al sig     
    }    
}    