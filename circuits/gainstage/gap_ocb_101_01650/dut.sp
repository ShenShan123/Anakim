* Analog Circuits SKY130, ocb_sky130_101_01650. See docs/source-audit.md.
.subckt gap_ocb_101_01650 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 n6 vss ${nmos} ${width}
${prefix}2 vout1 n10 vdd vdd ${pmos} ${mir}
G3 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n10 n10 vdd vdd ${pmos} ${mir}
G5 n10 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 vout1 1p
R7 vin1 vout1 10k
R8 vin1 n4 10k
C9 vin1 n4 1p
${prefix}10 n5 vin1 n7 vss ${nmos} ${width}
${prefix}11 n5 n11 vdd vdd ${pmos} ${mir}
G12 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n11 n11 vdd vdd ${pmos} ${mir}
G14 n11 vss cur='v(vdd,vss)*vb*10u/vd'
C15 vin1 n5 1p
${prefix}16 n5 n4 n8 vss ${nmos} ${width}
${prefix}17 n5 n12 vdd vdd ${pmos} ${mir}
G18 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n12 n12 vdd vdd ${pmos} ${mir}
G20 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C21 n4 n5 1p
${prefix}22 vout1 n5 n9 vss ${nmos} ${width}
${prefix}23 vout1 n13 vdd vdd ${pmos} ${mir}
G24 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n13 n13 vdd vdd ${pmos} ${mir}
G26 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C27 n5 vout1 1p
.ends gap_ocb_101_01650
