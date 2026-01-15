//Decodes the opcode -> generate 9 control signals
//functionality and operation of the functional units (ALU, MEM, MUX)
module control_unit (
    input  [5:0] opcode,
    output        Reg2Loc,
    output        Uncbranch,
    output        Branch,
    output        MemRead,
    output        Memwrite,
    output        memtoReg,
    output        ALUSrc,
    output        RegWrite,
    output [2:0]  ALUOp
);

    // internal control buffer
    reg [7:0] contr_buffer;

    // opcode decode (combinational)
    always @(*) begin
        case (opcode[5:3])
            3'b001: contr_buffer = 8'h01; // R-type
            3'b010: contr_buffer = 8'h03; // immediate
            3'b011: contr_buffer = 8'h8A; // store
            3'b100: contr_buffer = 8'h97; // load
            3'b101: contr_buffer = 8'h20; // cbz
            3'b110: contr_buffer = 8'h40; // b
            default: contr_buffer = 8'h00;
        endcase
    end

    // control signal assignment
    assign Reg2Loc   = contr_buffer[7];
    assign Uncbranch = contr_buffer[6];
    assign Branch    = contr_buffer[5];
    assign MemRead   = contr_buffer[4];
    assign Memwrite  = contr_buffer[3];
    assign memtoReg  = contr_buffer[2];
    assign ALUSrc    = contr_buffer[1];
    assign RegWrite  = contr_buffer[0];

    // ALU operation directly from opcode
    assign ALUOp = opcode[2:0];

endmodule