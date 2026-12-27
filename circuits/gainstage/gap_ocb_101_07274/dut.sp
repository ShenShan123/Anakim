* Analog Circuits SKY130, ocb_sky130_101_07274. See docs/source-audit.md.
.subckt gap_ocb_101_07274 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n14 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n14 n14 vdd vdd ${pmos} ${mir}
G5 n14 vss cur='v(vdd,vss)*vb*10u/vd'
R6 vin1 n5 10k
C7 n5 vout1 1p
${prefix}8 n6 n4 n9 vss ${nmos} ${width}
${prefix}9 n6 n15 vdd vdd ${pmos} ${mir}
G10 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n15 n15 vdd vdd ${pmos} ${mir}
G12 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C13 n4 n6 1p
R14 n4 n6 10k
${prefix}15 vout1 n4 n10 vss ${nmos} ${width}
${prefix}16 vout1 n16 vdd vdd ${pmos} ${mir}
G17 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n16 n16 vdd vdd ${pmos} ${mir}
G19 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C20 n4 vout1 1p
R21 n4 vout1 10k
${prefix}22 n7 n4 n11 vss ${nmos} ${width}
${prefix}23 n7 n17 vdd vdd ${pmos} ${mir}
G24 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n17 n17 vdd vdd ${pmos} ${mir}
G26 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 n7 n6 n12 vss ${nmos} ${width}
${prefix}28 n7 n18 vdd vdd ${pmos} ${mir}
G29 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n18 n18 vdd vdd ${pmos} ${mir}
G31 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}32 vout1 n7 n13 vss ${nmos} ${width}
${prefix}33 vout1 n19 vdd vdd ${pmos} ${mir}
G34 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}35 n19 n19 vdd vdd ${pmos} ${mir}
G36 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C37 n7 vout1 1p
.ends gap_ocb_101_07274
