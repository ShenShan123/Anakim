* Analog Circuits SKY130, ocb_sky130_101_00152. See docs/source-audit.md.
.subckt gap_ocb_101_00152 vdd vin1 vout1 vss
R1 vin1 n4 10k
${prefix}2 n5 vin1 n9 vss ${nmos} ${width}
${prefix}3 n5 n14 vdd vdd ${pmos} ${mir}
G4 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}5 n14 n14 vdd vdd ${pmos} ${mir}
G6 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C7 vin1 n5 1p
${prefix}8 n5 n4 n10 vss ${nmos} ${width}
${prefix}9 n5 n15 vdd vdd ${pmos} ${mir}
G10 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n15 n15 vdd vdd ${pmos} ${mir}
G12 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C13 n4 n5 1p
R14 n5 n7 10k
C15 n7 n6 1p
${prefix}16 n8 n5 n11 vss ${nmos} ${width}
${prefix}17 n8 n16 vdd vdd ${pmos} ${mir}
G18 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n16 n16 vdd vdd ${pmos} ${mir}
G20 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C21 n5 n8 1p
${prefix}22 n8 n6 n12 vss ${nmos} ${width}
${prefix}23 n8 n17 vdd vdd ${pmos} ${mir}
G24 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n17 n17 vdd vdd ${pmos} ${mir}
G26 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C27 n6 n8 1p
${prefix}28 vout1 n8 n13 vss ${nmos} ${width}
${prefix}29 vout1 n18 vdd vdd ${pmos} ${mir}
G30 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 n18 n18 vdd vdd ${pmos} ${mir}
G32 n18 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_00152
