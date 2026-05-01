#include "ej1.h"

uint32_t* acumuladoPorCliente(uint8_t cantidadDePagos, pago_t* arr_pagos){
    uint32_t* res = calloc(10, sizeof(uint32_t));
    int uint_8t i = 0;
    while(i < 10){
        int resA = 0;
        uint8_t j = 0;
        while(j < cantidadDePagos){
            if((arr_pagos[j]->cliente == i) &(arr_pagos[j]->aprobado == 1){
                resA += arr_pagos[j]->monto;
            }
        }
        res[i] = resA;
        i++;
    }
}

uint8_t en_blacklist(char* comercio, char** lista_comercios, uint8_t n){
}

pago_t** blacklistComercios(uint8_t cantidad_pagos, pago_t* arr_pagos, char** arr_comercios, uint8_t size_comercios){
}


