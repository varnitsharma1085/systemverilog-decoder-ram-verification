`ifndef RAM_GENERATOR_SV
`define RAM_GENERATOR_SV
class ram_generator;
  mailbox #(transaction) wr_mbox;
  mailbox #(transaction) rd_mbox;
  mailbox #(bit) wr_done_mbox;

  function new(mailbox #(transaction) wr_mbox, mailbox #(transaction) rd_mbox,
               mailbox #(bit) wr_done_mbox);
    this.wr_mbox = wr_mbox; this.rd_mbox = rd_mbox; this.wr_done_mbox = wr_done_mbox;
  endfunction

  task send_write(input logic [6:0] addr, input logic [7:0] data);
    transaction txn = new();
    txn.op = transaction::WRITE; txn.addr = addr; txn.wdata = data;
    txn.print("GEN-WR"); wr_mbox.put(txn);
  endtask

  task send_read(input logic [6:0] addr);
    transaction txn = new();
    txn.op = transaction::READ; txn.addr = addr;
    txn.print("GEN-RD"); rd_mbox.put(txn);
  endtask

  task wait_writes_done(input int n);
    bit tok;
    repeat (n) wr_done_mbox.get(tok);
  endtask

  task run(input logic [6:0] wr_addrs [], input logic [7:0] wr_datas [],
           input int n_writes, input logic [6:0] rd_addrs [], input int n_reads,
           input bit randomize_txns = 0);
    logic [6:0] written [$];
    transaction txn;
    $display("[GEN] Sending %0d writes", n_writes);
    for (int i = 0; i < n_writes; i++) begin
      if (randomize_txns) begin
        txn = new();
        if (!txn.randomize() with { op == transaction::WRITE; })
          $fatal(1, "[GEN] randomize() failed for WRITE %0d", i);
        written.push_back(txn.addr);
        send_write(txn.addr, txn.wdata);
      end else send_write(wr_addrs[i], wr_datas[i]);
    end
    wait_writes_done(n_writes);
    $display("[GEN] All writes done");
    $display("[GEN] Sending %0d reads", n_reads);
    for (int i = 0; i < n_reads; i++) begin
      if (randomize_txns) begin
        if (written.size() > 0 && (i % 2 == 0))
          send_read(written[$urandom_range(written.size()-1, 0)]);
        else begin
          txn = new();
          if (!txn.randomize() with { op == transaction::READ; })
            $fatal(1, "[GEN] randomize() failed for READ %0d", i);
          send_read(txn.addr);
        end
      end else send_read(rd_addrs[i]);
    end
    $display("[GEN] Done");
  endtask
endclass
`endif
