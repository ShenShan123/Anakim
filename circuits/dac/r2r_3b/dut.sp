.subckt inverter a y vdd vss
${prefix}1 y a vss vss ${nmos} ${width}
${prefix}2 y a vdd vdd ${pmos} ${width} M=2
.ends inverter

.subckt r2r_3b b2 b1 b0 out vdd vss
Xmsb b2 d2 vdd vss inverter
Xmid b1 d1 vdd vss inverter
Xlsb b0 d0 vdd vss inverter
R2 out d2 '2*rk*1k'
Ra out a 'rk*1k'
R1 a d1 '2*rk*1k'
Rb a b 'rk*1k'
R0 b d0 '2*rk*1k'
Rt b vss '2*rk*1k'
Cout out vss 'cpf*1p'
.ends r2r_3b
