* tg_mux system test
Vsup vdd 0 'vd'
Va a 0 '0.2*vd'
Vb b 0 '0.8*vd'
Vsel sel 0 PWL(0 0 2n 0 2.2n 'vd' 12n 'vd' 12.2n 0)
Xdut a b sel out vdd 0 tg_mux
Cl out 0 50f
.DATA candidates rid width rsk rlk cpf
.ENDDATA
.option delmax=0.1n
.tran 0.1n 22n SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran before_v avg v(out) from=1n to=2n
.measure tran branch_v avg v(xdut.sb) from=11n to=12n
.measure tran high_v avg v(out) from=11n to=12n
.measure tran low_v avg v(out) from=21n to=22n
.measure tran i_vdd avg i(Vsup) from=0 to=22n
.end
