* Selected switch with a forced 10 mV drop at midrail. The meter sees only the path current.
Vsup vdd 0 'vd'
Va a 0 '0.5*vd'
Vs s 0 0.5
Eb drive 0 s 0 'vd'
Vmeter drive b 0
Eout out 0 vol='v(b)-10m'
Xdut a b vdd out vdd 0 $top
.DATA candidates rid width rsk rlk cpf
.ENDDATA
* HSPICE's default 1 nA balance tolerance can accept a false operating point.
.option kcltest=1 itl1=5000 absvdc=1e-10 relvdc=1e-9
.dc Vs 0.5 0.75 0.25 SWEEP DATA=candidates
.measure dc row_id param='rid'
.measure dc i_path find i(Vmeter) at=0.5
.end
