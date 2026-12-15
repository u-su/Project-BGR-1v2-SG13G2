# Checks for Project-BGR-1v2-SG13G2. Run inside IIC-OSIC-TOOLS from this folder.
# Every target fails on a failed check. `make fill` writes the filled chip to a separate file,
# layout/bgr_top_filled.gds.
SHELL := /bin/bash
.SHELLFLAGS := -eo pipefail -c
# Every bash that make starts (recipes and the scripts they call) loads the project environment.
export BASH_ENV := $(CURDIR)/sim/env.sh
.PHONY: help check sim corners fill drc lvs pex post post-corners mc noise stb chip

help:
	@echo "make sim           schematic vs netlist, typical performance (pre-layout)"
	@echo "make corners       45 corners with start-up transients (pre-layout, long)"
	@echo "make fill          density fill into layout/bgr_top_filled.gds (PDK fillers)"
	@echo "make drc           DRC of the core, the chip, the filled chip with density, and antenna (about 7 min)"
	@echo "make lvs           core LVS, chip LVS, chip metal connectivity"
	@echo "make pex           RC and coupling-capacitance extraction of the core"
	@echo "make post          post-layout typical performance and supply step"
	@echo "make post-corners  post-layout corners (DC on RC netlist, start-up on reduced RC netlist)"
	@echo "make mc            Monte Carlo: mismatch (tt, ss, ff), process, per-group contributions"
	@echo "make noise         output noise, pre- and post-layout"
	@echo "make stb           loop gain, pre- and post-layout, -40/27/125 C"
	@echo "make chip          core with the IO pad cells and bond wires: DC, loop gain, power-up, supply and load steps"
	@echo "make check         fill + drc + lvs"

check: fill drc lvs

sim:
	bash scripts/check_sch.sh
	bash sim/tb/run_perf.sh netlist/bgr.spice tt

corners:
	bash sim/tb/run_corners.sh

fill:
	bash scripts/fill.sh

drc:
	bash scripts/drc.sh layout/bgr.gds bgr latest
	bash scripts/antenna.sh layout/bgr.gds bgr core
	bash scripts/antenna.sh layout/bgr_top.gds bgr_top top
	bash scripts/drc.sh layout/bgr_top.gds bgr_top top
	DENSITY=1 bash scripts/drc.sh layout/bgr_top_filled.gds bgr_top top_filled

lvs:
	bash scripts/lvs.sh
	bash scripts/lvs_chip.sh
	bash scripts/lvs_chip.sh layout/bgr_top_filled.gds chip_filled
	bash scripts/lvs_top.sh

pex:
	bash scripts/pex.sh
	MODE=CC OUT=pex/bgr_pex_cc.spice bash scripts/pex.sh
	TAG=red REDUCE=ticer TAU=1n OUT=pex/bgr_pex_red.spice bash scripts/pex.sh

post:
	bash sim/tb/run_perf.sh pex/bgr_pex.spice post
	bash sim/tb/run_step.sh netlist/bgr.spice pre
	bash sim/tb/run_step.sh pex/bgr_pex_red.spice post

post-corners:
	bash sim/tb/run_post_corners.sh
	tail -1 sim/results/corners_post.log
	tail -1 sim/results/corners_post_startup_rc.log

mc:
	bash sim/tb/run_mc_all.sh
	bash sim/tb/run_mc_contrib.sh
	cat sim/results/mc_*.log

noise:
	bash sim/tb/run_noise.sh netlist/bgr.spice pre
	bash sim/tb/run_noise.sh pex/bgr_pex.spice post

stb:
	source sim/env.sh; bash sim/tb/mk_stb.sh && ngspice -b sim/tb/tb_stb.spice | grep '^T='
	source sim/env.sh; python3 sim/tb/mk_stb_post.py pex/bgr_pex.spice sim/tb/bgr_stb_post.spice && ngspice -b sim/tb/tb_stb_post.spice | grep '^T='

chip:
	bash sim/tb/run_chip.sh netlist/bgr.spice pre
	TNET=pex/bgr_pex_red.spice bash sim/tb/run_chip.sh pex/bgr_pex.spice post
