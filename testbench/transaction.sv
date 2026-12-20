`ifndef RAM_TRANSACTION_SV
`define RAM_TRANSACTION_SV
class transaction;
  typedef enum {WRITE, READ} op_t;
  rand op_t        op;
  rand logic [6:0] addr;
  rand logic [7:0] wdata;
       logic [7:0] rdata;
       logic       valid;

  function new();
    op = WRITE; addr = 7'h00; wdata = 8'h00; rdata = 8'h00; valid = 1'b0;
  endfunction

  function transaction copy();
    transaction t = new();
    t.op = op; t.addr = addr; t.wdata = wdata; t.rdata = rdata; t.valid = valid;
    return t;
  endfunction

  function void print(string tag = "");
    $display("%0t : [%s] op=%s addr=0x%02h wdata=0x%02h rdata=0x%02h valid=%b",
             $time, tag, op.name(), addr, wdata, rdata, valid);
  endfunction
endclass
`endif
