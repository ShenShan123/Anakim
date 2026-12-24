* Response shape relative to the 1 Hz gain.
.option unwrap=1
Vsup vdd 0 'vd'
Vp ip 0 '0.5*vd' AC 0.5
Vn im 0 '0.5*vd' AC 0.5 180
Xdut ip im op om vdd 0 $top
.DATA candidates rid width gmu cpf damp
.ENDDATA
* HSPICE's default 1 nA balance tolerance can accept a false operating point.
.option kcltest=1 itl1=5000 absvdc=1e-10 relvdc=1e-9
.ac dec 48 1k 1e10 SWEEP DATA=candidates
.measure ac row_id param='rid'
.measure ac gain0 find vdb(op,om) at=1k
.measure ac peak_db max vdb(op,om)
.measure ac stop_hz when vdb(op,om)='gain0-40' fall=1
.measure ac phase_lo find vp(op,om) at=95k
.measure ac phase_hi find vp(op,om) at=105k
.end
