* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_05268 vdd vin1 vout1 vss
R1 vin1 n4 10k
C2 vin1 n4 1p
${prefix}3 n5 vin1 n9 vss ${nmos} ${width}
${prefix}4 n5 n16 vdd vdd ${pmos} ${mir}
G5 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n16 n16 vdd vdd ${pmos} ${mir}
G7 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}8 n5 n4 n10 vss ${nmos} ${width}
${prefix}9 n5 n17 vdd vdd ${pmos} ${mir}
G10 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n17 n17 vdd vdd ${pmos} ${mir}
G12 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n6 n5 n11 vss ${nmos} ${width}
${prefix}14 n6 n18 vdd vdd ${pmos} ${mir}
G15 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n18 n18 vdd vdd ${pmos} ${mir}
G17 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C18 n5 n6 1p
${prefix}19 n7 n5 n12 vss ${nmos} ${width}
${prefix}20 n7 n19 vdd vdd ${pmos} ${mir}
G21 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n19 n19 vdd vdd ${pmos} ${mir}
G23 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C24 n5 n7 1p
${prefix}25 n7 n6 n13 vss ${nmos} ${width}
${prefix}26 n7 n20 vdd vdd ${pmos} ${mir}
G27 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n20 n20 vdd vdd ${pmos} ${mir}
G29 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C30 n6 n7 1p
${prefix}31 vout1 n7 n14 vss ${nmos} ${width}
${prefix}32 vout1 n21 vdd vdd ${pmos} ${mir}
G33 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}34 n21 n21 vdd vdd ${pmos} ${mir}
G35 n21 vss cur='v(vdd,vss)*vb*10u/vd'
C36 n7 vout1 1p
${prefix}37 vout1 n7 n15 vss ${nmos} ${width}
${prefix}38 vout1 n22 vdd vdd ${pmos} ${mir}
G39 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}40 n22 n22 vdd vdd ${pmos} ${mir}
G41 n22 vss cur='v(vdd,vss)*vb*10u/vd'
C42 n7 n8 1p
R43 n8 vout1 10k
.ends sky_ocb_101_05268
