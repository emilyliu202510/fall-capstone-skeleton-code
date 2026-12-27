module alu (
    // based on your ISA, you may not have 3 bits for op -- ensure you tune the bit values
    input logic [2:0] op,
    input logic [7:0] src_1,
    input logic [7:0] src_2,

    output logic [7:0] dst_val,
    output logic zero // useful for branching -- you can remove this if you are not implementing branching
);

    always_comb begin
        case (op)
            3'b010:  dst_val = src_1 | src_2;   // or
            3'b011:  dst_val = src_1 & src_2;   // and
            3'b100:  dst_val = src_1 ^ src_2;   // xor
            3'b101:  dst_val = src_1 + src_2;   // add
            3'b110:  dst_val = src_1 - src_2;   // subtract
            default: dst_val = src_1;           // load, store, branch
        endcase
    end

    assign zero = (dst_val == 8'd0);

endmodule
