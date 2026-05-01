#include "ej2.h"


void YUYV_to_RGBA_c( int8_t *X, uint8_t *Y, uint32_t width, 
                            uint32_t height){
    uint32_t ancho_x_alto = width*height;
    uint32_t i = 0;
    while(i < ancho_x_alto){
        uint8_t y1 = X[0];
        uint8_t u = X[1];
        uint8_t y2 = X[2];
        uint8_t v = X[3];
        yuv_t y1uv;
        y1uv.y = y1;
        y1uv.u = u;
        y1uv.v = v;
        yuv_t y2uv;
        y2uv.u = u;
        y2uv.y = y2;
        y2uv.v = v;  
        if(u == 127 & v == 127){
            rgba_t res1;
            res1.r= 127;
            res1.g = 255;
            res1.b = 0;
            res1.a = 255;
            rgba_t res2;
            res2.r= 127;
            res2.g = 255;
            res2.b = 0;
            res2.a = 255;
        }else{  
            rgba_t res1 = YUV_to_RGBA(y1uv);
            rgba_t res2 = YUV_to_RGBA(y2uv);
        }
        rgba_t* Y2 = Y;
        *Y2 = res1;
        Y2 =Y2 + 32;
        *Y2 = res2;
        X = X + 32;
        Y = Y + 64;
        i++;
    }
}

rgba_t YUV_to_RGBA(yuv_t in) {
    int Y = in.y;
    int U = in.u - 128;
    int V = in.v - 128;
    return (rgba_t) {
        .R = Y + 1.370705 * V,
        .G = Y - 0.698001 * V - 0.337633 * U,
        .B = Y + 1.732446 * U,
        .A = 255
    };
}