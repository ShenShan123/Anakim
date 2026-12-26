* Adapted from Analog Circuits SKY130. ocb_sky130_101_01260, core. See docs/blocks.md.
.subckt blk_ocb_101_01260 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n5 vss ${nmos} ${width}
${prefix}2 n4 n7 vdd vdd ${pmos} ${mir}
G3 n5 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n7 n7 vdd vdd ${pmos} ${mir}
G5 n7 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
${prefix}7 vout1 n4 n6 vss ${nmos} ${width}
${prefix}8 vout1 n8 vdd vdd ${pmos} ${mir}
G9 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n8 n8 vdd vdd ${pmos} ${mir}
G11 n8 vss cur='v(vdd,vss)*vb*10u/vd'
C12 n4 vout1 1p
R13 n4 vout1 10k
C14 n4 vout1 1p
.ends blk_ocb_101_01260
