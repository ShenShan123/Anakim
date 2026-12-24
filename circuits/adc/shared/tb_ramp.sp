* Quasi-static 1 ms ramp from zero to VDD. Record the seven code transitions as fractions of the ramp.
Vsup vdd 0 'vd'
Vs s 0 PWL(0 0 1m 1)
Ein vin 0 s 0 'vd'
Xdut vin out vdd 0 $top
Rcode out 0 1meg
.DATA candidates rid width rk slope
.ENDDATA
.option runlvl=5 delmax=1u
.tran 1u 1m SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran t1 when v(out)='0.0625*vd' rise=1
.measure tran t2 when v(out)='0.1875*vd' rise=1
.measure tran t3 when v(out)='0.3125*vd' rise=1
.measure tran t4 when v(out)='0.4375*vd' rise=1
.measure tran t5 when v(out)='0.5625*vd' rise=1
.measure tran t6 when v(out)='0.6875*vd' rise=1
.measure tran t7 when v(out)='0.8125*vd' rise=1
.end
