* Resolve weak midrail current nulls on the whole legal differential interval.
Vsup vdd 0 'vd'
Vbias bias 0 'vd*vb'
Vcm cm 0 'vd*0.65'
Vs s 0 0
Ep ip cm s 0 '0.5*vd'
Em im cm 0 s '0.5*vd'
Vout out 0 'vd*0.5'
Xdrive ip im out bias vdd 0 $top
.DATA candidates rid inp mir tail vb minp mmir mtail
.ENDDATA
.option kcltest=1 itl1=5000 absvdc=1e-10 relvdc=1e-9 dv=0.1
.dc Vs -0.7 0.7 0.005 SWEEP DATA=candidates
.measure dc row_id param='rid'
.measure dc first_null when i(Vout)=0 cross=1
.measure dc last_null when i(Vout)=0 cross=last
.measure dc neg7 find i(Vout) at=-0.7
.measure dc neg6 find i(Vout) at=-0.6
.measure dc neg5 find i(Vout) at=-0.5
.measure dc neg4 find i(Vout) at=-0.4
.measure dc neg3 find i(Vout) at=-0.3
.measure dc neg2 find i(Vout) at=-0.2
.measure dc pos2 find i(Vout) at=0.2
.measure dc pos3 find i(Vout) at=0.3
.measure dc pos4 find i(Vout) at=0.4
.measure dc pos5 find i(Vout) at=0.5
.measure dc pos6 find i(Vout) at=0.6
.measure dc pos7 find i(Vout) at=0.7
.end
