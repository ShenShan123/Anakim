* Longer window after the original 50 ns supply ramp.
Vsup vdd 0 PWL(0 0 50n 'vd')
Xdut out vdd 0 $top
Rload out 0 10meg
.DATA candidates rid biasw branch rbk kptat
.ENDDATA
.option runlvl=5
.tran 5n 10u SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran final avg v(out) from=9u to=10u
.measure tran below when v(out)='0.99*final' cross=last
.measure tran above when v(out)='1.01*final' cross=last
.end
