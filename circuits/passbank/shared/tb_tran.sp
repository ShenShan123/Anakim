* Increase output conductance from 5 to 15 uS. Reference at 0.56 VDD.
Vsup vdd 0 'vd'
Vref ref 0 'vd*0.56'
Vstep load 0 PWL(0 0 100n 0 101n 1)
Gstep out 0 cur='v(out)*v(load)/100k'
Rload out 0 200k
Cload out 0 5p
$connections
.DATA candidates rid width mir vb
.ENDDATA
.option runlvl=5 delmax=1n
.tran 1n 500n SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran v_pre avg v(out) from=70n to=95n
.measure tran v_post avg v(out) from=450n to=500n
.measure tran v_early avg v(out) from=200n to=240n
.measure tran v_bottom min v(out) from=100n to=500n
.measure tran v_top max v(out) from=100n to=500n
.measure tran v_min min v(out) from=450n to=500n
.measure tran v_max max v(out) from=450n to=500n
.measure tran i_pre avg i(Vsup) from=70n to=95n
.measure tran i_post avg i(Vsup) from=450n to=500n
.measure tran p_avg avg par('-v(vdd)*i(Vsup)') from=0 to=500n
.end
