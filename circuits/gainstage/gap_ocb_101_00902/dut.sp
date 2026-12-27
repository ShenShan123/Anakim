* Analog Circuits SKY130, ocb_sky130_101_00902. See docs/source-audit.md.
.subckt gap_ocb_101_00902 vdd vin1 vout1 vss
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
C12 n4 n6 1p
${prefix}13 n6 n5 n10 vss ${nmos} ${width}
${prefix}14 n6 n16 vdd vdd ${pmos} ${mir}
G15 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n16 n16 vdd vdd ${pmos} ${mir}
G17 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C18 n5 n6 1p
${prefix}19 vout1 n6 n11 vss ${nmos} ${width}
${prefix}20 vout1 n17 vdd vdd ${pmos} ${mir}
G21 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n17 n17 vdd vdd ${pmos} ${mir}
G23 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C24 n6 vout1 1p
${prefix}25 vout1 n6 n12 vss ${nmos} ${width}
${prefix}26 vout1 n18 vdd vdd ${pmos} ${mir}
G27 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n18 n18 vdd vdd ${pmos} ${mir}
G29 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C30 n6 vout1 1p
R31 n6 vout1 10k
${prefix}32 vout1 n6 n13 vss ${nmos} ${width}
${prefix}33 vout1 n19 vdd vdd ${pmos} ${mir}
G34 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}35 n19 n19 vdd vdd ${pmos} ${mir}
G36 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C37 n6 n7 1p
R38 n7 vout1 10k
.ends gap_ocb_101_00902
