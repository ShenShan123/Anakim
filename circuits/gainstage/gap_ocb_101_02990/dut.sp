* Analog Circuits SKY130, ocb_sky130_101_02990. See docs/source-audit.md.
.subckt gap_ocb_101_02990 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n13 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n13 n13 vdd vdd ${pmos} ${mir}
G5 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
C7 vin1 vout1 1p
${prefix}8 n5 n4 n9 vss ${nmos} ${width}
${prefix}9 n5 n14 vdd vdd ${pmos} ${mir}
G10 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n14 n14 vdd vdd ${pmos} ${mir}
G12 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 vout1 n5 n10 vss ${nmos} ${width}
${prefix}14 vout1 n15 vdd vdd ${pmos} ${mir}
G15 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n15 n15 vdd vdd ${pmos} ${mir}
G17 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 vout1 n5 n11 vss ${nmos} ${width}
${prefix}19 vout1 n16 vdd vdd ${pmos} ${mir}
G20 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}21 n16 n16 vdd vdd ${pmos} ${mir}
G22 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C23 n5 n6 1p
R24 n6 vout1 10k
${prefix}25 vout1 n5 n12 vss ${nmos} ${width}
${prefix}26 vout1 n17 vdd vdd ${pmos} ${mir}
G27 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n17 n17 vdd vdd ${pmos} ${mir}
G29 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C30 n5 n7 1p
R31 n7 vout1 10k
.ends gap_ocb_101_02990
