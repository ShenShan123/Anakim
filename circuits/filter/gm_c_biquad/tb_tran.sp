* gm_c_biquad system test
Vsup vdd 0 'vd'
Vlo lo 0 SIN(0 '0.025*vd' 1meg)
Vhi hi 0 SIN(0 '0.025*vd' 20meg)
Vsel sel 0 PWL(0 0 5u 0 5.001u 1)
Ep ip 0 vol='0.5*vd+(1-v(sel))*v(lo)+v(sel)*v(hi)'
Em im 0 vol='vd-v(ip)'
Xdut ip im op om vdd 0 gm_c_biquad
.DATA candidates rid width gmu cpf damp
.ENDDATA
.option delmax=1n
.tran 1n 8u SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran pass_v rms v(op,om) from=3u to=5u
.measure tran stop_v rms v(op,om) from=7u to=8u
.measure tran band_v rms v(xdut.bp,xdut.bm) from=3u to=5u
.end
