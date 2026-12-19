.subckt gate_cell a b en enb vdd vss
${prefix}1 a en b vss ${nmos} ${width} M=4
${prefix}2 a enb b vdd ${pmos} ${width} M=4
.ends gate_cell

.subckt interleaved_2to1 a b out vdd vss
Ea ab vss vol='v(vdd)-v(a)'
Eb bb vss vol='v(vdd)-v(b)'
Xhi vdd top a ab vdd vss gate_cell
Xlo bot out a ab vdd vss gate_cell
Xmid top out b bb vdd vss gate_cell
Xgnd bot vss b bb vdd vss gate_cell
* Reverse the phases on the second leg, sharing the total flying capacitance.
Xhi2 vdd top2 b bb vdd vss gate_cell
Xlo2 bot2 out b bb vdd vss gate_cell
Xmid2 top2 out a ab vdd vss gate_cell
Xgnd2 bot2 vss a ab vdd vss gate_cell
Cf top bot 'flypf*0.5p'
Cf2 top2 bot2 'flypf*0.5p'
Co out vss 'outpf*1p'
.ends interleaved_2to1
