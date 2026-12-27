* Analog Circuits SKY130, ocb_sky130_101_06488. See docs/source-audit.md.
.subckt gap_ocb_101_06488 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n13 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n13 n13 vdd vdd ${pmos} ${mir}
G5 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
R7 vin1 n6 10k
C8 n6 n5 1p
${prefix}9 vout1 n4 n9 vss ${nmos} ${width}
${prefix}10 vout1 n14 vdd vdd ${pmos} ${mir}
G11 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n14 n14 vdd vdd ${pmos} ${mir}
G13 n14 vss cur='v(vdd,vss)*vb*10u/vd'
R14 n4 vout1 10k
${prefix}15 n7 n4 n10 vss ${nmos} ${width}
${prefix}16 n7 n15 vdd vdd ${pmos} ${mir}
G17 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n15 n15 vdd vdd ${pmos} ${mir}
G19 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C20 n4 n7 1p
${prefix}21 n7 n5 n11 vss ${nmos} ${width}
${prefix}22 n7 n16 vdd vdd ${pmos} ${mir}
G23 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n16 n16 vdd vdd ${pmos} ${mir}
G25 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C26 n5 n7 1p
${prefix}27 vout1 n7 n12 vss ${nmos} ${width}
${prefix}28 vout1 n17 vdd vdd ${pmos} ${mir}
G29 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n17 n17 vdd vdd ${pmos} ${mir}
G31 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C32 n7 vout1 1p
.ends gap_ocb_101_06488
