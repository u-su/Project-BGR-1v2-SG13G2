#!/bin/bash
# Monte Carlo set: mismatch at tt (300), global process (300), mismatch at ss and ff (100 each).
set -e
source sim/env.sh
KIND=mismatch MOS=tt N=300 PAR=8 bash sim/tb/run_mc.sh  > sim/results/mc_mismatch_tt.log 2>&1
KIND=process  MOS=tt N=300 PAR=8 bash sim/tb/run_mc.sh  > sim/results/mc_process_tt.log 2>&1
KIND=mismatch MOS=ss N=100 PAR=8 bash sim/tb/run_mc.sh  > sim/results/mc_mismatch_ss.log 2>&1
KIND=mismatch MOS=ff N=100 PAR=8 bash sim/tb/run_mc.sh  > sim/results/mc_mismatch_ff.log 2>&1
