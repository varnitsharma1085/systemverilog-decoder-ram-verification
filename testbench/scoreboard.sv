`ifndef RAM_SCOREBOARD_SV
`define RAM_SCOREBOARD_SV
class ram_scoreboard;
  mailbox #(transaction) sb_rd_mbox;
  mailbox #(transaction) sb_exp_mbox;
  mailbox #(transaction) sb_wr_mbox;
  ram_coverage cov;
  int pass_count, fail_count, wr_count;

  function new(mailbox #(transaction) sb_rd_mbox, mailbox #(transaction) sb_exp_mbox,
               mailbox #(transaction) sb_wr_mbox);
    this.sb_rd_mbox = sb_rd_mbox; this.sb_exp_mbox = sb_exp_mbox; this.sb_wr_mbox = sb_wr_mbox;
  endfunction

  task run_wr_collect();
    transaction w;
    forever begin
      sb_wr_mbox.get(w); wr_count++;
      if (cov != null) cov.sample_wr(w);
    end
  endtask

  task run_check();
    transaction actual, expected;
    $display("[SB] started");
    forever begin
      sb_rd_mbox.get(actual); sb_exp_mbox.get(expected);
      check(actual, expected);
      if (cov != null) cov.sample_rd(actual);
    end
  endtask

  function void check(transaction actual, transaction expected);
    bit addr_match = (actual.addr === expected.addr);
    bit data_match = (actual.rdata === expected.rdata);
    bit valid_match = (actual.valid === expected.valid);
    if (addr_match && data_match && valid_match) begin
      pass_count++;
      $display("[SB] PASS addr=0x%02h data=0x%02h", actual.addr, actual.rdata);
    end else begin
      fail_count++;
      $error("[SB] FAIL addr act=0x%02h exp=0x%02h | data act=0x%02h exp=0x%02h | valid act=%b exp=%b",
             actual.addr, expected.addr, actual.rdata, expected.rdata, actual.valid, expected.valid);
    end
  endfunction

  function void report();
    $display("--------------------------------------------");
    $display("[SB] writes observed = %0d", wr_count);
    $display("[SB] reads  passed   = %0d", pass_count);
    $display("[SB] reads  failed   = %0d", fail_count);
    if (fail_count == 0 && pass_count > 0) $display("[SB] RESULT : TEST PASSED");
    else $display("[SB] RESULT : TEST FAILED");
    $display("--------------------------------------------");
  endfunction
endclass
`endif
