* Adapted from Analog Circuits SKY130. ocb_sky130_101_07722, core. See docs/blocks.md.
.subckt blk_ocb_101_07722 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n5 vss ${nmos} ${width}
${prefix}2 n4 n8 vdd vdd ${pmos} ${mir}
G3 n5 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n8 n8 vdd vdd ${pmos} ${mir}
G5 n8 vss cur='v(vdd,vss)*vb*10u/vd'
R6 vin1 vout1 10k
C7 vin1 vout1 1p
R8 vin1 vout1 10k
C9 vin1 vout1 1p
${prefix}10 vout1 n4 n6 vss ${nmos} ${width}
${prefix}11 vout1 n9 vdd vdd ${pmos} ${mir}
G12 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n9 n9 vdd vdd ${pmos} ${mir}
G14 n9 vss cur='v(vdd,vss)*vb*10u/vd'
C15 n4 vout1 1p
${prefix}16 vout1 n4 n7 vss ${nmos} ${width}
${prefix}17 vout1 n10 vdd vdd ${pmos} ${mir}
G18 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n10 n10 vdd vdd ${pmos} ${mir}
G20 n10 vss cur='v(vdd,vss)*vb*10u/vd'
C21 n4 vout1 1p
.ends blk_ocb_101_07722
