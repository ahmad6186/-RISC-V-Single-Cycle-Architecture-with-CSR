module tb_processor;

    logic clk, rst;
    logic [31:0] csr_mem [5:0];

    processor dut (
        .clk(clk),
        .rst(rst)
    );

    // =========================================================
    // Clock generation
    // =========================================================
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // =========================================================
    // Test sequence
    // =========================================================
    initial begin
        // -----------------------------------------
        // Load memories BEFORE reset
        // -----------------------------------------
        $readmemb("instruction_memory", dut.imem_inst.mem);
        $readmemb("register_file",      dut.rf.reg_mem);
        $readmemb("datamemory",      dut.dmem.mem);
        $readmemb("csr_mem",            csr_mem);

        // -----------------------------------------
        // Apply reset
        // -----------------------------------------
        rst = 1'b1;
        repeat (2) @(posedge clk);
        rst = 1'b0;

        // -----------------------------------------
        // Initialize CSR registers after reset
        // -----------------------------------------
        dut.csr.csr_mstatus = csr_mem[0];
        dut.csr.csr_mie     = csr_mem[1];
        dut.csr.csr_mip     = csr_mem[2];
        dut.csr.csr_mtvec   = csr_mem[3];
        dut.csr.csr_mepc    = csr_mem[4];
        dut.csr.csr_mcause  = csr_mem[5];

        // -----------------------------------------
        // Run simulation
        // -----------------------------------------
        repeat (60) @(posedge clk);

        // -----------------------------------------
        // Final CSR dump
        // -----------------------------------------
        // $display("\n==== CSR FINAL VALUES ====");
        // $display("mstatus = %h", dut.csr.csr_mstatus);
        // $display("mie     = %h", dut.csr.csr_mie);
        // $display("mip     = %h", dut.csr.csr_mip);
        // $display("mtvec   = %h", dut.csr.csr_mtvec);
        // $display("mepc    = %h", dut.csr.csr_mepc);
        // $display("mcause  = %h", dut.csr.csr_mcause);
        // $display("==========================\n");

        $finish;
    end

    // =========================================================
    // Optional pipeline debug (VERY USEFUL)
    // =========================================================
    // always @(posedge clk) begin
    //     if (!rst) begin
    //         $display(
    //             "T=%0t | PC_IF=%h | PC_ID=%h | PC_EX=%h | RD_WB=%0d | WB_DATA=%h",
    //             $time,
    //             dut.pc_if,
    //             dut.pc_id,
    //             dut.pc_ex,
    //             dut.rd_wb,
    //             dut.wb_data
    //         );
    //     end
    // end

    // =========================================================
    // Waveform dump
    // =========================================================
    initial begin
        $dumpfile("processor.vcd");
        $dumpvars(0, tb_processor);
    end

endmodule
