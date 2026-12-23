* Voltage follower DC tracking at mid-step input.
Vsup vdd 0 'vd'
Vbias bias 0 'vb*vd'
Vin vin 0 0
Edrive ip 0 vin 0 'vd'
Xdut ip out out bias vdd 0 $top
.DATA candidates rid inp mir tail drive sink vb ccpf
.ENDDATA
.dc Vin 0.65 0.66 0.01 SWEEP DATA=candidates
.measure dc row_id param='rid'
.measure dc dc_out find v(out) at=0.65
.end
