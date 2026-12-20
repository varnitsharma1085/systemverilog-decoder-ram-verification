`ifndef RAM_TEST_SV
`define RAM_TEST_SV
class ram_base_test;
  virtual ram_if.WRITE_DRV wr_vif;
  virtual ram_if.READ_DRV rd_vif;
  virtual ram_if.WR_MON wr_mon_vif;
  virtual ram_if.RD_MON rd_mon_vif;
  ram_env env;
  logic [6:0] empty_addrs [];
  logic [7:0] empty_datas [];

  function new(virtual ram_if.WRITE_DRV wr_vif, virtual ram_if.READ_DRV rd_vif,
               virtual ram_if.WR_MON wr_mon_vif, virtual ram_if.RD_MON rd_mon_vif);
    this.wr_vif = wr_vif; this.rd_vif = rd_vif;
    this.wr_mon_vif = wr_mon_vif; this.rd_mon_vif = rd_mon_vif;
    empty_addrs = new[0]; empty_datas = new[0];
  endfunction

  virtual task body();
    $fatal(1, "[TEST] base body() called - override it in a child test");
  endtask

  task run();
    env = new(wr_vif, rd_vif, wr_mon_vif, rd_mon_vif);
    env.build(); env.start(); env.reset(); body(); env.report();
  endtask

  task write_then_read(input logic [6:0] addrs [], input logic [7:0] datas []);
    env.run(addrs, datas, addrs.size(), addrs, addrs.size(), 0);
  endtask
endclass

class ram_random_test extends ram_base_test;
  function new(virtual ram_if.WRITE_DRV w, virtual ram_if.READ_DRV r,
               virtual ram_if.WR_MON wm, virtual ram_if.RD_MON rm);
    super.new(w,r,wm,rm);
  endfunction
  virtual task body(); env.run(empty_addrs, empty_datas, 64, empty_addrs, 64, 1); endtask
endclass

class ram_full_sweep_test extends ram_base_test;
  function new(virtual ram_if.WRITE_DRV w, virtual ram_if.READ_DRV r,
               virtual ram_if.WR_MON wm, virtual ram_if.RD_MON rm);
    super.new(w,r,wm,rm);
  endfunction
  virtual task body();
    logic [6:0] a []; logic [7:0] d [];
    a = new[128]; d = new[128];
    for (int i=0;i<128;i++) begin a[i]=i[6:0]; d[i]=~i[7:0]; end
    write_then_read(a,d);
  endtask
endclass

class ram_block_boundary_test extends ram_base_test;
  function new(virtual ram_if.WRITE_DRV w, virtual ram_if.READ_DRV r,
               virtual ram_if.WR_MON wm, virtual ram_if.RD_MON rm);
    super.new(w,r,wm,rm);
  endfunction
  virtual task body();
    logic [6:0] a []; logic [7:0] d [];
    a = '{7'h00,7'h1F,7'h20,7'h3F,7'h40,7'h5F,7'h60,7'h7F};
    d = '{8'hA0,8'hA1,8'hB0,8'hB1,8'hC0,8'hC1,8'hD0,8'hD1};
    write_then_read(a,d);
  endtask
endclass

class ram_walking1_data_test extends ram_base_test;
  function new(virtual ram_if.WRITE_DRV w, virtual ram_if.READ_DRV r,
               virtual ram_if.WR_MON wm, virtual ram_if.RD_MON rm);
    super.new(w,r,wm,rm);
  endfunction
  virtual task body();
    logic [6:0] a []; logic [7:0] d [];
    a = new[32]; d = new[32];
    for (int blk=0;blk<4;blk++) for (int b=0;b<8;b++) begin
      a[blk*8+b] = {blk[1:0],5'(b+1)}; d[blk*8+b] = 8'h01 << b;
    end
    write_then_read(a,d);
  endtask
endclass

class ram_pattern_test extends ram_base_test;
  function new(virtual ram_if.WRITE_DRV w, virtual ram_if.READ_DRV r,
               virtual ram_if.WR_MON wm, virtual ram_if.RD_MON rm);
    super.new(w,r,wm,rm);
  endfunction
  virtual task body();
    logic [6:0] a []; logic [7:0] d [];
    logic [7:0] pat [4] = '{8'h00,8'hFF,8'hAA,8'h55};
    a = new[16]; d = new[16];
    for (int blk=0;blk<4;blk++) for (int p=0;p<4;p++) begin
      a[blk*4+p] = {blk[1:0],5'(p*2+3)}; d[blk*4+p] = pat[p];
    end
    write_then_read(a,d);
  endtask
endclass

class ram_read_unwritten_test extends ram_base_test;
  function new(virtual ram_if.WRITE_DRV w, virtual ram_if.READ_DRV r,
               virtual ram_if.WR_MON wm, virtual ram_if.RD_MON rm);
    super.new(w,r,wm,rm);
  endfunction
  virtual task body();
    logic [6:0] a [];
    a = '{7'h00,7'h1F,7'h20,7'h3F,7'h40,7'h5F,7'h60,7'h7F};
    env.run(empty_addrs, empty_datas, 0, a, a.size(), 0);
  endtask
endclass

class ram_all_tests extends ram_base_test;
  function new(virtual ram_if.WRITE_DRV w, virtual ram_if.READ_DRV r,
               virtual ram_if.WR_MON wm, virtual ram_if.RD_MON rm);
    super.new(w,r,wm,rm);
  endfunction
  virtual task body();
    ram_base_test seq [$];
    seq.push_back(ram_read_unwritten_test::new(wr_vif,rd_vif,wr_mon_vif,rd_mon_vif));
    seq.push_back(ram_block_boundary_test::new(wr_vif,rd_vif,wr_mon_vif,rd_mon_vif));
    seq.push_back(ram_walking1_data_test::new(wr_vif,rd_vif,wr_mon_vif,rd_mon_vif));
    seq.push_back(ram_pattern_test::new(wr_vif,rd_vif,wr_mon_vif,rd_mon_vif));
    seq.push_back(ram_random_test::new(wr_vif,rd_vif,wr_mon_vif,rd_mon_vif));
    seq.push_back(ram_full_sweep_test::new(wr_vif,rd_vif,wr_mon_vif,rd_mon_vif));
    foreach (seq[i]) begin
      seq[i].env = env;
      $display("[ALL] ---- scenario %0d/%0d ----",i+1,seq.size());
      seq[i].body();
    end
  endtask
endclass
`endif
