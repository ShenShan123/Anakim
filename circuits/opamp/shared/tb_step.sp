* Follower. Small step 0.60 to 0.70 VDD, then 0.50 to 0.80 VDD and back for slewing.
Vsup vdd 0 'vd'
Vbias bias 0 'vb*vd'
Vin vin 0 PWL(0 '0.6*vd' 100n '0.6*vd' 101n '0.7*vd' 10u '0.7*vd' 10.001u '0.5*vd' 15u '0.5*vd' 15.001u '0.8*vd' 20u '0.8*vd' 20.001u '0.5*vd')
Xamp vin out out bias vdd 0 $top
Cload out 0 0.5p
.DATA candidates rid inp mir tail drive sink vb ccpf
.ENDDATA
.option runlvl=5
.tran 2n 25u SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran initial avg v(out) from=50n to=99n
.measure tran final avg v(out) from=9u to=10u
.measure tran peak max v(out) from=100n to=10u
.measure tran below when v(out)='final-0.001*vd' cross=last from=100n to=10u
.measure tran above when v(out)='final+0.001*vd' cross=last from=100n to=10u
.measure tran rise_s trig v(out) val='0.56*vd' rise=1 td=15u targ v(out) val='0.74*vd' rise=1 td=15u
.measure tran fall_s trig v(out) val='0.74*vd' fall=1 td=20u targ v(out) val='0.56*vd' fall=1 td=20u
.end
