* Static readout across the original strain range.
Vsup vdd 0 'vd'
Vs strain 0 0
Rstim strain 0 1meg
Xdut strain out vdd 0 $top
.DATA candidates rid width rtk rlk av
.ENDDATA
* HSPICE's default 1 nA balance tolerance can accept a false operating point.
.option kcltest=1 itl1=5000 absvdc=1e-10 relvdc=1e-9
.dc Vs -0.01 0.01 0.001 SWEEP DATA=candidates
.measure dc row_id param='rid'
.measure dc s0 find v(out) at=-0.01
.measure dc s1 find v(out) at=-0.009
.measure dc s2 find v(out) at=-0.008
.measure dc s3 find v(out) at=-0.007
.measure dc s4 find v(out) at=-0.006
.measure dc s5 find v(out) at=-0.005
.measure dc s6 find v(out) at=-0.004
.measure dc s7 find v(out) at=-0.003
.measure dc s8 find v(out) at=-0.002
.measure dc s9 find v(out) at=-0.001
.measure dc s10 find v(out) at=0
.measure dc s11 find v(out) at=0.001
.measure dc s12 find v(out) at=0.002
.measure dc s13 find v(out) at=0.003
.measure dc s14 find v(out) at=0.004
.measure dc s15 find v(out) at=0.005
.measure dc s16 find v(out) at=0.006
.measure dc s17 find v(out) at=0.007
.measure dc s18 find v(out) at=0.008
.measure dc s19 find v(out) at=0.009
.measure dc s20 find v(out) at=0.01
.end
