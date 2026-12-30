# Set IVL_UVM_HOME to your IVL_UVM clone. Run "make help".
IVL_UVM_HOME ?= $(HOME)/ivl_uvm
U       := $(IVL_UVM_HOME)/ivl_uvm_src
STABLE  ?= 8
SEED    ?= 1
TEST    ?= random_test
SEEDS   ?= 100
RTL     ?= example/rtl/debouncer.sv
DUTDEF  ?=
TESTS   := fields press bounce boundary noise random reset
IVL      = iverilog -c sim.f -DVW_IVLOG_GO2UVM -DIVL_UVM -g2012 -I$(U) -Iuvc -DSTABLE=$(STABLE) $(DUTDEF) -s tb_top \
           $(U)/uvm_pkg.sv uvc/btn_if.sv uvc/btn_pkg.sv example/tb/ex_pkg.sv example/tb/tb_top.sv
RUN      = vvp build/tb.vvp +STABLE=$(STABLE) +SEED=$(SEED)
.PHONY: help compile test sim cov sva mutants regress doorbell all clean

help:
	@echo "make sim      - all tests and the functional coverage report"
	@echo "make test TEST=random_test SEED=5"
	@echo "make sva      - assertions and code coverage (needs Verilator 5)"
	@echo "make mutants  - planted bugs must all be caught"
	@echo "make regress SEEDS=100"
	@echo "make doorbell CHIPYATRA=/path/to/Chipyatra-v1"
	@echo "make all      - sim, sva, mutants"

compile:
	@mkdir -p build
	@$(IVL) $(RTL) -o build/tb.vvp

test: compile
	$(RUN) +UVM_TESTNAME=$(TEST)

sim: compile
	@fail=0; for t in $(TESTS); do $(RUN) +UVM_TESTNAME=$${t}_test +COV=build/$$t.cov +STIM=build/$$t.stim > build/$$t.log 2>&1; \
	  if grep -q "BUTTON: PASS" build/$$t.log; then echo "PASS $$t"; else echo "FAIL $$t (see build/$$t.log)"; fail=1; fi; done; \
	  python3 scripts/cov_report.py $(STABLE) $(patsubst %,build/%.cov,$(TESTS)) || fail=1; exit $$fail

cov: sim

sva: sim
	@sh scripts/sva.sh $(RTL) $(STABLE) $(DUTDEF)

mutants:
	@python3 scripts/mutants.py $(IVL)

regress: compile
	@fail=0; s=1; while [ $$s -le $(SEEDS) ]; do for t in random reset; do \
	  vvp build/tb.vvp +STABLE=$(STABLE) +SEED=$$s +UVM_TESTNAME=$${t}_test | grep -q "BUTTON: PASS" || { echo "FAIL seed $$s $$t"; fail=1; }; \
	  done; s=$$((s+1)); done; echo "regress: $(SEEDS) seeds, fail=$$fail"; exit $$fail

doorbell:
	@test -n "$(CHIPYATRA)" || { echo "usage: make doorbell CHIPYATRA=/path/to/Chipyatra-v1"; exit 1; }
	@$(MAKE) --no-print-directory sim RTL=$(CHIPYATRA)/01_rtl/debouncer.v DUTDEF=-DDOORBELL

all: sva mutants

clean:
	rm -rf build
