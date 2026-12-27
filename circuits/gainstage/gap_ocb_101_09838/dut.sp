* Analog Circuits SKY130, ocb_sky130_101_09838. See docs/source-audit.md.
.subckt gap_ocb_101_09838 vdd vin1 vout1 vss
C1 vin1 n4 1p
${prefix}2 n5 vin1 n9 vss ${nmos} ${width}
${prefix}3 n5 n15 vdd vdd ${pmos} ${mir}
G4 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}5 n15 n15 vdd vdd ${pmos} ${mir}
G6 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C7 vin1 n5 1p
${prefix}8 n5 n4 n10 vss ${nmos} ${width}
${prefix}9 n5 n16 vdd vdd ${pmos} ${mir}
G10 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n16 n16 vdd vdd ${pmos} ${mir}
G12 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C13 n4 n5 1p
${prefix}14 n6 n5 n11 vss ${nmos} ${width}
${prefix}15 n6 n17 vdd vdd ${pmos} ${mir}
G16 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n17 n17 vdd vdd ${pmos} ${mir}
G18 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C19 n5 n6 1p
${prefix}20 vout1 n6 n12 vss ${nmos} ${width}
${prefix}21 vout1 n18 vdd vdd ${pmos} ${mir}
G22 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n18 n18 vdd vdd ${pmos} ${mir}
G24 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 vout1 n6 n13 vss ${nmos} ${width}
${prefix}26 vout1 n19 vdd vdd ${pmos} ${mir}
G27 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n19 n19 vdd vdd ${pmos} ${mir}
G29 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C30 n6 n7 1p
R31 n7 vout1 10k
${prefix}32 vout1 n6 n14 vss ${nmos} ${width}
${prefix}33 vout1 n20 vdd vdd ${pmos} ${mir}
G34 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}35 n20 n20 vdd vdd ${pmos} ${mir}
G36 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C37 n6 n8 1p
R38 n8 vout1 10k
.ends gap_ocb_101_09838
