module top_level_design (
    input  wire        clk_t,
    input  wire        reset_t,
    output wire        output_t,

    // intermediate signals for verification
    output wire [31:0] address_t,
    output wire [31:0] instrt_t,
    output wire [5:0]  opcode_t,
    output wire [31:0] operand1_t,
    output wire [31:0] operand2_t,
    output wire [31:0] immediate_t,
    output wire [31:0] ALUresult_t,
    
    output wire [31:0] memWriteD_t,
    output wire [31:0] memReadD_t,
    output wire [31:0] regWriteaddr_t,
    output wire [31:0] regWriteD_t,
    
    output wire [31:0] reg0D_t,
    output wire [31:0] reg1D_t,
    output wire [31:0] reg2D_t,
    output wire [31:0] reg3D_t,
    output wire [31:0] reg4D_t,
    output wire [31:0] reg5D_t,
    output wire [31:0] reg6D_t,
    output wire [31:0] mem0D_t,
    output wire [31:0] mem1D_t,
    output wire [31:0] mem2D_t,
    output wire [31:0] mem3D_t,
    output wire [31:0] mem4D_t,
    output wire [31:0] mem5D_t,
    output wire [31:0] mem6D_t
);

    // internal signals
    wire [31:0] pc_out;
    wire [31:0] instruction;
    wire [5:0]  opcode;
    wire [31:0] imm_value;
    wire [4:0]  reg2Loc1, reg1Loc, reg2Loc2;
    wire [31:0] reg1_data, reg2_data;
    wire        Reg2Loc, Uncbranch, Branch, MemRead, Memwrite, memtoReg, ALUSrc, RegWrite;
    wire [2:0]  ALUOp;
    wire        zero_result;
    wire [31:0] alu_result;
    wire [31:0] data_read;
    wire [31:0] incr_addr;
    wire [31:0] branch_addr;
    wire [4:0]  reg2Loc_out;
    wire [31:0] operand2;
    wire [31:0] next_instr;
    wire [31:0] regw_data;
    wire        branch_contrl;

    // PC
    PC pc_inst (
        .clk(clk_t),
        .reset(reset_t),
        .pc_in(next_instr),
        .pc_out(pc_out)
    );

    // PC increment
    adder_n #(32) addpc_inst (
        .cin(1'b0),
        .x1(pc_out),
        .x2(32'h00000001),
        .y(incr_addr),
        .cout()
    );

    // Branch address
    adder_n #(32) addb_inst (
        .cin(1'b0),
        .x1(incr_addr),
        .x2(imm_value),
        .y(branch_addr),
        .cout()
    );

    assign branch_contrl = Uncbranch | (Branch & zero_result);

    // Branch MUX
    mux2x1 #(32) mx4_inst (
        .sel(branch_contrl),
        .x1(incr_addr),
        .x2(branch_addr),
        .y(next_instr)
    );

    // ROM
    rom64x32 rom_inst (
	.reset(reset_t),
        .addr(pc_out),
        .instr(instruction)
    );

    // Instruction handler
    instr_handler ihand_inst (
        .instr(instruction),
        .opcode(opcode),
        .imm_value(imm_value),
        .reg2Loc1(reg2Loc1),
        .reg1Loc(reg1Loc),
        .reg2Loc2(reg2Loc2)
    );

    assign regWriteaddr_t = {24'h000000, 3'b000, reg2Loc2};

    // Control unit
    control_unit contr_inst (
        .opcode(opcode),
        .Reg2Loc(Reg2Loc),
        .Uncbranch(Uncbranch),
        .Branch(Branch),
        .MemRead(MemRead),
        .Memwrite(Memwrite),
        .memtoReg(memtoReg),
        .ALUSrc(ALUSrc),
        .RegWrite(RegWrite),
        .ALUOp(ALUOp)
    );

    // reg2Loc MUX
    mux2x1 #(5) mux1_inst (
        .sel(Reg2Loc),
        .x1(reg2Loc1),
        .x2(reg2Loc2),
        .y(reg2Loc_out)
    );

    // operand2 MUX
    mux2x1 mx2_inst (
        .sel(ALUSrc),
        .x1(reg2_data),
        .x2(imm_value),
        .y(operand2)
    );

    // reg write source MUX
    mux2x1 mux3_inst (
        .sel(memtoReg),
        .x1(alu_result),
        .x2(data_read),
        .y(regw_data)
    );

    // Register file
    register_file rfile_inst (
        .clk(clk_t),
        .reset(reset_t),
        .write_en(RegWrite),
        .reg1_addr(reg1Loc),
        .reg2_addr(reg2Loc_out),
        .write_addr(reg2Loc2),
        .write_data(regw_data),
        .reg1_data(reg1_data),
        .reg2_data(reg2_data),
        .reg0D_t(reg0D_t),
        .reg1D_t(reg1D_t),
        .reg2D_t(reg2D_t),
        .reg3D_t(reg3D_t),
        .reg4D_t(reg4D_t),
        .reg5D_t(reg5D_t),
        .reg6D_t(reg6D_t)
    );

    // ALU
    alu_unit alu_inst (
        .alu_op(ALUOp),
        .operand1(reg1_data),
        .operand2(operand2),
        .zero_result(zero_result),
        .alu_result(alu_result)
    );

    // RAM
    ram32x32 ram_inst (
        .clk(clk_t),
	.reset(reset_t),
        .write_en(Memwrite),
        .read_en(MemRead),
        .addr(alu_result),
        .data_write(reg2_data),
        .data_read(data_read),
        .mem0D_t(mem0D_t),
        .mem1D_t(mem1D_t),
        .mem2D_t(mem2D_t),
        .mem3D_t(mem3D_t),
        .mem4D_t(mem4D_t),
        .mem5D_t(mem5D_t),
        .mem6D_t(mem6D_t)
    );

    // output assignments
    assign address_t   = pc_out;
    assign instrt_t    = instruction;
    assign opcode_t    = opcode;
    assign operand1_t  = reg1_data;
    assign operand2_t  = operand2;
    assign immediate_t = imm_value;
    assign ALUresult_t = alu_result;
    assign memWriteD_t = reg2_data;
    assign memReadD_t  = data_read;
    assign regWriteD_t = regw_data;
    assign output_t    = zero_result;

endmodule