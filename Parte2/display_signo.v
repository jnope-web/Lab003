// ------------------------------------------------------------
// Bloque 4.6: Display de signo
// Lab 3 - Parte 2
//
// Este display solo puede estar de dos formas:
//   signo = 0 -> apagado
//   signo = 1 -> muestra "-" (solo el segmento g)
// La salida sigue el mismo orden {a,b,c,d,e,f,g} del decodificador
// y tiene el mismo parametro para el tipo de display.
// ------------------------------------------------------------
module display_signo #(
    parameter ANODO_COMUN = 0   // 0 = catodo comun, 1 = anodo comun
)(
    input        signo,
    output [6:0] seg_signo
);

    //                                abcdefg      abcdefg
    wire [6:0] patron = signo ? 7'b0000001 : 7'b0000000;

    assign seg_signo = (ANODO_COMUN == 1) ? ~patron : patron;

endmodule
