* Analog Circuits SKY130, ocb_sky130_101_01090. See docs/source-audit.md.
.subckt gap_ocb_101_01090 vdd vin1 vout1 vss
C1 vin1 n4 1p
${prefix}2 n5 vin1 n7 vss ${nmos} ${width}
${prefix}3 n5 n13 vdd vdd ${pmos} ${mir}
G4 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}5 n13 n13 vdd vdd ${pmos} ${mir}
G6 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C7 vin1 n5 1p
${prefix}8 n5 n4 n8 vss ${nmos} ${width}
${prefix}9 n5 n14 vdd vdd ${pmos} ${mir}
G10 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n14 n14 vdd vdd ${pmos} ${mir}
G12 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C13 n4 n5 1p
${prefix}14 n6 n5 n9 vss ${nmos} ${width}
${prefix}15 n6 n15 vdd vdd ${pmos} ${mir}
G16 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n15 n15 vdd vdd ${pmos} ${mir}
G18 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 vout1 n5 n10 vss ${nmos} ${width}
${prefix}20 vout1 n16 vdd vdd ${pmos} ${mir}
G21 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n16 n16 vdd vdd ${pmos} ${mir}
G23 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C24 n5 vout1 1p
${prefix}25 vout1 n5 n11 vss ${nmos} ${width}
${prefix}26 vout1 n17 vdd vdd ${pmos} ${mir}
G27 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n17 n17 vdd vdd ${pmos} ${mir}
G29 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C30 n5 vout1 1p
R31 n5 vout1 10k
${prefix}32 vout1 n6 n12 vss ${nmos} ${width}
${prefix}33 vout1 n18 vdd vdd ${pmos} ${mir}
G34 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}35 n18 n18 vdd vdd ${pmos} ${mir}
G36 n18 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_01090
