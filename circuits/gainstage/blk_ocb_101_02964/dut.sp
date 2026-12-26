* Adapted from Analog Circuits SKY130. ocb_sky130_101_02964, core. See docs/blocks.md.
.subckt blk_ocb_101_02964 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n6 vss ${nmos} ${width}
${prefix}2 n4 n9 vdd vdd ${pmos} ${mir}
G3 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n9 n9 vdd vdd ${pmos} ${mir}
G5 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n5 n4 n7 vss ${nmos} ${width}
${prefix}7 n5 n10 vdd vdd ${pmos} ${mir}
G8 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n10 n10 vdd vdd ${pmos} ${mir}
G10 n10 vss cur='v(vdd,vss)*vb*10u/vd'
C11 n4 n5 1p
R12 n4 vout1 10k
C13 n4 vout1 1p
R14 n4 vout1 10k
${prefix}15 vout1 n5 n8 vss ${nmos} ${width}
${prefix}16 vout1 n11 vdd vdd ${pmos} ${mir}
G17 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n11 n11 vdd vdd ${pmos} ${mir}
G19 n11 vss cur='v(vdd,vss)*vb*10u/vd'
C20 n5 vout1 1p
.ends blk_ocb_101_02964
