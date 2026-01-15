// - increments instruction address at each rising_edge
// -- passes incremented addr_value to ROM address line
module PC (
    input  clk,
    input  reset,
    input  [31:0] pc_in,   // next instruction
    output [31:0] pc_out   // current PC value
);

    reg [31:0] pc_reg;

    // synchronous process with asynchronous reset to clk
    always @(posedge clk or posedge reset) begin
        if (reset)
            pc_reg <= 32'b0;
        else
            pc_reg <= pc_in;
    end

    // drive output
    assign pc_out = pc_reg;

endmodule