* Edge times over long windows, and propagation in a second copy at 95% supply and input swing.
Vsup vdd 0 'vd'
Vin vin 0 PWL(0 0 10n 0 10.2n 'vd' 400n 'vd' 400.2n 0)
Xdut vin out vdd 0 $top
Cl out 0 20f
Vlow low 0 '0.95*vd'
Elow vlow 0 vin 0 0.95
Xlow vlow slow low 0 $top
Cs slow 0 20f
.DATA candidates rid width rk cff outff
.ENDDATA
.option runlvl=5 delmax=2n
.tran 0.1n 800n SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran rise_s trig v(out) val='0.1*vd' rise=1 td=10n targ v(out) val='0.9*vd' rise=1 td=10n
.measure tran fall_s trig v(out) val='0.9*vd' fall=1 td=400n targ v(out) val='0.1*vd' fall=1 td=400n
.measure tran nominal_s trig at=10.1n targ v(out) val='0.5*vd' rise=1 td=10n
.measure tran reduced_s trig at=10.1n targ v(slow) val='0.475*vd' rise=1 td=10n
.end
