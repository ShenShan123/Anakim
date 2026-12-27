* Analog Circuits SKY130, ocb_sky130_101_01600. See docs/source-audit.md.
.subckt gap_ocb_101_01600 vdd vin1 vout1 vss
R1 vin1 n5 10k
C2 n5 n4 1p
${prefix}3 n6 vin1 n8 vss ${nmos} ${width}
${prefix}4 n6 n14 vdd vdd ${pmos} ${mir}
G5 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n14 n14 vdd vdd ${pmos} ${mir}
G7 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}8 n6 n4 n9 vss ${nmos} ${width}
${prefix}9 n6 n15 vdd vdd ${pmos} ${mir}
G10 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n15 n15 vdd vdd ${pmos} ${mir}
G12 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n7 n6 n10 vss ${nmos} ${width}
${prefix}14 n7 n16 vdd vdd ${pmos} ${mir}
G15 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n16 n16 vdd vdd ${pmos} ${mir}
G17 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 vout1 n6 n11 vss ${nmos} ${width}
${prefix}19 vout1 n17 vdd vdd ${pmos} ${mir}
G20 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}21 n17 n17 vdd vdd ${pmos} ${mir}
G22 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C23 n6 vout1 1p
${prefix}24 vout1 n7 n12 vss ${nmos} ${width}
${prefix}25 vout1 n18 vdd vdd ${pmos} ${mir}
G26 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 n18 n18 vdd vdd ${pmos} ${mir}
G28 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C29 n7 vout1 1p
${prefix}30 vout1 n7 n13 vss ${nmos} ${width}
${prefix}31 vout1 n19 vdd vdd ${pmos} ${mir}
G32 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}33 n19 n19 vdd vdd ${pmos} ${mir}
G34 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C35 n7 vout1 1p
R36 n7 vout1 10k
.ends gap_ocb_101_01600
