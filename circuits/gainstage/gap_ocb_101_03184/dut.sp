* Analog Circuits SKY130, ocb_sky130_101_03184. See docs/source-audit.md.
.subckt gap_ocb_101_03184 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n5 vss ${nmos} ${width}
${prefix}2 n4 n9 vdd vdd ${pmos} ${mir}
G3 n5 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n9 n9 vdd vdd ${pmos} ${mir}
G5 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 vout1 vin1 n6 vss ${nmos} ${width}
${prefix}7 vout1 n10 vdd vdd ${pmos} ${mir}
G8 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n10 n10 vdd vdd ${pmos} ${mir}
G10 n10 vss cur='v(vdd,vss)*vb*10u/vd'
C11 vin1 vout1 1p
R12 vin1 vout1 10k
${prefix}13 vout1 n4 n7 vss ${nmos} ${width}
${prefix}14 vout1 n11 vdd vdd ${pmos} ${mir}
G15 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n11 n11 vdd vdd ${pmos} ${mir}
G17 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 vout1 n4 n8 vss ${nmos} ${width}
${prefix}19 vout1 n12 vdd vdd ${pmos} ${mir}
G20 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}21 n12 n12 vdd vdd ${pmos} ${mir}
G22 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C23 n4 vout1 1p
R24 n4 vout1 10k
.ends gap_ocb_101_03184
