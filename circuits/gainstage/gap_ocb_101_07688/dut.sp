* Analog Circuits SKY130, ocb_sky130_101_07688. See docs/source-audit.md.
.subckt gap_ocb_101_07688 vdd vin1 vout1 vss
R1 vin1 n5 10k
C2 n5 n4 1p
${prefix}3 n6 vin1 n10 vss ${nmos} ${width}
${prefix}4 n6 n16 vdd vdd ${pmos} ${mir}
G5 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n16 n16 vdd vdd ${pmos} ${mir}
G7 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C8 vin1 n6 1p
${prefix}9 n6 n4 n11 vss ${nmos} ${width}
${prefix}10 n6 n17 vdd vdd ${pmos} ${mir}
G11 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n17 n17 vdd vdd ${pmos} ${mir}
G13 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C14 n4 n6 1p
${prefix}15 n7 n6 n12 vss ${nmos} ${width}
${prefix}16 n7 n18 vdd vdd ${pmos} ${mir}
G17 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n18 n18 vdd vdd ${pmos} ${mir}
G19 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n8 n6 n13 vss ${nmos} ${width}
${prefix}21 n8 n19 vdd vdd ${pmos} ${mir}
G22 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n19 n19 vdd vdd ${pmos} ${mir}
G24 n19 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n8 n7 n14 vss ${nmos} ${width}
${prefix}26 n8 n20 vdd vdd ${pmos} ${mir}
G27 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n20 n20 vdd vdd ${pmos} ${mir}
G29 n20 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 vout1 n8 n15 vss ${nmos} ${width}
${prefix}31 vout1 n21 vdd vdd ${pmos} ${mir}
G32 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}33 n21 n21 vdd vdd ${pmos} ${mir}
G34 n21 vss cur='v(vdd,vss)*vb*10u/vd'
R35 n8 n9 10k
C36 n9 vout1 1p
.ends gap_ocb_101_07688
