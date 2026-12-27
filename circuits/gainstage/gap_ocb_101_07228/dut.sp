* Analog Circuits SKY130, ocb_sky130_101_07228. See docs/source-audit.md.
.subckt gap_ocb_101_07228 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 n8 vss ${nmos} ${width}
${prefix}2 vout1 n13 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n13 n13 vdd vdd ${pmos} ${mir}
G5 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 vout1 1p
R7 vin1 vout1 10k
R8 vin1 n5 10k
C9 n5 n4 1p
${prefix}10 n6 vin1 n9 vss ${nmos} ${width}
${prefix}11 n6 n14 vdd vdd ${pmos} ${mir}
G12 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n14 n14 vdd vdd ${pmos} ${mir}
G14 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C15 vin1 n6 1p
${prefix}16 n6 n4 n10 vss ${nmos} ${width}
${prefix}17 n6 n15 vdd vdd ${pmos} ${mir}
G18 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n15 n15 vdd vdd ${pmos} ${mir}
G20 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C21 n4 n6 1p
${prefix}22 n7 n6 n11 vss ${nmos} ${width}
${prefix}23 n7 n16 vdd vdd ${pmos} ${mir}
G24 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n16 n16 vdd vdd ${pmos} ${mir}
G26 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 vout1 n7 n12 vss ${nmos} ${width}
${prefix}28 vout1 n17 vdd vdd ${pmos} ${mir}
G29 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n17 n17 vdd vdd ${pmos} ${mir}
G31 n17 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_07228
