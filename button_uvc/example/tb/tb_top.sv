`timescale 1ns/1ns
`include "uvm_macros.svh"
// Signals the test needs that are not part of the button UVC.
interface dut_if (input logic clk);
  logic rst_req = 0;
  logic out0, out1;
endinterface

module tb_top;
  import uvm_pkg::*;
  import ex_pkg::*;
`ifndef STABLE
  `define STABLE 8
`endif
  logic clk = 0;
  always #5 clk = ~clk;
  logic por_n = 0;
  initial begin repeat (5) @(negedge clk); por_n = 1; end

  dut_if d (clk);
  wire rst_n = por_n & ~d.rst_req;
  btn_if b0 (clk, rst_n);
  btn_if b1 (clk, rst_n);              // active-low button
  wire in1 = ~b1.pin;

`ifdef DOORBELL
  // the debouncer from Chipyatra-v1; STABLE must be a power of two
  debouncer #(.CNT_WIDTH($clog2(`STABLE))) u0 (.clk(clk), .rst_n(rst_n), .btn_in(b0.pin), .btn_out(d.out0));
  debouncer #(.CNT_WIDTH($clog2(`STABLE))) u1 (.clk(clk), .rst_n(rst_n), .btn_in(in1), .btn_out(d.out1));
`else
  debouncer #(.STABLE(`STABLE)) u0 (.clk(clk), .rst_n(rst_n), .btn_in(b0.pin), .btn_out(d.out0));
  debouncer #(.STABLE(`STABLE)) u1 (.clk(clk), .rst_n(rst_n), .btn_in(in1), .btn_out(d.out1));
`endif

  // +STIM=<file>: record pins and outputs for the Verilator assertion run
  integer fs = 0;
  string sname;
  initial if ($value$plusargs("STIM=%s", sname)) fs = $fopen(sname, "w");
  always @(negedge clk) begin
    #1;
    if (fs != 0) $fdisplay(fs, "%b %b %b %b %b", rst_n, b0.pin, in1, d.out0, d.out1);
  end

  initial begin
    uvm_config_db#(virtual btn_if)::set(null, "uvm_test_top", "v0", b0);
    uvm_config_db#(virtual btn_if)::set(null, "uvm_test_top", "v1", b1);
    uvm_config_db#(virtual dut_if)::set(null, "uvm_test_top", "dvif", d);
    run_test();
  end
endmodule
