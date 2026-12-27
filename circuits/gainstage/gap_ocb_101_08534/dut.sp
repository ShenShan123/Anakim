* Analog Circuits SKY130, ocb_sky130_101_08534. See docs/source-audit.md.
.subckt gap_ocb_101_08534 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n9 vss ${nmos} ${width}
${prefix}2 n4 n15 vdd vdd ${pmos} ${mir}
G3 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n15 n15 vdd vdd ${pmos} ${mir}
G5 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n5 vin1 n10 vss ${nmos} ${width}
${prefix}7 n5 n16 vdd vdd ${pmos} ${mir}
G8 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n16 n16 vdd vdd ${pmos} ${mir}
G10 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n5 n4 n11 vss ${nmos} ${width}
${prefix}12 n5 n17 vdd vdd ${pmos} ${mir}
G13 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n17 n17 vdd vdd ${pmos} ${mir}
G15 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n6 n5 n12 vss ${nmos} ${width}
${prefix}17 n6 n18 vdd vdd ${pmos} ${mir}
G18 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n18 n18 vdd vdd ${pmos} ${mir}
G20 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C21 n5 n6 1p
R22 n5 n7 10k
C23 n7 vout1 1p
${prefix}24 vout1 n6 n13 vss ${nmos} ${width}
${prefix}25 vout1 n19 vdd vdd ${pmos} ${mir}
G26 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 n19 n19 vdd vdd ${pmos} ${mir}
G28 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C29 n6 vout1 1p
${prefix}30 vout1 n6 n14 vss ${nmos} ${width}
${prefix}31 vout1 n20 vdd vdd ${pmos} ${mir}
G32 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}33 n20 n20 vdd vdd ${pmos} ${mir}
G34 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C35 n6 n8 1p
R36 n8 vout1 10k
.ends gap_ocb_101_08534
