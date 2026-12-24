* Clamped transconductance and supply current. The same circuit as ota_5t/tb_dc.sp with a strict operating point.
Vsup vdd 0 'vd'
Vbias bias 0 'vd*vb'
Vcm cm 0 'vd*0.65'
Vdiff diff 0 0
Ep ip cm diff 0 0.5
Em im cm diff 0 -0.5
Vout out 0 'vd*0.5'
Xdut ip im out bias vdd 0 $top
.DATA candidates rid inp mir tail vb minp mmir mtail
.ENDDATA
* HSPICE's default 1 nA balance tolerance can accept a false operating point. A 0.1 V limit on each Newton step keeps
* the stricter solve fast.
.option kcltest=1 itl1=5000 absvdc=1e-10 relvdc=1e-9 dv=0.1
.dc Vdiff -1m 1m 1m SWEEP DATA=candidates
.measure dc row_id param='rid'
.measure dc i_lo find i(Vout) at=-1m
.measure dc i_hi find i(Vout) at=1m
.measure dc i_vdd find i(Vsup) at=0
.end
