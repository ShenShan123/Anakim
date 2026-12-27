* Analog Circuits SKY130, ocb_sky130_101_03976. See docs/source-audit.md.
.subckt gap_ocb_101_03976 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n9 vss ${nmos} ${width}
${prefix}2 n4 n14 vdd vdd ${pmos} ${mir}
G3 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n14 n14 vdd vdd ${pmos} ${mir}
G5 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n5 1p
R7 n5 n4 10k
R8 vin1 vout1 10k
C9 vin1 vout1 1p
${prefix}10 n6 vin1 n10 vss ${nmos} ${width}
${prefix}11 n6 n15 vdd vdd ${pmos} ${mir}
G12 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n15 n15 vdd vdd ${pmos} ${mir}
G14 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n6 n4 n11 vss ${nmos} ${width}
${prefix}16 n6 n16 vdd vdd ${pmos} ${mir}
G17 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n16 n16 vdd vdd ${pmos} ${mir}
G19 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n7 n6 n12 vss ${nmos} ${width}
${prefix}21 n7 n17 vdd vdd ${pmos} ${mir}
G22 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n17 n17 vdd vdd ${pmos} ${mir}
G24 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 vout1 n7 n13 vss ${nmos} ${width}
${prefix}26 vout1 n18 vdd vdd ${pmos} ${mir}
G27 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n18 n18 vdd vdd ${pmos} ${mir}
G29 n18 vss cur='v(vdd,vss)*vb*10u/vd'
R30 n7 n8 10k
C31 n8 vout1 1p
.ends gap_ocb_101_03976
