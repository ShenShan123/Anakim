* Analog Circuits SKY130, ocb_sky130_101_07480. See docs/source-audit.md.
.subckt gap_ocb_101_07480 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n7 vss ${nmos} ${width}
${prefix}2 n4 n13 vdd vdd ${pmos} ${mir}
G3 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n13 n13 vdd vdd ${pmos} ${mir}
G5 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n5 n4 n8 vss ${nmos} ${width}
${prefix}7 n5 n14 vdd vdd ${pmos} ${mir}
G8 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n14 n14 vdd vdd ${pmos} ${mir}
G10 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C11 n4 n5 1p
R12 n4 n5 10k
${prefix}13 vout1 n4 n9 vss ${nmos} ${width}
${prefix}14 vout1 n15 vdd vdd ${pmos} ${mir}
G15 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n15 n15 vdd vdd ${pmos} ${mir}
G17 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C18 n4 vout1 1p
R19 n4 vout1 10k
${prefix}20 n6 n4 n10 vss ${nmos} ${width}
${prefix}21 n6 n16 vdd vdd ${pmos} ${mir}
G22 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n16 n16 vdd vdd ${pmos} ${mir}
G24 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C25 n4 n6 1p
${prefix}26 n6 n5 n11 vss ${nmos} ${width}
${prefix}27 n6 n17 vdd vdd ${pmos} ${mir}
G28 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n17 n17 vdd vdd ${pmos} ${mir}
G30 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C31 n5 n6 1p
${prefix}32 vout1 n6 n12 vss ${nmos} ${width}
${prefix}33 vout1 n18 vdd vdd ${pmos} ${mir}
G34 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}35 n18 n18 vdd vdd ${pmos} ${mir}
G36 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C37 n6 vout1 1p
.ends gap_ocb_101_07480
