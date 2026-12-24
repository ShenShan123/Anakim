* Steady state at 2 kohm, then a second 2 kohm branch at 4 us. Ten and five-cycle windows.
Vsup vdd 0 PWL(0 0 100n 'vd')
Xdut out vdd 0 $top
Rload out 0 2k
Vstep load 0 PWL(0 0 4u 0 4.01u 1)
Gload out 0 cur='v(out)*v(load)/2k'
.DATA candidates rid highw loww luh cpf gainfb
.ENDDATA
.option runlvl=5
.tran 1n 7u SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran light avg v(out) from=3u to=4u
.measure tran rms_v rms v(out) from=3u to=4u
.measure tran i_in avg i(Vsup) from=3u to=4u
.measure tran heavy avg v(out) from=6.5u to=7u
.measure tran dip min v(out) from=4u to=7u
.measure tran floor min v(out) from=3u to=4u
.measure tran ceiling max v(out) from=3u to=4u
.measure tran rise_at when v(out)='0.95*light' rise=1
.end
