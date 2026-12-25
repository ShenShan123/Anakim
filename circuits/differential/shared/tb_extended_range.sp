* Extend the transfer sweep from 0.4 to 0.6 VDD at the same common mode.
Vsup vdd 0 'vd'
Vcm cm 0 '0.7*vd'
Vs s 0 0
Ep ip cm s 0 '0.5*vd'
Em im cm 0 s '0.5*vd'
Xdut ip im op om vdd 0 $top
.DATA candidates rid width rtk rlk
.ENDDATA
.option kcltest=1 itl1=5000 absvdc=1e-10 relvdc=1e-9 dv=0.1
.dc Vs POI 4 0.001 0.4 0.5 0.6 SWEEP DATA=candidates
.measure dc row_id param='rid'
.measure dc pos1 find v(op,om) at=0.001
.measure dc pos400 find v(op,om) at=0.4
.measure dc pos500 find v(op,om) at=0.5
.measure dc pos600 find v(op,om) at=0.6
.end
