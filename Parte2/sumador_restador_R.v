// ------------------------------------------------------------
// Bloque 4.1: Sumador / Restador con resultado R de 5 bits
// Lab 3 - Parte 2
//
// No hicimos un sumador nuevo. Usamos el sumador_restador del
// lab 2 (que por dentro usa sumador4bit y sumador1bit) y solo le
// armamos el resultado R de 5 bits que pide la guia.
//
// Para el quinto bit pensamos en los dos casos:
//  - En la suma, el quinto bit es el acarreo Co. Por ejemplo
//    15 + 15 = 30 = 11110 necesita 5 bits.
//  - En la resta, en el lab 2 vimos que Co = 1 cuando el resultado
//    es positivo o cero y Co = 0 cuando es negativo. Entonces el
//    bit de signo en complemento a 2 es lo contrario de Co.
// Los dos casos quedan con una sola XOR entre Co y Op:
//    Op = 0 -> R[4] = Co
//    Op = 1 -> R[4] = ~Co
// ------------------------------------------------------------
module sumador_restador_R(
    input  [3:0] A,     // primer operando
    input  [3:0] B,     // segundo operando
    input        Op,    // 0 = suma, 1 = resta
    output [4:0] R      // resultado con signo implicito
);

    wire [3:0] So;   // los 4 bits que entrega el sumador/restador
    wire       Co;   // el acarreo final

    // El mismo modulo del lab 2: Op entra por Sel
    sumador_restador sr (.A(A), .B(B), .Sel(Op), .So(So), .Co(Co));

    // Juntamos el quinto bit con los otros cuatro
    assign R = {Co ^ Op, So};

endmodule
