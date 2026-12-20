`include "testbench/interface.sv"
`include "testbench/transaction.sv"
`include "testbench/generator.sv"
`include "testbench/write_driver.sv"
`include "testbench/read_driver.sv"
`include "testbench/write_monitor.sv"
`include "testbench/read_monitor.sv"
`include "testbench/referance_model.sv"
`include "testbench/coverage.sv"
`include "testbench/scoreboard.sv"
`include "testbench/environment.sv"
`include "testbench/test.sv"

module tb_top;
  logic clk;
  initial clk = 1'b0;
  always #5 clk = ~clk;
  ram_if ramif(clk);

  decoder_ram dut (
    .clk(clk), .rst_n(ramif.rst_n), .we(ramif.we), .re(ramif.re),
    .addr(ramif.addr), .wdata(ramif.wdata), .rdata(ramif.rdata), .valid(ramif.valid)
  );

  ram_base_test test;
  string testname;

  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, tb_top);
  end

  initial begin
    if (!$value$plusargs("TESTNAME=%s", testname)) testname = "ram_random_test";
    $display("\n==== [TOP] RUNNING TEST : %s ====\n", testname);
    case (testname)
      "ram_random_test": test = ram_random_test::new(ramif,ramif,ramif,ramif);
      "ram_full_sweep_test": test = ram_full_sweep_test::new(ramif,ramif,ramif,ramif);
      "ram_block_boundary_test": test = ram_block_boundary_test::new(ramif,ramif,ramif,ramif);
      "ram_walking1_data_test": test = ram_walking1_data_test::new(ramif,ramif,ramif,ramif);
      "ram_pattern_test": test = ram_pattern_test::new(ramif,ramif,ramif,ramif);
      "ram_read_unwritten_test": test = ram_read_unwritten_test::new(ramif,ramif,ramif,ramif);
      "ram_all_tests": test = ram_all_tests::new(ramif,ramif,ramif,ramif);
      default: begin $display("[TOP] ERROR : unknown test '%s'",testname); $finish; end
    endcase
    test.run();
    $display("\n==== [TOP] TEST COMPLETED : %s ====\n",testname);
    #20; $finish;
  end

  initial begin
    #5_000_000;
    $display("[TOP] GLOBAL TIMEOUT");
    $finish;
  end
endmodule
