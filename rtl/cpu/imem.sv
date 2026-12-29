// eventually, you'll need to append to this some way of writing instruction memory via spi slave; 
// for now, you can use initial begin to load instructions in at the start of execution.
module imem #(
    parameter IMEM_SIZE = 8
)(
    input logic clk,
    
    input logic write_enable,
    input logic [$clog2(IMEM_SIZE)-1:0] write_addr,
    input logic [7:0] write_data,
    
    input logic [$clog2(IMEM_SIZE)-1:0] pc, // 3-bit value for PC
    output logic [7:0] instruction // instructions are 8 bits
);

    // 8-deep array of 8-bit instructions
    logic [7:0] imem_reg [0:IMEM_SIZE-1];

    always_ff @(posedge clk) begin
        if (write_enable) begin
            imem_reg[write_addr] <= write_data;
        end
    end

    assign instruction = imem_reg[pc]; // asynchronous so that when PC changes, instruction is available without waiting for another clock edge

endmodule
