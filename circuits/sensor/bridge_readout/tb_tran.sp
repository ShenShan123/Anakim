* bridge_readout system test
Vsup vdd 0 'vd'
Vstim strain 0 PWL(0 -0.01 300n -0.01 305n 0.01)
Rstim strain 0 1meg
Xdut strain out vdd 0 bridge_readout
Cl out 0 2p
.DATA candidates rid width rtk rlk av
.ENDDATA
.option delmax=0.5n
.tran 1n 600n SWEEP DATA=candidates
.measure tran row_id param='rid'
.measure tran bridge_v avg v(xdut.ip,xdut.im) from=500n to=600n
.measure tran preamp_v avg v(xdut.op,xdut.om) from=500n to=600n
.measure tran before_v avg v(out) from=200n to=300n
.measure tran after_v avg v(out) from=500n to=600n
.measure tran i_vdd avg i(Vsup) from=500n to=600n
.end
