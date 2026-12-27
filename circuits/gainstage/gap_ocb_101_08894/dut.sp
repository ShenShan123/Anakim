* Analog Circuits SKY130, ocb_sky130_101_08894. See docs/source-audit.md.
.subckt gap_ocb_101_08894 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n9 vss ${nmos} ${width}
${prefix}2 n4 n14 vdd vdd ${pmos} ${mir}
G3 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n14 n14 vdd vdd ${pmos} ${mir}
G5 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
R7 vin1 n6 10k
C8 n6 n5 1p
R9 n4 vout1 10k
${prefix}10 vout1 n4 n10 vss ${nmos} ${width}
${prefix}11 vout1 n15 vdd vdd ${pmos} ${mir}
G12 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n15 n15 vdd vdd ${pmos} ${mir}
G14 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C15 n4 n7 1p
R16 n7 vout1 10k
${prefix}17 n8 n4 n11 vss ${nmos} ${width}
${prefix}18 n8 n16 vdd vdd ${pmos} ${mir}
G19 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n16 n16 vdd vdd ${pmos} ${mir}
G21 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C22 n4 n8 1p
${prefix}23 n8 n5 n12 vss ${nmos} ${width}
${prefix}24 n8 n17 vdd vdd ${pmos} ${mir}
G25 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n17 n17 vdd vdd ${pmos} ${mir}
G27 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C28 n5 n8 1p
${prefix}29 vout1 n8 n13 vss ${nmos} ${width}
${prefix}30 vout1 n18 vdd vdd ${pmos} ${mir}
G31 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}32 n18 n18 vdd vdd ${pmos} ${mir}
G33 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C34 n8 vout1 1p
.ends gap_ocb_101_08894
