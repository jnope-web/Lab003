// ------------------------------------------------------------
// Testbench del sistema completo
// Lab 3 - Parte 2
//
// Primero probamos casos escogidos a mano (sumas grandes, restas
// negativas, el cero y los extremos) y los imprimimos para el
// informe. Despues probamos las 512 combinaciones de A, B y Op y
// contamos cuantas veces el sistema no da lo que da la cuenta.
// ------------------------------------------------------------
`timescale 1ns/1ps

module sistema_tb;

    reg  [3:0] A, B;
    reg        Op;
    wire [6:0] seg_signo, seg_dec, seg_uni;
    wire [4:0] R;

    integer a, b, op, res, mag, errores;

    // Probamos con displays de catodo comun (1 = encendido)
    sistema uut (.A(A), .B(B), .Op(Op),
                 .seg_signo(seg_signo), .seg_dec(seg_dec), .seg_uni(seg_uni),
                 .R(R));

    // Ponemos un caso, esperamos y lo imprimimos en una linea
    task probar;
        input [3:0] ta;
        input [3:0] tb;
        input       top;
        begin
            A = ta; B = tb; Op = top;
            #10;
            $display("%b %b  %b | %b |   %b   %b | %b %b | %b   %b %b",
                     A, B, Op, R, uut.signo, uut.mag,
                     uut.decenas, uut.unidades, seg_signo, seg_dec, seg_uni);
        end
    endtask

    initial begin
        $dumpfile("sistema_tb.vcd");
        $dumpvars(0, sistema_tb);

        $display(" A    B   Op |   R   | signo  mag  | dec  uni  | signo     dec     uni");
        probar(4'd3,  4'd4,  1'b0);   //  3 +  4 =   7
        probar(4'd9,  4'd9,  1'b0);   //  9 +  9 =  18 (R[4] = 1 pero es positivo)
        probar(4'd15, 4'd15, 1'b0);   // 15 + 15 =  30 (decenas = 3)
        probar(4'd7,  4'd5,  1'b1);   //  7 -  5 =   2 (ejemplo del lab 2)
        probar(4'd3,  4'd7,  1'b1);   //  3 -  7 =  -4 (ejemplo del lab 2)
        probar(4'd9,  4'd9,  1'b1);   //  9 -  9 =   0
        probar(4'd0,  4'd1,  1'b1);   //  0 -  1 =  -1
        probar(4'd2,  4'd14, 1'b1);   //  2 - 14 = -12
        probar(4'd0,  4'd15, 1'b1);   //  0 - 15 = -15 (el mas negativo)

        // Ahora las 512 combinaciones
        errores = 0;
        for (op = 0; op < 2; op = op + 1)
            for (a = 0; a < 16; a = a + 1)
                for (b = 0; b < 16; b = b + 1) begin
                    A = a; B = b; Op = op;
                    #10;
                    // Lo que deberia dar, hecho con enteros
                    if (op == 0) res = a + b;
                    else         res = a - b;
                    if (res < 0) mag = -res;
                    else         mag = res;
                    if ((uut.signo !== (res < 0)) ||
                        (uut.decenas  !== mag / 10) ||
                        (uut.unidades !== mag % 10))
                        errores = errores + 1;
                end

        $display("Probamos las 512 combinaciones: %0d errores", errores);
        $finish;
    end

endmodule
