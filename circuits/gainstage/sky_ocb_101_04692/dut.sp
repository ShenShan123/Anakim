* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_04692 vdd vin1 vout1 vss
R1 vin1 n5 10k
C2 n5 n4 1p
${prefix}3 n6 vin1 n9 vss ${nmos} ${width}
${prefix}4 n6 n16 vdd vdd ${pmos} ${mir}
G5 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n16 n16 vdd vdd ${pmos} ${mir}
G7 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}8 n6 n4 n10 vss ${nmos} ${width}
${prefix}9 n6 n17 vdd vdd ${pmos} ${mir}
G10 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n17 n17 vdd vdd ${pmos} ${mir}
G12 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n7 n6 n11 vss ${nmos} ${width}
${prefix}14 n7 n18 vdd vdd ${pmos} ${mir}
G15 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n18 n18 vdd vdd ${pmos} ${mir}
G17 n18 vss cur='v(vdd,vss)*vb*10u/vd'
R18 n6 n7 10k
${prefix}19 vout1 n6 n12 vss ${nmos} ${width}
${prefix}20 vout1 n19 vdd vdd ${pmos} ${mir}
G21 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n19 n19 vdd vdd ${pmos} ${mir}
G23 n19 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n8 n6 n13 vss ${nmos} ${width}
${prefix}25 n8 n20 vdd vdd ${pmos} ${mir}
G26 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 n20 n20 vdd vdd ${pmos} ${mir}
G28 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C29 n6 n8 1p
${prefix}30 n8 n7 n14 vss ${nmos} ${width}
${prefix}31 n8 n21 vdd vdd ${pmos} ${mir}
G32 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}33 n21 n21 vdd vdd ${pmos} ${mir}
G34 n21 vss cur='v(vdd,vss)*vb*10u/vd'
C35 n7 n8 1p
${prefix}36 vout1 n8 n15 vss ${nmos} ${width}
${prefix}37 vout1 n22 vdd vdd ${pmos} ${mir}
G38 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}39 n22 n22 vdd vdd ${pmos} ${mir}
G40 n22 vss cur='v(vdd,vss)*vb*10u/vd'
C41 n8 vout1 1p
.ends sky_ocb_101_04692
