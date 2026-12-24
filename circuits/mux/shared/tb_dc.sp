* Fixed pass state. Measure worst tracking error at 25% and 75% VDD.
Vsup vdd 0 'vd'
Va a 0 '0.5*vd'
Vin in 0 0
Edrive vin 0 in 0 'vd'
Xdut a vin vdd out vdd 0 $top
Cl out 0 50f
.DATA candidates rid width rsk rlk cpf
.ENDDATA
* HSPICE's default 1 nA balance tolerance can accept a false operating point.
.option kcltest=1 itl1=5000 absvdc=1e-10 relvdc=1e-9
.dc Vin 0.25 0.75 0.5 SWEEP DATA=candidates
.measure dc row_id param='rid'
.measure dc vlo find v(out) at=0.25
.measure dc vhi find v(out) at=0.75
.end
