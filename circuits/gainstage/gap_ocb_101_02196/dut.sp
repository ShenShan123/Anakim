* Analog Circuits SKY130, ocb_sky130_101_02196. See docs/source-audit.md.
.subckt gap_ocb_101_02196 vdd vin1 vout1 vss
C1 vin1 n4 1p
${prefix}2 n5 vin1 n8 vss ${nmos} ${width}
${prefix}3 n5 n13 vdd vdd ${pmos} ${mir}
G4 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}5 n13 n13 vdd vdd ${pmos} ${mir}
G6 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}7 n5 n4 n9 vss ${nmos} ${width}
${prefix}8 n5 n14 vdd vdd ${pmos} ${mir}
G9 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n14 n14 vdd vdd ${pmos} ${mir}
G11 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n6 n5 n10 vss ${nmos} ${width}
${prefix}13 n6 n15 vdd vdd ${pmos} ${mir}
G14 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n15 n15 vdd vdd ${pmos} ${mir}
G16 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 vout1 n5 n11 vss ${nmos} ${width}
${prefix}18 vout1 n16 vdd vdd ${pmos} ${mir}
G19 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n16 n16 vdd vdd ${pmos} ${mir}
G21 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C22 n5 n7 1p
R23 n7 vout1 10k
${prefix}24 vout1 n6 n12 vss ${nmos} ${width}
${prefix}25 vout1 n17 vdd vdd ${pmos} ${mir}
G26 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 n17 n17 vdd vdd ${pmos} ${mir}
G28 n17 vss cur='v(vdd,vss)*vb*10u/vd'
R29 n6 vout1 10k
C30 n6 vout1 1p
.ends gap_ocb_101_02196
