* Loaded OTA, differential input switches from -1 to +1 mV around 0.65 VDD.
Vsup vdd 0 'vd'
Vbias bias 0 'vd*vb'
Vcm cm 0 'vd*0.65'
Vdiff diff 0 PWL(0 -1m 0.5n -1m 0.6n 1m)
Ep ip cm diff 0 0.5
Em im cm diff 0 -0.5
Vmid mid 0 'vd*0.5'
Rload out mid 1k
Cload out 0 0.5p
Xdut ip im out bias vdd 0 $top
.DATA candidates rid inp mir tail vb minp mmir mtail
.ENDDATA
.option delmax=0.1n
.tran 0.1n 3n SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran pre_v find v(out) at=0.4n
.measure tran post_v find v(out) at=3n
.end
