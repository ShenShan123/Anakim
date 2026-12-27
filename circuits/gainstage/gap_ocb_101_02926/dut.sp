* Analog Circuits SKY130, ocb_sky130_101_02926. See docs/source-audit.md.
.subckt gap_ocb_101_02926 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n10 vss ${nmos} ${width}
${prefix}2 n4 n15 vdd vdd ${pmos} ${mir}
G3 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n15 n15 vdd vdd ${pmos} ${mir}
G5 n15 vss cur='v(vdd,vss)*vb*10u/vd'
R6 vin1 n6 10k
C7 n6 n5 1p
R8 n4 n8 10k
C9 n8 n7 1p
${prefix}10 n9 n4 n11 vss ${nmos} ${width}
${prefix}11 n9 n16 vdd vdd ${pmos} ${mir}
G12 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n16 n16 vdd vdd ${pmos} ${mir}
G14 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n9 n5 n12 vss ${nmos} ${width}
${prefix}16 n9 n17 vdd vdd ${pmos} ${mir}
G17 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n17 n17 vdd vdd ${pmos} ${mir}
G19 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n9 n7 n13 vss ${nmos} ${width}
${prefix}21 n9 n18 vdd vdd ${pmos} ${mir}
G22 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n18 n18 vdd vdd ${pmos} ${mir}
G24 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 vout1 n9 n14 vss ${nmos} ${width}
${prefix}26 vout1 n19 vdd vdd ${pmos} ${mir}
G27 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n19 n19 vdd vdd ${pmos} ${mir}
G29 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C30 n9 vout1 1p
.ends gap_ocb_101_02926
