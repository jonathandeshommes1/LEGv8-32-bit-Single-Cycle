//32-bit logical left shifter using a hierarchical modular approach.
//Implemented 5-stage barrel shifter capable of shifting up to 31 bits in one combinational path.
//Each stage performs a fixed left shift by 1, 2, 4, 8, or 16 bits. And act as building block to the barrel shifter
//Each stages were constructed from cascading smaller units -> shift2created from 2 shift1
//This modular design forms a 5-stage barrel shifter capable of shifting up to 31 bits. 
//These elementary shifters act as building blocks to build the 32-bit barrel shifter."

module shift_left (
    input [31:0] sha,
    input [31:0] x,
    output [31:0] y
);

    wire [31:0] stage [0:5];
    wire [4:0] shift;

    assign stage[0] = x;
    assign shift = sha[4:0];

    shift_left1  left1_inst  (.sha(shift[0]), .x(stage[0]), .y(stage[1]));
    shift_left2  left2_inst  (.sha(shift[1]), .x(stage[1]), .y(stage[2]));
    shift_left4  left4_inst  (.sha(shift[2]), .x(stage[2]), .y(stage[3]));
    shift_left8  left8_inst  (.sha(shift[3]), .x(stage[3]), .y(stage[4]));
    shift_left16 left16_inst (.sha(shift[4]), .x(stage[4]), .y(stage[5]));

    assign y = stage[5];

endmodule