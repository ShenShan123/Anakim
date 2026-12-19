.subckt gate_cell a b en enb vdd vss
${prefix}1 a en b vss ${nmos} ${width} M=8
${prefix}2 a enb b vdd ${pmos} ${width} M=8
.ends gate_cell

.subckt flying_cap_2to1 a b out vdd vss
Ea ab vss vol='v(vdd)-v(a)'
Eb bb vss vol='v(vdd)-v(b)'
Xhi vdd top a ab vdd vss gate_cell
Xlo bot out a ab vdd vss gate_cell
Xmid top out b bb vdd vss gate_cell
Xgnd bot vss b bb vdd vss gate_cell
Cf top bot 'flypf*1p'
Co out vss 'outpf*1p'
.ends flying_cap_2to1
