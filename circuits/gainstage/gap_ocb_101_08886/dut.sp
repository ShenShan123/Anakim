* Analog Circuits SKY130, ocb_sky130_101_08886. See docs/source-audit.md.
.subckt gap_ocb_101_08886 vdd vin1 vout1 vss
R1 vin1 n4 10k
C2 vin1 n4 1p
R3 vin1 n5 10k
C4 vin1 n5 1p
${prefix}5 n6 vin1 n8 vss ${nmos} ${width}
${prefix}6 n6 n14 vdd vdd ${pmos} ${mir}
G7 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}8 n14 n14 vdd vdd ${pmos} ${mir}
G9 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n6 n4 n9 vss ${nmos} ${width}
${prefix}11 n6 n15 vdd vdd ${pmos} ${mir}
G12 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n15 n15 vdd vdd ${pmos} ${mir}
G14 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n7 n5 n10 vss ${nmos} ${width}
${prefix}16 n7 n16 vdd vdd ${pmos} ${mir}
G17 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n16 n16 vdd vdd ${pmos} ${mir}
G19 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C20 n5 n7 1p
${prefix}21 n7 n6 n11 vss ${nmos} ${width}
${prefix}22 n7 n17 vdd vdd ${pmos} ${mir}
G23 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n17 n17 vdd vdd ${pmos} ${mir}
G25 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C26 n6 n7 1p
${prefix}27 vout1 n7 n12 vss ${nmos} ${width}
${prefix}28 vout1 n18 vdd vdd ${pmos} ${mir}
G29 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n18 n18 vdd vdd ${pmos} ${mir}
G31 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}32 vout1 n7 n13 vss ${nmos} ${width}
${prefix}33 vout1 n19 vdd vdd ${pmos} ${mir}
G34 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}35 n19 n19 vdd vdd ${pmos} ${mir}
G36 n19 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_08886
