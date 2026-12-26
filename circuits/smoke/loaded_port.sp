* Parallel 10 kohm resistors and a 200 pF load with a noiseless one-ampere AC test current
.temp 27
Vprobe probe 0 0 AC 1
Ginject 0 out probe 0 1
Rsource out 0 10k
Rload out 0 10k
Cload out 0 200p
.ac lin 2 1k 1meg
.noise v(out) Vprobe listfreq=none
.measure ac row_id param='1'
.measure ac z1k find vm(out) at=1k
.measure ac z1meg find vm(out) at=1meg
.measure ac noise1k find onoise at=1k
.measure ac noise1meg find onoise at=1meg
.end
