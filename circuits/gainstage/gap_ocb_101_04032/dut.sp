* Analog Circuits SKY130, ocb_sky130_101_04032. See docs/source-audit.md.
.subckt gap_ocb_101_04032 vdd vin1 vout1 vss
R1 vin1 n5 10k
C2 n5 n4 1p
R3 vin1 n6 10k
${prefix}4 n7 vin1 n9 vss ${nmos} ${width}
${prefix}5 n7 n14 vdd vdd ${pmos} ${mir}
G6 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}7 n14 n14 vdd vdd ${pmos} ${mir}
G8 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C9 vin1 n7 1p
${prefix}10 n7 n4 n10 vss ${nmos} ${width}
${prefix}11 n7 n15 vdd vdd ${pmos} ${mir}
G12 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n15 n15 vdd vdd ${pmos} ${mir}
G14 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C15 n4 n7 1p
${prefix}16 n7 n6 n11 vss ${nmos} ${width}
${prefix}17 n7 n16 vdd vdd ${pmos} ${mir}
G18 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n16 n16 vdd vdd ${pmos} ${mir}
G20 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C21 n6 n7 1p
${prefix}22 n8 n7 n12 vss ${nmos} ${width}
${prefix}23 n8 n17 vdd vdd ${pmos} ${mir}
G24 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n17 n17 vdd vdd ${pmos} ${mir}
G26 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 vout1 n8 n13 vss ${nmos} ${width}
${prefix}28 vout1 n18 vdd vdd ${pmos} ${mir}
G29 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n18 n18 vdd vdd ${pmos} ${mir}
G31 n18 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_04032
