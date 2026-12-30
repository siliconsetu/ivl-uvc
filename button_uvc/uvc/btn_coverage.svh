// Counter-based functional coverage (Icarus has no covergroup).
class btn_coverage extends uvm_subscriber #(btn_event);
  btn_cfg cfg;
  virtual btn_if vif;
  int last_press_class = 0;
  `uvm_component_utils(btn_coverage)
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void hit(input int bin);
    btn_cfg c;
    c = cfg;
    cov_hits[c.id * NBIN + bin]++;
  endfunction
  static function int bclass(input int b);      // 0, 1, 2-3, 4 or more
    return (b == 0) ? 0 : (b == 1) ? 1 : (b <= 3) ? 2 : 3;
  endfunction

  virtual function void write(btn_event t);
    btn_cfg c;
    int n;
    c = cfg;
    n = c.stable_cycles;
    hit(t.kind);                                                      // 0-2
    if (t.kind == EV_PRESS) begin
      hit(3 + bclass(t.bounces));                                     // 3-6
      hit((t.duration <= n + 1) ? 7 : (t.duration <= 2 * n) ? 8 : 9); // 7-9 gap before
      last_press_class = bclass(t.bounces);
    end
    if (t.kind == EV_RELEASE) begin
      hit(10 + bclass(t.bounces));                                    // 10-13
      hit((t.duration <= n + 1) ? 14 : (t.duration <= 2 * n) ? 15 : 16); // 14-16 hold
      hit(23 + 4 * last_press_class + bclass(t.bounces));             // 23-38 cross
    end
    if (t.bounces > 0) hit((t.max_w == 1) ? 17 : (t.max_w == n - 1) ? 19 : 18);  // 17-19
    if (t.kind == EV_NOISE) hit((t.bounces == 1) ? 20 : (t.bounces <= 3) ? 21 : 22); // 20-22
  endfunction
endclass
