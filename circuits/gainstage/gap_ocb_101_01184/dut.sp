* Analog Circuits SKY130, ocb_sky130_101_01184. See docs/source-audit.md.
.subckt gap_ocb_101_01184 vdd vin1 vout1 vss
R1 vin1 n4 10k
${prefix}2 n5 vin1 n8 vss ${nmos} ${width}
${prefix}3 n5 n14 vdd vdd ${pmos} ${mir}
G4 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}5 n14 n14 vdd vdd ${pmos} ${mir}
G6 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}7 n5 n4 n9 vss ${nmos} ${width}
${prefix}8 n5 n15 vdd vdd ${pmos} ${mir}
G9 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n15 n15 vdd vdd ${pmos} ${mir}
G11 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n6 n5 n10 vss ${nmos} ${width}
${prefix}13 n6 n16 vdd vdd ${pmos} ${mir}
G14 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n16 n16 vdd vdd ${pmos} ${mir}
G16 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n7 n5 n11 vss ${nmos} ${width}
${prefix}18 n7 n17 vdd vdd ${pmos} ${mir}
G19 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n17 n17 vdd vdd ${pmos} ${mir}
G21 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n7 n6 n12 vss ${nmos} ${width}
${prefix}23 n7 n18 vdd vdd ${pmos} ${mir}
G24 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n18 n18 vdd vdd ${pmos} ${mir}
G26 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 vout1 n7 n13 vss ${nmos} ${width}
${prefix}28 vout1 n19 vdd vdd ${pmos} ${mir}
G29 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n19 n19 vdd vdd ${pmos} ${mir}
G31 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C32 n7 vout1 1p
.ends gap_ocb_101_01184
