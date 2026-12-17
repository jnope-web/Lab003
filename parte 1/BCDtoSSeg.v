// ------------------------------------------------------------
// Decodificador BCD a 7 segmentos
// Lab 3 - Parte 1
//
// Seguimos el bloque funcional de la guia: entra un digito BCD
// de 4 bits y salen los 7 segmentos en Sseg = {a,b,c,d,e,f,g},
// o sea Sseg[6] es el segmento a y Sseg[0] es el segmento g.
//
// Primero armamos el patron con 1 = segmento encendido, que es
// como enciende un display de catodo comun. Si el display es de
// anodo comun, al final invertimos todo. Asi el mismo modulo nos
// sirve para los dos tipos y no tuvimos que escribir dos tablas.
// ------------------------------------------------------------
module BCDtoSSeg #(
    parameter ANODO_COMUN = 0   // 0 = catodo comun (enciende con 1)
                                // 1 = anodo comun  (enciende con 0)
)(
    input  [3:0] BCD,    // digito que queremos mostrar (0 a 9)
    output [6:0] Sseg    // segmentos {a,b,c,d,e,f,g}
);

    reg [6:0] patron;    // aqui guardamos el patron con 1 = encendido

    // Escribimos la tabla de verdad con un case. Cada digito lo
    // dibujamos en papel y anotamos que segmentos se prenden.
    always @(*) begin
        case (BCD)
            //                 abcdefg
            4'd0:    patron = 7'b1111110;
            4'd1:    patron = 7'b0110000;
            4'd2:    patron = 7'b1101101;
            4'd3:    patron = 7'b1111001;
            4'd4:    patron = 7'b0110011;
            4'd5:    patron = 7'b1011011;
            4'd6:    patron = 7'b1011111;
            4'd7:    patron = 7'b1110000;
            4'd8:    patron = 7'b1111111;
            4'd9:    patron = 7'b1111011;
            // De 1010 a 1111 no son codigos BCD, asi que dejamos
            // el display apagado, como sugiere la guia.
            default: patron = 7'b0000000;
        endcase
    end

    // Si el display es de anodo comun, el segmento prende con 0
    assign Sseg = (ANODO_COMUN == 1) ? ~patron : patron;

endmodule
