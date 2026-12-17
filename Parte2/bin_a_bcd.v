// ------------------------------------------------------------
// Bloque 4.4: Conversor binario a BCD (decenas y unidades)
// Lab 3 - Parte 2
//
// Hicimos lo que sugiere la guia: miramos el rango de la entrada.
// La magnitud va de 0 a 30, entonces:
//    0 a  9 -> decenas = 0
//   10 a 19 -> decenas = 1
//   20 a 29 -> decenas = 2
//   30      -> decenas = 3   (el caso 15 + 15)
// y las unidades son lo que sobra despues de quitar las decenas.
// Asi siempre se cumple mag = 10 x decenas + unidades.
// ------------------------------------------------------------
module bin_a_bcd(
    input      [4:0] mag,       // magnitud en binario (0 a 30)
    output reg [3:0] decenas,   // digito BCD de las decenas
    output reg [3:0] unidades   // digito BCD de las unidades
);

    reg [4:0] resto;   // lo que queda al quitar las decenas (0 a 9)

    always @(*) begin
        if (mag >= 5'd30) begin
            decenas = 4'd3;
            resto   = mag - 5'd30;
        end else if (mag >= 5'd20) begin
            decenas = 4'd2;
            resto   = mag - 5'd20;
        end else if (mag >= 5'd10) begin
            decenas = 4'd1;
            resto   = mag - 5'd10;
        end else begin
            decenas = 4'd0;
            resto   = mag;
        end
        // El resto siempre queda entre 0 y 9, asi que caben en 4 bits
        unidades = resto[3:0];
    end

endmodule
