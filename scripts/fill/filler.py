# Fill driver, adapted from the IHP SG13G2 PDK script libs.tech/klayout/tech/scripts/filler.py
# (Apache-2.0, IHP PDK Authors). Runs the PDK Metal and TopMetal filler macros unchanged and the
# project copy of the Activ/GatPoly macro (scripts/fill/sg13g2_filler_ActGatP.lym, larger GatPoly
# filler), then writes the active layout to output_file.
# Usage: klayout -n sg13g2 -zz -r scripts/fill/filler.py -rd output_file=out.gds in.gds
import os, pathlib, sys, pya
try:
    output_file
except NameError:
    print("Missing output_file argument: -rd output_file=<path>"); sys.exit(1)
here = pathlib.Path(__file__).resolve().parent
pdk = pathlib.Path(os.environ['PDK_ROOT']) / os.environ['PDK'] / "libs.tech/klayout/tech/macros"
for name, path in [("ActGatP (project copy)", here / "sg13g2_filler_ActGatP.lym"),
                   ("Metal", pdk / "sg13g2_filler_Metal.lym"), ("TopMetal", pdk / "sg13g2_filler_TopMetal.lym")]:
    print("Start filling", name)
    pya.Macro(str(path)).run()
pya.CellView.active().layout().write(output_file)
