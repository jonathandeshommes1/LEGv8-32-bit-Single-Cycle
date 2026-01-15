module shift_right (
    input [31:0] sha,
    input [31:0] x,
    output [31:0] y
);

    wire [31:0] stage [0:5];

    assign stage[0] = x;

    shift_right1  u1  (.sha(sha[0]), .x(stage[0]), .y(stage[1]));
    shift_right2  u2  (.sha(sha[1]), .x(stage[1]), .y(stage[2]));
    shift_right4  u4  (.sha(sha[2]), .x(stage[2]), .y(stage[3]));
    shift_right8  u8  (.sha(sha[3]), .x(stage[3]), .y(stage[4]));
    shift_right16 u16 (.sha(sha[4]), .x(stage[4]), .y(stage[5]));

    assign y = stage[5];

endmodule