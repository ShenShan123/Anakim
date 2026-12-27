* Analog Circuits SKY130, ocb_sky130_101_01040. See docs/source-audit.md.
.subckt gap_ocb_101_01040 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n7 vss ${nmos} ${width}
${prefix}2 n4 n13 vdd vdd ${pmos} ${mir}
G3 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n13 n13 vdd vdd ${pmos} ${mir}
G5 n13 vss cur='v(vdd,vss)*vb*10u/vd'
R6 vin1 n4 10k
${prefix}7 n5 vin1 n8 vss ${nmos} ${width}
${prefix}8 n5 n14 vdd vdd ${pmos} ${mir}
G9 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n14 n14 vdd vdd ${pmos} ${mir}
G11 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n5 n4 n9 vss ${nmos} ${width}
${prefix}13 n5 n15 vdd vdd ${pmos} ${mir}
G14 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n15 n15 vdd vdd ${pmos} ${mir}
G16 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n6 n5 n10 vss ${nmos} ${width}
${prefix}18 n6 n16 vdd vdd ${pmos} ${mir}
G19 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n16 n16 vdd vdd ${pmos} ${mir}
G21 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C22 n5 n6 1p
${prefix}23 vout1 n6 n11 vss ${nmos} ${width}
${prefix}24 vout1 n17 vdd vdd ${pmos} ${mir}
G25 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n17 n17 vdd vdd ${pmos} ${mir}
G27 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C28 n6 vout1 1p
${prefix}29 vout1 n6 n12 vss ${nmos} ${width}
${prefix}30 vout1 n18 vdd vdd ${pmos} ${mir}
G31 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}32 n18 n18 vdd vdd ${pmos} ${mir}
G33 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C34 n6 vout1 1p
R35 n6 vout1 10k
C36 n6 vout1 1p
.ends gap_ocb_101_01040
