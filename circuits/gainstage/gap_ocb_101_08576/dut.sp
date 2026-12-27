* Analog Circuits SKY130, ocb_sky130_101_08576. See docs/source-audit.md.
.subckt gap_ocb_101_08576 vdd vin1 vout1 vss
C1 vin1 n4 1p
${prefix}2 n5 vin1 n7 vss ${nmos} ${width}
${prefix}3 n5 n13 vdd vdd ${pmos} ${mir}
G4 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}5 n13 n13 vdd vdd ${pmos} ${mir}
G6 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}7 n5 n4 n8 vss ${nmos} ${width}
${prefix}8 n5 n14 vdd vdd ${pmos} ${mir}
G9 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n14 n14 vdd vdd ${pmos} ${mir}
G11 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n6 n5 n9 vss ${nmos} ${width}
${prefix}13 n6 n15 vdd vdd ${pmos} ${mir}
G14 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n15 n15 vdd vdd ${pmos} ${mir}
G16 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 vout1 n6 n10 vss ${nmos} ${width}
${prefix}18 vout1 n16 vdd vdd ${pmos} ${mir}
G19 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n16 n16 vdd vdd ${pmos} ${mir}
G21 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C22 n6 vout1 1p
${prefix}23 vout1 n6 n11 vss ${nmos} ${width}
${prefix}24 vout1 n17 vdd vdd ${pmos} ${mir}
G25 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n17 n17 vdd vdd ${pmos} ${mir}
G27 n17 vss cur='v(vdd,vss)*vb*10u/vd'
R28 n6 vout1 10k
${prefix}29 vout1 n6 n12 vss ${nmos} ${width}
${prefix}30 vout1 n18 vdd vdd ${pmos} ${mir}
G31 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}32 n18 n18 vdd vdd ${pmos} ${mir}
G33 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C34 n6 vout1 1p
R35 n6 vout1 10k
.ends gap_ocb_101_08576
