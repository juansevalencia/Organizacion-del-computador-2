#include "ej1.h"

string_proc_list* string_proc_list_create(void){
	string_proc_list* lista = calloc(2, sizeof(string_proc_node*));
	return lista;
}

string_proc_node* string_proc_node_create(uint8_t type, char* hash){
	string_proc_node* nodo = malloc(25);
	nodo->next = NULL;
	nodo->previous = NULL;
	nodo->type = type;
	nodo->hash = hash;
}

void string_proc_list_add_node(string_proc_list* list, uint8_t type, char* hash){
	string_proc_node* nuevo = malloc(25);
	nuevo->next = NULL;
	nuevo->type = type;
	nuevo->hash = hash;
	if(list->first == NULL){
		nuevo->previous = NULL;
		list->first = nuevo;
		list->last = nuevo;
	}else{
		nuevo->previous = list->last;
		list->last->next = nuevo;
		list->last = nuevo;
	}
	
}

char* string_proc_list_concat(string_proc_list* list, uint8_t type , char* hash){
	string_proc_node* actual = list->first;
	char* acumulador_hash = hash;
	char* res = hash;
	while(actual != NULL){
		if(actual->type == type){
			uint64_t cantidad_char_actual = cantidad_char(actual->hash);
			uint64_t cantidad_char_parametro = cantidad_char(acumulador_hash);
			char* res = malloc(cantidad_char_actual + cantidad_char_parametro);
			int i = 0;
			while(i<cantidad_char_actual){
				res[i] = hash[i];
				i++;
			}
			int j = i;
			while(j<cantidad_char_parametro + i){
				res[j] = hash[j];
			}
		}
	}
	return res;
}
uint64_t cantidad_char(char* hash){
	uint64_t res = 0;
	while(*hash != "\0"){
		hash = hash + 1;
		res += 1;
	}
	return res;
}



/** AUX FUNCTIONS **/

void string_proc_list_destroy(string_proc_list* list){

	/* borro los nodos: */
	string_proc_node* current_node	= list->first;
	string_proc_node* next_node		= NULL;
	while(current_node != NULL){
		next_node = current_node->next;
		string_proc_node_destroy(current_node);
		current_node	= next_node;
	}
	/*borro la lista:*/
	list->first = NULL;
	list->last  = NULL;
	free(list);
}
void string_proc_node_destroy(string_proc_node* node){
	node->next      = NULL;
	node->previous	= NULL;
	node->hash		= NULL;
	node->type      = 0;			
	free(node);
}


char* str_concat(char* a, char* b) {
	int len1 = strlen(a);
    int len2 = strlen(b);
	int totalLength = len1 + len2;
    char *result = (char *)malloc(totalLength + 1); 
    strcpy(result, a);
    strcat(result, b);
    return result;  
}

void string_proc_list_print(string_proc_list* list, FILE* file){
        uint32_t length = 0;
        string_proc_node* current_node  = list->first;
        while(current_node != NULL){
                length++;
                current_node = current_node->next;
        }
        fprintf( file, "List length: %d\n", length );
		current_node    = list->first;
        while(current_node != NULL){
                fprintf(file, "\tnode hash: %s | type: %d\n", current_node->hash, current_node->type);
                current_node = current_node->next;
        }
}