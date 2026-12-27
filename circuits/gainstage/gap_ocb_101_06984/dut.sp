* Analog Circuits SKY130, ocb_sky130_101_06984. See docs/source-audit.md.
.subckt gap_ocb_101_06984 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n7 vss ${nmos} ${width}
${prefix}2 n4 n13 vdd vdd ${pmos} ${mir}
G3 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n13 n13 vdd vdd ${pmos} ${mir}
G5 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
R7 vin1 n4 10k
R8 vin1 vout1 10k
C9 vin1 vout1 1p
${prefix}10 n5 vin1 n8 vss ${nmos} ${width}
${prefix}11 n5 n14 vdd vdd ${pmos} ${mir}
G12 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n14 n14 vdd vdd ${pmos} ${mir}
G14 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C15 vin1 n5 1p
${prefix}16 n5 n4 n9 vss ${nmos} ${width}
${prefix}17 n5 n15 vdd vdd ${pmos} ${mir}
G18 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n15 n15 vdd vdd ${pmos} ${mir}
G20 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C21 n4 n5 1p
${prefix}22 n6 n5 n10 vss ${nmos} ${width}
${prefix}23 n6 n16 vdd vdd ${pmos} ${mir}
G24 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n16 n16 vdd vdd ${pmos} ${mir}
G26 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 vout1 n6 n11 vss ${nmos} ${width}
${prefix}28 vout1 n17 vdd vdd ${pmos} ${mir}
G29 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n17 n17 vdd vdd ${pmos} ${mir}
G31 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}32 vout1 n6 n12 vss ${nmos} ${width}
${prefix}33 vout1 n18 vdd vdd ${pmos} ${mir}
G34 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}35 n18 n18 vdd vdd ${pmos} ${mir}
G36 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C37 n6 vout1 1p
R38 n6 vout1 10k
.ends gap_ocb_101_06984
