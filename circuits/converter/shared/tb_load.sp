* Original clocks and start-up. Double the load current at 1 us. Four-cycle windows.
Vsup vdd 0 PWL(0 0 20n 'vd')
Va a 0 PULSE(0 'vd' 25n 0.5n 0.5n 22n 50n)
Vb b 0 PULSE(0 'vd' 50n 0.5n 0.5n 22n 50n)
Xdut a b out vdd 0 $top
Rload out 0 10k
Vstep load 0 PWL(0 0 1u 0 1.001u 1)
Gload out 0 cur='v(out)*v(load)/10k'
.DATA candidates rid width flypf outpf
.ENDDATA
.option runlvl=5
.tran 0.5n 2u SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran light avg v(out) from=800n to=1u
.measure tran rms_v rms v(out) from=800n to=1u
.measure tran i_in avg i(Vsup) from=800n to=1u
.measure tran heavy avg v(out) from=1.8u to=2u
.measure tran rise_at when v(out)='0.95*light' rise=1
.end
