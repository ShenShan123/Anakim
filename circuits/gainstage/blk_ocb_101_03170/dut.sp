* Adapted from Analog Circuits SKY130. ocb_sky130_101_03170, core. See docs/blocks.md.
.subckt blk_ocb_101_03170 vdd vin1 vout1 vss
R1 vin1 n4 10k
C2 vin1 n4 1p
R3 vin1 vout1 10k
C4 vin1 vout1 1p
${prefix}5 n5 vin1 n6 vss ${nmos} ${width}
${prefix}6 n5 n9 vdd vdd ${pmos} ${mir}
G7 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}8 n9 n9 vdd vdd ${pmos} ${mir}
G9 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n5 n4 n7 vss ${nmos} ${width}
${prefix}11 n5 n10 vdd vdd ${pmos} ${mir}
G12 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n10 n10 vdd vdd ${pmos} ${mir}
G14 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 vout1 n5 n8 vss ${nmos} ${width}
${prefix}16 vout1 n11 vdd vdd ${pmos} ${mir}
G17 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n11 n11 vdd vdd ${pmos} ${mir}
G19 n11 vss cur='v(vdd,vss)*vb*10u/vd'
.ends blk_ocb_101_03170
