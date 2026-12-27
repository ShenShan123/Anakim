* Analog Circuits SKY130, ocb_sky130_101_04820. See docs/source-audit.md.
.subckt gap_ocb_101_04820 vdd vin1 vout1 vss
R1 vin1 n4 10k
${prefix}2 n5 vin1 n8 vss ${nmos} ${width}
${prefix}3 n5 n14 vdd vdd ${pmos} ${mir}
G4 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}5 n14 n14 vdd vdd ${pmos} ${mir}
G6 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}7 n5 n4 n9 vss ${nmos} ${width}
${prefix}8 n5 n15 vdd vdd ${pmos} ${mir}
G9 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n15 n15 vdd vdd ${pmos} ${mir}
G11 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n6 n5 n10 vss ${nmos} ${width}
${prefix}13 n6 n16 vdd vdd ${pmos} ${mir}
G14 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n16 n16 vdd vdd ${pmos} ${mir}
G16 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C17 n5 n6 1p
R18 n5 n6 10k
${prefix}19 n7 n5 n11 vss ${nmos} ${width}
${prefix}20 n7 n17 vdd vdd ${pmos} ${mir}
G21 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n17 n17 vdd vdd ${pmos} ${mir}
G23 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n7 n6 n12 vss ${nmos} ${width}
${prefix}25 n7 n18 vdd vdd ${pmos} ${mir}
G26 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 n18 n18 vdd vdd ${pmos} ${mir}
G28 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 vout1 n7 n13 vss ${nmos} ${width}
${prefix}30 vout1 n19 vdd vdd ${pmos} ${mir}
G31 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}32 n19 n19 vdd vdd ${pmos} ${mir}
G33 n19 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_04820
