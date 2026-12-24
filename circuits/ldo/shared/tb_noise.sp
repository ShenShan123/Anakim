* Output noise at the post-step load. Reference and bias are noiseless.
Vsup vdd 0 'vd' AC 1
Vref ref 0 '0.56*vd'
Vbias bias 0 'vb*vd'
Xdut ref out bias vdd 0 $top
Rload out 0 200k
Rstep out 0 100k
Cload out 0 5p
.DATA candidates rid inp mir tail drive vb ccpf
.ENDDATA
* Weakly biased designs carry less current than the default 1 nA balance tolerance.
.option kcltest=1 itl1=5000 absvdc=1e-10 relvdc=1e-9
.ac dec 8 10 1meg SWEEP DATA=candidates
.noise v(out) Vsup listfreq=none
.measure ac row_id param='rid'
.measure ac noise1k find onoise at=1k
.measure ac power integ par('onoise*onoise') from=10 to=1meg
.end
