//extract instriction fields from instruction
module instr_handler (
    input  [31:0] instr,        // 32-bit instruction
    output [5:0]  opcode,       // 6-bit opcode
    output [31:0] imm_value,    // zero-extended 5-bit immediate
    output [4:0]  reg2Loc1,     // Rm (source 2)
    output [4:0]  reg1Loc,      // Rn (source 1)
    output [4:0]  reg2Loc2      // Rd / Rt
);

    // opcode field
    assign opcode = instr[30:25];

    // zero-extended immediate (instr[24:20]) -> {} -> concatanation
    assign imm_value = {27'b0, instr[24:20]};

    // register fields
    assign reg1Loc  = instr[9:5];
    assign reg2Loc1 = instr[19:15];
    assign reg2Loc2 = instr[4:0];

endmodule