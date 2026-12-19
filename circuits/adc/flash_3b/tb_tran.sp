* flash_3b system test
Vsup vdd 0 'vd'
Vin vin 0 PWL(0n '0.0625*vd' 98n '0.0625*vd' 100n '0.1875*vd' 198n '0.1875*vd' 200n '0.3125*vd' 298n '0.3125*vd' 300n '0.4375*vd' 398n '0.4375*vd' 400n '0.5625*vd' 498n '0.5625*vd' 500n '0.6875*vd' 598n '0.6875*vd' 600n '0.8125*vd' 698n '0.8125*vd' 700n '0.9375*vd' 798n '0.9375*vd')
Xdut vin out vdd 0 flash_3b
Rcode out 0 1meg
.DATA candidates rid width rk slope
.ENDDATA
.option delmax=0.5n
.tran 1n 800n SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran d0_v avg v(out) from=80n to=95n
.measure tran d1_v avg v(out) from=180n to=195n
.measure tran d2_v avg v(out) from=280n to=295n
.measure tran d3_v avg v(out) from=380n to=395n
.measure tran d4_v avg v(out) from=480n to=495n
.measure tran d5_v avg v(out) from=580n to=595n
.measure tran d6_v avg v(out) from=680n to=695n
.measure tran d7_v avg v(out) from=780n to=795n
.measure tran mid_v avg v(xdut.t4) from=480n to=495n
.measure tran i_vdd avg i(Vsup) from=0 to=800n
.end
