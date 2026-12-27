* Analog Circuits SKY130, ocb_sky130_101_03102. See docs/source-audit.md.
.subckt gap_ocb_101_03102 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n9 vss ${nmos} ${width}
${prefix}2 n4 n15 vdd vdd ${pmos} ${mir}
G3 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n15 n15 vdd vdd ${pmos} ${mir}
G5 n15 vss cur='v(vdd,vss)*vb*10u/vd'
R6 vin1 n6 10k
C7 n6 n5 1p
${prefix}8 n7 vin1 n10 vss ${nmos} ${width}
${prefix}9 n7 n16 vdd vdd ${pmos} ${mir}
G10 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n16 n16 vdd vdd ${pmos} ${mir}
G12 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n8 n4 n11 vss ${nmos} ${width}
${prefix}14 n8 n17 vdd vdd ${pmos} ${mir}
G15 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n17 n17 vdd vdd ${pmos} ${mir}
G17 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n7 n5 n12 vss ${nmos} ${width}
${prefix}19 n7 n18 vdd vdd ${pmos} ${mir}
G20 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}21 n18 n18 vdd vdd ${pmos} ${mir}
G22 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n8 n7 n13 vss ${nmos} ${width}
${prefix}24 n8 n19 vdd vdd ${pmos} ${mir}
G25 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n19 n19 vdd vdd ${pmos} ${mir}
G27 n19 vss cur='v(vdd,vss)*vb*10u/vd'
R28 n7 vout1 10k
C29 n7 vout1 1p
${prefix}30 vout1 n8 n14 vss ${nmos} ${width}
${prefix}31 vout1 n20 vdd vdd ${pmos} ${mir}
G32 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}33 n20 n20 vdd vdd ${pmos} ${mir}
G34 n20 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_03102
