`ifndef RAM_WR_MONITOR_SV
`define RAM_WR_MONITOR_SV
class write_monitor;
  virtual ram_if.WR_MON vif;
  mailbox #(transaction) sb_wr_mbox;
  mailbox #(transaction) rm_wr_mbox;
  int unsigned observed_count;

  function new(virtual ram_if.WR_MON vif, mailbox #(transaction) sb_wr_mbox,
               mailbox #(transaction) rm_wr_mbox);
    this.vif = vif; this.sb_wr_mbox = sb_wr_mbox; this.rm_wr_mbox = rm_wr_mbox;
  endfunction

  task run();
    transaction txn;
    $display("[WR_MON] started");
    forever begin
      @(vif.mon_cb);
      if (vif.mon_cb.we === 1'b1) begin
        txn = new(); txn.op = transaction::WRITE;
        txn.addr = vif.mon_cb.addr; txn.wdata = vif.mon_cb.wdata;
        observed_count++; txn.print("WR_MON");
        sb_wr_mbox.put(txn); rm_wr_mbox.put(txn.copy());
      end
    end
  endtask
endclass
`endif
