.subckt inverter a y vdd vss
${prefix}1 y a vss vss ${nmos} ${width}
${prefix}2 y a vdd vdd ${pmos} ${width} M=2
.ends inverter

.subckt slicer vin ref y vdd vss
Ecomp raw vss vol='0.5*v(vdd)*(1-tanh(slope*v(vin,ref)/vd))'
Xbuf raw y vdd vss inverter
Cbit y vss 100f
.ends slicer
.subckt subranging_3b vin out vdd vss
R0 vss r1 'rk*1k'
R1 r1 r2 'rk*1k'
R2 r2 r3 'rk*1k'
R3 r3 r4 'rk*1k'
R4 r4 vdd '4*rk*1k'
* The coarse decision subtracts half scale before the fine quantizer.
Xcoarse vin r4 t4 vdd vss slicer
Eres residue vss vol='v(vin)-0.5*v(t4)'
Xc1 residue r1 t1 vdd vss slicer
Xc2 residue r2 t2 vdd vss slicer
Xc3 residue r3 t3 vdd vss slicer
Ecode out vss vol='(4*v(t4)+v(t1)+v(t2)+v(t3))/8'
.ends subranging_3b
