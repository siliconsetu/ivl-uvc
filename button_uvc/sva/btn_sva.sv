// Reusable assertions for a debounced button (Verilator).
// pin: the raw input. level: the debounced output (1 = pressed).
module btn_sva #(
  parameter int   STABLE  = 8,      // N
  parameter int   LATENCY = 2,      // synchronizer flops before the counter
  parameter logic ACTIVE  = 1'b1    // pressed pin value
) (
  input logic clk,
  input logic rst_n,
  input logic pin,
  input logic level
);
  localparam int H = STABLE + LATENCY;
  logic [H-1:0] h;                  // h[i]: "pin active" sampled i+1 edges ago
  logic prev;
  int since_change, since_reset;
  wire act = (pin === ACTIVE);
  wire changed = (level != prev);

  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin h <= '0; prev <= 1'b0; since_change <= STABLE; since_reset <= 0; end
    else begin
      h <= {h[H-2:0], act};
      prev <= level;
      since_change <= changed ? 1 : since_change + 1;
      since_reset <= since_reset + 1;
    end

  wire all_on  = &h[H-1:LATENCY];
  wire all_off = ~|h[H-1:LATENCY];

  a_reset_low:     assert property (@(posedge clk) !rst_n |-> !level);
  a_rise_after_n:  assert property (@(posedge clk) disable iff (!rst_n) changed && level |-> all_on);
  a_fall_after_n:  assert property (@(posedge clk) disable iff (!rst_n) changed && !level |-> all_off);
  a_press_taken:   assert property (@(posedge clk) disable iff (!rst_n) all_on |-> level);
  a_release_taken: assert property (@(posedge clk) disable iff (!rst_n) all_off |-> !level);
  a_min_spacing:   assert property (@(posedge clk) disable iff (!rst_n) changed |-> since_change >= STABLE);
  a_not_early:     assert property (@(posedge clk) disable iff (!rst_n) changed |-> since_reset >= STABLE + LATENCY);

  c_press:         cover property (@(posedge clk) disable iff (!rst_n) changed && level);
  c_release:       cover property (@(posedge clk) disable iff (!rst_n) changed && !level);
  c_rejected:      cover property (@(posedge clk) disable iff (!rst_n) !level && h[0] && !act);
endmodule
