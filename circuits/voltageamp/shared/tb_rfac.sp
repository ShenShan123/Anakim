* Loaded gain and noise. Input drive is buffered.
Vsup vdd 0 'vd'
Rs src vin 50
Vinput src 0 0 AC 1
Vcm cm 0 'vb*vd'
Eip ip cm vin 0 0.5
Eim im cm vin 0 -0.5
$connections
Rload op om 'rk*1k'
Eout out 0 op om 1
.DATA candidates rid width rk vb
.ENDDATA
.option kcltest=1 itl1=500 absvdc=1e-10 relvdc=1e-9
.ac dec 20 1k 10g SWEEP DATA=candidates
.noise v(out) Vinput listfreq=none
.measure ac row_id param='rid'
.measure ac ac_low find vm(out) at=1k
.measure ac ac_mid find vm(out) at=1meg
.measure ac ac_hi find vm(out) at=10g
.measure ac ac_pk max vm(out) from=1k to=10g
.measure ac half_power when vm(out)='ac_low/sqrt(2)' fall=1
.measure ac ac_phase find vp(out) at=1meg
.measure ac noiseout find onoise at=1meg
.end
