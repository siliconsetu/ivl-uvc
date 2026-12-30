class btn_agent extends uvm_agent;
  btn_cfg cfg;
  virtual btn_if vif;
  btn_driver drv;
  uvm_sequencer #(btn_item) sqr;
  btn_monitor mon;
  btn_coverage cov;
  `uvm_component_utils(btn_agent)
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    btn_cfg c;
    btn_monitor m;
    btn_driver d;
    btn_coverage v;
    if (!uvm_config_db#(btn_cfg)::get(this, "", "cfg", cfg)) `uvm_fatal("BTN", "no cfg")
    if (!uvm_config_db#(virtual btn_if)::get(this, "", "vif", vif)) `uvm_fatal("BTN", "no vif")
    c = cfg;
    mon = btn_monitor::type_id::create("mon", this);
    m = mon; m.cfg = cfg; m.vif = vif;
    if (c.is_active) begin
      drv = btn_driver::type_id::create("drv", this);
      sqr = new("sqr", this);
      d = drv; d.cfg = cfg; d.vif = vif;
    end
    if (c.has_coverage) begin
      cov = btn_coverage::type_id::create("cov", this);
      v = cov; v.cfg = cfg; v.vif = vif;
    end
  endfunction

  function void connect_phase(uvm_phase phase);
    btn_cfg c;
    btn_driver d;
    btn_monitor m;
    btn_coverage v;
    uvm_sequencer #(btn_item) q;
    uvm_seq_item_pull_port #(btn_item, btn_item) sip;
    uvm_analysis_port #(btn_event) port;
    c = cfg;
    if (c.is_active) begin
      d = drv; q = sqr; sip = d.seq_item_port;
      sip.connect(q.seq_item_export);
    end
    if (c.has_coverage) begin
      m = mon; v = cov; port = m.ap;
      port.connect(v.analysis_export);
    end
  endfunction
endclass
