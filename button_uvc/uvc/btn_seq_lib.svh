// Sequences. Set n (N of the channel) before start().
class btn_base_seq extends uvm_sequence #(btn_item);
  int n = 8;
  int count = 10;
  `uvm_object_utils(btn_base_seq)
  function new(string name = "btn_base_seq");
    super.new(name);
  endfunction
  task send(input btn_kind_e kind, input int bounces, input int bounce_w, input int hold, input int rel_bounces, input int gap);
    btn_item it;
    it = btn_item::type_id::create("it");
    this.start_item(it);
    it.kind = kind;
    it.bounces = bounces;
    it.bounce_w = bounce_w;
    it.hold = hold;
    it.rel_bounces = rel_bounces;
    it.gap = gap;
    this.finish_item(it);
  endtask
endclass

class btn_press_seq extends btn_base_seq;      // clean presses
  `uvm_object_utils(btn_press_seq)
  function new(string name = "btn_press_seq");
    super.new(name);
  endfunction
  task body();
    int i;
    for (i = 0; i < count; i++) send(BTN_PRESS, 0, 1, n + $urandom_range(n, 0), 0, n + $urandom_range(n, 0));
  endtask
endclass

class btn_bounce_seq extends btn_base_seq;     // every press and release bounce pairing
  `uvm_object_utils(btn_bounce_seq)
  function new(string name = "btn_bounce_seq");
    super.new(name);
  endfunction
  task body();
    int p, r;
    int cnt [0:3];
    cnt[0] = 0; cnt[1] = 1; cnt[2] = 3; cnt[3] = 6;
    for (p = 0; p < 4; p++)
      for (r = 0; r < 4; r++)
        send(BTN_PRESS, cnt[p], n - 1, n + $urandom_range(3 * n, 0), cnt[r], n + $urandom_range(2 * n, 0));
  endtask
endclass

class btn_boundary_seq extends btn_base_seq;   // one below, at and one above N
  `uvm_object_utils(btn_boundary_seq)
  function new(string name = "btn_boundary_seq");
    super.new(name);
  endfunction
  task body();
    send(BTN_IDLE, 0, 1, 0, 0, 2 * n);
    send(BTN_GLITCH, 0, 1, 1, 0, 2 * n);
    send(BTN_GLITCH, 0, 1, n - 1, 0, 2 * n);
    send(BTN_PRESS, 0, 1, n, 0, n);             // shortest press and gap
    send(BTN_PRESS, 0, 1, n, 0, n);
    send(BTN_PRESS, 0, 1, n + 1, 0, n + 1);
    send(BTN_PRESS, 1, n - 1, n, 1, n);
    send(BTN_PRESS, 0, 1, 10 * n, 0, 4 * n);    // long hold
  endtask
endclass

class btn_noise_seq extends btn_base_seq;      // glitch storms
  `uvm_object_utils(btn_noise_seq)
  function new(string name = "btn_noise_seq");
    super.new(name);
  endfunction
  task body();
    int i, k, m;
    for (i = 0; i < count; i++) begin
      m = (i % 3 == 0) ? 1 : (i % 3 == 1) ? 3 : 7;
      for (k = 0; k < m; k++) send(BTN_GLITCH, 0, 1, 1 + $urandom_range(n - 2, 0), 0, 1 + $urandom_range(n - 3, 0));
      send(BTN_IDLE, 0, 1, 0, 0, 2 * n);
    end
  endtask
endclass

class btn_random_seq extends btn_base_seq;
  `uvm_object_utils(btn_random_seq)
  function new(string name = "btn_random_seq");
    super.new(name);
  endfunction
  task body();
    int i, s;
    for (i = 0; i < count; i++) begin
      s = $urandom_range(9, 0);
      if (s < 6) send(BTN_PRESS, $urandom_range(5, 0), 1 + $urandom_range(n - 2, 0), n + $urandom_range(3 * n, 0), $urandom_range(5, 0), n + $urandom_range(3 * n, 0));
      else if (s < 9) send(BTN_GLITCH, 0, 1, 1 + $urandom_range(n - 2, 0), 0, 1 + $urandom_range(2 * n, 0));
      else send(BTN_IDLE, 0, 1, 0, 0, 1 + $urandom_range(4 * n, 0));
    end
  endtask
endclass
