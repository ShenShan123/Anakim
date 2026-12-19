.subckt inverter a y vdd vss
${prefix}1 y a vss vss ${nmos} ${width}
${prefix}2 y a vdd vdd ${pmos} ${width} M=2
.ends inverter

.subckt slicer vin ref y vdd vss
Ecomp raw vss vol='0.5*v(vdd)*(1-tanh(slope*v(vin,ref)/vd))'
Xbuf raw y vdd vss inverter
Cbit y vss 100f
.ends slicer
.subckt flash_3b vin out vdd vss
R0 vss r1 'rk*1k'
R1 r1 r2 'rk*1k'
R2 r2 r3 'rk*1k'
R3 r3 r4 'rk*1k'
R4 r4 r5 'rk*1k'
R5 r5 r6 'rk*1k'
R6 r6 r7 'rk*1k'
R7 r7 vdd 'rk*1k'
Xc1 vin r1 t1 vdd vss slicer
Xc2 vin r2 t2 vdd vss slicer
Xc3 vin r3 t3 vdd vss slicer
Xc4 vin r4 t4 vdd vss slicer
Xc5 vin r5 t5 vdd vss slicer
Xc6 vin r6 t6 vdd vss slicer
Xc7 vin r7 t7 vdd vss slicer
* Encode the thermometer sum as VDD/8 per code.
Ecode out vss vol='(v(t1)+v(t2)+v(t3)+v(t4)+v(t5)+v(t6)+v(t7))/8'
.ends flash_3b
