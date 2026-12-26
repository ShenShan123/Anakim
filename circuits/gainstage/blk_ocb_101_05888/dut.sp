* Adapted from Analog Circuits SKY130. ocb_sky130_101_05888, core. See docs/blocks.md.
.subckt blk_ocb_101_05888 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n11 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n11 n11 vdd vdd ${pmos} ${mir}
G5 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n5 n4 n9 vss ${nmos} ${width}
${prefix}7 n5 n12 vdd vdd ${pmos} ${mir}
G8 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n12 n12 vdd vdd ${pmos} ${mir}
G10 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C11 n4 n5 1p
${prefix}12 vout1 n5 n10 vss ${nmos} ${width}
${prefix}13 vout1 n13 vdd vdd ${pmos} ${mir}
G14 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n13 n13 vdd vdd ${pmos} ${mir}
G16 n13 vss cur='v(vdd,vss)*vb*10u/vd'
R17 n5 n6 10k
C18 n6 vout1 1p
R19 n5 n7 10k
C20 n7 vout1 1p
.ends blk_ocb_101_05888
