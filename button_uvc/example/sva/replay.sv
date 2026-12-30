`timescale 1ns/1ns
// Replays the pins recorded by the Icarus run (+STIM) into the same design
// under Verilator, checks the outputs match and runs the assertions.
`ifndef STABLE
  `define STABLE 8
`endif
module replay;
  logic clk = 0;
  always #5 clk = ~clk;
  logic rst_n = 0, p0 = 0, in1 = 0, e0, e1;
  logic out0, out1;
  int fd, n, bad, lines;
  string fname;

`ifdef DOORBELL
  debouncer #(.CNT_WIDTH($clog2(`STABLE))) u0 (.clk(clk), .rst_n(rst_n), .btn_in(p0), .btn_out(out0));
  debouncer #(.CNT_WIDTH($clog2(`STABLE))) u1 (.clk(clk), .rst_n(rst_n), .btn_in(in1), .btn_out(out1));
`else
  debouncer #(.STABLE(`STABLE)) u0 (.clk(clk), .rst_n(rst_n), .btn_in(p0), .btn_out(out0));
  debouncer #(.STABLE(`STABLE)) u1 (.clk(clk), .rst_n(rst_n), .btn_in(in1), .btn_out(out1));
`endif

`ifdef BTN_SVA
  btn_sva #(.STABLE(`STABLE), .ACTIVE(1'b1)) chk0 (.clk(clk), .rst_n(rst_n), .pin(p0), .level(out0));
  wire pin1 = ~in1;                    // the active-low button pin
  btn_sva #(.STABLE(`STABLE), .ACTIVE(1'b0)) chk1 (.clk(clk), .rst_n(rst_n), .pin(pin1), .level(out1));
`endif

  initial begin
    if (!$value$plusargs("STIM=%s", fname)) $fatal(1, "give +STIM=<file>");
    fd = $fopen(fname, "r");
    if (fd == 0) $fatal(1, "cannot open stimulus file");
    forever begin
      @(negedge clk);
      n = $fscanf(fd, "%b %b %b %b %b\n", rst_n, p0, in1, e0, e1);
      if (n != 5) break;
      #1;
      lines++;
      if (out0 !== e0 || out1 !== e1) bad++;
    end
    $display("REPLAY: %0d cycles, %0d output mismatches", lines, bad);
    $finish;
  end
endmodule
