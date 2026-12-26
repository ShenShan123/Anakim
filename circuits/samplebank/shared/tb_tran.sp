* Complementary sampling clocks. Hold across both measurement windows.
Vsup vdd 0 'vd'
Vin vin 0 PWL(0 '0.25*vd' 100n '0.25*vd' 101n '0.75*vd')
Vclk clk 0 PWL(0 'vd' 50n 'vd' 51n 0 120n 0 121n 'vd' 350n 'vd' 351n 0)
Ebar bar 0 vol='vd-v(clk)'
Cload out 0 100f
Rload out 0 1g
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
