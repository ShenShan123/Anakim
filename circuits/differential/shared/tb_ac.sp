* Differential input and output, 0.70 VDD common-mode input.
Vsup vdd 0 'vd'
Vp ip 0 '0.7*vd' AC 0.5
Vn im 0 '0.7*vd' AC 0.5 180
Xdut ip im op om vdd 0 $top
Cp op 0 500f
Cm om 0 500f
.DATA candidates rid width rtk rlk
.ENDDATA
* HSPICE's default 1 nA balance tolerance can accept a false operating point.
.option kcltest=1 itl1=5000 absvdc=1e-10 relvdc=1e-9
.ac dec 12 1 1e12 SWEEP DATA=candidates
.measure ac row_id param='rid'
.measure ac gain_db find vdb(op,om) at=1
.measure ac bw_hz when vdb(op,om)='gain_db-3.01029995664' fall=1
.end
