* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_03274 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n9 vss ${nmos} ${width}
${prefix}2 n4 n16 vdd vdd ${pmos} ${mir}
G3 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n16 n16 vdd vdd ${pmos} ${mir}
G5 n16 vss cur='v(vdd,vss)*vb*10u/vd'
R6 vin1 n6 10k
C7 n6 n5 1p
${prefix}8 n7 vin1 n10 vss ${nmos} ${width}
${prefix}9 n7 n17 vdd vdd ${pmos} ${mir}
G10 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n17 n17 vdd vdd ${pmos} ${mir}
G12 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n7 n4 n11 vss ${nmos} ${width}
${prefix}14 n7 n18 vdd vdd ${pmos} ${mir}
G15 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n18 n18 vdd vdd ${pmos} ${mir}
G17 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n8 n5 n12 vss ${nmos} ${width}
${prefix}19 n8 n19 vdd vdd ${pmos} ${mir}
G20 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}21 n19 n19 vdd vdd ${pmos} ${mir}
G22 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C23 n5 n8 1p
${prefix}24 n8 n7 n13 vss ${nmos} ${width}
${prefix}25 n8 n20 vdd vdd ${pmos} ${mir}
G26 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 n20 n20 vdd vdd ${pmos} ${mir}
G28 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C29 n7 n8 1p
${prefix}30 vout1 n8 n14 vss ${nmos} ${width}
${prefix}31 vout1 n21 vdd vdd ${pmos} ${mir}
G32 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}33 n21 n21 vdd vdd ${pmos} ${mir}
G34 n21 vss cur='v(vdd,vss)*vb*10u/vd'
C35 n8 vout1 1p
${prefix}36 vout1 n8 n15 vss ${nmos} ${width}
${prefix}37 vout1 n22 vdd vdd ${pmos} ${mir}
G38 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}39 n22 n22 vdd vdd ${pmos} ${mir}
G40 n22 vss cur='v(vdd,vss)*vb*10u/vd'
C41 n8 vout1 1p
.ends sky_ocb_101_03274
