// One button pin. The clock and reset come from the testbench.
interface btn_if (input logic clk, input logic rst_n);
  logic pin = 0;
  int   cyc = 0;                  // cycle number, stable around each rising edge
  always @(negedge clk) cyc <= cyc + 1;
endinterface
