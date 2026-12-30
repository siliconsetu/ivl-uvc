class btn_driver extends uvm_driver #(btn_item);
  virtual btn_if vif;
  btn_cfg cfg;
  `uvm_component_utils(btn_driver)
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  // hold the pin active or inactive for w samples (REQ-PIN-1)
  task level(input bit active, input int w);
    btn_cfg c;
    c = cfg;
    repeat (w) begin
      @(negedge vif.clk);
      vif.pin <= active ? c.active_level : ~c.active_level;
    end
  endtask

  task bounce(input bit towards, input int count, input int widest);
    int i;
    for (i = 0; i < count; i++) begin
      level(towards, 1 + $urandom_range(widest - 1, 0));
      level(~towards, 1 + $urandom_range(widest - 1, 0));
    end
  endtask

  task run_phase(uvm_phase phase);
    btn_item it;
    btn_cfg c;
    c = cfg;
    vif.pin <= ~c.active_level;
    forever begin
      seq_item_port.get_next_item(it);
      case (it.kind)
        BTN_PRESS: begin
          if (it.hold >= c.stable_cycles) n_intended[c.id]++;
          bounce(1, it.bounces, it.bounce_w);
          level(1, it.hold);
          bounce(0, it.rel_bounces, it.bounce_w);
          level(0, it.gap);
        end
        BTN_GLITCH: begin level(1, it.hold); level(0, it.gap); end
        default: level(0, it.gap);
      endcase
      seq_item_port.item_done();
    end
  endtask
endclass
