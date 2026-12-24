* Differential step of 0.05 VDD through the filter.
Vsup vdd 0 'vd'
Vcm cm 0 '0.5*vd'
Vdiff diff 0 PWL(0 0 100n 0 101n 1)
Ep ip cm diff 0 '0.025*vd'
Em im cm diff 0 '-0.025*vd'
Xdut ip im op om vdd 0 $top
.DATA candidates rid width gmu cpf damp
.ENDDATA
.option runlvl=5 delmax=5n
.tran 1n 10u SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran final avg v(op,om) from=9.5u to=10u
.measure tran peak max v(op,om) from=100n to=10u
.measure tran below when v(op,om)='0.99*final' cross=last from=100n to=10u
.measure tran above when v(op,om)='1.01*final' cross=last from=100n to=10u
.end
