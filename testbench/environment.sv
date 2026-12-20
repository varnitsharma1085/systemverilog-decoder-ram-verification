`ifndef RAM_ENV_SV
`define RAM_ENV_SV
class ram_env;
  virtual ram_if.WRITE_DRV wr_vif;
  virtual ram_if.READ_DRV rd_vif;
  virtual ram_if.WR_MON wr_mon_vif;
  virtual ram_if.RD_MON rd_mon_vif;

  mailbox #(transaction) wr_mbox, rd_mbox;
  mailbox #(bit) wr_done_mbox;
  mailbox #(transaction) sb_wr_mbox, sb_rd_mbox, rm_wr_mbox, rm_rd_mbox, sb_exp_mbox;

  ram_generator gen;
  ram_wr_driver wr_drv;
  ram_read_driver rd_drv;
  write_monitor wr_mon;
  read_monitor rd_mon;
  ram_ref_model rm;
  ram_scoreboard sb;
  ram_coverage cov;

  function new(virtual ram_if.WRITE_DRV wr_vif, virtual ram_if.READ_DRV rd_vif,
               virtual ram_if.WR_MON wr_mon_vif, virtual ram_if.RD_MON rd_mon_vif);
    this.wr_vif = wr_vif; this.rd_vif = rd_vif;
    this.wr_mon_vif = wr_mon_vif; this.rd_mon_vif = rd_mon_vif;
  endfunction

  function void build();
    wr_mbox = new(); rd_mbox = new(); wr_done_mbox = new();
    sb_wr_mbox = new(); sb_rd_mbox = new(); rm_wr_mbox = new();
    rm_rd_mbox = new(); sb_exp_mbox = new();
    gen = new(wr_mbox, rd_mbox, wr_done_mbox);
    wr_drv = new(wr_vif, wr_mbox, wr_done_mbox);
    rd_drv = new(rd_vif, rd_mbox);
    wr_mon = new(wr_mon_vif, sb_wr_mbox, rm_wr_mbox);
    rd_mon = new(rd_mon_vif, sb_rd_mbox, rm_rd_mbox);
    rm = new(rm_wr_mbox, rm_rd_mbox, sb_exp_mbox);
    cov = new();
    sb = new(sb_rd_mbox, sb_exp_mbox, sb_wr_mbox);
    sb.cov = cov;
  endfunction

  task start();
    fork
      wr_drv.run(); rd_drv.run(); wr_mon.run(); rd_mon.run();
      rm.run_writes(); rm.run_reads(); sb.run_check(); sb.run_wr_collect();
    join_none
  endtask

  task reset();
    wr_drv.reset();
  endtask

  task run(input logic [6:0] wr_addrs [], input logic [7:0] wr_datas [],
           input int n_writes, input logic [6:0] rd_addrs [], input int n_reads,
           input bit randomize_txns = 0);
    int base = sb.pass_count + sb.fail_count;
    int timeout = n_reads * 6 + n_writes * 6 + 100;
    gen.run(wr_addrs, wr_datas, n_writes, rd_addrs, n_reads, randomize_txns);
    fork
      begin
        fork
          wait (sb.pass_count + sb.fail_count >= base + n_reads);
          begin
            repeat (timeout) @(wr_vif.wr_cb);
            $error("[ENV] TIMEOUT waiting for %0d read results", n_reads);
          end
        join_any
        disable fork;
      end
    join
    repeat (3) @(wr_vif.wr_cb);
  endtask

  function void report();
    sb.report(); cov.report();
    if (rd_mon.protocol_errors != 0)
      $display("[ENV] read-protocol errors = %0d", rd_mon.protocol_errors);
  endfunction
endclass
`endif
