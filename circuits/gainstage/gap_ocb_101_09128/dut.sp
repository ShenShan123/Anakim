* Analog Circuits SKY130, ocb_sky130_101_09128. See docs/source-audit.md.
.subckt gap_ocb_101_09128 vdd vin1 vout1 vss
C1 vin1 n4 1p
${prefix}2 n5 vin1 n8 vss ${nmos} ${width}
${prefix}3 n5 n13 vdd vdd ${pmos} ${mir}
G4 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}5 n13 n13 vdd vdd ${pmos} ${mir}
G6 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C7 vin1 n5 1p
${prefix}8 n5 n4 n9 vss ${nmos} ${width}
${prefix}9 n5 n14 vdd vdd ${pmos} ${mir}
G10 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n14 n14 vdd vdd ${pmos} ${mir}
G12 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C13 n4 n5 1p
${prefix}14 n6 n5 n10 vss ${nmos} ${width}
${prefix}15 n6 n15 vdd vdd ${pmos} ${mir}
G16 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n15 n15 vdd vdd ${pmos} ${mir}
G18 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C19 n5 n6 1p
${prefix}20 vout1 n5 n11 vss ${nmos} ${width}
${prefix}21 vout1 n16 vdd vdd ${pmos} ${mir}
G22 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n16 n16 vdd vdd ${pmos} ${mir}
G24 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C25 n5 n7 1p
R26 n7 vout1 10k
${prefix}27 vout1 n6 n12 vss ${nmos} ${width}
${prefix}28 vout1 n17 vdd vdd ${pmos} ${mir}
G29 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n17 n17 vdd vdd ${pmos} ${mir}
G31 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C32 n6 vout1 1p
.ends gap_ocb_101_09128
