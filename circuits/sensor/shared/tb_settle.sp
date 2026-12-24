* Strain step from -0.01 to +0.01.
Vsup vdd 0 'vd'
Vs strain 0 PWL(0 -0.01 10n -0.01 10.1n 0.01)
Rstim strain 0 1meg
Xdut strain out vdd 0 $top
Cl out 0 2p
.DATA candidates rid width rtk rlk av
.ENDDATA
.option runlvl=5
.tran 0.05n 210n SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran initial avg v(out) from=5n to=9.9n
.measure tran final avg v(out) from=200n to=210n
.measure tran below when v(out)='final-0.01*abs(final-initial)' cross=last from=10n to=210n
.measure tran above when v(out)='final+0.01*abs(final-initial)' cross=last from=10n to=210n
.end
