* Input-referred noise at the 0.70 VDD common mode. Interstage restoration is noiseless.
Vsup vdd 0 'vd'
Vcm cm 0 '0.7*vd'
Vdiff diff 0 0 AC 1
Ep ip cm diff 0 0.5
Em im cm diff 0 -0.5
Xdut ip im op om vdd 0 $top
Cp op 0 500f
Cm om 0 500f
.DATA candidates rid width rtk rlk
.ENDDATA
* HSPICE's default 1 nA balance tolerance can accept a false operating point.
.option kcltest=1 itl1=5000 absvdc=1e-10 relvdc=1e-9
.ac dec 12 1k 1meg SWEEP DATA=candidates
.noise v(op,om) Vdiff listfreq=none
.measure ac row_id param='rid'
.measure ac noise1k find inoise at=1k
.measure ac noise1m find inoise at=1meg
.end
