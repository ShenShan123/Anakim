* Analog Circuits SKY130, ocb_sky130_101_01698. See docs/source-audit.md.
.subckt gap_ocb_101_01698 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n14 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n14 n14 vdd vdd ${pmos} ${mir}
G5 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n5 vin1 n9 vss ${nmos} ${width}
${prefix}7 n5 n15 vdd vdd ${pmos} ${mir}
G8 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n15 n15 vdd vdd ${pmos} ${mir}
G10 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C11 vin1 n5 1p
R12 vin1 n5 10k
${prefix}13 vout1 n4 n10 vss ${nmos} ${width}
${prefix}14 vout1 n16 vdd vdd ${pmos} ${mir}
G15 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n16 n16 vdd vdd ${pmos} ${mir}
G17 n16 vss cur='v(vdd,vss)*vb*10u/vd'
R18 n4 vout1 10k
${prefix}19 n6 n4 n11 vss ${nmos} ${width}
${prefix}20 n6 n17 vdd vdd ${pmos} ${mir}
G21 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n17 n17 vdd vdd ${pmos} ${mir}
G23 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C24 n4 n6 1p
${prefix}25 n6 n5 n12 vss ${nmos} ${width}
${prefix}26 n6 n18 vdd vdd ${pmos} ${mir}
G27 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n18 n18 vdd vdd ${pmos} ${mir}
G29 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C30 n5 n6 1p
${prefix}31 vout1 n6 n13 vss ${nmos} ${width}
${prefix}32 vout1 n19 vdd vdd ${pmos} ${mir}
G33 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}34 n19 n19 vdd vdd ${pmos} ${mir}
G35 n19 vss cur='v(vdd,vss)*vb*10u/vd'
R36 n6 n7 10k
C37 n7 vout1 1p
.ends gap_ocb_101_01698
