* Post-step load. Isolate positive rail with ideal fixed reference and bias.
Vsup vdd 0 'vd' AC 1
Vref ref 0 '0.56*vd'
Vbias bias 0 'vb*vd'
Xdut ref out bias vdd 0 $top
Rload out 0 200k
Rstep out 0 100k
Cload out 0 5p
.DATA candidates rid inp mir tail drive vb ccpf
.ENDDATA
* HSPICE's default 1 nA balance tolerance can accept a false operating point.
.option kcltest=1 itl1=5000 absvdc=1e-10 relvdc=1e-9
.ac dec 1 1k 1meg SWEEP DATA=candidates
.measure ac row_id param='rid'
.measure ac rail1k find vdb(out) at=1k
.measure ac rail1m find vdb(out) at=1meg
.end
