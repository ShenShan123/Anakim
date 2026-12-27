* Analog Circuits SKY130, ocb_sky130_101_03480. See docs/source-audit.md.
.subckt gap_ocb_101_03480 vdd vin1 vout1 vss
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
C11 vin1 n6 1p
R12 n6 n5 10k
${prefix}13 vout1 n4 n11 vss ${nmos} ${width}
${prefix}14 vout1 n17 vdd vdd ${pmos} ${mir}
G15 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n17 n17 vdd vdd ${pmos} ${mir}
G17 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C18 n4 vout1 1p
R19 n4 vout1 10k
${prefix}20 n7 n4 n12 vss ${nmos} ${width}
${prefix}21 n7 n18 vdd vdd ${pmos} ${mir}
G22 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n18 n18 vdd vdd ${pmos} ${mir}
G24 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C25 n4 n7 1p
${prefix}26 n7 n5 n13 vss ${nmos} ${width}
${prefix}27 n7 n19 vdd vdd ${pmos} ${mir}
G28 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n19 n19 vdd vdd ${pmos} ${mir}
G30 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C31 n5 n7 1p
${prefix}32 vout1 n7 n14 vss ${nmos} ${width}
${prefix}33 vout1 n20 vdd vdd ${pmos} ${mir}
G34 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}35 n20 n20 vdd vdd ${pmos} ${mir}
G36 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C37 n7 vout1 1p
R38 n7 n8 10k
C39 n8 vout1 1p
.ends gap_ocb_101_03480
