* Analog Circuits SKY130, ocb_sky130_101_06354. See docs/source-audit.md.
.subckt gap_ocb_101_06354 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n10 vss ${nmos} ${width}
${prefix}2 n4 n15 vdd vdd ${pmos} ${mir}
G3 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n15 n15 vdd vdd ${pmos} ${mir}
G5 n15 vss cur='v(vdd,vss)*vb*10u/vd'
R6 vin1 n5 10k
C7 n5 vout1 1p
R8 n4 n7 10k
C9 n7 n6 1p
${prefix}10 vout1 n4 n11 vss ${nmos} ${width}
${prefix}11 vout1 n16 vdd vdd ${pmos} ${mir}
G12 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n16 n16 vdd vdd ${pmos} ${mir}
G14 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C15 n4 n8 1p
R16 n8 vout1 10k
${prefix}17 n9 n4 n12 vss ${nmos} ${width}
${prefix}18 n9 n17 vdd vdd ${pmos} ${mir}
G19 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n17 n17 vdd vdd ${pmos} ${mir}
G21 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C22 n4 n9 1p
${prefix}23 n9 n6 n13 vss ${nmos} ${width}
${prefix}24 n9 n18 vdd vdd ${pmos} ${mir}
G25 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n18 n18 vdd vdd ${pmos} ${mir}
G27 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C28 n6 n9 1p
${prefix}29 vout1 n9 n14 vss ${nmos} ${width}
${prefix}30 vout1 n19 vdd vdd ${pmos} ${mir}
G31 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}32 n19 n19 vdd vdd ${pmos} ${mir}
G33 n19 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_06354
