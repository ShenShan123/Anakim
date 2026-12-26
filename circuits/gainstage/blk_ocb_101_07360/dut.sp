* Adapted from Analog Circuits SKY130. ocb_sky130_101_07360, core. See docs/blocks.md.
.subckt blk_ocb_101_07360 vdd vin1 vout1 vss
R1 vin1 n4 10k
C2 n4 vout1 1p
R3 vin1 n6 10k
C4 n6 n5 1p
${prefix}5 n7 vin1 n8 vss ${nmos} ${width}
${prefix}6 n7 n11 vdd vdd ${pmos} ${mir}
G7 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}8 n11 n11 vdd vdd ${pmos} ${mir}
G9 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n7 n5 n9 vss ${nmos} ${width}
${prefix}11 n7 n12 vdd vdd ${pmos} ${mir}
G12 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n12 n12 vdd vdd ${pmos} ${mir}
G14 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 vout1 n7 n10 vss ${nmos} ${width}
${prefix}16 vout1 n13 vdd vdd ${pmos} ${mir}
G17 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n13 n13 vdd vdd ${pmos} ${mir}
G19 n13 vss cur='v(vdd,vss)*vb*10u/vd'
.ends blk_ocb_101_07360
