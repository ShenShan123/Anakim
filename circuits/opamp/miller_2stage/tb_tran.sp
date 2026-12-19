* Voltage follower. Step input from 60% to 70% supply.
Xamp vin out out bias vdd 0 miller_2stage
Vsup vdd 0 'vd'
Vbias bias 0 'vb*vd'
Vin vin 0 PWL(0 '0.60*vd' 100n '0.60*vd' 105n '0.70*vd')
Cload out 0 0.5p
.DATA candidates rid inp mir tail drive sink vb ccpf
.ENDDATA
.tran 2n 600n SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran before_v avg v(out) from=50n to=95n
.measure tran after_v avg v(out) from=500n to=600n
.measure tran low_v min v(out) from=500n to=600n
.measure tran high_v max v(out) from=500n to=600n
.measure tran i_vdd avg i(Vsup) from=500n to=600n
.end
