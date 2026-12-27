* Analog Circuits SKY130, ocb_sky130_101_08950. See docs/source-audit.md.
.subckt gap_ocb_101_08950 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n9 vss ${nmos} ${width}
${prefix}2 n4 n15 vdd vdd ${pmos} ${mir}
G3 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n15 n15 vdd vdd ${pmos} ${mir}
G5 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
R7 vin1 n6 10k
C8 n6 n5 1p
R9 vin1 n7 10k
C10 vin1 n7 1p
${prefix}11 vout1 n4 n10 vss ${nmos} ${width}
${prefix}12 vout1 n16 vdd vdd ${pmos} ${mir}
G13 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n16 n16 vdd vdd ${pmos} ${mir}
G15 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C16 n4 vout1 1p
R17 n4 vout1 10k
${prefix}18 n8 n4 n11 vss ${nmos} ${width}
${prefix}19 n8 n17 vdd vdd ${pmos} ${mir}
G20 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}21 n17 n17 vdd vdd ${pmos} ${mir}
G22 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C23 n4 n8 1p
${prefix}24 n8 n5 n12 vss ${nmos} ${width}
${prefix}25 n8 n18 vdd vdd ${pmos} ${mir}
G26 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 n18 n18 vdd vdd ${pmos} ${mir}
G28 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C29 n5 n8 1p
${prefix}30 n8 n7 n13 vss ${nmos} ${width}
${prefix}31 n8 n19 vdd vdd ${pmos} ${mir}
G32 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}33 n19 n19 vdd vdd ${pmos} ${mir}
G34 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C35 n7 n8 1p
${prefix}36 vout1 n8 n14 vss ${nmos} ${width}
${prefix}37 vout1 n20 vdd vdd ${pmos} ${mir}
G38 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}39 n20 n20 vdd vdd ${pmos} ${mir}
G40 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C41 n8 vout1 1p
.ends gap_ocb_101_08950
