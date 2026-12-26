* Adapted from Analog Circuits SKY130. ocb_sky130_101_01102, core. See docs/blocks.md.
.subckt blk_ocb_101_01102 vdd vin1 vout1 vss
R1 vin1 n5 10k
C2 n5 n4 1p
${prefix}3 n6 vin1 n7 vss ${nmos} ${width}
${prefix}4 n6 n10 vdd vdd ${pmos} ${mir}
G5 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n10 n10 vdd vdd ${pmos} ${mir}
G7 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}8 n6 n4 n8 vss ${nmos} ${width}
${prefix}9 n6 n11 vdd vdd ${pmos} ${mir}
G10 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n11 n11 vdd vdd ${pmos} ${mir}
G12 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 vout1 n6 n9 vss ${nmos} ${width}
${prefix}14 vout1 n12 vdd vdd ${pmos} ${mir}
G15 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n12 n12 vdd vdd ${pmos} ${mir}
G17 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C18 n6 vout1 1p
.ends blk_ocb_101_01102
