* Adapted from Analog Circuits SKY130. ocb_sky130_101_08414, core. See docs/blocks.md.
.subckt blk_ocb_101_08414 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n7 vss ${nmos} ${width}
${prefix}2 n4 n10 vdd vdd ${pmos} ${mir}
G3 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n10 n10 vdd vdd ${pmos} ${mir}
G5 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 vout1 vin1 n8 vss ${nmos} ${width}
${prefix}7 vout1 n11 vdd vdd ${pmos} ${mir}
G8 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
G10 n11 vss cur='v(vdd,vss)*vb*10u/vd'
C11 vin1 n5 1p
R12 n5 vout1 10k
${prefix}13 vout1 n4 n9 vss ${nmos} ${width}
${prefix}14 vout1 n12 vdd vdd ${pmos} ${mir}
G15 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n12 n12 vdd vdd ${pmos} ${mir}
G17 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C18 n4 vout1 1p
R19 n4 n6 10k
C20 n6 vout1 1p
.ends blk_ocb_101_08414
