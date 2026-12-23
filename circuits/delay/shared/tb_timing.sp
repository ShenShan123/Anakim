* First 50% crossings in response to the two edges of the original pulse.
Vsup vdd 0 'vd'
Vin vin 0 PWL(0 0 2n 0 2.2n 'vd' 12n 'vd' 12.2n 0)
Xdut vin out vdd 0 $top
Cl out 0 20f
.DATA candidates rid width rk cff outff
.ENDDATA
.option delmax=0.05n
.tran 0.1n 22n SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran tplh_s trig v(vin) val='0.5*vd' rise=1 targ v(out) val='0.5*vd' rise=1 td=2n
.measure tran tphl_s trig v(vin) val='0.5*vd' fall=1 targ v(out) val='0.5*vd' fall=1 td=12n
.end
