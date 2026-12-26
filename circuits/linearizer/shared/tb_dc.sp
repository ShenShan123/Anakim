* Three-point linearizer transfer and supply power
Vsup vdd 0 'vd'
Vaxis t 0 0
Edrive vin 0 vol='vd*(0.65+0.1*v(t))'
Xdut vin out vdd 0 $top
Rmeter out 0 10meg
.DATA candidates rid width mir rk
.ENDDATA
.option kcltest=1 itl1=120 absvdc=1e-10 relvdc=1e-9
.dc Vaxis -1 1 1 SWEEP DATA=candidates
.measure dc row_id param='rid'
.measure dc vminput find v(out) at=-1
.measure dc vcenter find v(out) at=0
.measure dc vpinput find v(out) at=1
.measure dc i_minus find i(Vsup) at=-1
.measure dc i_center find i(Vsup) at=0
.measure dc i_plus find i(Vsup) at=1
.end
