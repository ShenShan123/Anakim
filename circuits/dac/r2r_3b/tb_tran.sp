* r2r_3b system test
Vsup vdd 0 'vd'
V0 b0 0 PWL(0n '1*vd' 98n '1*vd' 100n '0*vd' 198n '0*vd' 200n '1*vd' 298n '1*vd' 300n '0*vd' 398n '0*vd' 400n '1*vd' 498n '1*vd' 500n '0*vd' 598n '0*vd' 600n '1*vd' 698n '1*vd' 700n '0*vd' 798n '0*vd')
V1 b1 0 PWL(0n '1*vd' 98n '1*vd' 100n '1*vd' 198n '1*vd' 200n '0*vd' 298n '0*vd' 300n '0*vd' 398n '0*vd' 400n '1*vd' 498n '1*vd' 500n '1*vd' 598n '1*vd' 600n '0*vd' 698n '0*vd' 700n '0*vd' 798n '0*vd')
V2 b2 0 PWL(0n '1*vd' 98n '1*vd' 100n '1*vd' 198n '1*vd' 200n '1*vd' 298n '1*vd' 300n '1*vd' 398n '1*vd' 400n '0*vd' 498n '0*vd' 500n '0*vd' 598n '0*vd' 600n '0*vd' 698n '0*vd' 700n '0*vd' 798n '0*vd')
Xdut b2 b1 b0 out vdd 0 r2r_3b
Rload out 0 10meg
.DATA candidates rid width rk cpf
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
.measure tran mid_v avg v(xdut.d2) from=480n to=495n
.measure tran i_vdd avg i(Vsup) from=0 to=800n
.end
