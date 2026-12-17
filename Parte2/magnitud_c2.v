// ------------------------------------------------------------
// Bloque 4.3: Calculo de magnitud (complemento a 2)
// Lab 3 - Parte 2
//
// Si el resultado es negativo le sacamos otra vez el complemento
// a 2 para tener su valor positivo: mag = ~R + 1.
// Si es positivo, la magnitud es el mismo R.
//
// Ejemplo de la guia: R = 11101 (-3) -> ~R = 00010 -> +1 -> 00011 (3)
//
// La guia pone mag[3:0], pero nosotros la dejamos de 5 bits porque
// en la suma la magnitud puede llegar a 30, y 30 no cabe en 4 bits.
// ------------------------------------------------------------
module magnitud_c2(
    input  [4:0] R,      // resultado con signo implicito
    input        signo,  // 1 = R es negativo
    output [4:0] mag     // valor sin signo (0 a 30)
);

    assign mag = signo ? (~R + 5'd1) : R;

endmodule
