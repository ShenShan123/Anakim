* Original start-up and load step with longer windows, followed by load release.
Vsup vdd 0 PWL(0 0 50n 'vd')
Eref ref 0 vdd 0 0.56
Ebias bias 0 vdd 0 'vb'
Xdut ref out bias vdd 0 $top
Rload out 0 200k
Cload out 0 5p
Vstep load 0 PWL(0 0 10u 0 10.01u 1 20u 1 20.01u 0)
Gload out 0 cur='v(out)*v(load)/100k'
.DATA candidates rid inp mir tail drive vb ccpf
.ENDDATA
.option runlvl=5
.tran 10n 30u SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran light avg v(out) from=9u to=10u
.measure tran heavy avg v(out) from=19u to=20u
.measure tran released avg v(out) from=29u to=30u
.measure tran peak max v(out) from=20u to=30u
.measure tran start_lo when v(out)='0.99*light' cross=last from=0 to=10u
.measure tran start_hi when v(out)='1.01*light' cross=last from=0 to=10u
.measure tran step_lo when v(out)='0.99*heavy' cross=last from=10u to=20u
.measure tran step_hi when v(out)='1.01*heavy' cross=last from=10u to=20u
.end
