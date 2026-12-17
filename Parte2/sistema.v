// ------------------------------------------------------------
// Sistema completo del lab 3
// Lab 3 - Parte 2
//
// Aqui solo conectamos los bloques en cascada, como en el
// diagrama de bloques de la guia:
//
//   A, B, Op -> sumador/restador -> R
//   R, Op    -> detector de signo -> signo
//   R, signo -> magnitud          -> mag
//   mag      -> binario a BCD     -> decenas, unidades
//   decenas  -> BCDtoSSeg -> Display 2
//   unidades -> BCDtoSSeg -> Display 3
//   signo    -> display de signo -> Display 1
//
// Este modulo trabaja con logica positiva (1 = interruptor en ON).
// Las negaciones que pide la tarjeta van en top_lab3.v, igual que
// hicimos en el lab 2.
// ------------------------------------------------------------
module sistema #(
    parameter ANODO_COMUN = 0   // tipo de los tres displays
)(
    input  [3:0] A,           // primer operando
    input  [3:0] B,           // segundo operando
    input        Op,          // 0 = suma, 1 = resta
    output [6:0] seg_signo,   // Display 1: signo
    output [6:0] seg_dec,     // Display 2: decenas
    output [6:0] seg_uni,     // Display 3: unidades
    output [4:0] R            // resultado en binario (lo vemos en los LEDs)
);

    // Cables entre un bloque y el siguiente
    wire       signo;
    wire [4:0] mag;
    wire [3:0] decenas;
    wire [3:0] unidades;

    // 4.1 Sumador / restador (con los modulos del lab 2)
    sumador_restador_R b1 (.A(A), .B(B), .Op(Op), .R(R));

    // 4.2 Detector de signo
    detector_signo b2 (.R(R), .Op(Op), .signo(signo));

    // 4.3 Magnitud
    magnitud_c2 b3 (.R(R), .signo(signo), .mag(mag));

    // 4.4 Binario a BCD
    bin_a_bcd b4 (.mag(mag), .decenas(decenas), .unidades(unidades));

    // 4.5 Un decodificador para las decenas y otro para las unidades
    BCDtoSSeg #(.ANODO_COMUN(ANODO_COMUN)) b5_dec (.BCD(decenas),  .Sseg(seg_dec));
    BCDtoSSeg #(.ANODO_COMUN(ANODO_COMUN)) b5_uni (.BCD(unidades), .Sseg(seg_uni));

    // 4.6 Display de signo
    display_signo #(.ANODO_COMUN(ANODO_COMUN)) b6 (.signo(signo), .seg_signo(seg_signo));

endmodule
