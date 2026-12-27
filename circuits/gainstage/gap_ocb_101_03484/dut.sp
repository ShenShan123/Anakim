* Analog Circuits SKY130, ocb_sky130_101_03484. See docs/source-audit.md.
.subckt gap_ocb_101_03484 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n9 vss ${nmos} ${width}
${prefix}2 n4 n15 vdd vdd ${pmos} ${mir}
G3 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n15 n15 vdd vdd ${pmos} ${mir}
G5 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n5 1p
R7 n5 n4 10k
R8 vin1 n6 10k
${prefix}9 n7 vin1 n10 vss ${nmos} ${width}
${prefix}10 n7 n16 vdd vdd ${pmos} ${mir}
G11 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n16 n16 vdd vdd ${pmos} ${mir}
G13 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n7 n4 n11 vss ${nmos} ${width}
${prefix}15 n7 n17 vdd vdd ${pmos} ${mir}
G16 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n17 n17 vdd vdd ${pmos} ${mir}
G18 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n7 n6 n12 vss ${nmos} ${width}
${prefix}20 n7 n18 vdd vdd ${pmos} ${mir}
G21 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n18 n18 vdd vdd ${pmos} ${mir}
G23 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n8 n7 n13 vss ${nmos} ${width}
${prefix}25 n8 n19 vdd vdd ${pmos} ${mir}
G26 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 n19 n19 vdd vdd ${pmos} ${mir}
G28 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C29 n7 n8 1p
${prefix}30 vout1 n8 n14 vss ${nmos} ${width}
${prefix}31 vout1 n20 vdd vdd ${pmos} ${mir}
G32 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}33 n20 n20 vdd vdd ${pmos} ${mir}
G34 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C35 n8 vout1 1p
.ends gap_ocb_101_03484
