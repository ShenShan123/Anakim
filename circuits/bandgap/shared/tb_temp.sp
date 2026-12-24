* Box temperature coefficient at the fixed process corner of the nominal condition.
Vsup vdd 0 'vd'
Xdut out vdd 0 $top
Rload out 0 10meg
.DATA candidates rid biasw branch rbk kptat
.ENDDATA
* HSPICE's default 1 nA balance tolerance can accept a false operating point.
.option kcltest=1 itl1=5000 absvdc=1e-10 relvdc=1e-9
.dc temp -40 125 15 SWEEP DATA=candidates
.measure dc row_id param='rid'
.measure dc ref_max max v(out)
.measure dc ref_min min v(out)
.measure dc ref_mean avg v(out)
.end
