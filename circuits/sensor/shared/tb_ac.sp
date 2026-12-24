* Sensor readout frequency response at zero strain, normalized by VDD.
Vsup vdd 0 'vd'
Vs strain 0 0 AC 1
Rstim strain 0 1meg
Xdut strain out vdd 0 $top
Cl out 0 2p
.DATA candidates rid width rtk rlk av
.ENDDATA
* HSPICE's default 1 nA balance tolerance can accept a false operating point.
.option kcltest=1 itl1=5000 absvdc=1e-10 relvdc=1e-9
.ac dec 1 1meg 100meg SWEEP DATA=candidates
.measure ac row_id param='rid'
.measure ac signal1m find vm(out) at=1meg
.measure ac signal100m find vm(out) at=100meg
.end
