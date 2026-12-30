// Example environment: two agents (channel 0 active-high, channel 1
// active-low), a passive third agent on channel 0 and a scoreboard per channel.
`include "uvm_macros.svh"
package ex_pkg;
  import uvm_pkg::*;
  import btn_pkg::*;

  localparam int LATENCY = 2;            // cycles from acceptance to output
  localparam int DEPTH = 4096;
  int q_cyc [0:2*DEPTH-1];               // expected output changes per channel
  bit q_val [0:2*DEPTH-1];
  int q_wr [0:1], q_rd [0:1];
  int n_err;
  // expected event details, used by fields_test (same list for both channels)
  int x_kind [0:31], x_bounces [0:31], x_maxw [0:31], x_dur [0:31];
  int x_n, x_rd [0:1];

  // Compares monitor events with the changes of the design's output.
  class scoreboard extends uvm_subscriber #(btn_event);
    virtual btn_if vif;
    virtual dut_if dvif;
    int ch = 0;
    `uvm_component_utils(scoreboard)
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void write(btn_event t);
      int i;
      if (x_n > 0) check_fields(t);
      if (t.kind == EV_NOISE) return;                  // no output change expected
      i = ch * DEPTH + (q_wr[ch] % DEPTH);
      q_cyc[i] = t.cyc + LATENCY;
      q_val[i] = (t.kind == EV_PRESS);
      q_wr[ch]++;
    endfunction

    // REQ-MON-2 to 4: bounces, max_w and duration (-1: not checked)
    function void check_fields(input btn_event t);
      int k;
      k = x_rd[ch];
      if (k >= x_n) begin fail("more events than expected"); return; end
      if (t.kind != x_kind[k] || t.bounces != x_bounces[k] || t.max_w != x_maxw[k] || (x_dur[k] >= 0 && t.duration != x_dur[k]))
        fail($sformatf("event %0d: expected kind %0d bounces %0d max_w %0d duration %0d, got %0d %0d %0d %0d",
                       k, x_kind[k], x_bounces[k], x_maxw[k], x_dur[k], t.kind, t.bounces, t.max_w, t.duration));
      x_rd[ch]++;
    endfunction

    function void fail(input string msg);
      n_err++;
      `uvm_error("SB", $sformatf("channel %0d: %s", ch, msg))
    endfunction

    task run_phase(uvm_phase phase);
      bit out, prev;
      int i, now;
      prev = 0;
      forever begin
        @(negedge vif.clk);
        #1;
        out = (ch == 0) ? dvif.out0 : dvif.out1;
        now = vif.cyc - 1;
        if (vif.rst_n !== 1'b1) begin
          if (out !== 1'b0) fail("output high in reset");
          q_rd[ch] = q_wr[ch];
          prev = 0;
        end else begin
          i = ch * DEPTH + (q_rd[ch] % DEPTH);
          if (out != prev) begin
            if (q_rd[ch] == q_wr[ch]) fail($sformatf("unexpected output change to %0d at cycle %0d", out, now));
            else begin
              if (q_val[i] != out || q_cyc[i] != now)
                fail($sformatf("expected %0d at cycle %0d, got %0d at cycle %0d", q_val[i], q_cyc[i], out, now));
              q_rd[ch]++;
            end
            prev = out;
          end else if (q_rd[ch] != q_wr[ch] && now > q_cyc[i]) begin
            fail($sformatf("missing output change to %0d at cycle %0d", q_val[i], q_cyc[i]));
            q_rd[ch]++;
          end
        end
      end
    endtask
  endclass

  class base_test extends uvm_test;
    btn_agent a0, a1, mon0;
    scoreboard sb0, sb1;
    btn_cfg c0, c1, c2;
    virtual btn_if v0, v1;
    virtual dut_if dvif;
    int n;
    bit check_intent = 1;
    `uvm_component_utils(base_test)
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    function btn_cfg make_cfg(input string name, input int id, input bit level, input bit active);
      btn_cfg c;
      c = btn_cfg::type_id::create(name);
      c.id = id;
      c.stable_cycles = n;
      c.active_level = level;
      c.is_active = active;
      c.has_coverage = active;
      return c;
    endfunction

    function void build_phase(uvm_phase phase);
      scoreboard s;
      int v;
      if (!$value$plusargs("STABLE=%d", v)) v = 8;
      n = v;
      if (!uvm_config_db#(virtual btn_if)::get(this, "", "v0", v0)) `uvm_fatal("TEST", "no v0")
      if (!uvm_config_db#(virtual btn_if)::get(this, "", "v1", v1)) `uvm_fatal("TEST", "no v1")
      if (!uvm_config_db#(virtual dut_if)::get(this, "", "dvif", dvif)) `uvm_fatal("TEST", "no dvif")
      c0 = make_cfg("c0", 0, 1'b1, 1'b1);
      c1 = make_cfg("c1", 1, 1'b0, 1'b1);
      c2 = make_cfg("c2", 2, 1'b1, 1'b0);              // passive, on channel 0
      uvm_config_db#(btn_cfg)::set(this, "a0", "cfg", c0);
      uvm_config_db#(btn_cfg)::set(this, "a1", "cfg", c1);
      uvm_config_db#(btn_cfg)::set(this, "mon0", "cfg", c2);
      uvm_config_db#(virtual btn_if)::set(this, "a0", "vif", v0);
      uvm_config_db#(virtual btn_if)::set(this, "a1", "vif", v1);
      uvm_config_db#(virtual btn_if)::set(this, "mon0", "vif", v0);
      a0 = btn_agent::type_id::create("a0", this);
      a1 = btn_agent::type_id::create("a1", this);
      mon0 = btn_agent::type_id::create("mon0", this);
      sb0 = scoreboard::type_id::create("sb0", this);
      sb1 = scoreboard::type_id::create("sb1", this);
      s = sb0; s.ch = 0; s.vif = v0; s.dvif = dvif;
      s = sb1; s.ch = 1; s.vif = v1; s.dvif = dvif;
    endfunction

    function void connect_phase(uvm_phase phase);
      btn_agent a;
      btn_monitor m;
      scoreboard s;
      uvm_analysis_port #(btn_event) port;
      a = a0; m = a.mon; port = m.ap; s = sb0; port.connect(s.analysis_export);
      a = a1; m = a.mon; port = m.ap; s = sb1; port.connect(s.analysis_export);
    endfunction

    // run one sequence type on both channels at the same time
    virtual task stimulus(input btn_base_seq s0, input btn_base_seq s1);
    endtask
    virtual function btn_base_seq new_seq(input string name);
      return null;
    endfunction

    task run_phase(uvm_phase phase);
      btn_base_seq s0, s1;
      btn_agent a;
      uvm_sequencer #(btn_item) q0, q1;
      virtual dut_if d;
      int seed;
      if (!$value$plusargs("SEED=%d", seed)) seed = 1;
      seed = $urandom(seed);
      phase.raise_objection(this);
      d = dvif;
      repeat (4 * n) @(negedge d.clk);
      s0 = new_seq("s0");
      s1 = new_seq("s1");
      s0.n = n; s1.n = n;
      s0.count = 30; s1.count = 30;
      a = a0; q0 = a.sqr;
      a = a1; q1 = a.sqr;
      fork
        s0.start(q0);
        s1.start(q1);
      join
      repeat (3 * n) @(negedge d.clk);
      phase.drop_objection(this);
    endtask

    function void report_phase(uvm_phase phase);
      int i, fd;
      string f;
      for (i = 0; i < 2; i++) begin
        $display("channel %0d: %0d presses, %0d releases, %0d noise bursts", i, n_press[i], n_release[i], n_noise[i]);
        if (check_intent && n_press[i] != n_intended[i]) begin
          n_err++;
          `uvm_error("TEST", $sformatf("channel %0d: driver intended %0d presses, monitor saw %0d", i, n_intended[i], n_press[i]))
        end
        if (q_rd[i] != q_wr[i]) begin n_err++; `uvm_error("TEST", "expected output changes left over") end
      end
      for (i = 0; i < 2; i++) begin
        if (x_rd[i] != x_n) begin n_err++; `uvm_error("TEST", $sformatf("channel %0d: %0d of %0d expected events seen", i, x_rd[i], x_n)) end
        if (check_intent && n_release[i] != n_press[i]) begin n_err++; `uvm_error("TEST", "a press was not released") end
      end
      if (n_press[2] != n_press[0] || n_release[2] != n_release[0] || n_noise[2] != n_noise[0]) begin
        n_err++;
        `uvm_error("TEST", "passive agent disagrees with the active agent")
      end
      if ($value$plusargs("COV=%s", f)) begin
        fd = $fopen(f, "w");
        for (i = 0; i < 2 * NBIN; i++) $fdisplay(fd, "ch%0d bin%0d %0d", i / NBIN, i % NBIN, cov_hits[i]);
        $fclose(fd);
      end
      if (n_err == 0 && n_press[0] + n_noise[0] > 0) $display("BUTTON: PASS");
      else $display("BUTTON: FAIL (%0d errors)", n_err);
    endfunction
  endclass

  class press_test extends base_test;
    `uvm_component_utils(press_test)
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    virtual function btn_base_seq new_seq(input string name);
      btn_press_seq s;
      s = btn_press_seq::type_id::create(name);
      return s;
    endfunction
  endclass

  class bounce_test extends base_test;
    `uvm_component_utils(bounce_test)
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    virtual function btn_base_seq new_seq(input string name);
      btn_bounce_seq s;
      s = btn_bounce_seq::type_id::create(name);
      return s;
    endfunction
  endclass

  class boundary_test extends base_test;
    `uvm_component_utils(boundary_test)
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    virtual function btn_base_seq new_seq(input string name);
      btn_boundary_seq s;
      s = btn_boundary_seq::type_id::create(name);
      return s;
    endfunction
  endclass

  class noise_test extends base_test;
    `uvm_component_utils(noise_test)
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    virtual function btn_base_seq new_seq(input string name);
      btn_noise_seq s;
      s = btn_noise_seq::type_id::create(name);
      return s;
    endfunction
  endclass

  class random_test extends base_test;
    `uvm_component_utils(random_test)
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    virtual function btn_base_seq new_seq(input string name);
      btn_random_seq s;
      s = btn_random_seq::type_id::create(name);
      return s;
    endfunction
  endclass

  // reset at random times while both buttons are being used
  class reset_test extends base_test;
    `uvm_component_utils(reset_test)
    function new(string name, uvm_component parent);
      super.new(name, parent);
      check_intent = 0;                 // a reset may swallow or repeat a press
    endfunction
    virtual function btn_base_seq new_seq(input string name);
      btn_random_seq s;
      s = btn_random_seq::type_id::create(name);
      return s;
    endfunction
    task run_phase(uvm_phase phase);
      virtual dut_if d;
      d = dvif;
      fork
        super.run_phase(phase);
        repeat (25) begin
          repeat (5 * n + $urandom_range(20 * n, 0)) @(negedge d.clk);
          d.rst_req <= 1;
          repeat (1 + $urandom_range(3, 0)) @(negedge d.clk);
          d.rst_req <= 0;
        end
      join
    endtask
  endclass

  // directed stimulus whose event details are worked out by hand
  class btn_fields_seq extends btn_base_seq;
    `uvm_object_utils(btn_fields_seq)
    function new(string name = "btn_fields_seq");
      super.new(name);
    endfunction
    task body();
      send(BTN_PRESS, 3, 1, 2 * n, 2, 3 * n);
      send(BTN_PRESS, 0, 1, n, 0, 2 * n);
      send(BTN_PRESS, 1, 1, 3 * n, 5, 2 * n);
      send(BTN_GLITCH, 0, 1, n - 1, 0, 2 * n);
      send(BTN_GLITCH, 0, 1, 2, 0, 1);
      send(BTN_GLITCH, 0, 1, 1, 0, 2 * n);
    endtask
  endclass

  class fields_test extends base_test;
    `uvm_component_utils(fields_test)
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    function void expect_ev(input btn_ev_e kind, input int bounces, input int maxw, input int dur);
      x_kind[x_n] = kind; x_bounces[x_n] = bounces; x_maxw[x_n] = maxw; x_dur[x_n] = dur;
      x_n++;
    endfunction
    virtual function btn_base_seq new_seq(input string name);
      btn_fields_seq s;
      s = btn_fields_seq::type_id::create(name);
      return s;
    endfunction
    function void start_of_simulation_phase(uvm_phase phase);
      expect_ev(EV_PRESS,   3, 1, -1);
      expect_ev(EV_RELEASE, 2, 1, 2 * n + 4);
      expect_ev(EV_PRESS,   0, 0, 3 * n);
      expect_ev(EV_RELEASE, 0, 0, n);
      expect_ev(EV_PRESS,   1, 1, 2 * n + 2);
      expect_ev(EV_RELEASE, 5, 1, 3 * n + 10);
      expect_ev(EV_NOISE,   1, n - 1, 3 * n - 1);
      expect_ev(EV_NOISE,   2, 2, 5 * n + 3);
    endfunction
  endclass
endpackage
