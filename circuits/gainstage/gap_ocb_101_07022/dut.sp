* Analog Circuits SKY130, ocb_sky130_101_07022. See docs/source-audit.md.
.subckt gap_ocb_101_07022 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n14 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n14 n14 vdd vdd ${pmos} ${mir}
G5 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n5 n4 n9 vss ${nmos} ${width}
${prefix}7 n5 n15 vdd vdd ${pmos} ${mir}
G8 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n15 n15 vdd vdd ${pmos} ${mir}
G10 n15 vss cur='v(vdd,vss)*vb*10u/vd'
R11 n4 n5 10k
${prefix}12 vout1 n4 n10 vss ${nmos} ${width}
${prefix}13 vout1 n16 vdd vdd ${pmos} ${mir}
G14 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n16 n16 vdd vdd ${pmos} ${mir}
G16 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C17 n4 n6 1p
R18 n6 vout1 10k
${prefix}19 n7 n4 n11 vss ${nmos} ${width}
${prefix}20 n7 n17 vdd vdd ${pmos} ${mir}
G21 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n17 n17 vdd vdd ${pmos} ${mir}
G23 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n7 n5 n12 vss ${nmos} ${width}
${prefix}25 n7 n18 vdd vdd ${pmos} ${mir}
G26 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 n18 n18 vdd vdd ${pmos} ${mir}
G28 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 vout1 n7 n13 vss ${nmos} ${width}
${prefix}30 vout1 n19 vdd vdd ${pmos} ${mir}
G31 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}32 n19 n19 vdd vdd ${pmos} ${mir}
G33 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C34 n7 vout1 1p
C35 n7 vout1 1p
.ends gap_ocb_101_07022
