* Differential DC transfer with output clamped at half supply
Xota ip im out bias vdd 0 ota_5t
Vsup vdd 0 'vd'
Vbias bias 0 'vd*vb'
Vout out 0 'vd*0.5'
Vcm cm 0 'vd*0.65'
Vdiff diff 0 0
Ep ip cm diff 0 0.5
Em im cm diff 0 -0.5
.DATA candidates rid inp mir tail vb
.ENDDATA
.DC Vdiff -1m 1m 1m SWEEP DATA=candidates
.measure dc row_id param='rid'
.measure dc i_lo find i(Vout) at=-1m
.measure dc i_hi find i(Vout) at=1m
.measure dc i_vdd find i(Vsup) at=0
.end
