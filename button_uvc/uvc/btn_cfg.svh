class btn_cfg extends uvm_object;
  int id = 0;
  int stable_cycles = 8;
  bit active_level = 1;
  bit is_active = 1;
  bit has_coverage = 1;
  `uvm_object_utils(btn_cfg)
  function new(string name = "btn_cfg");
    super.new(name);
  endfunction
endclass
