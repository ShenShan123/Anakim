* Adapted from Analog Circuits SKY130. ocb_sky130_101_01556, core. See docs/blocks.md.
.subckt blk_ocb_101_01556 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n5 vss ${nmos} ${width}
${prefix}2 n4 n7 vdd vdd ${pmos} ${mir}
G3 n5 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n7 n7 vdd vdd ${pmos} ${mir}
G5 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 vout1 n4 n6 vss ${nmos} ${width}
${prefix}7 vout1 n8 vdd vdd ${pmos} ${mir}
G8 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
G10 n8 vss cur='v(vdd,vss)*vb*10u/vd'
C11 n4 vout1 1p
R12 n4 vout1 10k
C13 n4 vout1 1p
R14 n4 vout1 10k
.ends blk_ocb_101_01556
