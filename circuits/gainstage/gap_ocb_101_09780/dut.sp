* Analog Circuits SKY130, ocb_sky130_101_09780. See docs/source-audit.md.
.subckt gap_ocb_101_09780 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n10 vss ${nmos} ${width}
${prefix}2 n4 n16 vdd vdd ${pmos} ${mir}
G3 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n16 n16 vdd vdd ${pmos} ${mir}
G5 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
R7 vin1 n5 10k
C8 n5 vout1 1p
${prefix}9 n6 n4 n11 vss ${nmos} ${width}
${prefix}10 n6 n17 vdd vdd ${pmos} ${mir}
G11 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n17 n17 vdd vdd ${pmos} ${mir}
G13 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C14 n4 n7 1p
R15 n7 n6 10k
${prefix}16 vout1 n4 n12 vss ${nmos} ${width}
${prefix}17 vout1 n18 vdd vdd ${pmos} ${mir}
G18 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n18 n18 vdd vdd ${pmos} ${mir}
G20 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C21 n4 n8 1p
R22 n8 vout1 10k
${prefix}23 n9 n4 n13 vss ${nmos} ${width}
${prefix}24 n9 n19 vdd vdd ${pmos} ${mir}
G25 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n19 n19 vdd vdd ${pmos} ${mir}
G27 n19 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n9 n6 n14 vss ${nmos} ${width}
${prefix}29 n9 n20 vdd vdd ${pmos} ${mir}
G30 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 n20 n20 vdd vdd ${pmos} ${mir}
G32 n20 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}33 vout1 n9 n15 vss ${nmos} ${width}
${prefix}34 vout1 n21 vdd vdd ${pmos} ${mir}
G35 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}36 n21 n21 vdd vdd ${pmos} ${mir}
G37 n21 vss cur='v(vdd,vss)*vb*10u/vd'
C38 n9 vout1 1p
.ends gap_ocb_101_09780
