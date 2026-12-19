* Target 0.70 VDD. Ramp supply, then increase load conductance.
Xldo ref out bias vdd 0 pmos_feedback
Vsup vdd 0 PWL(0 0 50n 'vd')
Eref ref 0 vdd 0 0.56
Ebias bias 0 vdd 0 'vb'
Rload out 0 200k
Cload out 0 5p
Vstep load 0 PWL(0 0 1u 0 1.01u 1)
Gload out 0 cur='v(out)*v(load)/100k'
.DATA candidates rid inp mir tail drive vb ccpf
.ENDDATA
.tran 10n 2u SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran before_v avg v(out) from=800n to=990n
.measure tran after_v avg v(out) from=1.8u to=2u
.measure tran low_v min v(out) from=1.8u to=2u
.measure tran high_v max v(out) from=1.8u to=2u
.measure tran dip_v min v(out) from=1u to=1.8u
.measure tran i_vdd avg i(Vsup) from=1.8u to=2u
.end
