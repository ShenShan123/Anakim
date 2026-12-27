* Analog Circuits SKY130, ocb_sky130_101_02694. See docs/source-audit.md.
.subckt gap_ocb_101_02694 vdd vin1 vout1 vss
R1 vin1 n5 10k
C2 n5 n4 1p
${prefix}3 n6 vin1 n7 vss ${nmos} ${width}
${prefix}4 n6 n12 vdd vdd ${pmos} ${mir}
G5 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n12 n12 vdd vdd ${pmos} ${mir}
G7 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C8 vin1 n6 1p
${prefix}9 n6 n4 n8 vss ${nmos} ${width}
${prefix}10 n6 n13 vdd vdd ${pmos} ${mir}
G11 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n13 n13 vdd vdd ${pmos} ${mir}
G13 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C14 n4 n6 1p
${prefix}15 vout1 n6 n9 vss ${nmos} ${width}
${prefix}16 vout1 n14 vdd vdd ${pmos} ${mir}
G17 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n14 n14 vdd vdd ${pmos} ${mir}
G19 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 vout1 n6 n10 vss ${nmos} ${width}
${prefix}21 vout1 n15 vdd vdd ${pmos} ${mir}
G22 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n15 n15 vdd vdd ${pmos} ${mir}
G24 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C25 n6 vout1 1p
R26 n6 vout1 10k
${prefix}27 vout1 n6 n11 vss ${nmos} ${width}
${prefix}28 vout1 n16 vdd vdd ${pmos} ${mir}
G29 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n16 n16 vdd vdd ${pmos} ${mir}
G31 n16 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_02694
