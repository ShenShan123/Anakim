.subckt inverter a y vdd vss
${prefix}1 y a vss vss ${nmos} ${width}
${prefix}2 y a vdd vdd ${pmos} ${width} M=2
.ends inverter

.subckt weighted_3b b2 b1 b0 out vdd vss
Xmsb b2 d2 vdd vss inverter
Xmid b1 d1 vdd vss inverter
Xlsb b0 d0 vdd vss inverter
R2 out d2 '2*rk*1k'
R1 out d1 '4*rk*1k'
R0 out d0 '8*rk*1k'
Rt out vss '8*rk*1k'
Cout out vss 'cpf*1p'
.ends weighted_3b
