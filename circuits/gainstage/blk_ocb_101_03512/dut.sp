* Adapted from Analog Circuits SKY130. ocb_sky130_101_03512, core. See docs/blocks.md.
.subckt blk_ocb_101_03512 vdd vin1 vout1 vss
R1 vin1 n4 10k
C2 n4 vout1 1p
C3 vin1 n5 1p
${prefix}4 n6 vin1 n7 vss ${nmos} ${width}
${prefix}5 n6 n10 vdd vdd ${pmos} ${mir}
G6 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}7 n10 n10 vdd vdd ${pmos} ${mir}
G8 n10 vss cur='v(vdd,vss)*vb*10u/vd'
C9 vin1 n6 1p
${prefix}10 n6 n5 n8 vss ${nmos} ${width}
${prefix}11 n6 n11 vdd vdd ${pmos} ${mir}
G12 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n11 n11 vdd vdd ${pmos} ${mir}
G14 n11 vss cur='v(vdd,vss)*vb*10u/vd'
C15 n5 n6 1p
${prefix}16 vout1 n6 n9 vss ${nmos} ${width}
${prefix}17 vout1 n12 vdd vdd ${pmos} ${mir}
G18 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n12 n12 vdd vdd ${pmos} ${mir}
G20 n12 vss cur='v(vdd,vss)*vb*10u/vd'
.ends blk_ocb_101_03512
