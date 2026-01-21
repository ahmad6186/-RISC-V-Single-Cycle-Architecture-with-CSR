module ex_mem_reg (
    input logic clk,

    input logic [31:0] alu_res_in,
    input logic [31:0] rdata2_in,
    input logic [4:0]  rd_in,

    input logic rf_en_in,
    input logic is_load_in,
    input logic mem_write_in,
    input logic [2:0] load_type_in,
    input logic [2:0] store_type_in,
    input logic load_unsigned_in,
    input logic csr_wr_req_in,
    input logic csr_rd_req_in,
    input logic is_mret_in,

    output logic [31:0] alu_res_out,
    output logic [31:0] rdata2_out,
    output logic [4:0]  rd_out,

    output logic rf_en_out,
    output logic is_load_out,
    output logic mem_write_out,
    output logic [2:0] load_type_out,
    output logic [2:0] store_type_out,
    output logic load_unsigned_out,
    output logic csr_wr_req_out,
    output logic csr_rd_req_out,
    output logic is_mret_out
);
    always_ff @(posedge clk) begin
        alu_res_out <= alu_res_in;
        rdata2_out <= rdata2_in;
        rd_out <= rd_in;

        rf_en_out <= rf_en_in;
        is_load_out <= is_load_in;
        mem_write_out <= mem_write_in;
        load_type_out <= load_type_in;
        store_type_out <= store_type_in;
        load_unsigned_out <= load_unsigned_in;
        csr_wr_req_out <= csr_wr_req_in;
        csr_rd_req_out <= csr_rd_req_in;
        is_mret_out <= is_mret_in;
    end
endmodule
