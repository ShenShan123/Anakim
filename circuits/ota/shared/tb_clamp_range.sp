* Extend the clamp sweep without changing common mode, bias, output or load.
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
.dc Vs POI 14 -0.7 -0.6 -0.5 -0.4 -0.3 -0.2 -0.002 0.002 0.2 0.3 0.4 0.5 0.6 0.7 SWEEP DATA=candidates
.measure dc row_id param='rid'
.measure dc neg700 find i(Vout) at=-0.7
.measure dc neg600 find i(Vout) at=-0.6
.measure dc neg500 find i(Vout) at=-0.5
.measure dc neg400 find i(Vout) at=-0.4
.measure dc neg300 find i(Vout) at=-0.3
.measure dc neg200 find i(Vout) at=-0.2
.measure dc neg2 find i(Vout) at=-0.002
.measure dc pos2 find i(Vout) at=0.002
.measure dc pos200 find i(Vout) at=0.2
.measure dc pos300 find i(Vout) at=0.3
.measure dc pos400 find i(Vout) at=0.4
.measure dc pos500 find i(Vout) at=0.5
.measure dc pos600 find i(Vout) at=0.6
.measure dc pos700 find i(Vout) at=0.7
.end
