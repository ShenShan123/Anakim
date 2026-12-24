* Readout bandwidth and strain-referred noise at zero strain. The readout is noiseless.
Vsup vdd 0 'vd'
Vs strain 0 0 AC 1
Rstim strain 0 1meg
Xdut strain out vdd 0 $top
Cl out 0 2p
.DATA candidates rid width rtk rlk av
.ENDDATA
* HSPICE's default 1 nA balance tolerance can accept a false operating point.
.option kcltest=1 itl1=5000 absvdc=1e-10 relvdc=1e-9
.ac dec 12 1 1e12 SWEEP DATA=candidates
.noise v(out) Vs listfreq=none
.measure ac row_id param='rid'
.measure ac gain0 find vdb(out) at=1
.measure ac bw_hz when vdb(out)='gain0-3.01029995664' fall=1
.measure ac noise1k find inoise at=1k
.measure ac noise1m find inoise at=1meg
.end
