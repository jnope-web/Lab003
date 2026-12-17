// ------------------------------------------------------------
// Sumador completo de 1 bit (version con operadores logicos)
// Lab 2 - Parte 1
//
// Este fue el primer modulo que hicimos. Suma dos bits (A y B)
// mas el acarreo que llega de la etapa anterior (Ci).
// Sacamos la suma (So) y el acarreo que sale (Co).
// ------------------------------------------------------------
module sumador1bit(
    input  A,     // primer bit que sumamos
    input  B,     // segundo bit que sumamos
    input  Ci,    // acarreo de entrada (viene del bit anterior)
    output So,    // bit de suma
    output Co     // acarreo de salida (va al siguiente bit)
);

    // La suma vale 1 cuando hay un numero impar de unos en la
    // entrada, por eso usamos XOR entre las tres entradas.
    assign So = A ^ B ^ Ci;

    // Para el acarreo usamos la forma AB + Ci(A xor B).
    // Es igual a la del mapa de Karnaugh (AB + ACi + BCi), pero asi
    // reutilizamos la XOR de A y B que ya teniamos para la suma.
    assign Co = (A & B) | (Ci & (A ^ B));

endmodule
