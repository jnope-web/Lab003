// ------------------------------------------------------------
// Testbench del decodificador BCD a 7 segmentos
// Lab 3 - Parte 1
//
// Recorremos las 16 combinaciones de la entrada: las 10 que son
// BCD (0 a 9) y las 6 que no (1010 a 1111), para ver que esas
// ultimas dejan el display apagado.
// ------------------------------------------------------------
`timescale 1ns/1ps

module BCDtoSSeg_tb;

    reg  [3:0] BCD;     // la entrada la manejamos nosotros
    wire [6:0] Sseg;    // la salida la maneja el modulo

    integer i;

    // Probamos con el valor por defecto: catodo comun (1 = encendido)
    BCDtoSSeg uut (.BCD(BCD), .Sseg(Sseg));

    initial begin
        // Guardamos las ondas para verlas despues en GTKWave
        $dumpfile("BCDtoSSeg_tb.vcd");
        $dumpvars(0, BCDtoSSeg_tb);

        $display("BCD  | abcdefg");

        // Un valor cada 10 ns, de 0000 a 1111
        for (i = 0; i < 16; i = i + 1) begin
            BCD = i;
            #10;
            $display("%b | %b", BCD, Sseg);
        end

        $finish;
    end

endmodule
