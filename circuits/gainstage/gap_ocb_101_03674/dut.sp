* Analog Circuits SKY130, ocb_sky130_101_03674. See docs/source-audit.md.
.subckt gap_ocb_101_03674 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n14 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n14 n14 vdd vdd ${pmos} ${mir}
G5 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
${prefix}7 vout1 vin1 n9 vss ${nmos} ${width}
${prefix}8 vout1 n15 vdd vdd ${pmos} ${mir}
G9 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n15 n15 vdd vdd ${pmos} ${mir}
G11 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C12 vin1 vout1 1p
R13 vin1 n6 10k
C14 n6 n5 1p
${prefix}15 vout1 n4 n10 vss ${nmos} ${width}
${prefix}16 vout1 n16 vdd vdd ${pmos} ${mir}
G17 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n16 n16 vdd vdd ${pmos} ${mir}
G19 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C20 n4 vout1 1p
R21 n4 vout1 10k
${prefix}22 n7 n4 n11 vss ${nmos} ${width}
${prefix}23 n7 n17 vdd vdd ${pmos} ${mir}
G24 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n17 n17 vdd vdd ${pmos} ${mir}
G26 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 n7 n5 n12 vss ${nmos} ${width}
${prefix}28 n7 n18 vdd vdd ${pmos} ${mir}
G29 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n18 n18 vdd vdd ${pmos} ${mir}
G31 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}32 vout1 n7 n13 vss ${nmos} ${width}
${prefix}33 vout1 n19 vdd vdd ${pmos} ${mir}
G34 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}35 n19 n19 vdd vdd ${pmos} ${mir}
G36 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C37 n7 vout1 1p
.ends gap_ocb_101_03674
