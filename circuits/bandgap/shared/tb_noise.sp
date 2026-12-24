* Output noise of the reference. The weighted summer is noiseless.
Vsup vdd 0 'vd' AC 1
Xdut out vdd 0 $top
Rload out 0 10meg
.DATA candidates rid biasw branch rbk kptat
.ENDDATA
* HSPICE's default 1 nA balance tolerance can accept a false operating point.
.option kcltest=1 itl1=5000 absvdc=1e-10 relvdc=1e-9
.ac dec 8 10 1meg SWEEP DATA=candidates
.noise v(out) Vsup listfreq=none
.measure ac row_id param='rid'
.measure ac noise1k find onoise at=1k
.measure ac power integ par('onoise*onoise') from=10 to=1meg
.end
