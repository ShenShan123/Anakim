* Unity-feedback stability and noise at 0.65 VDD input. The clamped pair gives open-loop CMRR.
Vsup vdd 0 'vd'
Vbias bias 0 'vd*vb'
Vin vin 0 'vd*0.65' AC 1
Vloop out sense 0
Cload out 0 0.5p
Xfollow vin sense out bias vdd 0 $top
Vcm cm 0 'vd*0.65'
Vp ip cm 0 AC 0.5
Vn im cm 0 AC 0.5 180
Vcommon both 0 'vd*0.65' AC 1
Vmid mid 0 'vd*0.5'
Lone diff mid 1e12
Ltwo com mid 1e12
Cone diff 0 0.5p
Ctwo com 0 0.5p
Xsignal ip im diff bias vdd 0 $top
Xcommon both both com bias vdd 0 $top
.DATA candidates rid inp mir tail drive sink vb ccpf
.ENDDATA
* Weakly biased designs carry less current than the default 1 nA balance tolerance.
.option kcltest=1 itl1=5000 absvdc=1e-10 relvdc=1e-9
.option unwrap=1
.ac dec 48 1 1e12 SWEEP DATA=candidates
.noise v(out) Vin listfreq=none
.lstb mode=single vsource=vloop
.measure ac row_id param='rid'
.measure ac gain1k find vdb(diff) at=1k
.measure ac common1k find vdb(com) at=1k
.measure ac noise1k find inoise at=1k
.measure ac noise1m find inoise at=1meg
* The built-in margin search can return the wrong crossing, so read the loop-gain curve.
.measure ac start_deg find lstb(p) at=1
.measure ac phase find lstb(p) when lstb(db)=0 cross=last
.measure ac cross_db find lstb(db) when lstb(p)=0 cross=1
.measure ac wrap_db find lstb(db) when lstb(p)=-360 cross=1
.end
