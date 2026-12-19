* Ramp supply into a high-impedance reference load.
Xbg out vdd 0 dual_pnp
Vsup vdd 0 PWL(0 0 50n 'vd')
Rload out 0 10meg
.DATA candidates rid biasw branch rbk kptat
.ENDDATA
.tran 5n 1u SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran ref_v avg v(out) from=800n to=1u
.measure tran low_v min v(out) from=800n to=1u
.measure tran high_v max v(out) from=800n to=1u
.measure tran vbe1_v find v(xbg.e1) at=1u
.measure tran vbe8_v find v(xbg.e8) at=1u
.measure tran i_vdd avg i(Vsup) from=800n to=1u
.end
