`ifndef RAM_IF_SV
`define RAM_IF_SV

interface ram_if (input logic clk);
  logic       rst_n;
  logic       we;
  logic       re;
  logic [6:0] addr;
  logic [7:0] wdata;
  logic [7:0] rdata;
  logic       valid;

  initial begin
    rst_n = 1'b0;
    we    = 1'b0;
    re    = 1'b0;
    addr  = 7'h00;
    wdata = 8'h00;
  end

  clocking wr_cb @(posedge clk);
    default input #1 output #1;
    output rst_n, we, addr, wdata;
    input rdata, valid;
  endclocking

  clocking rd_cb @(posedge clk);
    default input #1 output #1;
    output re, addr;
    input rdata, valid;
  endclocking

  clocking mon_cb @(posedge clk);
    default input #1;
    input rst_n, we, re, addr, wdata, rdata, valid;
  endclocking

  modport WRITE_DRV (clocking wr_cb, input clk);
  modport READ_DRV  (clocking rd_cb, input clk);
  modport WR_MON    (clocking mon_cb, input clk);
  modport RD_MON    (clocking mon_cb, input clk);
endinterface

`endif
