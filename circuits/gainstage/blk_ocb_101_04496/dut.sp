* Adapted from Analog Circuits SKY130. ocb_sky130_101_04496, core. See docs/blocks.md.
.subckt blk_ocb_101_04496 vdd vin1 vout1 vss
R1 vin1 vout1 10k
C2 vin1 vout1 1p
R3 vin1 n5 10k
C4 n5 n4 1p
${prefix}5 n6 vin1 n7 vss ${nmos} ${width}
${prefix}6 n6 n10 vdd vdd ${pmos} ${mir}
G7 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}8 n10 n10 vdd vdd ${pmos} ${mir}
G9 n10 vss cur='v(vdd,vss)*vb*10u/vd'
C10 vin1 n6 1p
${prefix}11 n6 n4 n8 vss ${nmos} ${width}
${prefix}12 n6 n11 vdd vdd ${pmos} ${mir}
G13 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n11 n11 vdd vdd ${pmos} ${mir}
G15 n11 vss cur='v(vdd,vss)*vb*10u/vd'
C16 n4 n6 1p
${prefix}17 vout1 n6 n9 vss ${nmos} ${width}
${prefix}18 vout1 n12 vdd vdd ${pmos} ${mir}
G19 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n12 n12 vdd vdd ${pmos} ${mir}
G21 n12 vss cur='v(vdd,vss)*vb*10u/vd'
R22 n6 vout1 10k
.ends blk_ocb_101_04496
