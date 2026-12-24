* End-to-end sensor sensitivity at +/-1% strain.
Vsup vdd 0 'vd'
Vs strain 0 0
Rstim strain 0 1meg
Xdut strain out vdd 0 $top
.DATA candidates rid width rtk rlk av
.ENDDATA
* HSPICE's default 1 nA balance tolerance can accept a false operating point.
.option kcltest=1 itl1=5000 absvdc=1e-10 relvdc=1e-9
.dc Vs -0.01 0.01 0.02 SWEEP DATA=candidates
.measure dc row_id param='rid'
.measure dc vlo find v(out) at=-0.01
.measure dc vhi find v(out) at=0.01
.end
