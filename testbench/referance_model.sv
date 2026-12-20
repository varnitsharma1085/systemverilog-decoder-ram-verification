`ifndef RAM_REF_MODEL_SV
`define RAM_REF_MODEL_SV
class ram_ref_model;
  logic [7:0] mem [0:127];
  mailbox #(transaction) rm_wr_mbx;
  mailbox #(transaction) rm_rd_mbx;
  mailbox #(transaction) sb_exp_mbx;
  int unsigned wr_processed, rd_processed;

  function new(mailbox #(transaction) rm_wr_mbx, mailbox #(transaction) rm_rd_mbx,
               mailbox #(transaction) sb_exp_mbx);
    this.rm_wr_mbx = rm_wr_mbx; this.rm_rd_mbx = rm_rd_mbx; this.sb_exp_mbx = sb_exp_mbx;
    for (int i = 0; i < 128; i++) mem[i] = 8'h00;
  endfunction

  task run_writes();
    transaction txn;
    $display("[RM] write thread started");
    forever begin
      rm_wr_mbx.get(txn);
      mem[txn.addr] = txn.wdata; wr_processed++;
      $display("[RM] wr addr=0x%02h data=0x%02h block=%0d", txn.addr, txn.wdata, txn.addr[6:5]);
    end
  endtask

  task run_reads();
    transaction req, exp;
    $display("[RM] read thread started");
    forever begin
      rm_rd_mbx.get(req);
      exp = new(); exp.op = transaction::READ; exp.addr = req.addr;
      exp.rdata = mem[req.addr]; exp.valid = 1'b1;
      rd_processed++; sb_exp_mbx.put(exp);
    end
  endtask
endclass
`endif
