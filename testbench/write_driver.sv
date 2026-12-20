`ifndef RAM_WR_DRIVER_SV
`define RAM_WR_DRIVER_SV
class ram_wr_driver;
  virtual ram_if.WRITE_DRV vif;
  mailbox #(transaction) wr_mbox;
  mailbox #(bit) wr_done_mbox;
  int unsigned txn_count;

  function new(virtual ram_if.WRITE_DRV vif, mailbox #(transaction) wr_mbox,
               mailbox #(bit) wr_done_mbox);
    this.vif = vif; this.wr_mbox = wr_mbox; this.wr_done_mbox = wr_done_mbox;
  endfunction

  task reset(int unsigned cycles = 4);
    $display("[WR_DRV] applying reset");
    vif.wr_cb.rst_n <= 1'b0; vif.wr_cb.we <= 1'b0;
    vif.wr_cb.addr <= 7'h00; vif.wr_cb.wdata <= 8'h00;
    repeat (cycles) @(vif.wr_cb);
    vif.wr_cb.rst_n <= 1'b1;
    @(vif.wr_cb);
    $display("[WR_DRV] reset de-asserted");
  endtask

  task drive(transaction txn);
    @(vif.wr_cb);
    vif.wr_cb.we <= 1'b1; vif.wr_cb.addr <= txn.addr; vif.wr_cb.wdata <= txn.wdata;
    @(vif.wr_cb);
    vif.wr_cb.we <= 1'b0; vif.wr_cb.addr <= 7'h00; vif.wr_cb.wdata <= 8'h00;
  endtask

  task run();
    transaction txn;
    forever begin
      wr_mbox.get(txn); drive(txn); txn_count++; wr_done_mbox.put(1'b1);
    end
  endtask
endclass
`endif
