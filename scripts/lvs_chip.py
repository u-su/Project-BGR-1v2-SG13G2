#!/usr/bin/env python3
# Wrapper used by scripts/lvs_chip.sh.
"""Run the PDK run_lvs.py with scripts/lvs_chip.lvs (PDK deck + IO black boxes) as the rule deck.
Same arguments as run_lvs.py."""
import os, sys, runpy, subprocess
RUN = os.path.join(os.environ["PDK_ROOT"], os.environ["PDK"], "libs.tech/klayout/tech/lvs/run_lvs.py")
DECK = os.path.join(os.path.dirname(RUN), "sg13g2.lvs")
MINE = os.path.abspath(os.path.join(os.path.dirname(__file__), "lvs_chip.lvs"))
_Popen = subprocess.Popen
class Popen(_Popen):
    def __init__(self, args, *a, **k):
        if isinstance(args, str): args = args.replace(DECK, MINE)
        else: args = [x.replace(DECK, MINE) if isinstance(x, str) else x for x in args]
        super().__init__(args, *a, **k)
subprocess.Popen = Popen
sys.argv = [RUN] + sys.argv[1:]
runpy.run_path(RUN, run_name="__main__")
