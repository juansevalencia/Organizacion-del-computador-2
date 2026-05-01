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
  ordering_table_t* Ordering_List = malloc(sizeof(ordering_table_t));
  Ordering_List->table_size = table_size;
  Ordering_List->table = calloc(table_size, sizeof(nodo_ot_t*));
}

void calcular_z(nodo_display_list_t* nodo, uint8_t z_size) {
  uint8_t z = nodo->primitiva(nodo->x, nodo->y,z_size);
  nodo->z = z;
}

void ordenar_display_list(ordering_table_t* ot, nodo_display_list_t* display_list) {
  nodo_display_list_t* actual = display_list;
  while(actual != NULL){
    calcular_z(actual, ot->table_size);
    uint8_t z = actual->z;
    nodo_ot_t* nodo_a_poner = malloc(sizeof(nodo_ot_t)); //quiero colocarlo en la ot con el respectivo z
    nodo_a_poner->display_element = display_list;
    nodo_a_poner->siguiente = NULL;
    if(ot->table[z] == 0){
      ot->table[z] = nodo_a_poner;
    }else{
      nodo_ot_t* nodo_a_ponerle_el_nuevo = ot->table[z];
      while(nodo_a_ponerle_el_nuevo->siguiente != NULL ){
        nodo_a_ponerle_el_nuevo = nodo_a_ponerle_el_nuevo->siguiente;
      }
      nodo_a_ponerle_el_nuevo->siguiente = nodo_a_poner; 
    }
    actual = actual->siguiente;
  }


}
