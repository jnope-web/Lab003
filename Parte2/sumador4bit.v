// ------------------------------------------------------------
// Sumador de 4 bits
// Lab 2 - Parte 1
//
// No volvimos a escribir la logica de la suma: instanciamos 4
// veces el sumador de 1 bit y los conectamos en cadena. El
// acarreo que sale de un bit entra como acarreo del siguiente.
// ------------------------------------------------------------
module sumador4bit(
    input  [3:0] A,    // primer numero (A[0] es el bit menos significativo)
    input  [3:0] B,    // segundo numero
    input        Ci,   // acarreo de entrada del primer bit
    output [3:0] So,   // resultado de 4 bits
    output       Co    // acarreo final (se prende si la suma pasa de 15)
);

    // Cables que llevan el acarreo de una etapa a la otra
    wire c1, c2, c3;

    // Conectamos por nombre: .puerto_del_sumador1bit(senal_de_aqui)
    // Asi no importa el orden de los puertos y es mas facil revisar.
    sumador1bit fa0 (.A(A[0]), .B(B[0]), .Ci(Ci), .So(So[0]), .Co(c1));
    sumador1bit fa1 (.A(A[1]), .B(B[1]), .Ci(c1), .So(So[1]), .Co(c2));
    sumador1bit fa2 (.A(A[2]), .B(B[2]), .Ci(c2), .So(So[2]), .Co(c3));
    sumador1bit fa3 (.A(A[3]), .B(B[3]), .Ci(c3), .So(So[3]), .Co(Co));

endmodule
