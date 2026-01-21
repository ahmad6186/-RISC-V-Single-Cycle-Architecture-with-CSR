module processor (
    input logic clk,
    input logic rst
);

    // =====================================================
    // GLOBAL SIGNALS (declare once, all stages)
    // =====================================================

    // IF stage
    logic [31:0] pc_if, pc_if_next, inst_if;

    // IF/ID pipeline
    logic [31:0] pc_id, inst_id;

    // ID stage
    logic [6:0] opcode, funct7;
    logic [2:0] funct3;
    logic [4:0] rs1, rs2, rd;
    logic [31:0] rdata1, rdata2, imm;

    logic [3:0] aluop;
    logic rf_en, sel_b;
    logic is_load, mem_write;
    logic is_jal, is_jalr;
    logic csr_wr_req, csr_rd_req, is_mret;

    // ID/EX pipeline
    logic [31:0] pc_ex, a_ex, b_ex, imm_ex;
    logic [4:0] rd_ex;
    logic [3:0] aluop_ex;
    logic rf_en_ex, sel_b_ex, is_load_ex;
    logic csr_wr_ex, csr_rd_ex, is_mret_ex;

    // EX stage
    logic [31:0] alu_b, alu_res;

    // EX/MEM pipeline
    logic [31:0] alu_mem, rs2_mem;
    logic [4:0] rd_mem;
    logic rf_en_mem, is_load_mem;
    logic csr_wr_mem, csr_rd_mem, is_mret_mem;

    // MEM stage
    logic [31:0] mem_data;
    logic [31:0] csr_rdata;
    logic [31:0] mepc_out;

    // MEM/WB pipeline
    logic [31:0] wb_data;
    logic [4:0] rd_wb;
    logic rf_wb;

    // =====================================================
    // IF STAGE
    // =====================================================
    pc pc0 (.clk(clk), .rst(rst), .pc_in(pc_if_next), .pc_out(pc_if));
    inst_mem imem_inst (.addr(pc_if), .data(inst_if));

    // Simple PC increment (no hazard handling)
    assign pc_if_next = pc_if + 32'd4;

    // =====================================================
    // IF/ID PIPELINE REGISTER
    // =====================================================
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            pc_id   <= 32'b0;
            inst_id <= 32'b0;
        end else begin
            pc_id   <= pc_if;
            inst_id <= inst_if;
        end
    end

    // =====================================================
    // ID STAGE
    // =====================================================
    inst_dec idec (
        .inst(inst_id), 
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd)
    );

    imm_gen immg (.inst(inst_id), .imm_out(imm));

    controller ctrl (
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),
        .aluop(aluop),
        .rf_en(rf_en),
        .sel_b(sel_b),
        .is_load(is_load),
        .mem_write(mem_write),
        .load_type(), .load_unsigned(), .store_type(),
        .is_branch(), .is_jal(is_jal),
        .is_jalr(is_jalr),
        .csr_wr_req(csr_wr_req),
        .csr_rd_req(csr_rd_req),
        .is_mret(is_mret)
    );

    reg_file rf (
        .clk(clk),
        .rf_en(rf_wb),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd_wb),
        .wdata(wb_data),
        .rdata1(rdata1),
        .rdata2(rdata2)
    );

    // =====================================================
    // ID/EX PIPELINE REGISTER
    // =====================================================
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            pc_ex        <= 0;
            a_ex         <= 0;
            b_ex         <= 0;
            imm_ex       <= 0;
            rd_ex        <= 0;
            aluop_ex     <= 0;
            rf_en_ex     <= 0;
            sel_b_ex     <= 0;
            is_load_ex   <= 0;
            csr_wr_ex    <= 0;
            csr_rd_ex    <= 0;
            is_mret_ex   <= 0;
        end else begin
            pc_ex        <= pc_id;
            a_ex         <= rdata1;
            b_ex         <= rdata2;
            imm_ex       <= imm;
            rd_ex        <= rd;
            aluop_ex     <= aluop;
            rf_en_ex     <= rf_en;
            sel_b_ex     <= sel_b;
            is_load_ex   <= is_load;
            csr_wr_ex    <= csr_wr_req;
            csr_rd_ex    <= csr_rd_req;
            is_mret_ex   <= is_mret;
        end
    end

    // =====================================================
    // EX STAGE
    // =====================================================
    assign alu_b = sel_b_ex ? imm_ex : b_ex;

    alu alu0 (
        .opr_a(a_ex),
        .opr_b(alu_b),
        .aluop(aluop_ex),
        .alu_res(alu_res),
        .zero()
    );

    // =====================================================
    // EX/MEM PIPELINE REGISTER
    // =====================================================
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            alu_mem     <= 0;
            rs2_mem     <= 0;
            rd_mem      <= 0;
            rf_en_mem   <= 0;
            is_load_mem <= 0;
            csr_wr_mem  <= 0;
            csr_rd_mem  <= 0;
            is_mret_mem <= 0;
        end else begin
            alu_mem     <= alu_res;
            rs2_mem     <= b_ex;
            rd_mem      <= rd_ex;
            rf_en_mem   <= rf_en_ex;
            is_load_mem <= is_load_ex;
            csr_wr_mem  <= csr_wr_ex;
            csr_rd_mem  <= csr_rd_ex;
            is_mret_mem <= is_mret_ex;
        end
    end

    // =====================================================
    // MEM STAGE
    // =====================================================
    data_mem dmem (
        .clk(clk),
        .addr(alu_mem),
        .wdata(rs2_mem),
        .load_type(3'b010),
        .load_unsigned(1'b0),
        .mem_write(mem_write),
        .store_type(3'b010),
        .rdata(mem_data)
    );

    csr_regfile csr (
        .clk(clk),
        .rst_n(~rst),
        .csr_wr_req(csr_wr_mem),
        .csr_rd_req(csr_rd_mem),
        .is_mret(is_mret_mem),
        .csr_addr(inst_id[31:20]),
        .csr_wdata(a_ex),
        .pc_in(pc_ex),
        .interrupt(1'b0),
        .intr_cause(32'd0),
        .csr_rdata(csr_rdata),
        .mepc_out(mepc_out),
        .epc_taken()
    );

    // =====================================================
    // MEM/WB PIPELINE REGISTER
    // =====================================================
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            wb_data <= 0;
            rd_wb   <= 0;
            rf_wb   <= 0;
        end else begin
            wb_data <= csr_rd_mem ? csr_rdata :
                       is_load_mem ? mem_data : alu_mem;
            rd_wb <= rd_mem;
            rf_wb <= rf_en_mem;
        end
    end

endmodule
