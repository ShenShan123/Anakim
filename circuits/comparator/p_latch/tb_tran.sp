* p_latch system test
Vsup vdd 0 'vd'
Vip ip 0 PWL(0 '0.45*vd' 12n '0.45*vd' 13n '0.55*vd')
Vim im 0 PWL(0 '0.55*vd' 12n '0.55*vd' 13n '0.45*vd')
Vrst rst 0 PWL(0 'vd' 2n 'vd' 2.2n 0 10n 0 10.2n 'vd' 14n 'vd' 14.2n 0)
Xdut ip im rst op om vdd 0 p_latch
Cp op 0 10f
Cm om 0 10f
.DATA candidates rid width rtk rlk cff
.ENDDATA
.option delmax=0.05n
.tran 0.1n 22n SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran negative_v avg v(op,om) from=9n to=10n
.measure tran reset_v avg v(op,om) from=13.5n to=14n
.measure tran positive_v avg v(op,om) from=21n to=22n
.measure tran tail_v avg v(xdut.tail) from=21n to=22n
.measure tran i_vdd avg i(Vsup) from=0 to=22n
.end
