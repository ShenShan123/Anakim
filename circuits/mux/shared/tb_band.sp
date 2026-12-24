* Selected-path bandwidth and noise, and leakage from the unselected input of a second copy.
Vsup vdd 0 'vd'
Vq quiet 0 '0.5*vd'
Vin vin 0 '0.5*vd' AC 1
Xdut quiet vin vdd out vdd 0 $top
Cl out 0 50f
Xoff vin quiet vdd off vdd 0 $top
Co off 0 50f
.DATA candidates rid width rsk rlk cpf
.ENDDATA
* HSPICE's default 1 nA balance tolerance can accept a false operating point.
.option kcltest=1 itl1=5000 absvdc=1e-10 relvdc=1e-9
.ac dec 12 1k 1e12 SWEEP DATA=candidates
.measure ac row_id param='rid'
.measure ac gain0 find vdb(out) at=1k
.measure ac bw_hz when vdb(out)='gain0-3.01029995664' fall=1
.measure ac feed1m find vdb(off) at=1meg
.measure ac feed100m find vdb(off) at=100meg
.end
