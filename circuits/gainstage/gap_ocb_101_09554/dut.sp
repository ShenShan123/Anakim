* Analog Circuits SKY130, ocb_sky130_101_09554. See docs/source-audit.md.
.subckt gap_ocb_101_09554 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n14 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n14 n14 vdd vdd ${pmos} ${mir}
G5 n14 vss cur='v(vdd,vss)*vb*10u/vd'
R6 vin1 n4 10k
R7 vin1 n5 10k
C8 n5 vout1 1p
${prefix}9 n6 vin1 n9 vss ${nmos} ${width}
${prefix}10 n6 n15 vdd vdd ${pmos} ${mir}
G11 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n15 n15 vdd vdd ${pmos} ${mir}
G13 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C14 vin1 n6 1p
${prefix}15 n6 n4 n10 vss ${nmos} ${width}
${prefix}16 n6 n16 vdd vdd ${pmos} ${mir}
G17 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n16 n16 vdd vdd ${pmos} ${mir}
G19 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C20 n4 n6 1p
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
C32 n7 vout1 1p
${prefix}33 vout1 n7 n13 vss ${nmos} ${width}
${prefix}34 vout1 n19 vdd vdd ${pmos} ${mir}
G35 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}36 n19 n19 vdd vdd ${pmos} ${mir}
G37 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C38 n7 vout1 1p
R39 n7 vout1 10k
.ends gap_ocb_101_09554
