export PDK_ROOT=/foss/pdks
export PDK=ihp-sg13g2
export PDKPATH=$PDK_ROOT/$PDK
export SPICE_USERINIT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)   # project folder (.spiceinit)
export KLAYOUT_PATH=/headless/.klayout:$PDK_ROOT/$PDK/libs.tech/klayout:$PDK_ROOT/$PDK/libs.tech/klayout/tech
export OMP_NUM_THREADS=1
