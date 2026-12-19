.subckt gate_cell a b en enb vdd vss
${prefix}1 a en b vss ${nmos} ${width} M=8
${prefix}2 a enb b vdd ${pmos} ${width} M=8
.ends gate_cell

.subckt rail_switch_2to1 a b out vdd vss
Ea ab vss vol='v(vdd)-v(a)'
Eb bb vss vol='v(vdd)-v(b)'
${prefix}1 top ab vdd vdd ${pmos} ${width} M=8
Xlo bot out a ab vdd vss gate_cell
Xmid top out b bb vdd vss gate_cell
${prefix}2 bot b vss vss ${nmos} ${width} M=8
Cf top bot 'flypf*1p'
Co out vss 'outpf*1p'
.ends rail_switch_2to1
