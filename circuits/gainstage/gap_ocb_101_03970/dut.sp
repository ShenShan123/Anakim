* Analog Circuits SKY130, ocb_sky130_101_03970. See docs/source-audit.md.
.subckt gap_ocb_101_03970 vdd vin1 vout1 vss
R1 vin1 n4 10k
C2 vin1 n4 1p
${prefix}3 n5 vin1 n9 vss ${nmos} ${width}
${prefix}4 n5 n14 vdd vdd ${pmos} ${mir}
G5 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n14 n14 vdd vdd ${pmos} ${mir}
G7 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C8 vin1 n5 1p
${prefix}9 n5 n4 n10 vss ${nmos} ${width}
${prefix}10 n5 n15 vdd vdd ${pmos} ${mir}
G11 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n15 n15 vdd vdd ${pmos} ${mir}
G13 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C14 n4 n5 1p
${prefix}15 n6 n5 n11 vss ${nmos} ${width}
${prefix}16 n6 n16 vdd vdd ${pmos} ${mir}
G17 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n16 n16 vdd vdd ${pmos} ${mir}
G19 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 vout1 n6 n12 vss ${nmos} ${width}
${prefix}21 vout1 n17 vdd vdd ${pmos} ${mir}
G22 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n17 n17 vdd vdd ${pmos} ${mir}
G24 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C25 n6 vout1 1p
${prefix}26 vout1 n6 n13 vss ${nmos} ${width}
${prefix}27 vout1 n18 vdd vdd ${pmos} ${mir}
G28 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n18 n18 vdd vdd ${pmos} ${mir}
G30 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C31 n6 n7 1p
R32 n7 vout1 10k
R33 n6 n8 10k
C34 n8 vout1 1p
.ends gap_ocb_101_03970
