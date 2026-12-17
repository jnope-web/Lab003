// ------------------------------------------------------------
// Bloque 4.2: Detector de signo
// Lab 3 - Parte 2
//
// En complemento a 2 el bit mas significativo es el signo, asi
// que al principio pensamos mirar solo R[4]. Pero al hacer las
// cuentas vimos que en la suma R llega hasta 30 = 11110, y ahi
// R[4] = 1 no quiere decir negativo: 9 + 9 = 18 se habria visto
// como -14. Un resultado negativo solo puede salir cuando restamos,
// por eso le pasamos tambien Op.
//
// La magnitud la dejamos para el bloque 4.3, asi cada bloque hace
// una sola cosa.
// ------------------------------------------------------------
module detector_signo(
    input  [4:0] R,      // resultado del sumador/restador
    input        Op,     // 0 = suma, 1 = resta
    output       signo   // 1 = resultado negativo
);

    // Negativo solo si estamos restando y R[4] vale 1
    assign signo = Op & R[4];

endmodule
