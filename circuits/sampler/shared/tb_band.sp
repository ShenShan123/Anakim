* Track-mode bandwidth and noise, and feedthrough of a second copy in hold.
Vsup vdd 0 'vd'
Vin vin 0 '0.5*vd' AC 1
Xdut vin vdd out vdd 0 $top
Cl out 0 100f
Xhold vin 0 held vdd 0 $top
Ch held 0 100f
.DATA candidates rid width rsk cpf leakmeg
.ENDDATA
* HSPICE's default 1 nA balance tolerance can accept a false operating point.
.option kcltest=1 itl1=5000 absvdc=1e-10 relvdc=1e-9
.ac dec 12 1k 1e12 SWEEP DATA=candidates
.noise v(out) Vin listfreq=none
.measure ac row_id param='rid'
.measure ac gain0 find vdb(out) at=1k
.measure ac bw_hz when vdb(out)='gain0-3.01029995664' fall=1
.measure ac feed1m find vdb(held) at=1meg
.measure ac feed100m find vdb(held) at=100meg
.measure ac power integ par('onoise*onoise') from=1k to=1e12
.end
