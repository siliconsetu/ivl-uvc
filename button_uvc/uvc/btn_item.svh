// What to drive.
class btn_item extends uvm_sequence_item;
  btn_kind_e kind;
  int bounces, rel_bounces;     // rejected pulses before the press and the release
  int bounce_w = 1;             // widest bounce pulse, below N
  int hold, gap;
  `uvm_object_utils(btn_item)
  function new(string name = "btn_item");
    super.new(name);
  endfunction
endclass

// What the monitor saw.
class btn_event extends uvm_sequence_item;
  btn_ev_e kind;
  int id, bounces, max_w, duration, cyc;
  `uvm_object_utils(btn_event)
  function new(string name = "btn_event");
    super.new(name);
  endfunction
endclass
