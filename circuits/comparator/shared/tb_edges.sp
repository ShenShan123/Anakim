* Evaluate +0.1 VDD, reset, then evaluate +0.01 VDD. A second copy sees 1 kohm input sources.
Vsup vdd 0 'vd'
Vdiff diff 0 PWL(0 0.1 60n 0.1 61n 0.01)
Ep ip 0 vol='vd*(0.5+0.5*v(diff))'
Em im 0 vol='vd*(0.5-0.5*v(diff))'
Vrst rst 0 PWL(0 'vd' 10n 'vd' 10.2n 0 50n 0 50.2n 'vd' 80n 'vd' 80.2n 0)
Xdut ip im rst op om vdd 0 $top
Cp op 0 10f
Cm om 0 10f
Rp ip kp 1k
Rm im km 1k
Xkick kp km rst qp qm vdd 0 $top
Cqp qp 0 10f
Cqm qm 0 10f
.DATA candidates rid width rtk rlk cff
.ENDDATA
.option runlvl=5 delmax=0.2n
.tran 0.05n 130n SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran large_s trig at=10.1n targ v(op,om) val='0.25*vd' rise=1 td=10n
.measure tran small_s trig at=80.1n targ v(op,om) val='0.25*vd' rise=1 td=80n
.measure tran reset_s trig at=50.1n targ v(op,om) val='0.01*vd' fall=1 td=50n
.measure tran kick_hi max v(kp,ip) from=9n to=50n
.measure tran kick_lo min v(kp,ip) from=9n to=50n
.end
