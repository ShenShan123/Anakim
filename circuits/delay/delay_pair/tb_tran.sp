* delay_pair system test
Vsup vdd 0 'vd'
Vin vin 0 PWL(0 0 2n 0 2.2n 'vd' 12n 'vd' 12.2n 0)
Xdut vin out vdd 0 delay_pair
Cl out 0 20f
.DATA candidates rid width rk cff outff
.ENDDATA
.option delmax=0.05n
.tran 0.1n 22n SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran rise_mean_v avg v(out) from=2n to=12n
.measure tran fall_mean_v avg v(out) from=12n to=22n
.measure tran internal_v avg v(xdut.tap) from=11n to=12n
.measure tran high_v avg v(out) from=11n to=12n
.measure tran low_v avg v(out) from=21n to=22n
.measure tran i_vdd avg i(Vsup) from=2n to=22n
.end
