* tg_hold system test
Vsup vdd 0 'vd'
Vin vin 0 PWL(0 '0.25*vd' 12n '0.25*vd' 13n '0.75*vd' 32n '0.75*vd' 33n '0.25*vd')
Vtrack track 0 PWL(0 'vd' 10n 'vd' 10.2n 0 20n 0 20.2n 'vd' 30n 'vd' 30.2n 0)
Xdut vin track out vdd 0 tg_hold
Cl out 0 100f
.DATA candidates rid width rsk cpf leakmeg
.ENDDATA
.option delmax=0.1n
.tran 0.1n 40n SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran low_v avg v(out) from=18n to=19n
.measure tran track_v avg v(xdut.mem) from=29n to=30n
.measure tran initial_v avg v(out) from=31n to=32n
.measure tran high_v avg v(out) from=38n to=39n
.measure tran i_vdd avg i(Vsup) from=0 to=40n
.end
