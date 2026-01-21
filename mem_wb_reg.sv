module mem_wb_reg (
    input logic clk,

    input logic [31:0] alu_res_in,
    input logic [31:0] load_data_in,
    input logic [4:0]  rd_in,

    input logic rf_en_in,
    input logic is_load_in,
    input logic csr_wr_req_in,
    input logic csr_rd_req_in,

    output logic [31:0] alu_res_out,
    output logic [31:0] load_data_out,
    output logic [4:0]  rd_out,

    output logic rf_en_out,
    output logic is_load_out,
    output logic csr_wr_req_out,
    output logic csr_rd_req_out
);
    always_ff @(posedge clk) begin
        alu_res_out <= alu_res_in;
        load_data_out <= load_data_in;
        rd_out <= rd_in;

        rf_en_out <= rf_en_in;
        is_load_out <= is_load_in;
        csr_wr_req_out <= csr_wr_req_in;
        csr_rd_req_out <= csr_rd_req_in;
    end
endmodule
