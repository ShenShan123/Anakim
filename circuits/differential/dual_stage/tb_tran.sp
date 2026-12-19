* dual_stage system test
Vsup vdd 0 'vd'
Vip ip 0 PWL(0 '0.695*vd' 300n '0.695*vd' 305n '0.705*vd')
Vim im 0 PWL(0 '0.705*vd' 300n '0.705*vd' 305n '0.695*vd')
Xdut ip im op om vdd 0 dual_stage
Cp op 0 500f
Cm om 0 500f
.DATA candidates rid width rtk rlk
.ENDDATA
.option delmax=0.5n
.tran 1n 600n SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran stage_v avg v(xdut.a,xdut.b) from=500n to=600n
.measure tran before_v avg v(op,om) from=200n to=300n
.measure tran after_v avg v(op,om) from=500n to=600n
.measure tran pos_v avg v(op) from=500n to=600n
.measure tran neg_v avg v(om) from=500n to=600n
.measure tran i_vdd avg i(Vsup) from=500n to=600n
.end
