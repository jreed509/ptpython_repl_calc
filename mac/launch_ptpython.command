#!/bin/zsh
echo -ne "\033]0;ptpython_repl_calc\007"
source ~/opt/miniconda3/etc/profile.d/conda.sh
conda activate jupyter
ptpython