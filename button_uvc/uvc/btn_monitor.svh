// Rebuilds presses, releases and noise from the pin alone (REQ-MON-1).
class btn_monitor extends uvm_monitor;
  virtual btn_if vif;
  btn_cfg cfg;
  uvm_analysis_port #(btn_event) ap;
  `uvm_component_utils(btn_monitor)
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction
  function void build_phase(uvm_phase phase);
    ap = new("ap", this);
  endfunction

  function void publish(input btn_ev_e kind, input int bounces, input int max_w, input int duration);
    btn_event ev;
    btn_cfg c;
    c = cfg;
    ev = btn_event::type_id::create("ev");
    ev.kind = kind;
    ev.id = c.id;
    ev.bounces = bounces;
    ev.max_w = max_w;
    ev.duration = duration;
    ev.cyc = vif.cyc;
    case (kind)
      EV_PRESS:   n_press[c.id]++;
      EV_RELEASE: n_release[c.id]++;
      default:    n_noise[c.id]++;
    endcase
    ap.write(ev);
  endfunction

  task run_phase(uvm_phase phase);
    bit pressed, active;
    int run, bounces, max_w, calm, since;
    btn_cfg c;
    c = cfg;
    pressed = 0; run = 0; bounces = 0; max_w = 0; calm = 0; since = 0;
    forever begin
      @(posedge vif.clk);
      if (vif.rst_n !== 1'b1) begin                    // REQ-PIN-4
        pressed = 0; run = 0; bounces = 0; max_w = 0; calm = 0; since = 0;
      end else begin
        active = (vif.pin === c.active_level);
        since++;
        if (active != pressed) begin
          run++;
          calm = 0;
          if (run == c.stable_cycles) begin            // REQ-PIN-2
            pressed = active;
            publish(pressed ? EV_PRESS : EV_RELEASE, bounces, max_w, since);
            run = 0; bounces = 0; max_w = 0; since = 0;
          end
        end else begin
          if (run > 0) begin                           // REQ-PIN-3
            bounces++;
            if (run > max_w) max_w = run;
            run = 0;
            calm = 0;
          end
          calm++;
          if (bounces > 0 && calm == c.stable_cycles) begin
            publish(EV_NOISE, bounces, max_w, since);
            bounces = 0; max_w = 0;
          end
        end
      end
    end
  endtask
endclass
