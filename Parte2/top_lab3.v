// ------------------------------------------------------------
// Top para probar el lab 3 en la tarjeta
// Lab 3 - Parte 2
//
// Dejamos el montaje del lab 2 tal como estaba y solo le
// agregamos los displays:
//  - A y B salen del DIP switch de 8 del lab 2. Los interruptores
//    van a GND y usamos la pull-up interna, asi que el pin lee 0
//    con el interruptor en ON. Por eso los negamos.
//  - Op sale del interruptor del DIP pequeno, el mismo que era Sel
//    en el lab 2: OFF = suma, ON = resta. Tambien lo negamos.
//  - Los LEDs L1-L4 de la Core muestran R[3:0] y el LED verde de
//    la protoboard muestra R[4]. Asi vemos R completo en binario,
//    como en el lab 2. L1-L4 prenden con 0 (los negamos) y el LED
//    verde prende con 1 (no se niega).
//  - Los displays van al conector 16I/Os_2 de la DVK601. Los que
//    compramos resultaron de anodo comun (lo vimos con el
//    multimetro en modo diodo), asi que el comun va a 3.3 V y el
//    segmento prende cuando el pin de la FPGA esta en 0. Eso lo
//    resuelve el parametro ANODO_COMUN = 1, sin cambiar los bloques.
//  - Del display de signo solo cableamos el segmento g, porque
//    los otros seis nunca se prenden.
// ------------------------------------------------------------
module top_lab3(
    input  [3:0] sw_a,         // interruptores 1 a 4 (A)
    input  [3:0] sw_b,         // interruptores 5 a 8 (B)
    input        sw_op,        // interruptor del DIP pequeno (OFF = suma, ON = resta)
    output [6:0] seg_uni,      // Display 3 (unidades), {a,b,c,d,e,f,g}
    output [6:0] seg_dec,      // Display 2 (decenas),  {a,b,c,d,e,f,g}
    output       seg_signo_g,  // Display 1 (signo), solo el segmento g
    output [3:0] led,          // LEDs L1-L4 de la Core: R[3:0]
    output       led_verde     // LED verde de la protoboard: R[4]
);

    wire [6:0] seg_signo;   // las 7 salidas del bloque de signo
    wire [4:0] R;           // resultado en binario

    // Nuestros displays son de anodo comun: va 1. Con displays de
    // catodo comun este 1 se cambia por un 0.
    sistema #(.ANODO_COMUN(1)) s (
        .A(~sw_a), .B(~sw_b), .Op(~sw_op),
        .seg_signo(seg_signo), .seg_dec(seg_dec), .seg_uni(seg_uni),
        .R(R)
    );

    // seg_signo[0] es el segmento g
    assign seg_signo_g = seg_signo[0];

    // Negamos porque los LEDs de la tarjeta son activos en bajo
    assign led = ~R[3:0];

    // El LED verde va por su resistencia a GND: prende con 1
    assign led_verde = R[4];

endmodule
