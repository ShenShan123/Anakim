* Adapted from Analog Circuits SKY130. ocb_sky130_101_02126, core. See docs/blocks.md.
.subckt blk_ocb_101_02126 vdd vin1 vout1 vss
R1 vin1 n4 10k
C2 vin1 n4 1p
C3 vin1 vout1 1p
${prefix}4 n5 vin1 n6 vss ${nmos} ${width}
${prefix}5 n5 n9 vdd vdd ${pmos} ${mir}
G6 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}7 n9 n9 vdd vdd ${pmos} ${mir}
G8 n9 vss cur='v(vdd,vss)*vb*10u/vd'
C9 vin1 n5 1p
${prefix}10 n5 n4 n7 vss ${nmos} ${width}
${prefix}11 n5 n10 vdd vdd ${pmos} ${mir}
G12 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n10 n10 vdd vdd ${pmos} ${mir}
G14 n10 vss cur='v(vdd,vss)*vb*10u/vd'
C15 n4 n5 1p
${prefix}16 vout1 n5 n8 vss ${nmos} ${width}
${prefix}17 vout1 n11 vdd vdd ${pmos} ${mir}
G18 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n11 n11 vdd vdd ${pmos} ${mir}
G20 n11 vss cur='v(vdd,vss)*vb*10u/vd'
C21 n5 vout1 1p
.ends blk_ocb_101_02126
