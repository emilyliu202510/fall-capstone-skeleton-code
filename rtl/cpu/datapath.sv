module datapath (
    input logic clk,
    input logic rst_n,

    input logic imem_write_enable,
    input logic [2:0] imem_write_addr,
    input logic [7:0] imem_write_data // these needs to be imported from spi
);

    // todo: instantiate all modules you've written to complete the datapath
    // todo: add some datapath muxing for immediate support, etc.

    logic [2:0] pc;
    logic [7:0] instruction;
    logic reg_write, mem_write, mem_to_reg, branch, alu_src; //for ctrlunit
    logic [2:0] alu_op; logic [7:0] src_1, src_2, dst_val; logic zero; logic [1:0] rd, rs, dst_reg;// for alu module
    logic [7:0] wr_data; //for rf module
    logic [2:0] memoryaddress; logic [7:0] ld_data;//for dmem module
    logic [2:0] branch_pc; logic signed [2:0] offset;//for pc, offset signed from -4 to 3
        
    assign rd = instruction [4:3]; //for alu, rd = rd + rs
    assign rs = instruction [1:0]; //for alu
    assign dst_reg = rd; //for alu

    assign memoryaddress = instruction[2:0]; //for dmem
    
    assign wr_data = mem_to_reg ? ld_data : dst_val; //choose between load to memory or write alu calculation to memory

    logic signed [3:0] branch_sum;
    assign offset = $signed(instruction[2:0]);
    assign branch_sum = $signed({1'b0, pc}) +
                    $signed({offset[2], offset});
    assign branch_pc = branch_sum[2:0]; //for pc, offset signed from -4 to 3
    
    ctrl_unit ctrl (
    .insn(instruction),
    .reg_write(reg_write),
    .mem_write(mem_write),
    .mem_to_reg(mem_to_reg),
    .branch(branch),
    .alu_op(alu_op),
    .alu_src(alu_src)
    );
    pc #(.IMEM_SIZE(8)) programcounter (
        .clk(clk), 
        .rst_n(rst_n), 
        .branch_taken(zero && branch), //branch when rs == 0
        .branch_pc(branch_pc), 
        .pc_out(pc)
    );
    alu arithmetic(
        .op(alu_op), 
        .src_1(src_1), 
        .src_2(src_2), 
        .dst_val(dst_val), 
        .zero(zero)
    );
    rf #(.RF_SIZE(4))registerfile (
        .clk(clk),
        .rst_n(rst_n),
        .rs1(rd),
        .rs1_val(src_1),
        .rs2(rs),
        .rs2_val(src_2),
        .dst_reg(dst_reg),
        .wr_data(wr_data),
        .wr_enable(reg_write)
    );
    dmem #(.DMEM_SIZE(8)) datamemory (
        .clk(clk),
        .rst_n(rst_n),
        .st_data(src_1), // get this from reading rs value
        .st_address(memoryaddress),
        .mem_write(mem_write),
        .ld_addr(memoryaddress),
        .ld_data(ld_data) //the output, needs to store it in rs
    );
    imem #(.IMEM_SIZE(8)) instrumemory (
        .write_enable(imem_write_enable) //get it from spi slave
        .write_addr(imem_write_addr),
        .write_data(imem_write_data),
        .pc(pc),
        .instruction(instruction)
    );
    

endmodule
