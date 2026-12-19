.subckt inverter a y vdd vss
${prefix}1 y a vss vss ${nmos} ${width}
${prefix}2 y a vdd vdd ${pmos} ${width} M=2
.ends inverter

.subckt segmented_3b b2 b1 b0 out vdd vss
* Active-low thermometer drive for the upper two bits.
Eu1 u1 vss vol='min(v(b1),v(b2))'
Eu3 u3 vss vol='max(v(b1),v(b2))'
Xone u1 d1 vdd vss inverter
Xtwo b2 d2 vdd vss inverter
Xthree u3 d3 vdd vss inverter
Xlsb b0 d0 vdd vss inverter
R1 out d1 '4*rk*1k'
R2 out d2 '4*rk*1k'
R3 out d3 '4*rk*1k'
R0 out d0 '8*rk*1k'
Rt out vss '8*rk*1k'
Cout out vss 'cpf*1p'
.ends segmented_3b
