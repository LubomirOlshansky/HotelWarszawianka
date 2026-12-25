cd /tmp/ny; export TAKES=/tmp/ny/v4_takes.json
two(){ ./run.sh B_$1 $1 d_$1.json $2 --life=0 & ./run.sh B_$3 $3 d_$3.json $4 --life=0 & wait; echo "done $1 $3"; }
python3 shots4.py
two side 124 mirror 124; two clock 124 party 124; two front 124 rocket 124; ./run.sh B_finale finale d_finale.json 184 --life=0
