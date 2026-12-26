* Adapted from Analog Circuits SKY130. ocb_sky130_101_05324, core. See docs/blocks.md.
.subckt blk_ocb_101_05324 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n7 vss ${nmos} ${width}
${prefix}2 n4 n10 vdd vdd ${pmos} ${mir}
G3 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n10 n10 vdd vdd ${pmos} ${mir}
G5 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n5 n4 n8 vss ${nmos} ${width}
${prefix}7 n5 n11 vdd vdd ${pmos} ${mir}
G8 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
G10 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 vout1 n5 n9 vss ${nmos} ${width}
${prefix}12 vout1 n12 vdd vdd ${pmos} ${mir}
G13 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n12 n12 vdd vdd ${pmos} ${mir}
G15 n12 vss cur='v(vdd,vss)*vb*10u/vd'
R16 n5 vout1 10k
C17 n5 vout1 1p
R18 n5 vout1 10k
R19 n5 n6 10k
C20 n6 vout1 1p
.ends blk_ocb_101_05324
