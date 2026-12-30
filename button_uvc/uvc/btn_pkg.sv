// Button UVC. See docs/SPEC.md. Include files are in dependency order.
`include "uvm_macros.svh"
package btn_pkg;
  import uvm_pkg::*;

  localparam int NCH  = 8;      // channels
  localparam int NBIN = 39;     // coverage bins per channel

  // IVL_UVM does not keep arrays inside classes, so counters live here,
  // indexed by the channel id.
  int n_intended [0:NCH-1];     // presses the driver meant to produce
  int n_press    [0:NCH-1];     // presses the monitor saw
  int n_release  [0:NCH-1];
  int n_noise    [0:NCH-1];
  int cov_hits   [0:NCH*NBIN-1];

  typedef enum int { BTN_PRESS, BTN_GLITCH, BTN_IDLE } btn_kind_e;
  typedef enum int { EV_PRESS, EV_RELEASE, EV_NOISE } btn_ev_e;

`include "btn_cfg.svh"
`include "btn_item.svh"
`include "btn_seq_lib.svh"
`include "btn_driver.svh"
`include "btn_monitor.svh"
`include "btn_coverage.svh"
`include "btn_agent.svh"
endpackage
