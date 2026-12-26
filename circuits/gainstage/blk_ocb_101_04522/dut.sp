* Adapted from Analog Circuits SKY130. ocb_sky130_101_04522, core. See docs/blocks.md.
.subckt blk_ocb_101_04522 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n6 vss ${nmos} ${width}
${prefix}2 n4 n9 vdd vdd ${pmos} ${mir}
G3 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n9 n9 vdd vdd ${pmos} ${mir}
G5 n9 vss cur='v(vdd,vss)*vb*10u/vd'
R6 vin1 n5 10k
C7 n5 vout1 1p
R8 vin1 vout1 10k
${prefix}9 vout1 n4 n7 vss ${nmos} ${width}
${prefix}10 vout1 n10 vdd vdd ${pmos} ${mir}
G11 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n10 n10 vdd vdd ${pmos} ${mir}
G13 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 vout1 n4 n8 vss ${nmos} ${width}
${prefix}15 vout1 n11 vdd vdd ${pmos} ${mir}
G16 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n11 n11 vdd vdd ${pmos} ${mir}
G18 n11 vss cur='v(vdd,vss)*vb*10u/vd'
C19 n4 vout1 1p
R20 n4 vout1 10k
.ends blk_ocb_101_04522
