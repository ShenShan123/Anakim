* Select 0.2 then 0.8 VDD, then pass a 1 MHz tone of 0.25 VDD peak at midrail. Sample its second period.
.option runlvl=6
Vsup vdd 0 'vd'
Va a 0 '0.2*vd'
Vsel sel 0 PWL(0 0 10n 0 10.2n 'vd')
Vlevel level 0 PWL(0 0.8 500n 0.8 510n 0.5)
Vtone tone 0 SIN(0 0.25 1meg 600n)
Eb b 0 vol='vd*(v(level)+v(tone))'
Xdut a b sel out vdd 0 $top
Cl out 0 50f
.DATA candidates rid width rsk rlk cpf
.ENDDATA
.option delmax=10n
.tran 0.1n 2.6u SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran final avg v(out) from=450n to=500n
.measure tran below when v(out)='final-0.01*vd' cross=last from=10n to=500n
.measure tran above when v(out)='final+0.01*vd' cross=last from=10n to=500n
.measure tran s0 find v(out) at=1600n
.measure tran s1 find v(out) at=1631.25n
.measure tran s2 find v(out) at=1662.5n
.measure tran s3 find v(out) at=1693.75n
.measure tran s4 find v(out) at=1725n
.measure tran s5 find v(out) at=1756.25n
.measure tran s6 find v(out) at=1787.5n
.measure tran s7 find v(out) at=1818.75n
.measure tran s8 find v(out) at=1850n
.measure tran s9 find v(out) at=1881.25n
.measure tran s10 find v(out) at=1912.5n
.measure tran s11 find v(out) at=1943.75n
.measure tran s12 find v(out) at=1975n
.measure tran s13 find v(out) at=2006.25n
.measure tran s14 find v(out) at=2037.5n
.measure tran s15 find v(out) at=2068.75n
.measure tran s16 find v(out) at=2100n
.measure tran s17 find v(out) at=2131.25n
.measure tran s18 find v(out) at=2162.5n
.measure tran s19 find v(out) at=2193.75n
.measure tran s20 find v(out) at=2225n
.measure tran s21 find v(out) at=2256.25n
.measure tran s22 find v(out) at=2287.5n
.measure tran s23 find v(out) at=2318.75n
.measure tran s24 find v(out) at=2350n
.measure tran s25 find v(out) at=2381.25n
.measure tran s26 find v(out) at=2412.5n
.measure tran s27 find v(out) at=2443.75n
.measure tran s28 find v(out) at=2475n
.measure tran s29 find v(out) at=2506.25n
.measure tran s30 find v(out) at=2537.5n
.measure tran s31 find v(out) at=2568.75n
.end
