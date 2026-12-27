* Independent copies at 0.25 and 0.75 VDD. A 100 ps startup pulse injects differential charge.
Vslo raillo 0 'vd'
Vctrllo ctrllo 0 '0.25*vd'
Xlo ctrllo oplo omlo raillo 0 $top
Ilo oplo omlo PWL(0 0 1n 0 1.01n 100u 1.11n 100u 1.12n 0)
Rloadlo oplo omlo 10meg
Edifflo outlo 0 oplo omlo 1
Vshi railhi 0 'vd'
Vctrlhi ctrlhi 0 '0.75*vd'
Xhi ctrlhi ophi omhi railhi 0 $top
Ihi ophi omhi PWL(0 0 1n 0 1.01n 100u 1.11n 100u 1.12n 0)
Rloadhi ophi omhi 10meg
Ediffhi outhi 0 ophi omhi 1
.DATA candidates rid width mir vb
.ENDDATA
.option runlvl=5 delmax=5p
.tran 5p 120n SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran i_lo avg i(Vslo) from=80n to=120n
.measure tran max_lo max v(outlo) from=80n to=120n
.measure tran min_lo min v(outlo) from=80n to=120n
.measure tran rms_lo rms v(outlo) from=80n to=120n
.measure tran early_lo rms v(outlo) from=40n to=80n
.measure tran cycles_lo_s trig v(outlo) val=0 rise=1 td=80n targ v(outlo) val=0 rise=11 td=80n
.measure tran i_hi avg i(Vshi) from=80n to=120n
.measure tran max_hi max v(outhi) from=80n to=120n
.measure tran min_hi min v(outhi) from=80n to=120n
.measure tran rms_hi rms v(outhi) from=80n to=120n
.measure tran early_hi rms v(outhi) from=40n to=80n
.measure tran cycles_hi_s trig v(outhi) val=0 rise=1 td=80n targ v(outhi) val=0 rise=11 td=80n
.end
