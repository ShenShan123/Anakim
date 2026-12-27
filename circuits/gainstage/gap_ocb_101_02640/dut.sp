* Analog Circuits SKY130, ocb_sky130_101_02640. See docs/source-audit.md.
.subckt gap_ocb_101_02640 vdd vin1 vout1 vss
R1 vin1 n4 10k
C2 vin1 n4 1p
R3 vin1 vout1 10k
C4 vin1 vout1 1p
${prefix}5 n5 vin1 n7 vss ${nmos} ${width}
${prefix}6 n5 n12 vdd vdd ${pmos} ${mir}
G7 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}8 n12 n12 vdd vdd ${pmos} ${mir}
G9 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n5 n4 n8 vss ${nmos} ${width}
${prefix}11 n5 n13 vdd vdd ${pmos} ${mir}
G12 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n13 n13 vdd vdd ${pmos} ${mir}
G14 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n6 n5 n9 vss ${nmos} ${width}
${prefix}16 n6 n14 vdd vdd ${pmos} ${mir}
G17 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n14 n14 vdd vdd ${pmos} ${mir}
G19 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 vout1 n5 n10 vss ${nmos} ${width}
${prefix}21 vout1 n15 vdd vdd ${pmos} ${mir}
G22 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n15 n15 vdd vdd ${pmos} ${mir}
G24 n15 vss cur='v(vdd,vss)*vb*10u/vd'
R25 n5 vout1 10k
${prefix}26 vout1 n6 n11 vss ${nmos} ${width}
${prefix}27 vout1 n16 vdd vdd ${pmos} ${mir}
G28 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n16 n16 vdd vdd ${pmos} ${mir}
G30 n16 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_02640
