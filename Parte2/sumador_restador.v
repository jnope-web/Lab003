// ------------------------------------------------------------
// Sumador/restador de 4 bits
// Lab 2 - Parte 2
//
// La idea fue reutilizar el sumador de 4 bits para restar usando
// complemento a 2:  A - B = A + (~B + 1)
//   Sel = 0 -> sumamos   (So = A + B)
//   Sel = 1 -> restamos  (So = A - B)
// En la resta, si Co = 1 el resultado es positivo (o cero) y si
// Co = 0 el resultado es negativo y queda en complemento a 2.
// ------------------------------------------------------------
module sumador_restador(
    input  [3:0] A,     // minuendo (o primer sumando)
    input  [3:0] B,     // sustraendo (o segundo sumando)
    input        Sel,   // 0 = suma, 1 = resta
    output [3:0] So,    // resultado
    output       Co     // acarreo final
);

    wire [3:0] Bx;   // lo que de verdad le entra al sumador: B o ~B

    // Pasamos cada bit de B por una XOR con Sel.
    // Si Sel = 0 la XOR deja B igual; si Sel = 1 lo invierte
    // y asi obtenemos el complemento a 1.
    xor x0 (Bx[0], B[0], Sel);
    xor x1 (Bx[1], B[1], Sel);
    xor x2 (Bx[2], B[2], Sel);
    xor x3 (Bx[3], B[3], Sel);

    // Conectamos Sel al acarreo inicial: en la resta eso suma el +1
    // que falta para completar el complemento a 2.
    sumador4bit s4 (.A(A), .B(Bx), .Ci(Sel), .So(So), .Co(Co));

endmodule
