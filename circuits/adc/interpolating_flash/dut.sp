.subckt inverter a y vdd vss
${prefix}1 y a vss vss ${nmos} ${width}
${prefix}2 y a vdd vdd ${pmos} ${width} M=2
.ends inverter


* Four ladder intervals. Odd thresholds interpolate adjacent limited preamp outputs.
.subckt decision a b y vdd vss
Ecomp raw vss vol='0.5*v(vdd)*(1-tanh(slope*(v(a)+v(b))/(2*vd)))'
Xbuf raw y vdd vss inverter
Cbit y vss 100f
.ends decision
.subckt interpolating_flash vin out vdd vss
R0 vss r2 '2*rk*1k'
R1 r2 r4 '2*rk*1k'
R2 r4 r6 '2*rk*1k'
R3 r6 vdd '2*rk*1k'
Ea0 a0 vss vol='0.25*vd*tanh(4*v(vin,vss)/vd)'
Ra0 a0 vss 1meg
Ea2 a2 vss vol='0.25*vd*tanh(4*v(vin,r2)/vd)'
Ra2 a2 vss 1meg
Ea4 a4 vss vol='0.25*vd*tanh(4*v(vin,r4)/vd)'
Ra4 a4 vss 1meg
Ea6 a6 vss vol='0.25*vd*tanh(4*v(vin,r6)/vd)'
Ra6 a6 vss 1meg
Ea8 a8 vss vol='0.25*vd*tanh(4*v(vin,vdd)/vd)'
Ra8 a8 vss 1meg
Xc1 a0 a2 t1 vdd vss decision
Xc2 a2 a2 t2 vdd vss decision
Xc3 a2 a4 t3 vdd vss decision
Xc4 a4 a4 t4 vdd vss decision
Xc5 a4 a6 t5 vdd vss decision
Xc6 a6 a6 t6 vdd vss decision
Xc7 a6 a8 t7 vdd vss decision
* Encode the thermometer sum as VDD/8 per code.
Ecode out vss vol='(v(t1)+v(t2)+v(t3)+v(t4)+v(t5)+v(t6)+v(t7))/8'
.ends interpolating_flash
