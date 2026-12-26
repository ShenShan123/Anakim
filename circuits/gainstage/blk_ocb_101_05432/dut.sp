* Adapted from Analog Circuits SKY130. ocb_sky130_101_05432, core. See docs/blocks.md.
.subckt blk_ocb_101_05432 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n7 vss ${nmos} ${width}
${prefix}2 n4 n10 vdd vdd ${pmos} ${mir}
G3 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n10 n10 vdd vdd ${pmos} ${mir}
G5 n10 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
${prefix}7 vout1 vin1 n8 vss ${nmos} ${width}
${prefix}8 vout1 n11 vdd vdd ${pmos} ${mir}
G9 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n11 n11 vdd vdd ${pmos} ${mir}
G11 n11 vss cur='v(vdd,vss)*vb*10u/vd'
C12 vin1 n5 1p
R13 n5 vout1 10k
R14 vin1 n6 10k
C15 n6 vout1 1p
${prefix}16 vout1 n4 n9 vss ${nmos} ${width}
${prefix}17 vout1 n12 vdd vdd ${pmos} ${mir}
G18 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n12 n12 vdd vdd ${pmos} ${mir}
G20 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C21 n4 vout1 1p
C22 n4 vout1 1p
.ends blk_ocb_101_05432
