* Last entry into a 1% band after a unit step into 10 ns. Also sample the exponential.
.param rid=1
Vin in 0 PWL(0 0 10n 0 10.001n 1)
R1 in out 10k
C1 out 0 1p
.option runlvl=5
.tran 0.1n 300n
.measure tran row_id param='rid'
.measure tran final avg v(out) from=250n to=300n
.measure tran below when v(out)='0.99*final' cross=last from=10n to=300n
.measure tran above when v(out)='1.01*final' cross=last from=10n to=300n
.measure tran sample find v(out) at=20n
.end
