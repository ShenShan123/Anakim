* Adapted from Analog Circuits SKY130. ocb_sky130_101_09448, core. See docs/blocks.md.
.subckt blk_ocb_101_09448 vdd vin1 vout1 vss
C1 vin1 n4 1p
${prefix}2 n5 vin1 n6 vss ${nmos} ${width}
${prefix}3 n5 n9 vdd vdd ${pmos} ${mir}
G4 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}5 n9 n9 vdd vdd ${pmos} ${mir}
G6 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}7 n5 n4 n7 vss ${nmos} ${width}
${prefix}8 n5 n10 vdd vdd ${pmos} ${mir}
G9 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n10 n10 vdd vdd ${pmos} ${mir}
G11 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 vout1 n5 n8 vss ${nmos} ${width}
${prefix}13 vout1 n11 vdd vdd ${pmos} ${mir}
G14 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n11 n11 vdd vdd ${pmos} ${mir}
G16 n11 vss cur='v(vdd,vss)*vb*10u/vd'
C17 n5 vout1 1p
R18 n5 vout1 10k
C19 n5 vout1 1p
R20 n5 vout1 10k
.ends blk_ocb_101_09448
