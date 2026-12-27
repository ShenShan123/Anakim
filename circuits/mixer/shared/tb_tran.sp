* Two equal open-circuit tones. Measure coherent in-phase and quadrature averages.
Vsup vdd 0 'vd'
Rs src vin 50
Vfirst src aux sin(0 10m 1g)
Vsecond aux 0 sin(0 10m 1.1g)
Vcm cm 0 '0.55*vd'
Eip ip cm vin 0 0.5
Eim im cm vin 0 -0.5
Vlo a 0 sin('0.75*vd' '0.25*vd' 700meg)
Ebar b 0 vol='1.5*vd-v(a)'
Xdut ip im a b op om vdd 0 $top
Rload op om 10k
Eout out 0 op om 1
.DATA candidates rid width mir vb
.ENDDATA
Vrefas refas 0 sin(0 1 300meg 0 0 0)
Vrefac refac 0 sin(0 1 300meg 0 0 90)
Vrefbs refbs 0 sin(0 1 400meg 0 0 0)
Vrefbc refbc 0 sin(0 1 400meg 0 0 90)
Vrefims refims 0 sin(0 1 200meg 0 0 0)
Vrefimc refimc 0 sin(0 1 200meg 0 0 90)
Vreflos reflos 0 sin(0 1 700meg 0 0 0)
Vrefloc refloc 0 sin(0 1 700meg 0 0 90)
Vrefrfs refrfs 0 sin(0 1 1g 0 0 0)
Vrefrfc refrfc 0 sin(0 1 1g 0 0 90)
.option runlvl=5 delmax=4p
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
.measure tran q_los avg par('v(out)*v(reflos)') from=40n to=60n
.measure tran q_loc avg par('v(out)*v(refloc)') from=40n to=60n
.measure tran q_rfs avg par('v(out)*v(refrfs)') from=40n to=60n
.measure tran q_rfc avg par('v(out)*v(refrfc)') from=40n to=60n
.end
