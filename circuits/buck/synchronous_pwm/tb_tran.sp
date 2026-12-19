* Startup under a 2 kohm load. Observe five complete periods.
Xbuck out vdd 0 synchronous_pwm
Vsup vdd 0 PWL(0 0 100n 'vd')
Rload out 0 2k
.DATA candidates rid highw loww luh cpf gainfb
.ENDDATA
.tran 1n 2.5u SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran avg_v avg v(out) from=2u to=2.5u
.measure tran low_v min v(out) from=2u to=2.5u
.measure tran high_v max v(out) from=2u to=2.5u
.measure tran rms_v rms v(out) from=2u to=2.5u
.measure tran sw_lo min v(xbuck.sw) from=2u to=2.5u
.measure tran sw_hi max v(xbuck.sw) from=2u to=2.5u
.measure tran cy1_v avg v(out) from=2u to=2.1u
.measure tran cy2_v avg v(out) from=2.1u to=2.2u
.measure tran cy3_v avg v(out) from=2.2u to=2.3u
.measure tran cy4_v avg v(out) from=2.3u to=2.4u
.measure tran cy5_v avg v(out) from=2.4u to=2.5u
.measure tran i_vdd avg i(Vsup) from=2u to=2.5u
.end
