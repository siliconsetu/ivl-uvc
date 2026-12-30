// Example design: 2-flop synchronizer and a stability counter. The output
// takes a new value after STABLE consecutive synchronized samples.
module debouncer #(parameter int STABLE = 8) (
  input  logic clk,
  input  logic rst_n,
  input  logic btn_in,
  output logic btn_out
);
  logic s0, s1;
  localparam int W = $clog2(STABLE);
  logic [W-1:0] cnt;

  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin s0 <= 1'b0; s1 <= 1'b0; end
    else        begin s0 <= btn_in; s1 <= s0; end

  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin cnt <= '0; btn_out <= 1'b0; end
    else if (s1 != btn_out) begin
      if (cnt == W'(STABLE - 1)) begin btn_out <= s1; cnt <= '0; end
      else cnt <= cnt + 1'b1;
    end else cnt <= '0;
endmodule
