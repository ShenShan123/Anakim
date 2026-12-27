* Two equal open-circuit tones. Measure coherent in-phase and quadrature averages.
Vsup vdd 0 'vd'
Rs src vin 50
Vfirst src aux sin(0 10m 1meg)
Vsecond aux 0 sin(0 10m 1.1meg)
Vcm cm 0 'vb*vd'
Eip ip cm vin 0 0.5
Eim im cm vin 0 -0.5
$connections
Rload op om 'rk*1k'
Eout out 0 op om 1
.DATA candidates rid width rk vb
.ENDDATA
Vrefas refas 0 sin(0 1 1meg 0 0 0)
Vrefac refac 0 sin(0 1 1meg 0 0 90)
Vrefbs refbs 0 sin(0 1 1.1meg 0 0 0)
Vrefbc refbc 0 sin(0 1 1.1meg 0 0 90)
Vrefims refims 0 sin(0 1 900k 0 0 0)
Vrefimc refimc 0 sin(0 1 900k 0 0 90)
.option runlvl=5 delmax=2n
.tran 2n 20u SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran i_sup avg i(Vsup) from=10u to=20u
.measure tran v_avg avg v(out) from=10u to=20u
.measure tran v_pk max v(out) from=10u to=20u
.measure tran v_lo min v(out) from=10u to=20u
.measure tran v_rms rms v(out) from=10u to=20u
.measure tran q_as avg par('v(out)*v(refas)') from=10u to=20u
.measure tran q_ac avg par('v(out)*v(refac)') from=10u to=20u
.measure tran q_bs avg par('v(out)*v(refbs)') from=10u to=20u
.measure tran q_bc avg par('v(out)*v(refbc)') from=10u to=20u
.measure tran q_ims avg par('v(out)*v(refims)') from=10u to=20u
.measure tran q_imc avg par('v(out)*v(refimc)') from=10u to=20u
.end
