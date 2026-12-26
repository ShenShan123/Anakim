* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_03838 vdd vin1 vout1 vss
R1 vin1 n4 10k
C2 vin1 n4 1p
${prefix}3 n5 vin1 n8 vss ${nmos} ${width}
${prefix}4 n5 n15 vdd vdd ${pmos} ${mir}
G5 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n15 n15 vdd vdd ${pmos} ${mir}
G7 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}8 n5 n4 n9 vss ${nmos} ${width}
${prefix}9 n5 n16 vdd vdd ${pmos} ${mir}
G10 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n16 n16 vdd vdd ${pmos} ${mir}
G12 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n6 n5 n10 vss ${nmos} ${width}
${prefix}14 n6 n17 vdd vdd ${pmos} ${mir}
G15 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n17 n17 vdd vdd ${pmos} ${mir}
G17 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 vout1 n5 n11 vss ${nmos} ${width}
${prefix}19 vout1 n18 vdd vdd ${pmos} ${mir}
G20 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}21 n18 n18 vdd vdd ${pmos} ${mir}
G22 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C23 n5 vout1 1p
R24 n5 vout1 10k
${prefix}25 n7 n5 n12 vss ${nmos} ${width}
${prefix}26 n7 n19 vdd vdd ${pmos} ${mir}
G27 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n19 n19 vdd vdd ${pmos} ${mir}
G29 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C30 n5 n7 1p
${prefix}31 n7 n6 n13 vss ${nmos} ${width}
${prefix}32 n7 n20 vdd vdd ${pmos} ${mir}
G33 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}34 n20 n20 vdd vdd ${pmos} ${mir}
G35 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C36 n6 n7 1p
${prefix}37 vout1 n7 n14 vss ${nmos} ${width}
${prefix}38 vout1 n21 vdd vdd ${pmos} ${mir}
G39 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}40 n21 n21 vdd vdd ${pmos} ${mir}
G41 n21 vss cur='v(vdd,vss)*vb*10u/vd'
C42 n7 vout1 1p
.ends sky_ocb_101_03838
