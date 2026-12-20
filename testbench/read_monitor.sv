`ifndef RAM_RD_MONITOR_SV
`define RAM_RD_MONITOR_SV
// The DUT read response is expected one cycle after the request.
class read_monitor;
  virtual ram_if.RD_MON vif;
  mailbox #(transaction) sb_rd_mbox;
  mailbox #(transaction) rm_rd_mbox;
  int unsigned observed_count;
  int unsigned protocol_errors;

  function new(virtual ram_if.RD_MON vif, mailbox #(transaction) sb_rd_mbox,
               mailbox #(transaction) rm_rd_mbox);
    this.vif = vif; this.sb_rd_mbox = sb_rd_mbox; this.rm_rd_mbox = rm_rd_mbox;
  endfunction

  task run();
    transaction txn;
    bit pend = 1'b0;
    logic [6:0] pend_addr = 7'h00;
    $display("[RD_MON] started");
    forever begin
      @(vif.mon_cb);
      if (vif.mon_cb.valid === 1'b1) begin
        if (!pend) begin
          protocol_errors++;
          $error("[RD_MON] valid=1 without a read request in the previous cycle");
        end else begin
          txn = new(); txn.op = transaction::READ; txn.addr = pend_addr;
          txn.rdata = vif.mon_cb.rdata; txn.valid = 1'b1;
          observed_count++; txn.print("RD_MON");
          sb_rd_mbox.put(txn); rm_rd_mbox.put(txn.copy());
        end
      end else if (pend) begin
        protocol_errors++;
        $error("[RD_MON] read request seen but valid did not assert");
      end
      pend = (vif.mon_cb.re === 1'b1);
      pend_addr = vif.mon_cb.addr;
    end
  endtask
endclass
`endif
