* Analog Circuits SKY130, ocb_sky130_101_07690. See docs/source-audit.md.
.subckt gap_ocb_101_07690 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n14 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n14 n14 vdd vdd ${pmos} ${mir}
G5 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
${prefix}7 vout1 vin1 n9 vss ${nmos} ${width}
${prefix}8 vout1 n15 vdd vdd ${pmos} ${mir}
G9 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n15 n15 vdd vdd ${pmos} ${mir}
G11 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 vout1 n4 n10 vss ${nmos} ${width}
${prefix}13 vout1 n16 vdd vdd ${pmos} ${mir}
G14 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n16 n16 vdd vdd ${pmos} ${mir}
G16 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C17 n4 n5 1p
R18 n5 vout1 10k
R19 n4 n6 10k
${prefix}20 n7 n4 n11 vss ${nmos} ${width}
${prefix}21 n7 n17 vdd vdd ${pmos} ${mir}
G22 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n17 n17 vdd vdd ${pmos} ${mir}
G24 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n7 n6 n12 vss ${nmos} ${width}
${prefix}26 n7 n18 vdd vdd ${pmos} ${mir}
G27 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n18 n18 vdd vdd ${pmos} ${mir}
G29 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 vout1 n7 n13 vss ${nmos} ${width}
${prefix}31 vout1 n19 vdd vdd ${pmos} ${mir}
G32 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}33 n19 n19 vdd vdd ${pmos} ${mir}
G34 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C35 n7 vout1 1p
.ends gap_ocb_101_07690
