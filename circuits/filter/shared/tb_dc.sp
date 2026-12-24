* Static balanced transfer over a 2% VDD differential range.
Vsup vdd 0 'vd'
Vdiff diff 0 0
Vcm cm 0 '0.5*vd'
Ep ip cm diff 0 '0.5*vd'
Em im cm diff 0 '-0.5*vd'
Xdut ip im op om vdd 0 $top
.DATA candidates rid width gmu cpf damp
.ENDDATA
* HSPICE's default 1 nA balance tolerance can accept a false operating point.
.option kcltest=1 itl1=5000 absvdc=1e-10 relvdc=1e-9
.dc Vdiff -0.01 0.01 0.02 SWEEP DATA=candidates
.measure dc row_id param='rid'
.measure dc vlo find v(op,om) at=-0.01
.measure dc vhi find v(op,om) at=0.01
.end
