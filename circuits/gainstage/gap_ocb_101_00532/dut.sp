* Analog Circuits SKY130, ocb_sky130_101_00532. See docs/source-audit.md.
.subckt gap_ocb_101_00532 vdd vin1 vout1 vss
R1 vin1 n4 10k
C2 vin1 n4 1p
R3 vin1 n6 10k
C4 n6 n5 1p
${prefix}5 n7 vin1 n9 vss ${nmos} ${width}
${prefix}6 n7 n14 vdd vdd ${pmos} ${mir}
G7 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}8 n14 n14 vdd vdd ${pmos} ${mir}
G9 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n8 n4 n10 vss ${nmos} ${width}
${prefix}11 n8 n15 vdd vdd ${pmos} ${mir}
G12 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n15 n15 vdd vdd ${pmos} ${mir}
G14 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n7 n5 n11 vss ${nmos} ${width}
${prefix}16 n7 n16 vdd vdd ${pmos} ${mir}
G17 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n16 n16 vdd vdd ${pmos} ${mir}
G19 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n8 n7 n12 vss ${nmos} ${width}
${prefix}21 n8 n17 vdd vdd ${pmos} ${mir}
G22 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n17 n17 vdd vdd ${pmos} ${mir}
G24 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 vout1 n8 n13 vss ${nmos} ${width}
${prefix}26 vout1 n18 vdd vdd ${pmos} ${mir}
G27 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n18 n18 vdd vdd ${pmos} ${mir}
G29 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C30 n8 vout1 1p
C31 n8 vout1 1p
.ends gap_ocb_101_00532
