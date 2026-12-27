* Analog Circuits SKY130, ocb_sky130_101_06122. See docs/source-audit.md.
.subckt gap_ocb_101_06122 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n10 vss ${nmos} ${width}
${prefix}2 n4 n16 vdd vdd ${pmos} ${mir}
G3 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n16 n16 vdd vdd ${pmos} ${mir}
G5 n16 vss cur='v(vdd,vss)*vb*10u/vd'
R6 vin1 n6 10k
C7 n6 n5 1p
R8 n4 n7 10k
${prefix}9 n8 n4 n11 vss ${nmos} ${width}
${prefix}10 n8 n17 vdd vdd ${pmos} ${mir}
G11 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n17 n17 vdd vdd ${pmos} ${mir}
G13 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C14 n4 n8 1p
${prefix}15 n8 n5 n12 vss ${nmos} ${width}
${prefix}16 n8 n18 vdd vdd ${pmos} ${mir}
G17 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n18 n18 vdd vdd ${pmos} ${mir}
G19 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C20 n5 n8 1p
${prefix}21 n8 n7 n13 vss ${nmos} ${width}
${prefix}22 n8 n19 vdd vdd ${pmos} ${mir}
G23 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n19 n19 vdd vdd ${pmos} ${mir}
G25 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C26 n7 n8 1p
${prefix}27 vout1 n8 n14 vss ${nmos} ${width}
${prefix}28 vout1 n20 vdd vdd ${pmos} ${mir}
G29 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n20 n20 vdd vdd ${pmos} ${mir}
G31 n20 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}32 vout1 n8 n15 vss ${nmos} ${width}
${prefix}33 vout1 n21 vdd vdd ${pmos} ${mir}
G34 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}35 n21 n21 vdd vdd ${pmos} ${mir}
G36 n21 vss cur='v(vdd,vss)*vb*10u/vd'
C37 n8 n9 1p
R38 n9 vout1 10k
.ends gap_ocb_101_06122
