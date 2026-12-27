* Analog Circuits SKY130, ocb_sky130_101_06414. See docs/source-audit.md.
.subckt gap_ocb_101_06414 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n13 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n13 n13 vdd vdd ${pmos} ${mir}
G5 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 vout1 vin1 n9 vss ${nmos} ${width}
${prefix}7 vout1 n14 vdd vdd ${pmos} ${mir}
G8 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n14 n14 vdd vdd ${pmos} ${mir}
G10 n14 vss cur='v(vdd,vss)*vb*10u/vd'
R11 vin1 vout1 10k
R12 vin1 n5 10k
C13 n5 vout1 1p
${prefix}14 n6 n4 n10 vss ${nmos} ${width}
${prefix}15 n6 n15 vdd vdd ${pmos} ${mir}
G16 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n15 n15 vdd vdd ${pmos} ${mir}
G18 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C19 n4 n6 1p
${prefix}20 vout1 n4 n11 vss ${nmos} ${width}
${prefix}21 vout1 n16 vdd vdd ${pmos} ${mir}
G22 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n16 n16 vdd vdd ${pmos} ${mir}
G24 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C25 n4 n7 1p
R26 n7 vout1 10k
${prefix}27 vout1 n6 n12 vss ${nmos} ${width}
${prefix}28 vout1 n17 vdd vdd ${pmos} ${mir}
G29 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n17 n17 vdd vdd ${pmos} ${mir}
G31 n17 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_06414
