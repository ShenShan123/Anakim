* PLL charge pump. 10 ns UP, DOWN and simultaneous pulses into a midrail current meter.
Vsup vdd 0 'vd'
Vclamp out 0 'vd/2'
Vup up 0 PWL(0 0 5n 0 5.1n 'vd' 15n 'vd' 15.1n 0 35n 0 35.1n 'vd' 45n 'vd' 45.1n 0)
Vdn dn 0 PWL(0 0 20n 0 20.1n 'vd' 30n 'vd' 30.1n 0 35n 0 35.1n 'vd' 45n 'vd' 45.1n 0)
Eu ub 0 vol='vd-v(up)'
Ed db 0 vol='vd-v(dn)'
Xp up dn ub db out vdd 0 $top
.DATA candidates rid inp mir tail
.ENDDATA
.option runlvl=5
.tran 20p 50n SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran i_up avg i(Vclamp) from=12n to=15n
.measure tran i_down avg i(Vclamp) from=27n to=30n
.measure tran i_off avg i(Vclamp) from=2n to=5n
.measure tran i_both avg i(Vclamp) from=42n to=45n
.measure tran i_after avg i(Vclamp) from=48n to=50n
.measure tran i_sup avg i(Vsup) from=0 to=50n
.measure tran i_up_mean avg i(Vclamp) from=5n to=15n
.measure tran i_down_mean avg i(Vclamp) from=20n to=30n
.end
