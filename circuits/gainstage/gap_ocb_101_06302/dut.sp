* Analog Circuits SKY130, ocb_sky130_101_06302. See docs/source-audit.md.
.subckt gap_ocb_101_06302 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n10 vss ${nmos} ${width}
${prefix}2 n4 n16 vdd vdd ${pmos} ${mir}
G3 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n16 n16 vdd vdd ${pmos} ${mir}
G5 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n5 1p
R7 n5 n4 10k
R8 vin1 n7 10k
C9 n7 n6 1p
${prefix}10 n8 vin1 n11 vss ${nmos} ${width}
${prefix}11 n8 n17 vdd vdd ${pmos} ${mir}
G12 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n17 n17 vdd vdd ${pmos} ${mir}
G14 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C15 vin1 n8 1p
${prefix}16 n8 n4 n12 vss ${nmos} ${width}
${prefix}17 n8 n18 vdd vdd ${pmos} ${mir}
G18 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n18 n18 vdd vdd ${pmos} ${mir}
G20 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C21 n4 n8 1p
${prefix}22 n9 n6 n13 vss ${nmos} ${width}
${prefix}23 n9 n19 vdd vdd ${pmos} ${mir}
G24 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n19 n19 vdd vdd ${pmos} ${mir}
G26 n19 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 n9 n8 n14 vss ${nmos} ${width}
${prefix}28 n9 n20 vdd vdd ${pmos} ${mir}
G29 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n20 n20 vdd vdd ${pmos} ${mir}
G31 n20 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}32 vout1 n9 n15 vss ${nmos} ${width}
${prefix}33 vout1 n21 vdd vdd ${pmos} ${mir}
G34 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}35 n21 n21 vdd vdd ${pmos} ${mir}
G36 n21 vss cur='v(vdd,vss)*vb*10u/vd'
C37 n9 vout1 1p
.ends gap_ocb_101_06302
