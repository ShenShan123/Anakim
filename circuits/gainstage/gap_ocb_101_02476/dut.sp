* Analog Circuits SKY130, ocb_sky130_101_02476. See docs/source-audit.md.
.subckt gap_ocb_101_02476 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n14 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n14 n14 vdd vdd ${pmos} ${mir}
G5 n14 vss cur='v(vdd,vss)*vb*10u/vd'
R6 vin1 n6 10k
C7 n6 n5 1p
${prefix}8 vout1 n4 n9 vss ${nmos} ${width}
${prefix}9 vout1 n15 vdd vdd ${pmos} ${mir}
G10 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n15 n15 vdd vdd ${pmos} ${mir}
G12 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n7 n4 n10 vss ${nmos} ${width}
${prefix}14 n7 n16 vdd vdd ${pmos} ${mir}
G15 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n16 n16 vdd vdd ${pmos} ${mir}
G17 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n7 n5 n11 vss ${nmos} ${width}
${prefix}19 n7 n17 vdd vdd ${pmos} ${mir}
G20 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}21 n17 n17 vdd vdd ${pmos} ${mir}
G22 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 vout1 n7 n12 vss ${nmos} ${width}
${prefix}24 vout1 n18 vdd vdd ${pmos} ${mir}
G25 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n18 n18 vdd vdd ${pmos} ${mir}
G27 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C28 n7 vout1 1p
${prefix}29 vout1 n7 n13 vss ${nmos} ${width}
${prefix}30 vout1 n19 vdd vdd ${pmos} ${mir}
G31 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}32 n19 n19 vdd vdd ${pmos} ${mir}
G33 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C34 n7 vout1 1p
.ends gap_ocb_101_02476
