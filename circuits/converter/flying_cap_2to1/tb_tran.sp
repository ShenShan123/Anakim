* flying_cap_2to1 system test
Vsup vdd 0 PWL(0 0 20n 'vd')
Va a 0 PULSE(0 'vd' 25n 0.5n 0.5n 22n 50n)
Vb b 0 PULSE(0 'vd' 50n 0.5n 0.5n 22n 50n)
Xdut a b out vdd 0 flying_cap_2to1
Rload out 0 10k
.DATA candidates rid width flypf outpf
.ENDDATA
.option delmax=0.2n
.tran 0.5n 1u SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran early_v avg v(out) from=600n to=800n
.measure tran avg_v avg v(out) from=800n to=1u
.measure tran high_v max v(out) from=800n to=1u
.measure tran low_v min v(out) from=800n to=1u
.measure tran fly_v avg v(xdut.top,xdut.bot) from=800n to=1u
.measure tran i_vdd avg i(Vsup) from=800n to=1u
.end
