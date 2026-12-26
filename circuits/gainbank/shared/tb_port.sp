* Loaded output impedance and output noise at the central DC setting
Vsup vdd 0 'vd'
Vin vin 0 '.5*vd'
Vsignal a 0 '0.7*vd'
Xdut vin a out vdd 0 $top
Rmeter out 0 100k
Vprobe probe 0 0 AC 1
Ginject 0 out probe 0 1
.DATA candidates rid width mir rk
.ENDDATA
.option kcltest=1 itl1=300 absvdc=1e-10 relvdc=1e-9 dv=0.1
.ac lin 2 1k 1meg SWEEP DATA=candidates
.noise v(out) Vprobe listfreq=none
.measure ac row_id param='rid'
.measure ac z1k find vm(out) at=1k
.measure ac z1meg find vm(out) at=1meg
.measure ac noise1k find onoise at=1k
.measure ac noise1meg find onoise at=1meg
.end
