* Analog Circuits SKY130, ocb_sky130_101_07864. See docs/source-audit.md.
.subckt gap_ocb_101_07864 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n14 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n14 n14 vdd vdd ${pmos} ${mir}
G5 n14 vss cur='v(vdd,vss)*vb*10u/vd'
R6 vin1 n5 10k
${prefix}7 n6 n4 n9 vss ${nmos} ${width}
${prefix}8 n6 n15 vdd vdd ${pmos} ${mir}
G9 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n15 n15 vdd vdd ${pmos} ${mir}
G11 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n7 n4 n10 vss ${nmos} ${width}
${prefix}13 n7 n16 vdd vdd ${pmos} ${mir}
G14 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n16 n16 vdd vdd ${pmos} ${mir}
G16 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C17 n4 n7 1p
${prefix}18 n7 n5 n11 vss ${nmos} ${width}
${prefix}19 n7 n17 vdd vdd ${pmos} ${mir}
G20 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}21 n17 n17 vdd vdd ${pmos} ${mir}
G22 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C23 n5 n7 1p
${prefix}24 n7 n6 n12 vss ${nmos} ${width}
${prefix}25 n7 n18 vdd vdd ${pmos} ${mir}
G26 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 n18 n18 vdd vdd ${pmos} ${mir}
G28 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C29 n6 n7 1p
${prefix}30 vout1 n7 n13 vss ${nmos} ${width}
${prefix}31 vout1 n19 vdd vdd ${pmos} ${mir}
G32 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}33 n19 n19 vdd vdd ${pmos} ${mir}
G34 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C35 n7 vout1 1p
.ends gap_ocb_101_07864
