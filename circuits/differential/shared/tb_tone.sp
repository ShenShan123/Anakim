* Differential step of 0.02 VDD, then a 1 MHz tone of 0.01 VDD peak. Sample its second period.
.option runlvl=6
Vsup vdd 0 'vd'
Vcm cm 0 '0.7*vd'
Vpulse diff_a 0 PWL(0 -0.01 10n -0.01 10.1n 0.01 500n 0.01 510n 0)
Vtone diff_b 0 SIN(0 0.01 1meg 600n)
Ep ip cm vol='0.5*vd*(v(diff_a)+v(diff_b))'
Em im cm vol='-0.5*vd*(v(diff_a)+v(diff_b))'
Xdut ip im op om vdd 0 $top
Cp op 0 500f
Cm om 0 500f
.DATA candidates rid width rtk rlk
.ENDDATA
.option delmax=3n
.tran 0.1n 2.6u SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran initial avg v(op,om) from=5n to=9.9n
.measure tran final avg v(op,om) from=450n to=500n
.measure tran below when v(op,om)='final-0.01*abs(final-initial)' cross=last from=10n to=500n
.measure tran above when v(op,om)='final+0.01*abs(final-initial)' cross=last from=10n to=500n
.measure tran s0 find v(op,om) at=1600n
.measure tran s1 find v(op,om) at=1631.25n
.measure tran s2 find v(op,om) at=1662.5n
.measure tran s3 find v(op,om) at=1693.75n
.measure tran s4 find v(op,om) at=1725n
.measure tran s5 find v(op,om) at=1756.25n
.measure tran s6 find v(op,om) at=1787.5n
.measure tran s7 find v(op,om) at=1818.75n
.measure tran s8 find v(op,om) at=1850n
.measure tran s9 find v(op,om) at=1881.25n
.measure tran s10 find v(op,om) at=1912.5n
.measure tran s11 find v(op,om) at=1943.75n
.measure tran s12 find v(op,om) at=1975n
.measure tran s13 find v(op,om) at=2006.25n
.measure tran s14 find v(op,om) at=2037.5n
.measure tran s15 find v(op,om) at=2068.75n
.measure tran s16 find v(op,om) at=2100n
.measure tran s17 find v(op,om) at=2131.25n
.measure tran s18 find v(op,om) at=2162.5n
.measure tran s19 find v(op,om) at=2193.75n
.measure tran s20 find v(op,om) at=2225n
.measure tran s21 find v(op,om) at=2256.25n
.measure tran s22 find v(op,om) at=2287.5n
.measure tran s23 find v(op,om) at=2318.75n
.measure tran s24 find v(op,om) at=2350n
.measure tran s25 find v(op,om) at=2381.25n
.measure tran s26 find v(op,om) at=2412.5n
.measure tran s27 find v(op,om) at=2443.75n
.measure tran s28 find v(op,om) at=2475n
.measure tran s29 find v(op,om) at=2506.25n
.measure tran s30 find v(op,om) at=2537.5n
.measure tran s31 find v(op,om) at=2568.75n
.end
