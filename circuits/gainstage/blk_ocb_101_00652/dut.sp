* Adapted from Analog Circuits SKY130. ocb_sky130_101_00652, core. See docs/blocks.md.
.subckt blk_ocb_101_00652 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n5 vss ${nmos} ${width}
${prefix}2 n4 n8 vdd vdd ${pmos} ${mir}
G3 n5 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n8 n8 vdd vdd ${pmos} ${mir}
G5 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 vout1 n4 n6 vss ${nmos} ${width}
${prefix}7 vout1 n9 vdd vdd ${pmos} ${mir}
G8 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
G10 n9 vss cur='v(vdd,vss)*vb*10u/vd'
C11 n4 vout1 1p
R12 n4 vout1 10k
${prefix}13 vout1 n4 n7 vss ${nmos} ${width}
${prefix}14 vout1 n10 vdd vdd ${pmos} ${mir}
G15 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n10 n10 vdd vdd ${pmos} ${mir}
G17 n10 vss cur='v(vdd,vss)*vb*10u/vd'
C18 n4 vout1 1p
R19 n4 vout1 10k
.ends blk_ocb_101_00652
