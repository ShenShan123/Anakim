* Adapted from Analog Circuits SKY130. ocb_sky130_101_02514, core. See docs/blocks.md.
.subckt blk_ocb_101_02514 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n11 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n11 n11 vdd vdd ${pmos} ${mir}
G5 n11 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
R7 vin1 n5 10k
C8 n5 vout1 1p
R9 vin1 n6 10k
C10 n6 vout1 1p
${prefix}11 n7 n4 n9 vss ${nmos} ${width}
${prefix}12 n7 n12 vdd vdd ${pmos} ${mir}
G13 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n12 n12 vdd vdd ${pmos} ${mir}
G15 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 vout1 n7 n10 vss ${nmos} ${width}
${prefix}17 vout1 n13 vdd vdd ${pmos} ${mir}
G18 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n13 n13 vdd vdd ${pmos} ${mir}
G20 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C21 n7 vout1 1p
.ends blk_ocb_101_02514
