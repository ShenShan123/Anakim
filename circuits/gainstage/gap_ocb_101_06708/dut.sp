* Analog Circuits SKY130, ocb_sky130_101_06708. See docs/source-audit.md.
.subckt gap_ocb_101_06708 vdd vin1 vout1 vss
R1 vin1 vout1 10k
C2 vin1 vout1 1p
R3 vin1 n5 10k
C4 n5 n4 1p
${prefix}5 n6 vin1 n9 vss ${nmos} ${width}
${prefix}6 n6 n14 vdd vdd ${pmos} ${mir}
G7 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}8 n14 n14 vdd vdd ${pmos} ${mir}
G9 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n6 n4 n10 vss ${nmos} ${width}
${prefix}11 n6 n15 vdd vdd ${pmos} ${mir}
G12 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n15 n15 vdd vdd ${pmos} ${mir}
G14 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n7 n6 n11 vss ${nmos} ${width}
${prefix}16 n7 n16 vdd vdd ${pmos} ${mir}
G17 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n16 n16 vdd vdd ${pmos} ${mir}
G19 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C20 n6 n7 1p
${prefix}21 vout1 n7 n12 vss ${nmos} ${width}
${prefix}22 vout1 n17 vdd vdd ${pmos} ${mir}
G23 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n17 n17 vdd vdd ${pmos} ${mir}
G25 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 vout1 n7 n13 vss ${nmos} ${width}
${prefix}27 vout1 n18 vdd vdd ${pmos} ${mir}
G28 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n18 n18 vdd vdd ${pmos} ${mir}
G30 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C31 n7 n8 1p
R32 n8 vout1 10k
.ends gap_ocb_101_06708
