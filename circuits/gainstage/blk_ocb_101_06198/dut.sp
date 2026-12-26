* Adapted from Analog Circuits SKY130. ocb_sky130_101_06198, core. See docs/blocks.md.
.subckt blk_ocb_101_06198 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n6 vss ${nmos} ${width}
${prefix}2 n4 n9 vdd vdd ${pmos} ${mir}
G3 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n9 n9 vdd vdd ${pmos} ${mir}
G5 n9 vss cur='v(vdd,vss)*vb*10u/vd'
R6 vin1 vout1 10k
C7 vin1 vout1 1p
${prefix}8 n5 n4 n7 vss ${nmos} ${width}
${prefix}9 n5 n10 vdd vdd ${pmos} ${mir}
G10 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n10 n10 vdd vdd ${pmos} ${mir}
G12 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 vout1 n5 n8 vss ${nmos} ${width}
${prefix}14 vout1 n11 vdd vdd ${pmos} ${mir}
G15 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n11 n11 vdd vdd ${pmos} ${mir}
G17 n11 vss cur='v(vdd,vss)*vb*10u/vd'
C18 n5 vout1 1p
R19 n5 vout1 10k
C20 n5 vout1 1p
.ends blk_ocb_101_06198
