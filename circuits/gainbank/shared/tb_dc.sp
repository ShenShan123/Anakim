* gainbank transfer, load sensitivity and rail current
Vsup vdd 0 'vd'
Vaxis t 0 0
Edrive vin 0 vol='vd*(0.25+0.125*(min(v(t),4)-2*min(1,max(0,v(t)-4))))'
Esignal a 0 vol='vd*(0.7-0.4*max(0,v(t)-5))'
Xdut vin a out vdd 0 $top
Rmeter out 0 100000
Gextra out 0 cur='v(out)*max(0,1-abs(v(t)-5))/100000'
.DATA candidates rid width mir rk
.ENDDATA
.option kcltest=1 itl1=300 absvdc=1e-10 relvdc=1e-9 dv=0.1
.dc Vaxis 0 6 1 SWEEP DATA=candidates
.measure dc row_id param='rid'
.measure dc vminput find v(out) at=0
.measure dc i_minus find i(Vsup) at=0
.measure dc vq1 find v(out) at=1
.measure dc i_q1 find i(Vsup) at=1
.measure dc vcenter find v(out) at=2
.measure dc i_center find i(Vsup) at=2
.measure dc vq3 find v(out) at=3
.measure dc i_q3 find i(Vsup) at=3
.measure dc vpinput find v(out) at=4
.measure dc i_plus find i(Vsup) at=4
.measure dc vload find v(out) at=5
.measure dc i_load find i(Vsup) at=5
.measure dc vsignal find v(out) at=6
.end
