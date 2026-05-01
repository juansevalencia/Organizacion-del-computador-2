/* ** por compatibilidad se omiten tildes **
================================================================================
 TALLER System Programming - ORGANIZACION DE COMPUTADOR II - FCEN
================================================================================

  Rutinas del controlador de interrupciones.
*/
#include "pic.h"

#define PIC1_PORT 0x20
#define PIC2_PORT 0xA0
//el put funciona para escribir 
//el in funciona
static __inline __attribute__((always_inline)) void outb(uint32_t port,
                                                         uint8_t data) {
  __asm __volatile("outb %0,%w1" : : "a"(data), "d"(port));
}
void pic_finish1(void) { outb(PIC1_PORT, 0x20); }
void pic_finish2(void) {
  outb(PIC1_PORT, 0x20);
  outb(PIC2_PORT, 0x20);
}

// COMPLETAR: implementar pic_reset()
void pic_reset() { //quiero remapea r la pic1 y pic2 después de las excepciones del procesador. 
  //inicializar pic 1
  outb(PIC1_PORT,0x11); //ICW1  1 ,se atienden de a varias 0 , modo cascada si 1 ,ICW4 si 1
  outb(PIC1_PORT + 1, 0x20); //ICW2 bit 0-2 bits mas bajos de la direcciond e interrupcion base para el pic
  outb(PIC1_PORT + 1, 0x4); //ICW3 indica que lineas de interrupcion estan conectados a los pines de esclavo del pic
  outb(PIC1_PORT + 1, 0xFF); //ICW4
  //inicializar pic 2
  outb(PIC2_PORT, 0x11); //ICW1
  outb(PIC2_PORT + 1 ,0x28); //ICW2
  outb(PIC2_PORT + 1, 0x2); //ICW3
  outb(PIC2_PORT + 1, 0x1); //ICW4
}

void pic_enable() {
  outb(PIC1_PORT + 1, 0x00);
  outb(PIC2_PORT + 1, 0x00);
}

void pic_disable() {
  outb(PIC1_PORT + 1, 0xFF);
  outb(PIC2_PORT + 1, 0xFF);
}
