* Loaded gain and noise. The reflected wave is normalized to the incident voltage.
Vsup vdd 0 'vd'
Rs src vin 50
Vinput src 0 0 AC 1
Ereflect reflected 0 vol='2*v(vin)-v(src)'
Vdrive ip vin '0.55*vd'
Vfixed im 0 '0.55*vd'
$connections
Cblock sensed op 10p
Rload op om 50
Eout out 0 op om 1
.DATA candidates rid width mir vb
.ENDDATA
.option kcltest=1 itl1=500 absvdc=1e-10 relvdc=1e-9
.ac dec 20 1k 10g SWEEP DATA=candidates
.noise v(out) Vinput listfreq=none
.measure ac row_id param='rid'
.measure ac ac_low find vm(out) at=1k
.measure ac ac_mid find vm(out) at=1g
.measure ac ac_hi find vm(out) at=10g
.measure ac ac_pk max vm(out) from=1k to=10g
.measure ac ac_ref find vm(reflected) at=1g
.measure ac ac_phase find vp(out) at=1g
.measure ac noiseout find onoise at=1g
.end
