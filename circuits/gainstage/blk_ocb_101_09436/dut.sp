* Adapted from Analog Circuits SKY130. ocb_sky130_101_09436, core. See docs/blocks.md.
.subckt blk_ocb_101_09436 vdd vin1 vout1 vss
R1 vin1 n4 10k
${prefix}2 n5 vin1 n6 vss ${nmos} ${width}
${prefix}3 n5 n9 vdd vdd ${pmos} ${mir}
G4 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}5 n9 n9 vdd vdd ${pmos} ${mir}
G6 n9 vss cur='v(vdd,vss)*vb*10u/vd'
C7 vin1 n5 1p
${prefix}8 n5 n4 n7 vss ${nmos} ${width}
${prefix}9 n5 n10 vdd vdd ${pmos} ${mir}
G10 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n10 n10 vdd vdd ${pmos} ${mir}
G12 n10 vss cur='v(vdd,vss)*vb*10u/vd'
C13 n4 n5 1p
${prefix}14 vout1 n5 n8 vss ${nmos} ${width}
${prefix}15 vout1 n11 vdd vdd ${pmos} ${mir}
G16 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n11 n11 vdd vdd ${pmos} ${mir}
G18 n11 vss cur='v(vdd,vss)*vb*10u/vd'
C19 n5 vout1 1p
R20 n5 vout1 10k
.ends blk_ocb_101_09436
