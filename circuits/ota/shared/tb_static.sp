* Normalized sweep s from -1 to 1, with quadratic input spacing. Clamped drive current, output conductance and open swing.
Vsup vdd 0 'vd'
Vbias bias 0 'vd*vb'
Vcm cm 0 'vd*0.65'
Vs s 0 0
Ep ip cm vol='0.1*vd*v(s)*abs(v(s))'
Em im cm vol='-0.1*vd*v(s)*abs(v(s))'
Vout out 0 'vd*0.5'
Xdrive ip im out bias vdd 0 $top
Eforce force 0 vol='vd*(0.5+0.5*v(s))'
Vsense force load 0
Xload cm cm load bias vdd 0 $top
Xfree ip im free bias vdd 0 $top
.DATA candidates rid inp mir tail vb minp mmir mtail
.ENDDATA
* HSPICE's default 1 nA balance tolerance can accept a false operating point.
.option kcltest=1 itl1=5000 absvdc=1e-10 relvdc=1e-9
.dc Vs -1 1 0.1 SWEEP DATA=candidates
.measure dc row_id param='rid'
.measure dc i_0 find i(Vout) at=-1
.measure dc i_1 find i(Vout) at=-0.9
.measure dc i_2 find i(Vout) at=-0.8
.measure dc i_3 find i(Vout) at=-0.7
.measure dc i_4 find i(Vout) at=-0.6
.measure dc i_5 find i(Vout) at=-0.5
.measure dc i_6 find i(Vout) at=-0.4
.measure dc i_7 find i(Vout) at=-0.3
.measure dc i_8 find i(Vout) at=-0.2
.measure dc i_9 find i(Vout) at=-0.1
.measure dc i_10 find i(Vout) at=0
.measure dc i_11 find i(Vout) at=0.1
.measure dc i_12 find i(Vout) at=0.2
.measure dc i_13 find i(Vout) at=0.3
.measure dc i_14 find i(Vout) at=0.4
.measure dc i_15 find i(Vout) at=0.5
.measure dc i_16 find i(Vout) at=0.6
.measure dc i_17 find i(Vout) at=0.7
.measure dc i_18 find i(Vout) at=0.8
.measure dc i_19 find i(Vout) at=0.9
.measure dc i_20 find i(Vout) at=1
.measure dc null when i(Vout)=0 cross=1
.measure dc i_lo find i(Vsense) at=-0.1
.measure dc i_hi find i(Vsense) at=0.1
.measure dc v_neg find v(free) at=-1
.measure dc v_pos find v(free) at=1
.end
