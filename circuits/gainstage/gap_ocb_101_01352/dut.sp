* Analog Circuits SKY130, ocb_sky130_101_01352. See docs/source-audit.md.
.subckt gap_ocb_101_01352 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 n8 vss ${nmos} ${width}
${prefix}2 vout1 n12 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n12 n12 vdd vdd ${pmos} ${mir}
G5 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
R7 n4 vout1 10k
R8 vin1 n6 10k
C9 n6 n5 1p
${prefix}10 n7 vin1 n9 vss ${nmos} ${width}
${prefix}11 n7 n13 vdd vdd ${pmos} ${mir}
G12 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n13 n13 vdd vdd ${pmos} ${mir}
G14 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n7 n5 n10 vss ${nmos} ${width}
${prefix}16 n7 n14 vdd vdd ${pmos} ${mir}
G17 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n14 n14 vdd vdd ${pmos} ${mir}
G19 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 vout1 n7 n11 vss ${nmos} ${width}
${prefix}21 vout1 n15 vdd vdd ${pmos} ${mir}
G22 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n15 n15 vdd vdd ${pmos} ${mir}
G24 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C25 n7 vout1 1p
.ends gap_ocb_101_01352
