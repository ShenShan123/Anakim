* Analog Circuits SKY130, ocb_sky130_101_03384. See docs/source-audit.md.
.subckt gap_ocb_101_03384 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n9 vss ${nmos} ${width}
${prefix}2 n4 n15 vdd vdd ${pmos} ${mir}
G3 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n15 n15 vdd vdd ${pmos} ${mir}
G5 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
${prefix}7 n5 vin1 n10 vss ${nmos} ${width}
${prefix}8 n5 n16 vdd vdd ${pmos} ${mir}
G9 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n16 n16 vdd vdd ${pmos} ${mir}
G11 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n5 n4 n11 vss ${nmos} ${width}
${prefix}13 n5 n17 vdd vdd ${pmos} ${mir}
G14 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n17 n17 vdd vdd ${pmos} ${mir}
G16 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n6 n5 n12 vss ${nmos} ${width}
${prefix}18 n6 n18 vdd vdd ${pmos} ${mir}
G19 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n18 n18 vdd vdd ${pmos} ${mir}
G21 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 vout1 n5 n13 vss ${nmos} ${width}
${prefix}23 vout1 n19 vdd vdd ${pmos} ${mir}
G24 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n19 n19 vdd vdd ${pmos} ${mir}
G26 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C27 n5 n7 1p
R28 n7 vout1 10k
${prefix}29 vout1 n6 n14 vss ${nmos} ${width}
${prefix}30 vout1 n20 vdd vdd ${pmos} ${mir}
G31 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}32 n20 n20 vdd vdd ${pmos} ${mir}
G33 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C34 n6 vout1 1p
R35 n6 n8 10k
C36 n8 vout1 1p
.ends gap_ocb_101_03384
