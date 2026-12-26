* Adapted from Analog Circuits SKY130. ocb_sky130_101_09960, core. See docs/blocks.md.
.subckt blk_ocb_101_09960 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n5 vss ${nmos} ${width}
${prefix}2 n4 n8 vdd vdd ${pmos} ${mir}
G3 n5 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n8 n8 vdd vdd ${pmos} ${mir}
G5 n8 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
${prefix}7 vout1 vin1 n6 vss ${nmos} ${width}
${prefix}8 vout1 n9 vdd vdd ${pmos} ${mir}
G9 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n9 n9 vdd vdd ${pmos} ${mir}
G11 n9 vss cur='v(vdd,vss)*vb*10u/vd'
R12 vin1 vout1 10k
R13 vin1 vout1 10k
C14 vin1 vout1 1p
${prefix}15 vout1 n4 n7 vss ${nmos} ${width}
${prefix}16 vout1 n10 vdd vdd ${pmos} ${mir}
G17 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n10 n10 vdd vdd ${pmos} ${mir}
G19 n10 vss cur='v(vdd,vss)*vb*10u/vd'
C20 n4 vout1 1p
.ends blk_ocb_101_09960
