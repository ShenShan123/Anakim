* Coherent near-Nyquist tone, 13 cycles in 32 samples at 50 MS/s, then full-scale code steps.
Vsup vdd 0 'vd'
Vtone tone 0 SIN(0.5 0.499 20.3125meg)
Vstep step 0 PWL(0 0.0625 800n 0.0625 801n 0.9375 1u 0.9375 1.001u 0.0625)
Vsel sel 0 PWL(0 0 690n 0 691n 1)
Ein vin 0 vol='vd*((1-v(sel))*v(tone)+v(sel)*v(step))'
Xdut vin out vdd 0 $top
Rcode out 0 1meg
.DATA candidates rid width rk slope
.ENDDATA
.option runlvl=5 delmax=0.5n
.tran 0.1n 1.2u SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran up_s trig at=800.5n targ v(out) val='0.8125*vd' rise=1 td=800n
.measure tran down_s trig at=1000.5n targ v(out) val='0.0625*vd' fall=1 td=1u
.measure tran s0 find v(out) at=50n
.measure tran s1 find v(out) at=70n
.measure tran s2 find v(out) at=90n
.measure tran s3 find v(out) at=110n
.measure tran s4 find v(out) at=130n
.measure tran s5 find v(out) at=150n
.measure tran s6 find v(out) at=170n
.measure tran s7 find v(out) at=190n
.measure tran s8 find v(out) at=210n
.measure tran s9 find v(out) at=230n
.measure tran s10 find v(out) at=250n
.measure tran s11 find v(out) at=270n
.measure tran s12 find v(out) at=290n
.measure tran s13 find v(out) at=310n
.measure tran s14 find v(out) at=330n
.measure tran s15 find v(out) at=350n
.measure tran s16 find v(out) at=370n
.measure tran s17 find v(out) at=390n
.measure tran s18 find v(out) at=410n
.measure tran s19 find v(out) at=430n
.measure tran s20 find v(out) at=450n
.measure tran s21 find v(out) at=470n
.measure tran s22 find v(out) at=490n
.measure tran s23 find v(out) at=510n
.measure tran s24 find v(out) at=530n
.measure tran s25 find v(out) at=550n
.measure tran s26 find v(out) at=570n
.measure tran s27 find v(out) at=590n
.measure tran s28 find v(out) at=610n
.measure tran s29 find v(out) at=630n
.measure tran s30 find v(out) at=650n
.measure tran s31 find v(out) at=670n
.end
