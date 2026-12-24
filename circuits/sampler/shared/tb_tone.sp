* Acquire a 0.25 to 0.75 VDD step, then sample 7 cycles in 16 periods at 50 MS/s, tracking 10 ns each.
Vsup vdd 0 'vd'
Vstep step 0 PWL(0 0.25 20n 0.25 21n 0.75)
Vtone tone 0 SIN(0.5 0.25 21.875meg)
Vsel sel 0 PWL(0 0 600n 0 601n 1)
Ein vin 0 vol='vd*((1-v(sel))*v(step)+v(sel)*v(tone))'
Vgate gate 0 PWL(0 1 10n 1 10.2n 0 30n 0 30.2n 1 600n 1 600.2n 0)
Vclock clock 0 PULSE(0 1 620n 0.2n 0.2n 9.8n 20n)
Etrack track 0 vol='vd*max(v(gate),v(clock))'
Xdut vin track out vdd 0 $top
Cl out 0 100f
.DATA candidates rid width rsk cpf leakmeg
.ENDDATA
.option delmax=0.5n runlvl=6
.tran 0.1n 1u SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran final avg v(out) from=580n to=600n
.measure tran below when v(out)='final-0.005*vd' cross=last from=30n to=600n
.measure tran above when v(out)='final+0.005*vd' cross=last from=30n to=600n
.measure tran s0 find v(out) at=679n
.measure tran s1 find v(out) at=699n
.measure tran s2 find v(out) at=719n
.measure tran s3 find v(out) at=739n
.measure tran s4 find v(out) at=759n
.measure tran s5 find v(out) at=779n
.measure tran s6 find v(out) at=799n
.measure tran s7 find v(out) at=819n
.measure tran s8 find v(out) at=839n
.measure tran s9 find v(out) at=859n
.measure tran s10 find v(out) at=879n
.measure tran s11 find v(out) at=899n
.measure tran s12 find v(out) at=919n
.measure tran s13 find v(out) at=939n
.measure tran s14 find v(out) at=959n
.measure tran s15 find v(out) at=979n
.end
