* All eight codes, active-low as in the transient stimulus.
Vsup vdd 0 'vd'
Vcode code 0 0
E0 b0 0 vol='vd*(1-v(code)+2*floor(v(code)/2))'
E1 b1 0 vol='vd*(1-floor(v(code)/2)+2*floor(v(code)/4))'
E2 b2 0 vol='vd*(1-floor(v(code)/4))'
Xdut b2 b1 b0 out vdd 0 $top
Rload out 0 10meg
.DATA candidates rid width rk cpf
.ENDDATA
* HSPICE's default 1 nA balance tolerance can accept a false operating point.
.option kcltest=1 itl1=5000 absvdc=1e-10 relvdc=1e-9
.dc Vcode 0 7 1 SWEEP DATA=candidates
.measure dc row_id param='rid'
.measure dc code0 find v(out) at=0
.measure dc code1 find v(out) at=1
.measure dc code2 find v(out) at=2
.measure dc code3 find v(out) at=3
.measure dc code4 find v(out) at=4
.measure dc code5 find v(out) at=5
.measure dc code6 find v(out) at=6
.measure dc code7 find v(out) at=7
.end
