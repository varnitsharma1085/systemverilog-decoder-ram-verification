`ifndef RAM_RD_DRIVER_SV
`define RAM_RD_DRIVER_SV
class ram_read_driver;
  virtual ram_if.READ_DRV vif;
  mailbox #(transaction) rd_mbox;
  int unsigned txn_count;

  function new(virtual ram_if.READ_DRV vif, mailbox #(transaction) rd_mbox);
    this.vif = vif; this.rd_mbox = rd_mbox;
  endfunction

  task drive(transaction txn);
    @(vif.rd_cb);
    vif.rd_cb.re <= 1'b1; vif.rd_cb.addr <= txn.addr;
    @(vif.rd_cb);
    vif.rd_cb.re <= 1'b0; vif.rd_cb.addr <= 7'h00;
  endtask

  task run();
    transaction txn;
    forever begin
      rd_mbox.get(txn); drive(txn); txn_count++;
    end
  endtask
endclass
`endif
