* Active-low codes at 10 MS/s. 13 cycles of a full-scale sine in 32 samples, then steps 0 to 7 and 3 to 4.
Vsup vdd 0 'vd'
V0 b0 0 PWL(0n 'vd' 100n 'vd' 102n 'vd' 200n 'vd' 202n 'vd' 300n 'vd' 302n 0 400n 0 402n 0 500n 0 502n 'vd' 600n 'vd' 602n 0 700n 0 702n 'vd' 800n 'vd' 802n 0 900n 0 902n 'vd' 1000n 'vd' 1002n 0 1100n 0 1102n 'vd' 1200n 'vd' 1202n 0 1300n 0 1302n 0 1400n 0 1402n 'vd' 1500n 'vd' 1502n 'vd' 1600n 'vd' 1602n 0 1700n 0 1702n 0 1800n 0 1802n 0 1900n 0 1902n 'vd' 2000n 'vd' 2002n 'vd' 2100n 'vd' 2102n 0 2200n 0 2202n 'vd' 2300n 'vd' 2302n 0 2400n 0 2402n 'vd' 2500n 'vd' 2502n 0 2600n 0 2602n 'vd' 2700n 'vd' 2702n 0 2800n 0 2802n 'vd' 2900n 'vd' 2902n 'vd' 3000n 'vd' 3002n 0 3100n 0 3102n 0 3200n 0 3202n 'vd' 3300n 'vd' 3302n 'vd' 3400n 'vd' 3402n 0 3500n 0 3502n 0 3600n 0 3602n 0 3700n 0 3702n 0 3800n 0 3802n 0 3900n 0 3902n 0 4000n 0 4002n 0 4100n 0 4102n 0 4200n 0 4202n 'vd' 4300n 'vd' 4302n 'vd' 4400n 'vd' 4402n 'vd' 4500n 'vd' 4502n 'vd' 4600n 'vd')
V1 b1 0 PWL(0n 'vd' 100n 'vd' 102n 0 200n 0 202n 'vd' 300n 'vd' 302n 0 400n 0 402n 'vd' 500n 'vd' 502n 'vd' 600n 'vd' 602n 'vd' 700n 'vd' 702n 'vd' 800n 'vd' 802n 0 900n 0 902n 'vd' 1000n 'vd' 1002n 'vd' 1100n 'vd' 1102n 'vd' 1200n 'vd' 1202n 'vd' 1300n 'vd' 1302n 0 1400n 0 1402n 'vd' 1500n 'vd' 1502n 0 1600n 0 1602n 0 1700n 0 1702n 'vd' 1800n 'vd' 1802n 0 1900n 0 1902n 'vd' 2000n 'vd' 2002n 0 2100n 0 2102n 0 2200n 0 2202n 0 2300n 0 2302n 0 2400n 0 2402n 'vd' 2500n 'vd' 2502n 0 2600n 0 2602n 0 2700n 0 2702n 0 2800n 0 2802n 0 2900n 0 2902n 'vd' 3000n 'vd' 3002n 0 3100n 0 3102n 'vd' 3200n 'vd' 3202n 'vd' 3300n 'vd' 3302n 'vd' 3400n 'vd' 3402n 0 3500n 0 3502n 0 3600n 0 3602n 0 3700n 0 3702n 0 3800n 0 3802n 0 3900n 0 3902n 0 4000n 0 4002n 0 4100n 0 4102n 0 4200n 0 4202n 'vd' 4300n 'vd' 4302n 'vd' 4400n 'vd' 4402n 'vd' 4500n 'vd' 4502n 'vd' 4600n 'vd')
V2 b2 0 PWL(0n 0 100n 0 102n 0 200n 0 202n 'vd' 300n 'vd' 302n 0 400n 0 402n 'vd' 500n 'vd' 502n 0 600n 0 602n 0 700n 0 702n 'vd' 800n 'vd' 802n 0 900n 0 902n 'vd' 1000n 'vd' 1002n 0 1100n 0 1102n 0 1200n 0 1202n 'vd' 1300n 'vd' 1302n 0 1400n 0 1402n 'vd' 1500n 'vd' 1502n 0 1600n 0 1602n 'vd' 1700n 'vd' 1702n 'vd' 1800n 'vd' 1802n 0 1900n 0 1902n 'vd' 2000n 'vd' 2002n 0 2100n 0 2102n 'vd' 2200n 'vd' 2202n 'vd' 2300n 'vd' 2302n 0 2400n 0 2402n 'vd' 2500n 'vd' 2502n 0 2600n 0 2602n 'vd' 2700n 'vd' 2702n 'vd' 2800n 'vd' 2802n 0 2900n 0 2902n 'vd' 3000n 'vd' 3002n 0 3100n 0 3102n 'vd' 3200n 'vd' 3202n 'vd' 3300n 'vd' 3302n 'vd' 3400n 'vd' 3402n 0 3500n 0 3502n 0 3600n 0 3602n 0 3700n 0 3702n 0 3800n 0 3802n 'vd' 3900n 'vd' 3902n 'vd' 4000n 'vd' 4002n 'vd' 4100n 'vd' 4102n 'vd' 4200n 'vd' 4202n 0 4300n 0 4302n 0 4400n 0 4402n 0 4500n 0 4502n 0 4600n 0)
Xdut b2 b1 b0 out vdd 0 $top
Rload out 0 10meg
.DATA candidates rid width rk cpf
.ENDDATA
.option runlvl=5
.tran 0.5n 4.6u SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran final avg v(out) from=3.75u to=3.8u
.measure tran below when v(out)='final-0.0625*vd' cross=last from=3.4u to=3.8u
.measure tran above when v(out)='final+0.0625*vd' cross=last from=3.4u to=3.8u
.measure tran three avg v(out) from=4.15u to=4.2u
.measure tran four avg v(out) from=4.55u to=4.6u
.measure tran high max v(out) from=4.2u to=4.6u
.measure tran low min v(out) from=4.2u to=4.6u
.measure tran s0 find v(out) at=97n
.measure tran s1 find v(out) at=197n
.measure tran s2 find v(out) at=297n
.measure tran s3 find v(out) at=397n
.measure tran s4 find v(out) at=497n
.measure tran s5 find v(out) at=597n
.measure tran s6 find v(out) at=697n
.measure tran s7 find v(out) at=797n
.measure tran s8 find v(out) at=897n
.measure tran s9 find v(out) at=997n
.measure tran s10 find v(out) at=1097n
.measure tran s11 find v(out) at=1197n
.measure tran s12 find v(out) at=1297n
.measure tran s13 find v(out) at=1397n
.measure tran s14 find v(out) at=1497n
.measure tran s15 find v(out) at=1597n
.measure tran s16 find v(out) at=1697n
.measure tran s17 find v(out) at=1797n
.measure tran s18 find v(out) at=1897n
.measure tran s19 find v(out) at=1997n
.measure tran s20 find v(out) at=2097n
.measure tran s21 find v(out) at=2197n
.measure tran s22 find v(out) at=2297n
.measure tran s23 find v(out) at=2397n
.measure tran s24 find v(out) at=2497n
.measure tran s25 find v(out) at=2597n
.measure tran s26 find v(out) at=2697n
.measure tran s27 find v(out) at=2797n
.measure tran s28 find v(out) at=2897n
.measure tran s29 find v(out) at=2997n
.measure tran s30 find v(out) at=3097n
.measure tran s31 find v(out) at=3197n
.end
