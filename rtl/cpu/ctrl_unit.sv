// generate control signals based on instruction
module ctrl_unit (
    input logic [7:0] insn,
    output logic reg_write,         // write back to rf (0 for branch, store, etc.)
    output logic mem_write,         // write to mem (can remove if you don't have ld/st support)
    output logic mem_to_reg,        // perform load (write to rf from memory)
    output logic branch,            // perform branch (can remove if you don't have branch support)
    output logic [2:0] alu_op,      // ALU operation (e.g. 000 -> add, 001 -> sub, etc.)
    output logic alu_src            // immediate or second source register as ALU input
);

    always_comb begin
        reg_write  = 1'b0;
        mem_write  = 1'b0;
        mem_to_reg = 1'b0;
        branch     = 1'b0;
        alu_src    = 1'b0;          // no immediates in our ISA
        alu_op     = insn[7:5];     // ALU op is the opcode

        case (insn[7:5])
            3'b000: begin           // load
                reg_write  = 1'b1;
                mem_to_reg = 1'b1;
            end
            3'b001:  mem_write = 1'b1;   // store
            3'b111:  branch    = 1'b1;   // branch
            default: reg_write = 1'b1;   // ALU ops
        endcase
    end

endmodule
