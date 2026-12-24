* Static supply current at both input levels.
Vsup vdd 0 'vd'
Vs s 0 0
Ein vin 0 s 0 'vd'
Xdut vin out vdd 0 $top
.DATA candidates rid width rk cff outff
.ENDDATA
* HSPICE's default 1 nA balance tolerance can accept a false operating point.
.option kcltest=1 itl1=5000 absvdc=1e-10 relvdc=1e-9
.dc Vs 0 1 1 SWEEP DATA=candidates
.measure dc row_id param='rid'
.measure dc i_low find i(Vsup) at=0
.measure dc i_high find i(Vsup) at=1
.end
