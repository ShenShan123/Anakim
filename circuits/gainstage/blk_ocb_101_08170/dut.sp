* Adapted from Analog Circuits SKY130. ocb_sky130_101_08170, core. See docs/blocks.md.
.subckt blk_ocb_101_08170 vdd vin1 vout1 vss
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
C12 n4 vout1 1p
R13 n4 n6 10k
C14 n6 vout1 1p
${prefix}15 vout1 n5 n10 vss ${nmos} ${width}
${prefix}16 vout1 n13 vdd vdd ${pmos} ${mir}
G17 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n13 n13 vdd vdd ${pmos} ${mir}
G19 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C20 n5 vout1 1p
R21 n5 n7 10k
C22 n7 vout1 1p
.ends blk_ocb_101_08170
