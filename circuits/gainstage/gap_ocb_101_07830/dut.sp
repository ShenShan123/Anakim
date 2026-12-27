* Analog Circuits SKY130, ocb_sky130_101_07830. See docs/source-audit.md.
.subckt gap_ocb_101_07830 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n9 vss ${nmos} ${width}
${prefix}2 n4 n14 vdd vdd ${pmos} ${mir}
G3 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n14 n14 vdd vdd ${pmos} ${mir}
G5 n14 vss cur='v(vdd,vss)*vb*10u/vd'
R6 n4 n6 10k
C7 n6 n5 1p
C8 n4 n7 1p
${prefix}9 n8 n4 n10 vss ${nmos} ${width}
${prefix}10 n8 n15 vdd vdd ${pmos} ${mir}
G11 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n15 n15 vdd vdd ${pmos} ${mir}
G13 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n8 n5 n11 vss ${nmos} ${width}
${prefix}15 n8 n16 vdd vdd ${pmos} ${mir}
G16 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n16 n16 vdd vdd ${pmos} ${mir}
G18 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n8 n7 n12 vss ${nmos} ${width}
${prefix}20 n8 n17 vdd vdd ${pmos} ${mir}
G21 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n17 n17 vdd vdd ${pmos} ${mir}
G23 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 vout1 n8 n13 vss ${nmos} ${width}
${prefix}25 vout1 n18 vdd vdd ${pmos} ${mir}
G26 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 n18 n18 vdd vdd ${pmos} ${mir}
G28 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C29 n8 vout1 1p
.ends gap_ocb_101_07830
