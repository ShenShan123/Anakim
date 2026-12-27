* Analog Circuits SKY130, ocb_sky130_101_01380. See docs/source-audit.md.
.subckt gap_ocb_101_01380 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n10 vss ${nmos} ${width}
${prefix}2 n4 n16 vdd vdd ${pmos} ${mir}
G3 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n16 n16 vdd vdd ${pmos} ${mir}
G5 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
R7 vin1 n6 10k
C8 n6 n5 1p
C9 vin1 n7 1p
${prefix}10 vout1 n4 n11 vss ${nmos} ${width}
${prefix}11 vout1 n17 vdd vdd ${pmos} ${mir}
G12 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n17 n17 vdd vdd ${pmos} ${mir}
G14 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C15 n4 n8 1p
R16 n8 vout1 10k
${prefix}17 n9 n4 n12 vss ${nmos} ${width}
${prefix}18 n9 n18 vdd vdd ${pmos} ${mir}
G19 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n18 n18 vdd vdd ${pmos} ${mir}
G21 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C22 n4 n9 1p
${prefix}23 n9 n5 n13 vss ${nmos} ${width}
${prefix}24 n9 n19 vdd vdd ${pmos} ${mir}
G25 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n19 n19 vdd vdd ${pmos} ${mir}
G27 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C28 n5 n9 1p
${prefix}29 n9 n7 n14 vss ${nmos} ${width}
${prefix}30 n9 n20 vdd vdd ${pmos} ${mir}
G31 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}32 n20 n20 vdd vdd ${pmos} ${mir}
G33 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C34 n7 n9 1p
${prefix}35 vout1 n9 n15 vss ${nmos} ${width}
${prefix}36 vout1 n21 vdd vdd ${pmos} ${mir}
G37 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}38 n21 n21 vdd vdd ${pmos} ${mir}
G39 n21 vss cur='v(vdd,vss)*vb*10u/vd'
C40 n9 vout1 1p
.ends gap_ocb_101_01380
