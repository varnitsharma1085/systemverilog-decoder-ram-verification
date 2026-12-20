`ifndef RAM_COVERAGE_SV
`define RAM_COVERAGE_SV
class ram_coverage;
  logic [6:0] c_addr;
  logic [7:0] c_data;
  bit c_written;
  bit written [128];

  covergroup cg_wr;
    option.per_instance = 1;
    option.name = "cg_wr";
    cp_blk : coverpoint c_addr[6:5] { bins blk[] = {[0:3]}; }
    cp_off : coverpoint c_addr[4:0] { bins first = {0}; bins mid = {[1:30]}; bins last = {31}; }
    cp_data : coverpoint c_data {
      bins zero = {8'h00}; bins ones = {8'hFF}; bins alt[] = {8'hAA, 8'h55};
      bins walk1[] = {8'h01,8'h02,8'h04,8'h08,8'h10,8'h20,8'h40,8'h80};
      bins low = {[8'h03:8'h7F]}; bins high = {[8'h81:8'hFE]};
    }
    cx_blk_off : cross cp_blk, cp_off;
    cx_blk_data : cross cp_blk, cp_data;
  endgroup

  covergroup cg_rd;
    option.per_instance = 1;
    option.name = "cg_rd";
    cp_blk : coverpoint c_addr[6:5] { bins blk[] = {[0:3]}; }
    cp_off : coverpoint c_addr[4:0] { bins first = {0}; bins mid = {[1:30]}; bins last = {31}; }
    cp_written : coverpoint c_written { bins unwritten = {0}; bins written = {1}; }
    cp_rdata_zero : coverpoint (c_data == 8'h00) { bins zero = {1}; bins nonzero = {0}; }
    cx_blk_off : cross cp_blk, cp_off;
    cx_blk_written : cross cp_blk, cp_written;
    cx_written_val : cross cp_written, cp_rdata_zero;
  endgroup

  function new();
    cg_wr = new(); cg_rd = new();
    foreach (written[i]) written[i] = 1'b0;
  endfunction

  function void sample_wr(transaction t);
    c_addr = t.addr; c_data = t.wdata; cg_wr.sample(); written[t.addr] = 1'b1;
  endfunction

  function void sample_rd(transaction t);
    c_addr = t.addr; c_data = t.rdata; c_written = written[t.addr]; cg_rd.sample();
  endfunction

  function void report();
    $display("============ FUNCTIONAL COVERAGE ============");
    $display("  cg_wr (writes) : %6.2f %%", cg_wr.get_inst_coverage());
    $display("  cg_rd (reads)  : %6.2f %%", cg_rd.get_inst_coverage());
    $display("=============================================");
  endfunction
endclass
`endif
