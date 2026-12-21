.subckt inverter a y vdd vss
${prefix}1 y a vss vss ${nmos} ${width}
${prefix}2 y a vdd vdd ${pmos} ${width} M=2
.ends inverter

.subckt switch_cell a b en enb vdd vss
${prefix}1 a en b vss ${nmos} ${width} M=2
${prefix}2 a enb b vdd ${pmos} ${width} M=2
.ends switch_cell

.subckt series_hold vin track out vdd vss
Xclock track hold vdd vss inverter
Rs vin src 'rsk*1k'
Xfirst src mid track hold vdd vss switch_cell
Xsecond mid mem track hold vdd vss switch_cell
Cmid mid vss 20f
Rmid mid vss 1g
Chold mem vss 'cpf*1p'
Rleak mem vss 'leakmeg*1meg'
Eread buf vss vol='v(mem,vss)'
Rout buf out 200
.ends series_hold
