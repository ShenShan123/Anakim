* Line sensitivity below nominal supply. Hold non-supply inputs constant.
Vscale s 0 1
Erail vdd 0 s 0 'vd'
Vref ref 0 '0.56*vd'
Vbias bias 0 'vb*vd'
Xdut ref out bias vdd 0 $top
Rload out 0 200k
Rstep out 0 100k
.DATA candidates rid inp mir tail drive vb ccpf
.ENDDATA
* HSPICE's default 1 nA balance tolerance can accept a false operating point.
.option kcltest=1 itl1=5000 absvdc=1e-10 relvdc=1e-9
.dc Vscale 0.99 1 0.01 SWEEP DATA=candidates
.measure dc row_id param='rid'
.measure dc vlo find v(out) at=0.99
.measure dc vnom find v(out) at=1
.end
