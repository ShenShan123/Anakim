* Reference against supply, from zero to nominal.
Vs s 0 1
Erail vdd 0 s 0 'vd'
Xdut out vdd 0 $top
Rload out 0 10meg
.DATA candidates rid biasw branch rbk kptat
.ENDDATA
* HSPICE's default 1 nA balance tolerance can accept a false operating point.
.option kcltest=1 itl1=5000 absvdc=1e-10 relvdc=1e-9
.dc Vs 0 1 0.05 SWEEP DATA=candidates
.measure dc row_id param='rid'
.measure dc s0 find v(out) at=0
.measure dc s1 find v(out) at=0.05
.measure dc s2 find v(out) at=0.1
.measure dc s3 find v(out) at=0.15
.measure dc s4 find v(out) at=0.2
.measure dc s5 find v(out) at=0.25
.measure dc s6 find v(out) at=0.3
.measure dc s7 find v(out) at=0.35
.measure dc s8 find v(out) at=0.4
.measure dc s9 find v(out) at=0.45
.measure dc s10 find v(out) at=0.5
.measure dc s11 find v(out) at=0.55
.measure dc s12 find v(out) at=0.6
.measure dc s13 find v(out) at=0.65
.measure dc s14 find v(out) at=0.7
.measure dc s15 find v(out) at=0.75
.measure dc s16 find v(out) at=0.8
.measure dc s17 find v(out) at=0.85
.measure dc s18 find v(out) at=0.9
.measure dc s19 find v(out) at=0.95
.measure dc s20 find v(out) at=1
.end
