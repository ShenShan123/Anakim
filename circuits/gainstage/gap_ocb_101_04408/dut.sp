* Analog Circuits SKY130, ocb_sky130_101_04408. See docs/source-audit.md.
.subckt gap_ocb_101_04408 vdd vin1 vout1 vss
R1 vin1 n5 10k
C2 n5 n4 1p
${prefix}3 n6 vin1 n10 vss ${nmos} ${width}
${prefix}4 n6 n15 vdd vdd ${pmos} ${mir}
G5 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n15 n15 vdd vdd ${pmos} ${mir}
G7 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C8 vin1 n6 1p
${prefix}9 n6 n4 n11 vss ${nmos} ${width}
${prefix}10 n6 n16 vdd vdd ${pmos} ${mir}
G11 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n16 n16 vdd vdd ${pmos} ${mir}
G13 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C14 n4 n6 1p
${prefix}15 n7 n6 n12 vss ${nmos} ${width}
${prefix}16 n7 n17 vdd vdd ${pmos} ${mir}
G17 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n17 n17 vdd vdd ${pmos} ${mir}
G19 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 vout1 n6 n13 vss ${nmos} ${width}
${prefix}21 vout1 n18 vdd vdd ${pmos} ${mir}
G22 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n18 n18 vdd vdd ${pmos} ${mir}
G24 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C25 n6 n8 1p
R26 n8 vout1 10k
${prefix}27 vout1 n7 n14 vss ${nmos} ${width}
${prefix}28 vout1 n19 vdd vdd ${pmos} ${mir}
G29 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n19 n19 vdd vdd ${pmos} ${mir}
G31 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C32 n7 vout1 1p
R33 n7 n9 10k
C34 n9 vout1 1p
.ends gap_ocb_101_04408
