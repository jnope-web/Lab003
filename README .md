# Laboratorio 3: Visualización del sumador/restador en displays de 7 segmentos

**Integrantes:**

- Julian Ricardo Pinzón Rodríguez
- Carlos David Camacho Urrea
- John Harold Nope Aguilar

## Contenido

1. [Herramientas y estructura del proyecto](#1-herramientas-y-estructura-del-proyecto)
2. [Parte 1: Decodificador BCD a 7 segmentos](#2-parte-1-decodificador-bcd-a-7-segmentos)
3. [Parte 2: Análisis del sistema](#3-parte-2-análisis-del-sistema)
4. [Parte 2: Bloques funcionales](#4-parte-2-bloques-funcionales)
5. [Simulación](#5-simulación)
6. [Implementación en la FPGA](#6-implementación-en-la-fpga)
7. [Conclusiones](#7-conclusiones)

---

## 1. Herramientas y estructura del proyecto

Trabajamos con lo mismo del laboratorio 2:

- Ubuntu 26.04.1 LTS en una máquina virtual de Oracle VirtualBox, con el USB Blaster pasado por un filtro USB.
- Quartus Prime 25.1std.0 Lite Edition, para la síntesis y la implementación.
- Icarus Verilog (`iverilog`, `vvp`) y GTKWave, para la simulación.
- La tarjeta CoreEP4CE6 de Waveshare, con la FPGA Cyclone IV **EP4CE6E22C8**, montada sobre la base DVK601.

Esta práctica pide mostrar en displays el resultado de un sumador/restador, y ese sumador/restador ya lo teníamos del laboratorio 2. Por eso no lo volvimos a hacer: copiamos `sumador1bit.v`, `sumador4bit.v` y `sumador_restador.v` sin cambios y armamos lo nuevo alrededor. También reutilizamos el montaje físico del lab 2 sin desconectar nada.

Organizamos los archivos así:

```
lab03/
├── README.md
├── parte1/
│   ├── BCDtoSSeg.v            # decodificador BCD a 7 segmentos
│   ├── BCDtoSSeg_tb.v         # testbench
│   └── BCDtoSSeg.gtkw         # vista guardada de GTKWave
├── parte2/
│   ├── sumador1bit.v          # copia del lab 2
│   ├── sumador4bit.v          # copia del lab 2
│   ├── sumador_restador.v     # copia del lab 2
│   ├── sumador_restador_R.v   # bloque 4.1: resultado R de 5 bits
│   ├── detector_signo.v       # bloque 4.2
│   ├── magnitud_c2.v          # bloque 4.3
│   ├── bin_a_bcd.v            # bloque 4.4
│   ├── BCDtoSSeg.v            # bloque 4.5 (copia de la parte 1)
│   ├── display_signo.v        # bloque 4.6
│   ├── sistema.v              # une los bloques
│   ├── top_lab3.v             # top para la tarjeta
│   ├── sistema_tb.v           # testbench
│   ├── sistema.gtkw           # vista guardada de GTKWave
│   ├── top_lab3.qpf           # proyecto de Quartus
│   └── top_lab3.qsf           # dispositivo, archivos y pines
└── figs/
    ├── sim_BCDtoSSeg.png              # captura GTKWave del decodificador
    ├── sim_sistema.png                # captura GTKWave del sistema
    ├── decodificador_compuertas.png   # decodificador con compuertas (CircuitVerse)
    ├── decodificador_funcionamiento.png  # decodificador probado con un display (CircuitVerse)
    └── montaje_experimental.png       # foto del montaje con los displays
```

---

## 2. Parte 1: Decodificador BCD a 7 segmentos

### 2.1 Bloque funcional

Seguimos el bloque de la guía: una entrada `BCD` de 4 bits y una salida `Sseg` de 7 bits. En `Sseg` usamos el orden `{a, b, c, d, e, f, g}`, o sea que `Sseg[6]` es el segmento a y `Sseg[0]` es el segmento g.

### 2.2 Tabla de verdad

Dibujamos cada dígito y anotamos qué segmentos se encienden. La tabla está en lógica positiva (1 = segmento encendido), que es como enciende un display de cátodo común. Los códigos 1010 a 1111 no son BCD, y decidimos dejar el display apagado, como sugiere la guía.

| BCD | Dígito | Segmentos encendidos | Sseg (abcdefg) |
|:---:|:---:|---|:---:|
| 0000 | 0 | a b c d e f | 1111110 |
| 0001 | 1 | b c | 0110000 |
| 0010 | 2 | a b d e g | 1101101 |
| 0011 | 3 | a b c d g | 1111001 |
| 0100 | 4 | b c f g | 0110011 |
| 0101 | 5 | a c d f g | 1011011 |
| 0110 | 6 | a c d e f g | 1011111 |
| 0111 | 7 | a b c | 1110000 |
| 1000 | 8 | a b c d e f g | 1111111 |
| 1001 | 9 | a b c d f g | 1111011 |
| 1010–1111 | — | ninguno | 0000000 |

Para un display de ánodo común la columna `Sseg` es la misma pero invertida bit a bit.

### 2.3 Descripción (`parte1/BCDtoSSeg.v`)

```verilog
module BCDtoSSeg #(
    parameter ANODO_COMUN = 0   // 0 = catodo comun (enciende con 1)
                                // 1 = anodo comun  (enciende con 0)
)(
    input  [3:0] BCD,    // digito que queremos mostrar (0 a 9)
    output [6:0] Sseg    // segmentos {a,b,c,d,e,f,g}
);

    reg [6:0] patron;    // aqui guardamos el patron con 1 = encendido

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
            default: patron = 7'b0000000;
        endcase
    end

    assign Sseg = (ANODO_COMUN == 1) ? ~patron : patron;

endmodule
```

- Usamos `always @(*)` con un `case`, porque es la tabla de verdad escrita casi igual.
- El `default` cubre los códigos que no son BCD. Además hace que `patron` tenga valor en todos los casos, así Quartus no arma un *latch*.
- La guía advierte que con la polaridad equivocada se ve el complemento del dígito. Por eso pusimos el parámetro `ANODO_COMUN`: escribimos una sola tabla y, si el display es de ánodo común, la invertimos al final.

### 2.4 Diseño con compuertas en CircuitVerse

Antes de pasar a Verilog también diseñamos y probamos el decodificador con compuertas lógicas en CircuitVerse. La Figura 1 es el circuito completo: la entrada de 4 bits, cuatro inversores para tener cada bit negado y, a partir de ahí, una red de compuertas por cada segmento, con las salidas marcadas de A a G.

![Figura 1: decodificador con compuertas lógicas](figs/decodificador_compuertas.png)

*Figura 1: Decodificador con compuertas lógicas.*

Para comprobarlo encapsulamos ese circuito en un bloque `DECODER_BCD` y conectamos sus siete salidas a un display de 7 segmentos. En la Figura 2 la entrada es `0000` y el display muestra el 0: se encienden todos los segmentos menos el g, igual que la primera fila de la tabla de la sección 2.2.

![Figura 2: funcionamiento del decodificador](figs/decodificador_funcionamiento.png)

*Figura 2: Funcionamiento del decodificador.*

---

## 3. Parte 2: Análisis del sistema

El sistema recibe `A` y `B` de 4 bits y `Op` (0 = suma, 1 = resta), y muestra el resultado en tres displays: signo, decenas y unidades.

### 3.1 Diagrama de bloques

Partimos el problema en etapas, donde cada una resuelve una sola cosa y le pasa su resultado a la siguiente:

```mermaid
flowchart LR
    A["A [3:0]"] --> B1
    B["B [3:0]"] --> B1
    Op["Op"] --> B1
    Op --> B2

    B1["4.1 Sumador / Restador<br/>R = {Co ^ Op, So}"]
    B2["4.2 Detector de signo<br/>signo = Op & R[4]"]
    B3["4.3 Magnitud<br/>mag = signo ? ~R+1 : R"]
    B4["4.4 Binario a BCD<br/>mag = 10·dec + uni"]
    B5D["4.5 BCDtoSSeg<br/>(decenas)"]
    B5U["4.5 BCDtoSSeg<br/>(unidades)"]
    B6["4.6 Display de signo<br/>solo segmento g"]

    B1 -- "R [4:0]" --> B2
    B1 -- "R [4:0]" --> B3
    B2 -- "signo" --> B3
    B2 -- "signo" --> B6
    B3 -- "mag [4:0]" --> B4
    B4 -- "decenas [3:0]" --> B5D
    B4 -- "unidades [3:0]" --> B5U
    B5D -- "seg_dec [6:0]" --> D2["Display 2"]
    B5U -- "seg_uni [6:0]" --> D3["Display 3"]
    B6 -- "seg_signo" --> D1["Display 1"]
```

El flujo es: se calcula `R`, se decide el signo, se pasa a magnitud, se separa en decenas y unidades, y cada dígito se convierte en segmentos.

### 3.2 Qué entra y qué sale de cada bloque

El ancho de cada señal salió del análisis de los casos extremos de la sección 3.3:

| Bloque | Entradas | Salidas | Función |
|---|---|---|---|
| 4.1 Sumador / Restador | `A` (4), `B` (4), `Op` (1) | `R` (5) | Suma o resta, con el quinto bit de `R` |
| 4.2 Detector de signo | `R` (5), `Op` (1) | `signo` (1) | Dice si el resultado es negativo |
| 4.3 Magnitud | `R` (5), `signo` (1) | `mag` (5) | Valor absoluto del resultado |
| 4.4 Binario a BCD | `mag` (5) | `decenas` (4), `unidades` (4) | Separa `mag` en dos dígitos decimales |
| 4.5 BCDtoSSeg (×2) | `BCD` (4) | `Sseg` (7) | Convierte un dígito en segmentos |
| 4.6 Display de signo | `signo` (1) | `seg_signo` (7) | Enciende el segmento g si es negativo |

Dos conexiones del diagrama son las que más importan:

- `Op` entra al detector de signo y no solo al sumador/restador. Sin eso el signo saldría mal en las sumas de 16 a 30.
- `signo` va por dos caminos: al bloque de magnitud (para decidir si se vuelve a sacar el complemento a 2) y al display de signo.

### 3.3 Casos extremos

Antes de escribir código calculamos los casos extremos. Tomamos A y B sin signo (0 a 15), como en el lab 2:

| Caso | Operación | Resultado | R (5 bits) |
|---|:---:|:---:|:---:|
| Suma más grande | 15 + 15 | 30 | 11110 |
| Suma más pequeña | 0 + 0 | 0 | 00000 |
| Resta más grande | 15 − 0 | 15 | 01111 |
| Resta más negativa | 0 − 15 | −15 | 10001 |

De esta tabla salieron tres cosas que tuvimos en cuenta:

1. **El signo no se puede sacar solo de R[4].** En la suma, 11110 vale 30, pero en complemento a 2 se leería como −2. Si miráramos solo R[4], todas las sumas de 16 a 30 saldrían negativas (por ejemplo 9 + 9 = 18 se vería como −14). Como solo puede salir negativo al restar, el detector de signo también recibe `Op`.
2. **Las decenas pueden valer 3.** La guía da de ejemplo 0, 1 o 2, pero 15 + 15 = 30.
3. **La magnitud necesita 5 bits.** La sección 4.3 de la guía dice `mag[3:0]`, pero 30 no cabe en 4 bits, así que la dejamos de 5 bits en todo el sistema.

---

## 4. Parte 2: Bloques funcionales

### 4.1 Sumador / Restador (`parte2/sumador_restador_R.v`)

Usamos el `sumador_restador` del lab 2, que entrega `So` de 4 bits y el acarreo `Co`. A eso solo le faltaba el quinto bit de `R`:

- En la suma, el quinto bit es el acarreo `Co`.
- En la resta, en el lab 2 vimos que `Co = 1` cuando el resultado es positivo o cero y `Co = 0` cuando es negativo. Entonces el bit de signo es lo contrario de `Co`.

Las dos cosas quedan con una XOR:

$$R = \{C_o \oplus Op,\ S_o\}$$

```verilog
module sumador_restador_R(
    input  [3:0] A,
    input  [3:0] B,
    input        Op,    // 0 = suma, 1 = resta
    output [4:0] R      // resultado con signo implicito
);

    wire [3:0] So;
    wire       Co;

    // El mismo modulo del lab 2: Op entra por Sel
    sumador_restador sr (.A(A), .B(B), .Sel(Op), .So(So), .Co(Co));

    assign R = {Co ^ Op, So};

endmodule
```

Con el ejemplo del lab 2, 3 − 7: `Co = 0` y `So = 1100`, así que `R = 1 1100`, que es −4 en complemento a 2 de 5 bits.

### 4.2 Detector de signo (`parte2/detector_signo.v`)

```verilog
assign signo = Op & R[4];
```

- Es negativo solo si estamos restando y el bit de signo vale 1. Es lo mismo que decir `Op` y `Co = 0`, que fue lo que usamos en el reto de la caldera.
- La guía pone en este bloque también la magnitud. Nosotros la dejamos en el bloque 4.3 para que cada bloque haga una sola cosa.

### 4.3 Cálculo de magnitud (`parte2/magnitud_c2.v`)

```verilog
assign mag = signo ? (~R + 5'd1) : R;
```

Si el resultado es negativo le volvemos a sacar el complemento a 2; si es positivo, la magnitud es el mismo `R`. Con el ejemplo de la guía: `R = 11101` (−3) → `~R = 00010` → `+1` → `mag = 00011` (3).

### 4.4 Conversor binario a BCD (`parte2/bin_a_bcd.v`)

Hicimos lo que sugiere la guía: miramos el rango de la entrada. La magnitud va de 0 a 30, así que basta comparar con 30, 20 y 10:

| mag | decenas | unidades |
|:---:|:---:|:---:|
| 0 a 9 | 0000 | mag |
| 10 a 19 | 0001 | mag − 10 |
| 20 a 29 | 0010 | mag − 20 |
| 30 | 0011 | 0000 |

```verilog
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
    unidades = resto[3:0];
end
```

El `resto` siempre queda entre 0 y 9, por eso tomamos solo sus 4 bits bajos. Así se cumple `mag = 10 × decenas + unidades`.

### 4.5 Decodificador BCD a 7 segmentos

Es el `BCDtoSSeg` de la parte 1. Lo instanciamos dos veces: una para las decenas y otra para las unidades.

### 4.6 Display de signo (`parte2/display_signo.v`)

```verilog
wire [6:0] patron = signo ? 7'b0000001 : 7'b0000000;   // abcdefg
assign seg_signo = (ANODO_COMUN == 1) ? ~patron : patron;
```

Con `signo = 1` solo enciende el segmento g, que dibuja el "−". Con `signo = 0` queda apagado.

### 4.7 Sistema completo (`parte2/sistema.v`)

En `sistema.v` solo conectamos los bloques en cascada, como en el diagrama de la guía:

```verilog
sumador_restador_R b1 (.A(A), .B(B), .Op(Op), .R(R));
detector_signo     b2 (.R(R), .Op(Op), .signo(signo));
magnitud_c2        b3 (.R(R), .signo(signo), .mag(mag));
bin_a_bcd          b4 (.mag(mag), .decenas(decenas), .unidades(unidades));
BCDtoSSeg #(.ANODO_COMUN(ANODO_COMUN)) b5_dec (.BCD(decenas),  .Sseg(seg_dec));
BCDtoSSeg #(.ANODO_COMUN(ANODO_COMUN)) b5_uni (.BCD(unidades), .Sseg(seg_uni));
display_signo #(.ANODO_COMUN(ANODO_COMUN)) b6 (.signo(signo), .seg_signo(seg_signo));
```

Este módulo trabaja con lógica positiva (interruptor en ON = 1). Las negaciones que pide la tarjeta las dejamos en el top, igual que en el lab 2.

---

## 5. Simulación

Simulamos con Icarus Verilog. Los testbenches imprimen una tabla en la consola y guardan las ondas en un archivo `.vcd` para verlas en GTKWave.

### 5.1 Decodificador BCD a 7 segmentos

```bash
cd parte1
iverilog -o simdec BCDtoSSeg.v BCDtoSSeg_tb.v
vvp simdec
gtkwave BCDtoSSeg_tb.vcd BCDtoSSeg.gtkw
```

El archivo `BCDtoSSeg.gtkw` lo guardamos con las señales ya puestas (`BCD` y `Sseg` en binario), para que la vista de la captura salga igual cada vez.

Salida en consola (la copiamos de la terminal de la máquina virtual):

```
BCD  | abcdefg
0000 | 1111110
0001 | 0110000
0010 | 1101101
0011 | 1111001
0100 | 0110011
0101 | 1011011
0110 | 1011111
0111 | 1110000
1000 | 1111111
1001 | 1111011
1010 | 0000000
1011 | 0000000
1100 | 0000000
1101 | 0000000
1110 | 0000000
1111 | 0000000
```

Las diez primeras filas son la tabla de verdad de la sección 2.2, y de 1010 en adelante el display queda apagado.

![Simulación decodificador](figs/sim_BCDtoSSeg.png)

En la captura GTKWave muestra los buses en hexadecimal. Cada 10 ns cambia `BCD` y `Sseg` toma el patrón del dígito: 2 → `6D` (1101101), 3 → `79`, 4 → `33`, 5 → `5B`, 6 → `5F`, 7 → `70`, 8 → `7F`, 9 → `7B`, y desde `A` (1010) la salida queda en `00`, es decir, display apagado. Son los mismos valores de la tabla de la sección 2.2.

### 5.2 Sistema completo

```bash
cd parte2
iverilog -o simsis sumador1bit.v sumador4bit.v sumador_restador.v sumador_restador_R.v \
    detector_signo.v magnitud_c2.v bin_a_bcd.v BCDtoSSeg.v display_signo.v sistema.v sistema_tb.v
vvp simsis
gtkwave sistema_tb.vcd sistema.gtkw
```

En `sistema.gtkw` dejamos `A`, `B`, `mag`, `decenas` y `unidades` en decimal y `R` y los segmentos en binario, mostrando los primeros 90 ns, que son los 9 casos de la tabla (después vienen las 512 combinaciones y ya no se alcanza a leer).

Salida en consola (la copiamos de la terminal de la máquina virtual):

```
 A    B   Op |   R   | signo  mag  | dec  uni  | signo     dec     uni
0011 0100  0 | 00111 |   0   00111 | 0000 0111 | 0000000   1111110 1110000
1001 1001  0 | 10010 |   0   10010 | 0001 1000 | 0000000   0110000 1111111
1111 1111  0 | 11110 |   0   11110 | 0011 0000 | 0000000   1111001 1111110
0111 0101  1 | 00010 |   0   00010 | 0000 0010 | 0000000   1111110 1101101
0011 0111  1 | 11100 |   1   00100 | 0000 0100 | 0000001   1111110 0110011
1001 1001  1 | 00000 |   0   00000 | 0000 0000 | 0000000   1111110 1111110
0000 0001  1 | 11111 |   1   00001 | 0000 0001 | 0000001   1111110 0110000
0010 1110  1 | 10100 |   1   01100 | 0001 0010 | 0000001   0110000 1101101
0000 1111  1 | 10001 |   1   01111 | 0001 0101 | 0000001   0110000 1011011
Probamos las 512 combinaciones: 0 errores
```

| Operación | R | signo | mag | Displays |
|---|:---:|:---:|:---:|:---:|
| 3 + 4 | 00111 | 0 | 7 | ` 0 7` |
| 9 + 9 | 10010 | 0 | 18 | ` 1 8` |
| 15 + 15 | 11110 | 0 | 30 | ` 3 0` |
| 7 − 5 | 00010 | 0 | 2 | ` 0 2` |
| 3 − 7 | 11100 | 1 | 4 | `− 0 4` |
| 9 − 9 | 00000 | 0 | 0 | ` 0 0` |
| 0 − 1 | 11111 | 1 | 1 | `− 0 1` |
| 2 − 14 | 10100 | 1 | 12 | `− 1 2` |
| 0 − 15 | 10001 | 1 | 15 | `− 1 5` |

Nos fijamos en dos casos. En 9 + 9, `R[4] = 1` y aun así `signo = 0`: ahí se ve por qué el detector recibe `Op`. En 15 + 15 las decenas valen 3. Los ejemplos del lab 2 (7 − 5 = 2 y 3 − 7 = −4) también salieron bien.

Además de esos casos, el testbench recorre las 512 combinaciones de `A`, `B` y `Op`, compara el signo, las decenas y las unidades con la cuenta hecha con enteros, y cuenta los errores.

![Simulación sistema](figs/sim_sistema.png)

En la captura se ve la simulación completa (0 a 5210 ns). Al principio están los 9 casos de la tabla y después el recorrido de las 512 combinaciones, donde `A` sube de 0 a 15 mientras `B` recorre todos sus valores. La señal `errores` se queda en 0 durante todo el recorrido, y `seg_signo` vale `01` (segmento g encendido) solo en las restas con resultado negativo.

---

## 6. Implementación en la FPGA

### 6.1 Montaje: lo que dejamos del lab 2 y lo que agregamos

En el lab 2 aprendimos que entre menos cables, menos fallas. Por eso no desconectamos nada del montaje del lab 2 y solo agregamos los displays:

- **Entradas A y B:** el mismo DIP switch de 8 con los mismos cables (PIN_54, 51, 50 y 59 para A; PIN_64, 66, 68 y 70 para B). Cada interruptor va a GND y en Quartus activamos la *pull-up* interna, así que el pin lee 1 con el interruptor abierto y 0 en ON.
- **Op:** el interruptor del DIP de 2 (PIN_72), el mismo que era `Sel` en el lab 2: OFF = suma, ON = resta.
- **LEDs L1–L4 de la Core:** muestran `R[3:0]` en binario, como mostraban `So` en el lab 2.
- **LED verde de la protoboard (PIN_74):** ahora muestra `R[4]`. En la suma es el mismo `Co` del lab 2 y en la resta es el bit de signo de `R`. Así tenemos `R` completo en binario al lado de los displays, y nos sirve para comparar.

Lo nuevo:

- **Tres displays de ánodo común de un dígito.** Habíamos planeado displays de cátodo común, pero al probar los que compramos con el multímetro en modo diodo (punta negra en COM y roja en un segmento marcaba «OL»; al invertir las puntas sí marcaba) vimos que eran de ánodo común. No hubo que cambiar ningún bloque: pusimos `ANODO_COMUN = 1` en el top y llevamos el común a 3.3 V.
- **15 resistencias de 330 Ω**, una por segmento: 7 para las unidades, 7 para las decenas y solo 1 para el signo, porque de ese display solo usamos el segmento g (los otros seis nunca se encienden).
- **16 cables al conector 16I/Os_2 de la DVK601:** 15 de segmentos y 1 del VCC del conector al riel rojo (+) de la protoboard de los displays. Antes de usar ese VCC lo medimos con el multímetro: da 3.3 V, igual que los pines de la FPGA, así que un segmento queda apagado cuando su pin está en 1. Escogimos ese conector porque ninguno de sus pines lo usa el montaje del lab 2, así que los tres displays salen de un solo conector sin mover nada.
- **Quitamos dos jumpers amarillos de la DVK601:** el del zumbador (Buzzer JMP) y el del sensor 1-Wire (1-WIRE JMP). En el archivo de pines de Waveshare el zumbador está en el PIN_1 y el 1-Wire en el PIN_2, y esos dos pines son las posiciones 2 y 1 de 16I/Os_2. Lo comprobamos sin querer: la primera vez se nos quedó puesto el del zumbador y la tarjeta pitaba con todos los interruptores en OFF.
- **3 cables cortos** del común de arriba de cada display al riel rojo (3.3 V). Antes de encender revisamos con el multímetro en continuidad que ese riel no tocara ningún GND.

| Periférico | Cantidad | Uso | ¿Del lab 2? |
|---|:---:|---|:---:|
| DIP switch de 8 | 1 | A y B | sí |
| DIP switch de 2 | 1 | Op (se usa un interruptor) | sí |
| LED verde con resistencia de 330 Ω | 1 | R[4] | sí |
| LEDs L1–L4 de la Core | — | R[3:0] | sí |
| Display de 7 segmentos de ánodo común | 3 | signo, decenas, unidades | nuevo |
| Resistencia de 330 Ω | 15 | una por segmento | nuevo |

### 6.2 Módulo top (`parte2/top_lab3.v`)

```verilog
module top_lab3(
    input  [3:0] sw_a,         // interruptores 1 a 4 (A)
    input  [3:0] sw_b,         // interruptores 5 a 8 (B)
    input        sw_op,        // interruptor del DIP pequeno (OFF = suma, ON = resta)
    output [6:0] seg_uni,      // Display 3 (unidades), {a,b,c,d,e,f,g}
    output [6:0] seg_dec,      // Display 2 (decenas),  {a,b,c,d,e,f,g}
    output       seg_signo_g,  // Display 1 (signo), solo el segmento g
    output [3:0] led,          // LEDs L1-L4 de la Core: R[3:0]
    output       led_verde     // LED verde de la protoboard: R[4]
);

    wire [6:0] seg_signo;
    wire [4:0] R;

    sistema #(.ANODO_COMUN(1)) s (
        .A(~sw_a), .B(~sw_b), .Op(~sw_op),
        .seg_signo(seg_signo), .seg_dec(seg_dec), .seg_uni(seg_uni),
        .R(R)
    );

    assign seg_signo_g = seg_signo[0];
    assign led = ~R[3:0];
    assign led_verde = R[4];

endmodule
```

- Negamos las entradas porque los dos DIP dan 0 cuando están en ON, igual que en el lab 2.
- Los displays son de ánodo común, así que un segmento prende cuando su pin está en 0. Eso lo hace el parámetro `ANODO_COMUN(1)`, que invierte la salida del decodificador y del bloque de signo. Con displays de cátodo común bastaría con poner `ANODO_COMUN(0)` y llevar el común a GND.
- Negamos los LEDs de la Core porque encienden con 0. El LED verde no se niega porque va del pin a GND y enciende con 1, como el `Co` del lab 2.

### 6.3 Asignación de pines

Todos con *3.3-V LVTTL*. Las entradas llevan *Weak Pull-Up Resistor* en *On*. Los pines del lab 2 no cambian. Los de los displays los tomamos del archivo de configuración de pines de Waveshare para la CoreEP4CE6. «Hueco» es el número impreso por detrás de la DVK601 junto a 16I/Os_2 (impares en la columna del borde, pares en la de adentro).

Al programar la primera vez, con todo en OFF, el display de las decenas mostraba una «d» en vez de un 0. Vimos que cada cable había quedado en el hueco vecino de su par (el 1 con el 2, el 3 con el 4…). En lugar de mover los 15 cables, intercambiamos los pines de cada par en el `.qsf`, y por eso en la tabla el segmento a de las unidades está en el hueco 2 y el b en el 1.

| Conexión en la tarjeta | Pin FPGA | Señal en `top_lab3` |
|---|:---:|---|
| H2 → interruptor 1 (lab 2) | PIN_54 | sw_a[0] |
| H2 → interruptor 2 (lab 2) | PIN_51 | sw_a[1] |
| H2 → interruptor 3 (lab 2) | PIN_50 | sw_a[2] |
| H1 → interruptor 4 (lab 2) | PIN_59 | sw_a[3] |
| H1 → interruptor 5 (lab 2) | PIN_64 | sw_b[0] |
| H1 → interruptor 6 (lab 2) | PIN_66 | sw_b[1] |
| H1 → interruptor 7 (lab 2) | PIN_68 | sw_b[2] |
| H1 → interruptor 8 (lab 2) | PIN_70 | sw_b[3] |
| H1 → interruptor del DIP de 2 (lab 2) | PIN_72 | sw_op |
| H1 → 330 Ω → LED verde (lab 2) | PIN_74 | led_verde |
| LED L1 de la CoreEP4CE6 | PIN_3 | led[0] |
| LED L2 de la CoreEP4CE6 | PIN_7 | led[1] |
| LED L3 de la CoreEP4CE6 | PIN_10 | led[2] |
| LED L4 de la CoreEP4CE6 | PIN_11 | led[3] |
| 16I/Os_2 hueco 2 → Display 3, segmento a | PIN_1 | seg_uni[6] |
| 16I/Os_2 hueco 1 → Display 3, segmento b | PIN_2 | seg_uni[5] |
| 16I/Os_2 hueco 4 → Display 3, segmento c | PIN_143 | seg_uni[4] |
| 16I/Os_2 hueco 3 → Display 3, segmento d | PIN_144 | seg_uni[3] |
| 16I/Os_2 hueco 6 → Display 3, segmento e | PIN_141 | seg_uni[2] |
| 16I/Os_2 hueco 5 → Display 3, segmento f | PIN_142 | seg_uni[1] |
| 16I/Os_2 hueco 8 → Display 3, segmento g | PIN_137 | seg_uni[0] |
| 16I/Os_2 hueco 7 → Display 2, segmento a | PIN_138 | seg_dec[6] |
| 16I/Os_2 hueco 10 → Display 2, segmento b | PIN_135 | seg_dec[5] |
| 16I/Os_2 hueco 9 → Display 2, segmento c | PIN_136 | seg_dec[4] |
| 16I/Os_2 hueco 12 → Display 2, segmento d | PIN_132 | seg_dec[3] |
| 16I/Os_2 hueco 11 → Display 2, segmento e | PIN_133 | seg_dec[2] |
| 16I/Os_2 hueco 14 → Display 2, segmento f | PIN_128 | seg_dec[1] |
| 16I/Os_2 hueco 13 → Display 2, segmento g | PIN_129 | seg_dec[0] |
| 16I/Os_2 hueco 16 → Display 1, segmento g | PIN_126 | seg_signo_g |

El hueco 15 (PIN_127) queda libre. El VCC de 16I/Os_2 (3.3 V) va al riel rojo de la protoboard de los displays, donde llegan los tres comunes, y el GND de ese conector no se usa.

### 6.4 Flujo en Quartus

1. Abrimos `parte2/top_lab3.qpf` con *File → Open Project*, desde `~/Desktop/lab03`. Como en el lab 2, el proyecto se llama igual que el top. Ya tiene el dispositivo `EP4CE6E22C8`, los archivos (sin los testbenches), `top_lab3` como *Top-level entity* y los 29 pines de la tabla con la *pull-up* de las entradas. Lo dejamos así para no escribir los pines a mano; si se quiere hacer como en el lab 2, se pueden poner en el *Pin Planner*.
2. Corrimos *Processing → Start Compilation* y revisamos en *Fitter → Resource Section → Input Pins* y *Output Pins* que cada señal estuviera en su pin.
3. Al cambiar los pines agregando líneas al `.qsf` desde la terminal, la compilación falló con *Error reading Quartus Prime Settings File*: Quartus deja la última línea del archivo sin salto de línea y la primera línea nueva quedó pegada a ella. Es lo mismo que nos pasó en el lab 2, y lo arreglamos separando las dos líneas con `sed`.
4. Como en el lab 2, programamos desde la terminal con `quartus_pgm`, porque en la máquina virtual el *Programmer* gráfico se queda detenido:

```bash
~/altera_lite/25.1std/quartus/bin/quartus_pgm -c "USB-Blaster [1-2]" -m jtag -o "p;/home/vboxuser/Desktop/lab03/parte2/output_files/top_lab3.sof"
```

### 6.5 Pruebas en la tarjeta

Interruptores 1–4 = A (el 1 es A0), interruptores 5–8 = B (el 5 es B0) y el DIP de 2 = Op. En la tabla, 1 = interruptor en ON.

| Prueba | A | B | Op | Displays | LEDs L4 L3 L2 L1 | LED verde |
|---|:---:|:---:|:---:|:---:|:---:|:---:|
| 3 + 4 | 0011 | 0100 | OFF | ` 0 7` | 0111 | apagado |
| 8 + 0 | 1000 | 0000 | OFF | ` 0 8` | 1000 | apagado |
| 9 + 9 | 1001 | 1001 | OFF | ` 1 8` | 0010 | encendido |
| 15 + 15 | 1111 | 1111 | OFF | ` 3 0` | 1110 | encendido |
| 7 − 5 | 0111 | 0101 | ON | ` 0 2` | 0010 | apagado |
| 3 − 7 | 0011 | 0111 | ON | `− 0 4` | 1100 | encendido |
| 9 − 9 | 1001 | 1001 | ON | ` 0 0` | 0000 | apagado |
| 0 − 15 | 0000 | 1111 | ON | `− 1 5` | 0001 | encendido |

El caso 8 + 0 sirve para revisar el cableado del display de unidades, porque prende sus siete segmentos. En las sumas el display de signo debe quedar apagado. El caso 9 + 9 muestra lo que vimos en el análisis: el LED verde (`R[4]`) se enciende, pero el signo no, porque en la suma ese bit es acarreo y no signo.

Estas pruebas las mostramos en la sustentación presencial con la tarjeta.

### 6.6 Montaje experimental

La Figura 3 es una foto del montaje funcionando: a la izquierda la protoboard con los tres displays de ánodo común (el de signo apagado y los de decenas y unidades mostrando 2 y 8) y a la derecha la tarjeta CoreEP4CE6 sobre la DVK601, con los cables que salen del conector 16I/Os_2.

![Figura 3: montaje experimental](figs/montaje_experimental.png)

*Figura 3: Montaje experimental.*

---

## 7. Conclusiones

- Reutilizamos el sumador/restador del lab 2 sin cambiarlo. Para tener el resultado de 5 bits que pide la guía solo le agregamos una XOR entre `Co` y `Op`, gracias a lo que ya sabíamos del acarreo en la resta.
- Hacer las cuentas de los casos extremos antes de programar nos mostró que el bit de signo solo vale en la resta, que las decenas llegan a 3 y que la magnitud necesita 5 bits.
- Con el parámetro `ANODO_COMUN` escribimos una sola tabla para el decodificador y nos sirve para los dos tipos de display.
- Separar el sistema en bloques nos dejó revisar cada uno por aparte, y el testbench con las 512 combinaciones nos dio la seguridad de que el sistema completo estaba bien antes de llevarlo a la tarjeta.
- No desconectamos nada del montaje del lab 2: los dos DIP a GND con *pull-up* interna, el LED verde y los LEDs de la Core siguen igual. Lo nuevo fue solo 3 displays, 15 resistencias, 16 cables a un solo conector (16I/Os_2) y 3 cables cortos para los comunes.
- Medir antes de conectar nos ahorró problemas: con el multímetro supimos que los displays eran de ánodo común y que el VCC de 16I/Os_2 daba 3.3 V. Gracias al parámetro `ANODO_COMUN` el cambio de tipo de display fue una sola línea del top.
- En la tarjeta aparecieron fallas que la simulación no podía mostrar: un jumper que dejaba sonar el zumbador, cables en el hueco vecino de su par y algunos segmentos mal conectados. Las encontramos con pruebas que prenden muchos segmentos a la vez (0 0 y 8 + 0) y comparando con la tabla de pines.
