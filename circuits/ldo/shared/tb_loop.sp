* Post-step load. The collector inserts Vloop between the output and the feedback divider.
Vsup vdd 0 'vd'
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
.option unwrap=1
.ac dec 48 1 1e12 SWEEP DATA=candidates
.lstb mode=single vsource=xdut.vloop
.measure ac row_id param='rid'
* The built-in margin search can return the wrong crossing, so read the loop-gain curve.
.measure ac start_deg find lstb(p) at=1
.measure ac phase find lstb(p) when lstb(db)=0 cross=last
.measure ac cross_db find lstb(db) when lstb(p)=0 cross=1
.measure ac wrap_db find lstb(db) when lstb(p)=-360 cross=1
.measure ac loop_db find lstb(db) at=1
.measure ac loop_hz when lstb(db)=0 cross=last
.end
