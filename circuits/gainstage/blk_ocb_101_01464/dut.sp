* Adapted from Analog Circuits SKY130. ocb_sky130_101_01464, core. See docs/blocks.md.
.subckt blk_ocb_101_01464 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n6 vss ${nmos} ${width}
${prefix}2 n4 n8 vdd vdd ${pmos} ${mir}
G3 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n8 n8 vdd vdd ${pmos} ${mir}
G5 n8 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
R7 vin1 n5 10k
C8 n5 vout1 1p
${prefix}9 vout1 n4 n7 vss ${nmos} ${width}
${prefix}10 vout1 n9 vdd vdd ${pmos} ${mir}
G11 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n9 n9 vdd vdd ${pmos} ${mir}
G13 n9 vss cur='v(vdd,vss)*vb*10u/vd'
C14 n4 vout1 1p
.ends blk_ocb_101_01464
