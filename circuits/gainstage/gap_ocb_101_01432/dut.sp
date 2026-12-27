* Analog Circuits SKY130, ocb_sky130_101_01432. See docs/source-audit.md.
.subckt gap_ocb_101_01432 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n9 vss ${nmos} ${width}
${prefix}2 n4 n15 vdd vdd ${pmos} ${mir}
G3 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n15 n15 vdd vdd ${pmos} ${mir}
G5 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
R7 vin1 n6 10k
C8 n6 n5 1p
${prefix}9 vout1 n4 n10 vss ${nmos} ${width}
${prefix}10 vout1 n16 vdd vdd ${pmos} ${mir}
G11 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n16 n16 vdd vdd ${pmos} ${mir}
G13 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C14 n4 vout1 1p
${prefix}15 n7 n4 n11 vss ${nmos} ${width}
${prefix}16 n7 n17 vdd vdd ${pmos} ${mir}
G17 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n17 n17 vdd vdd ${pmos} ${mir}
G19 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C20 n4 n7 1p
${prefix}21 n7 n5 n12 vss ${nmos} ${width}
${prefix}22 n7 n18 vdd vdd ${pmos} ${mir}
G23 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n18 n18 vdd vdd ${pmos} ${mir}
G25 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C26 n5 n7 1p
${prefix}27 vout1 n7 n13 vss ${nmos} ${width}
${prefix}28 vout1 n19 vdd vdd ${pmos} ${mir}
G29 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n19 n19 vdd vdd ${pmos} ${mir}
G31 n19 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}32 vout1 n7 n14 vss ${nmos} ${width}
${prefix}33 vout1 n20 vdd vdd ${pmos} ${mir}
G34 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}35 n20 n20 vdd vdd ${pmos} ${mir}
G36 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C37 n7 n8 1p
R38 n8 vout1 10k
.ends gap_ocb_101_01432
