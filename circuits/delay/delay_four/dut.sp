.subckt inverter a y vdd vss
${prefix}1 y a vss vss ${nmos} ${width}
${prefix}2 y a vdd vdd ${pmos} ${width} M=2
.ends inverter

.subckt delay_four vin out vdd vss
X1 vin n1 vdd vss inverter
X2 n1 n2 vdd vss inverter
X3 n2 drive vdd vss inverter
Rdelay drive tap 'rk*1k'
Cdelay tap vss 'cff*1f'
Xlast tap out vdd vss inverter
Cout out vss 'outff*1f'
.ends delay_four
