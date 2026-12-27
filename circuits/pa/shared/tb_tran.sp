* Two equal open-circuit tones. Measure coherent in-phase and quadrature averages.
Vsup vdd 0 'vd'
Vfirst src aux sin(0 50m 1g)
Vsecond aux 0 sin(0 50m 1.1g)
Vcm cm 0 '0'
Eip injp cm src 0 0.5
Eim injm cm src 0 -0.5
Rpos injp ip 25
Rneg injm im 25
Xdut ip im op om vdd 0 $top
Rcm op 0 1k
Rload op om 50
Eout out 0 op om 1
.DATA candidates rid width mir vb
.ENDDATA
Vrefas refas 0 sin(0 1 1g 0 0 0)
Vrefac refac 0 sin(0 1 1g 0 0 90)
Vrefbs refbs 0 sin(0 1 1.1g 0 0 0)
Vrefbc refbc 0 sin(0 1 1.1g 0 0 90)
Vrefims refims 0 sin(0 1 900meg 0 0 0)
Vrefimc refimc 0 sin(0 1 900meg 0 0 90)
.option method=gear runlvl=5 delmax=2p
.tran 4p 60n SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran i_sup avg i(Vsup) from=40n to=60n
.measure tran v_avg avg v(out) from=40n to=60n
.measure tran v_pk max v(out) from=40n to=60n
.measure tran v_lo min v(out) from=40n to=60n
.measure tran v_rms rms v(out) from=40n to=60n
.measure tran q_as avg par('v(out)*v(refas)') from=40n to=60n
.measure tran q_ac avg par('v(out)*v(refac)') from=40n to=60n
.measure tran q_bs avg par('v(out)*v(refbs)') from=40n to=60n
.measure tran q_bc avg par('v(out)*v(refbc)') from=40n to=60n
.measure tran q_ims avg par('v(out)*v(refims)') from=40n to=60n
.measure tran q_imc avg par('v(out)*v(refimc)') from=40n to=60n
.end
