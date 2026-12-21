.subckt inverter a y vdd vss
${prefix}1 y a vss vss ${nmos} ${width}
${prefix}2 y a vdd vdd ${pmos} ${width} M=2
.ends inverter

.subckt switch_cell a b en enb vdd vss
${prefix}1 a en b vss ${nmos} ${width} M=2
${prefix}2 a enb b vdd ${pmos} ${width} M=2
.ends switch_cell

.subckt dummy_hold vin track out vdd vss
Xclock track hold vdd vss inverter
Rs vin src 'rsk*1k'
Xsample src mem track hold vdd vss switch_cell
* Half-size dummy devices inject opposing charge at the aperture.
${prefix}1 mem hold mem vss ${nmos} ${width}
${prefix}2 mem track mem vdd ${pmos} ${width}
Chold mem vss 'cpf*1p'
Rleak mem vss 'leakmeg*1meg'
Eread buf vss vol='v(mem,vss)'
Rout buf out 200
.ends dummy_hold
