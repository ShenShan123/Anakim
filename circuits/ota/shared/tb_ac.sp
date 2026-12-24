* Balanced input. Inductors clamp DC output only, as in the gm bench.
Vsup vdd 0 'vd'
Vripple rail 0 'vd' AC 1
Vbias bias 0 'vd*vb'
Vcm cm 0 'vd*0.65'
Vp ip cm 0 AC 0.5
Vn im cm 0 AC 0.5 180
Vmid mid 0 'vd*0.5'
Lone out mid 1e12
Ltwo ripple mid 1e12
Cone out 0 0.5p
Ctwo ripple 0 0.5p
Xsignal ip im out bias vdd 0 $top
Xrail cm cm ripple bias rail 0 $top
.DATA candidates rid inp mir tail vb minp mmir mtail
.ENDDATA
* HSPICE's default 1 nA balance tolerance can accept a false operating point.
.option kcltest=1 itl1=5000 absvdc=1e-10 relvdc=1e-9
.ac dec 12 1 1e12 SWEEP DATA=candidates
.measure ac row_id param='rid'
.measure ac gain_db find vdb(out) at=1
.measure ac gain1k find vdb(out) at=1k
.measure ac rail1k find vdb(ripple) at=1k
.measure ac bw_hz when vdb(out)='gain_db-3.01029995664' fall=1
.measure ac unity_hz when vdb(out)=0 fall=1
.end
